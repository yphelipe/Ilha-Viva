extends SceneTree
## M08 behavioural AI + residents + dialogue: godot --headless --path godot -s res://scripts/tests/ia_tests.gd
const AI=preload("res://scripts/sim/agent_ai.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
var failures: Array=[]

func check(cond: bool,msg: String) -> void:
	if not cond:
		failures.append(msg)
		push_error("FALHA: "+msg)

func _world(day: int,hour: float,facts: Array=[],rain: float=0.0,clima: String="seco",season: int=0) -> Dictionary:
	return {"day":day,"hour":hour,"rain":rain,"fatos":facts,"clima":clima,"season":season}

func _init() -> void:
	# ---- 1. Utility AI: determinism, personality, explanation
	var opts: Array=[{"id":"comer","considerations":[{"key":"fome","weight":2.0}]},{"id":"descansar","considerations":[{"key":"cansaco","weight":1.0}]},{"id":"fugir","considerations":[{"key":"medo","curve":"quad","weight":3.0}]}]
	var ctx: Dictionary={"fome":0.9,"cansaco":0.3,"medo":0.1}
	var r1: Dictionary=AI.evaluate(opts,ctx)
	var r2: Dictionary=AI.evaluate(opts,ctx)
	check(r1.id=="comer" and JSON.stringify(r1)==JSON.stringify(r2),"utilidade determinística e escolhe a necessidade dominante")
	check(AI.evaluate(opts,{"fome":0.2,"cansaco":0.1,"medo":0.95}).id=="fugir","medo alto domina")
	check(AI.evaluate(opts,{"fome":0.5,"cansaco":0.55,"medo":0.0},{"fome":0.3}).id=="descansar","personalidade muda o peso (fome pouco importante)")
	check(AI.evaluate([{"id":"x","veto":true,"considerations":[{"key":"fome","weight":1.0}]},{"id":"y","considerations":[{"key":"cansaco","weight":1.0}]}],ctx).id=="y","veto remove a opção")
	check(AI.explain(r1).contains("comer") and r1.why.size()>=1,"explicação da decisão")
	# ---- 2. memory decays, habituation is verifiable
	var mem: Array=[]
	AI.remember(mem,"perigo",Vector2(10,10),0.0,1.0)
	check(AI.recall(mem,"perigo",1.0).size()==1 and AI.recall(mem,"perigo",40.0).is_empty(),"memória decai (meia-vida 6 dias)")
	AI.remember(mem,"perigo",Vector2(12,12),2.0,1.0)
	check(mem.size()==1 and float(mem[0].w)>1.0,"memória reforça o mesmo lugar")
	var h: float=0.0
	for i in range(10):
		h=AI.habituate(h,true)
	check(h>0.3 and AI.flee_distance_scale(h)<AI.flee_distance_scale(0.0),"habituação aumenta com encontros inofensivos e reduz a distância de fuga")
	check(AI.habituate(h,false)<h*0.6,"um susto derruba a tolerância")
	check(AI.daily_decay(0.02)==0.0 and AI.habituate(0.0,true)>0.0,"decaimento diário limitado")
	# ---- 3. residents: data valid, routine, no teleport, no omniscience
	var errs: Array=[]
	for id in Mor.ids():
		var d: Dictionary=Mor.defs().moradores[id]
		for k in ["casa","trabalho","almoco"]:
			if not Mor.defs().grafo.nos.has(d[k]):
				errs.append("%s: lugar inexistente %s" % [id,d[k]])
		for f in d.interesses:
			if not Mor.defs().fatos.has(f) and not Mor.defs().grafo.nos.has(f):
				errs.append("%s: interesse desconhecido %s" % [id,f])
	for l in Mor.dialogs().linhas:
		for f in l.get("cond",{}).get("sabe",[]):
			if not Mor.defs().fatos.has(f):
				errs.append("linha %s: fato desconhecido %s" % [l.id,f])
	for e in Mor.defs().grafo.arestas:
		if not (Mor.defs().grafo.nos.has(e[0]) and Mor.defs().grafo.nos.has(e[1])):
			errs.append("aresta inválida")
	check(errs.is_empty(),"dados dos moradores inválidos: "+str(errs))
	var rota: Array=Mor.route("leste","galinheiro")      # M17: o galinheiro foi reimplantado no pasto leste, mais perto do nó "leste" (3 nós: leste → r1 → galinheiro)
	var comp: float=0.0
	for i in range(rota.size()-1):
		comp+=Mor.node_pos(rota[i]).distance_to(Mor.node_pos(rota[i+1]))
	check(rota.size()>=3 and rota[0]=="leste" and rota[rota.size()-1]=="galinheiro" and comp>=Mor.node_pos("leste").distance_to(Mor.node_pos("galinheiro"))-0.01,"rota pelo grafo")
	var state: Dictionary={"farm":{"world":{"day":0},"campaign":{"structures":{"galinheiro":{"state":"ruina"},"deposito":{"state":"parcial"},"cerca_horta":{"state":"quebrada"}},"progress":{"stats":{}},"flags":{}}}}
	var st: Dictionary=Mor.ensure(state)
	check(st.res.helena.on_map==false and st.res.helena.act=="em_casa","moradores começam em casa")
	var speed: float=float(Mor.defs().velocidade_px_min)
	var max_jump: float=0.0
	var seen_on_map: Dictionary={}
	var visited_work: Dictionary={}
	var world: Dictionary=_world(0,5.0)
	for minute in range(0,24*60,5):
		var hour: float=fposmod(5.0+float(minute)/60.0,24.0)
		world.hour=hour
		var before: Dictionary={}
		for id in st.res:
			before[id]=st.res[id].pos
		Mor.step(state,5.0,world)
		for id in st.res:
			var r: Dictionary=st.res[id]
			max_jump=maxf(max_jump,r.pos.distance_to(before[id])-speed*5.0)
			if r.on_map:
				seen_on_map[id]=true
			if r.act=="trabalhar" and r.pos.distance_to(Mor.node_pos(str(Mor.defs().moradores[id].trabalho)))<4.0:
				visited_work[id]=true
	check(max_jump<=0.01,"sem teleporte: deslocamento nunca excede a velocidade (%.2f px extra)" % max_jump)
	check(seen_on_map.size()==3 and visited_work.size()==3,"todos saem de casa e chegam ao trabalho na rotina")
	check(Mor.validate(state)=="","estado dos moradores válido")
	# at night everyone is home again (off the map) after 24h of simulation
	var sleeping: int=0
	for id in st.res:
		if not st.res[id].on_map:
			sleeping+=1
	check(sleeping==3,"à noite todos voltaram para casa (%d)" % sleeping)
	# ---- 4. limited perception: facts become known only by being near (or hearing)
	var s2: Dictionary=state.duplicate(true)
	s2.moradores.res.helena.know={}
	var w2: Dictionary=_world(3,9.0,["galinheiro_reformado"])
	# Helena works at the venda, far from the coop (>95 px): she does not know it while working
	for i in range(30):
		w2.hour=8.0+float(i)*5.0/60.0
		Mor.step(s2,5.0,w2)
	check(not s2.moradores.res.helena.know.has("galinheiro_reformado"),"Helena (na venda) não sabe do galinheiro sem ter visto ou ouvido")
	# Clara visits properties; Tobias passes the barn: simulate a day and check knowledge is only source obs/gossip
	var s3: Dictionary={"farm":s2.farm}
	var w3: Dictionary=_world(1,5.0,["galinheiro_reformado","horta_plantada","tem_galinhas"])
	for minute in range(0,3*24*60,5):
		w3.hour=fposmod(5.0+float(minute)/60.0,24.0)
		w3.day=1+int((5.0*60.0+float(minute))/1440.0)
		Mor.step(s3,5.0,w3)
	var knowers: int=0
	for id in s3.moradores.res:
		for f in s3.moradores.res[id].know:
			var src: String=str(s3.moradores.res[id].know[f].fonte)
			check(src=="obs" or Mor.defs().moradores.has(src),"fonte do conhecimento válida (%s/%s: %s)" % [id,f,src])
			knowers+=1
	check(knowers>=2,"depois de três dias alguém soube dos fatos por observação ou conversa (%d)" % knowers)
	var gossips: int=0
	for e in s3.moradores.log:
		if e.tipo=="conversa_independente":
			gossips+=1
	# ---- 5. unseen facts cannot be spoken: dialogue only draws from knowledge
	var s4: Dictionary={"farm":s2.farm}
	Mor.ensure(s4)
	var wd: Dictionary=_world(5,10.0,["galinheiro_reformado"],0.0,"seco",0)
	var t1: Dictionary=Mor.talk(s4,"helena",wd,0.5)
	check(t1.id=="h_primeira","primeira conversa é a apresentação")
	var banned: Array=["h_f_galinheiro","h_f_galinhas","h_f_colheita","h_f_cerca","h_f_casa"]
	var said: Array=[]
	for i in range(14):
		wd.day=6+i
		wd.hour=9.0+float(i%5)
		var t: Dictionary=Mor.talk(s4,"helena",wd,float(i)/14.0)
		said.append(t.id)
		check(not t.id in banned,"Helena citou um fato que ela não conhece (%s)" % t.id)
	var uniq: Dictionary={}
	for i in range(said.size()):
		uniq[said[i]]=true
		if i>=1:
			check(said[i]!=said[i-1],"fala repetida em sequência (%s)" % said[i])
	check(uniq.size()>=5,"variedade de falas em 14 conversas: %d" % uniq.size())
	# knowledge opens new lines, with the right source wording
	s4.moradores.res.helena.know["galinheiro_reformado"]={"dia":20,"fonte":"tobias"}
	wd.day=20
	wd.hour=10.0
	var found: String=""
	for i in range(10):
		wd.day=20+i*3
		var tt: Dictionary=Mor.talk(s4,"helena",wd,0.0)
		if tt.id=="h_f_galinheiro":
			found=tt.texto
			break
	check(found.begins_with("Ouvi de Tobias Wren que"),"a fala cita a fonte real do boato: '%s'" % found)
	# context: weather and season select different lines
	var s5: Dictionary={"farm":s2.farm}
	Mor.ensure(s5)
	Mor.talk(s5,"clara",_world(1,10.0),0.0)
	var rainy: Dictionary=Mor.talk(s5,"clara",_world(2,10.0,[],4.0,"chuva",0),0.0)
	check(rainy.id=="c_chuva","clima de chuva escolhe a fala de chuva (%s)" % rainy.id)
	# relationship and memory persist (state is plain data: round trip)
	var raw: String=Marshalls.raw_to_base64(var_to_bytes(s4))
	var back=bytes_to_var(Marshalls.base64_to_raw(raw))
	check(back is Dictionary and int(back.moradores.res.helena.rel_player.talks)==int(s4.moradores.res.helena.rel_player.talks) and Mor.validate(back)=="","relação e memória persistem no save")
	check(int(s4.moradores.res.helena.rel_player.value)>=1 and int(s4.moradores.res.helena.rel_player.value)<=100,"relação cresce com conversas e fica na faixa")
	# ---- 6. utility leisure respects personality and weather; trace explains
	var d_clara: Dictionary=Mor.defs().moradores.clara
	var d_tobias: Dictionary=Mor.defs().moradores.tobias
	var rc: Dictionary={"needs":{"energia":0.8,"social":0.5},"know":{}}
	var c_dry: Dictionary=Mor.choose_leisure(rc,d_clara,_world(1,17.0),0.0)
	check(c_dry.id=="visitar_propriedade","Clara (curiosa) visita a propriedade quando há novidade (%s)" % c_dry.id)
	var c_rain: Dictionary=Mor.choose_leisure({"needs":{"energia":0.8,"social":0.5},"know":{}},d_tobias,_world(1,17.0,[],6.0,"chuva"),0.0)
	check(c_rain.id=="descansar","Tobias (cauteloso) descansa em vez de sair na chuva forte (%s)" % c_rain.id)
	var tr_ok: bool=false
	for id in s3.moradores.res:
		for e in s3.moradores.res[id].trace:
			if str(e.porque)!="":
				tr_ok=true
	check(tr_ok,"rastro de decisões com motivo disponível")
	# ---- 7. LOD: far-away simulation uses coarse steps and still reaches the same place
	var sA: Dictionary={"farm":s2.farm}
	var sB: Dictionary={"farm":s2.farm}
	var wa: Dictionary=_world(1,6.0)
	var wb: Dictionary=_world(1,6.0)
	wb["player"]=Vector2(-5000,-5000)
	for i in range(10):
		wa.hour=6.0+float(i)*0.5
		wb.hour=wa.hour
		Mor.step(sA,30.0,wa)
		Mor.step(sB,30.0,wb)
	var diff: float=0.0
	for id in sA.moradores.res:
		diff=maxf(diff,sA.moradores.res[id].pos.distance_to(sB.moradores.res[id].pos))
	check(diff<25.0,"LOD não altera a rotina em período estável (11h, %.1f px)" % diff)
	print("M08_IA ",JSON.stringify({"failures":failures.size(),"falas_distintas":uniq.size(),"conhecimentos":knowers,"conversas_independentes":gossips}))
	if failures.is_empty():
		print("M08_IA_OK")
	quit(0 if failures.is_empty() else 1)
