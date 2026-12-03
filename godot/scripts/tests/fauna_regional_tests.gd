extends SceneTree
## M15 fauna regional: fichas completas, vidas realistas, presença condicionada (horário/estação/temperatura/chuva), migração contabilizada, população conservada, determinismo.
const FR=preload("res://scripts/sim/fauna_regional.gd")
const Eco=preload("res://scripts/sim/fauna_eco.gd")
var fails: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		fails.append(m)
		push_error("FALHA: "+m)
func ctx(month: int,hour: float,t: float,rain: float=0.0,extra: Dictionary={}) -> Dictionary:
	var c: Dictionary={"month":month,"hour":hour,"tempC":t,"rain":rain,"food":0.8,"shelter":0.8,"snow":false,"gelo":0.0}
	c.merge(extra,true)
	return c
func _init() -> void:
	var F: Dictionary=FR.fichas()
	check(F.size()>=15,"catálogo regional com %d fichas (ativas + planejadas)" % F.size())
	for k in FR.ativos():
		var f: Dictionary=F[k]
		for req in ["nome","cientifico","categoria","habitats","comprimento_m","dieta","vida_dias","reproducao","atividade","temperatura_c","migracao","abrigo","predadores","fonte","incerteza"]:
			check(f.has(req),"%s: ficha tem '%s'" % [k,req])
		check(float(f.vida_dias.media)<20000.0 and float(f.vida_dias.media)>=20.0,"%s: vida média plausível (%d d), sem 99999" % [k,int(f.vida_dias.media)])
		check(float(f.vida_dias.max)>=float(f.vida_dias.media),"%s: máximo >= média" % k)
	for k in ["beaver","otter","coyote","owl","lynx","bear"]:
		check(F.has(k) and str(F[k].categoria)=="planejada","%s planejado para habitat/território compatível (não povoa o terreno inicial)" % k)
	# vidas das espécies simuladas antigas corrigidas
	for k in Eco.SPECIES:
		check(int(Eco.SPECIES[k].life)<99999,"fauna_eco %s: vida realista (%d d)" % [k,int(Eco.SPECIES[k].life)])
	# presença condicionada
	check(FR.presence("raccoon",ctx(6,23.0,18.0))>FR.presence("raccoon",ctx(6,13.0,18.0))*5.0,"guaxinim: noturno")
	check(FR.presence("deer",ctx(6,6.5,15.0))>FR.presence("deer",ctx(6,13.0,15.0))*2.0,"veado: crepuscular")
	check(FR.presence("hummingbird",ctx(1,12.0,5.0))==0.0 and FR.presence("hummingbird",ctx(7,12.0,26.0))>0.4,"beija-flor: ausente no inverno (migração), ativo no verão")
	check(FR.presence("hummingbird",ctx(7,23.0,22.0))==0.0,"beija-flor: não ativo à noite")
	check(FR.presence("frog",ctx(7,22.0,22.0,5.0))>FR.presence("frog",ctx(7,22.0,22.0,0.0))*0.99,"rã: chuva não a reduz")
	check(FR.presence("frog",ctx(1,22.0,2.0))==0.0,"rã: inativa/hibernando abaixo de 6 °C")
	check(FR.presence("turtle",ctx(7,13.0,28.0))>FR.presence("turtle",ctx(7,8.0,20.0)),"tartaruga: toma sol no meio do dia quente")
	check(FR.presence("turtle",ctx(1,13.0,3.0))==0.0,"tartaruga: hiberna no frio")
	check(FR.presence("trout",ctx(7,12.0,26.0))==0.0 and FR.presence("trout",ctx(7,6.0,12.0))>0.3,"truta: água quente (>20 °C) inviabiliza")
	check(FR.presence("raccoon",ctx(1,23.0,-24.0))<FR.presence("raccoon",ctx(1,23.0,2.0)),"guaxinim: frio extremo reduz atividade")
	check(FR.presence("deer",ctx(11,6.5,2.0,0.0,{"food":0.2}))<FR.presence("deer",ctx(11,6.5,2.0,0.0,{"food":0.9})),"veado: pouco alimento reduz presença")
	check(FR.habitat_q("wood_duck",ctx(6,8.0,20.0,0.0,{"habitats":{"lagoa":1.0}}))>0.9 and FR.habitat_q("wood_duck",ctx(6,8.0,20.0,0.0,{"habitats":{"lagoa":1.0},"gelo":1.0}))==0.0,"pato: lagoa totalmente congelada = sem habitat")
	check(FR.habitat_q("turtle",ctx(6,8.0,20.0))==0.0,"sem lagoa na região inicial: tartaruga não povoa o terreno (nada de espécie por cenário)")
	# população: determinismo, conservação e ciclo anual
	var st1: Dictionary={}
	var st2: Dictionary={}
	var ledger_ok: bool=true
	var start_total: Dictionary={}
	var c0: Dictionary=ctx(1,12.0,5.0,0.0,{"habitats":{"mata_borda":0.8,"clareira":0.6,"pasto":0.7,"riacho":1.0,"quintal":0.8,"lagoa":1.0,"margem_umida":0.7}})
	FR.ensure(st1,c0)
	FR.ensure(st2,c0)
	for sp in FR.ativos():
		start_total[sp]=FR.total(st1,sp)
	var migr_out: Dictionary={}
	var min_hum: int=99
	for day in range(0,365*5):
		var month: int=1+int(posmod(day,365)/30.4)
		month=mini(month,12)
		var t: float=12.0-14.0*cos(TAU*(float(day%365)-15.0)/365.0)
		var c: Dictionary=ctx(month,12.0,t,0.0,{"habitats":c0.habitats})
		var e1: Array=FR.daily(st1,c,day)
		FR.daily(st2,c,day)
		for e in e1:
			if str(e.tipo)=="migracao_saida":
				migr_out[str(e.sp)]=int(migr_out.get(str(e.sp),0))+int(e.n)
		if day%365==200:
			min_hum=mini(min_hum,int(st1.fauna_regional.pop.hummingbird.n))
	check(JSON.stringify(st1.fauna_regional.pop)==JSON.stringify(st2.fauna_regional.pop),"determinístico: duas execuções idênticas")
	for sp in FR.ativos():
		if str(F[sp].categoria)=="ambiental":
			continue
		var p: Dictionary=st1.fauna_regional.pop[sp]
		var expect: int=int(start_total[sp])+int(p.births)+int(p.immig)-int(p.deaths)
		check(FR.total(st1,sp)==expect,"%s: população conserva (início %d + nasc %d + imigração %d - mortes %d = %d)" % [sp,int(start_total[sp]),int(p.births),int(p.immig),int(p.deaths),FR.total(st1,sp)])
		check(FR.total(st1,sp)<=FR.capacity(sp,c0)+2,"%s: população limitada pela capacidade do habitat (%d)" % [sp,FR.total(st1,sp)])
	check(int(migr_out.get("hummingbird",0))>0,"beija-flor migrou (saída contabilizada)")
	check(min_hum>0,"beija-flor volta a cada verão (n=%d no pico)" % min_hum)
	var alive_after: int=0
	for sp in FR.ativos():
		if str(F[sp].categoria)=="individual" and FR.total(st1,sp)>0:
			alive_after+=1
	check(alive_after>=5,"após 5 anos há pelo menos 5 espécies individuais persistindo (%d)" % alive_after)
	# visitas: só espécies individuais, horário coerente, sem teleporte (hora dentro de 0..24)
	var vs: Array=FR.visits(st1,ctx(6,12.0,20.0,0.0,{"habitats":c0.habitats}),400)
	for v in vs:
		check(str(F[v.sp].categoria)=="individual" and float(v.hora)>=0.0 and float(v.hora)<25.0,"visita válida de %s" % v.sp)
	check(FR.avistar(st1,"deer",400) and not FR.avistar(st1,"deer",401),"diário naturalista: primeiro avistamento marcado uma vez")
	# PF-28: habitats e distribuição não dependem do jogador.
	var cx: Dictionary=ctx(6,12.0,20.0)
	var rr: Dictionary={1:ctx(6,12.0,20.0,0.0,{"habitats":{"pasto":1.0}}),2:ctx(6,12.0,20.0,0.0,{"habitats":{"lagoa":1.0}}),3:ctx(6,12.0,20.0,0.0,{"habitats":{"mata_borda":1.0}})}
	for j in range(30):
		check(FR.region_for_visit("turtle",rr,400,j)==2,"tartaruga só atribuída à região com lagoa")
	check(FR.region_for_visit("turtle",{1:rr[1]},400,0)==0,"sem habitat não agenda visita")
	check(FR.valley_context(cx,rr).habitats.lagoa==1.0,"habitats do vale incluem região fora da propriedade")
	var regions: Dictionary=FR.territory_contexts(cx,true)
	var baseline: Dictionary=FR.valley_context(cx,regions)
	var moved: Dictionary=cx.duplicate(true)
	moved["hero_position"]=Vector2(2500,1400)
	moved["habitats"]={"lagoa":0.0}
	check(FR.valley_context(moved,FR.territory_contexts(moved,true)).habitats==baseline.habitats,"contexto territorial ignora posição e habitat do jogador")
	var va: Dictionary={}
	var vb: Dictionary={}
	var pa: Array=FR.territorial_visits(va,cx,400,true)
	var pb: Array=FR.territorial_visits(vb,moved,400,true)
	check(JSON.stringify(pa)==JSON.stringify(pb),"agenda territorial determinística sem posição do jogador")
	for v in pa:
		check(regions.has(v.region) and FR.habitat_q(v.sp,regions[v.region])>0.0,"visita em região compatível")
	# O relógio do modelo avança fauna sem cena e durante salto de dias.
	var S=preload("res://scripts/tests/scenarios.gd")
	var w=S.make({"profile":"campaign","regional_atlas":true})
	var day0: int=w.day()
	w.sync_regional_fauna()
	check(int(w.state.fauna_regional.last_day)==day0,"população inicial sincronizada sem cena")
	var snapshot: String=JSON.stringify(w.state.fauna_regional)
	w.sync_regional_fauna()
	check(JSON.stringify(w.state.fauna_regional)==snapshot,"sincronização no mesmo dia idempotente")
	w.advance(1440.0*3.0)
	check(w.day()==day0+3 and int(w.state.fauna_regional.last_day)==w.day(),"fauna atualizada em avanço de três dias sem jogador")
	print("M15_FAUNA_REGIONAL fichas=%d falhas=%d" % [F.size(),fails.size()])
	if fails.is_empty():
		print("M15_FAUNA_REGIONAL_OK")
	else:
		for f in fails:
			print("  - ",f)
	quit(0 if fails.is_empty() else 1)
