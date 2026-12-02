extends SceneTree
## M14 oportunidades emergentes v2: nove geradores, no máximo 2 abertas, rotação, consequências persistentes na memória/relações, sem punição por ignorar.
const Op=preload("res://scripts/sim/oportunidades.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const Social=preload("res://scripts/sim/social.gd")
const Cat=preload("res://scripts/sim/catalogo.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func Progress_stats(w) -> Dictionary:
	return load("res://scripts/sim/progress.gd").ensure(w.camp()).stats

func make():
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	Mor.ensure(w.state)
	w.camp().needs.energy=1.0
	return w

func give(w,item: String,q: float) -> void:
	var c: Dictionary=w.camp()
	Campaign._add_lot(c,item,q,q*0.05,q*0.005,"market")
	c.counters.boughtC+=q*0.05
	c.counters.boughtN+=q*0.005

func _init() -> void:
	var w=make()
	var day: int=int(w.state.farm.world.day)
	# 1) colheita farta
	give(w,"cenoura",8.0)
	Op.daily(w.state,day)
	check(w.state.oportunidades.abertas.has("colheita_farta"),"8 kg de cenoura viram a oportunidade de colheita farta")
	var o: Dictionary=w.state.oportunidades.abertas.colheita_farta
	check(o.opcoes.size()>=3,"alternativas reais (conservar, vender, repartir)")
	var rel0: int=int(w.state.moradores.res.clara.rel_player.value)
	var q0: float=Campaign.qty(w.camp(),"cenoura")
	var r=Op.decide(w.state,"colheita_farta","repartir",day,4)
	check(r.ok and Campaign.qty(w.camp(),"cenoura")<q0 and int(w.state.moradores.res.clara.rel_player.value)==rel0+2,"repartir tira cenouras e a Clara passa a gostar mais")
	check(w.state.moradores.res.clara.know.has("jogador_generoso"),"Clara lembra do gesto")
	check(w.state.oportunidades.historico.size()==1,"memória registrada")
	# 2) aniversário: dia de aniversário real do catálogo
	var w2=make()
	var bd_day: int=-1
	var bid: String=""
	for d in range(120,600):
		for id in Cat.birthdays(d):
			if w2.state.moradores.res.has(id) and bid=="":
				bd_day=d
				bid=str(id)
	check(bid!="","existe um aniversário no catálogo")
	give(w2,"ovo",8.0)
	w2.state.farm.world.day=bd_day
	Op.daily(w2.state,bd_day)
	check(w2.state.oportunidades.abertas.has("aniversario"),"aniversário de %s vira oportunidade no dia" % bid)
	var rel_b: int=int(w2.state.moradores.res[bid].rel_player.value)
	var rb=Op.decide(w2.state,"aniversario","presente_ovos",bd_day,4)
	check(rb.ok and int(w2.state.moradores.res[bid].rel_player.value)==rel_b+3 and w2.state.moradores.res[bid].know.has("jogador_lembrou_aniversario"),"presente de aniversário: confiança sobe e %s lembra" % bid)
	# ignorar não pune: relação inalterada, só memória
	var w2b=make()
	w2b.state.farm.world.day=bd_day
	Op.daily(w2b.state,bd_day)
	var rel_i: int=int(w2b.state.moradores.res[bid].rel_player.value)
	Op.decide(w2b.state,"aniversario","ignorar",bd_day,4)
	check(int(w2b.state.moradores.res[bid].rel_player.value)==rel_i,"ignorar o aniversário não derruba a relação (sem punição)")
	# a oportunidade some sozinha no dia seguinte+1
	var w2c=make()
	w2c.state.farm.world.day=bd_day
	Op.daily(w2c.state,bd_day)
	Op.daily(w2c.state,bd_day+3)
	check(not w2c.state.oportunidades.abertas.has("aniversario"),"o aniversário expira sozinho")
	# 3) desentendimento
	var w3=make()
	Social.bump(w3.state.moradores,"tobias","helena",0.0,0.0,0.6)
	Op.daily(w3.state,day)
	check(w3.state.oportunidades.abertas.has("desentendimento"),"conflito alto entre vizinhos vira oportunidade de mediação")
	var c0: float=float(Social.get_pair(w3.state.moradores,"tobias","helena").conflito)
	var rm=Op.decide(w3.state,"desentendimento","mediar",day,4)
	var c1: float=float(Social.get_pair(w3.state.moradores,"tobias","helena").conflito)
	check(rm.ok and c1<c0-0.2,"mediar reduz o conflito (%.2f -> %.2f)" % [c0,c1])
	check(w3.state.moradores.res.tobias.know.has("jogador_mediou"),"os dois lembram da mediação")
	var w3b=make()
	Social.bump(w3b.state.moradores,"tobias","helena",0.0,0.0,0.6)
	Op.daily(w3b.state,day)
	var par: Array=w3b.state.oportunidades.abertas.desentendimento.par
	var ra=Op.decide(w3b.state,"desentendimento","apoiar",day,4)
	check(ra.ok and int(w3b.state.moradores.res[par[1]].rel_player.value)<int(Mor.ensure(make().state).res[par[1]].rel_player.value),"tomar partido tem custo com o outro lado")
	# 4) seca: canteiro plantado e seco
	var w4=make()
	var cell: int=int(w4.state.farm.garden.plots[0].index)
	w4.camp().plots[str(cell)]={"crop":"lettuce"}
	w4.state.farm.world.cells[cell].soil.water=10.0
	w4.state.farm.world.cells[cell].soil.snow=0.0
	Op.daily(w4.state,day)
	check(w4.state.oportunidades.abertas.has("seca_horta"),"canteiro plantado e seco vira oportunidade")
	# 5) lenha: frio, sem madeira, casa habitada
	var w5=make()
	w5.state.farm.world.last={"climate":{"tempC":2.0}}
	check(Op.facts(w5.state,day).has("lenha_inverno")==Campaign.house_lived_in(w5.state),"lenha: oportunidade só com frio, pouca madeira e casa habitada")
	# 6) feno com vaca
	var w6=make()
	var f6=Op.facts(w6.state,day)
	check(not f6.has("feno_baixo"),"sem vaca não há oportunidade de feno")
	# 6b) fauna regional: visitante noturno + porta aberta; primeiro avistamento
	var wf=make()
	wf.camp().structures.galinheiro.state="reparado"
	wf.camp().doors.galinheiro=true
	var FRm=load("res://scripts/sim/fauna_regional.gd")
	FRm.ensure(wf.state,{})
	wf.state.fauna_regional["visit_today"]=[{"sp":"raccoon","hora":23.0}]
	check(Op.facts(wf.state,day).has("rastros_noturnos"),"visitante noturno com a porta aberta vira oportunidade")
	wf.state.oportunidades=Op.ensure(wf.state)
	Op.daily(wf.state,day)
	check(wf.state.oportunidades.abertas.has("rastros_noturnos"),"aberta pelo gerador diário")
	Op.decide(wf.state,"rastros_noturnos","fechar_porta",day,4)
	check(not wf.camp().doors.galinheiro,"fechar a porta realmente fecha")
	check(not Op.facts(wf.state,day).has("rastros_noturnos"),"com a porta fechada o fato some")
	var wg=make()
	FRm.ensure(wg.state,{})
	FRm.avistar(wg.state,"deer",day)
	Op.daily(wg.state,day)
	check(wg.state.oportunidades.abertas.has("primeiro_avistamento"),"primeiro avistamento abre o diário naturalista")
	var rn=Op.decide(wg.state,"primeiro_avistamento","anotar",day,4)
	check(rn.ok and int(Progress_stats(wg).get("avistamentos",0))==1,"anotar soma ao diário e ao progresso")
	# 7) máximo de 2 abertas, rotação e nada obrigatório
	var w7=make()
	give(w7,"cenoura",9.0)
	give(w7,"ovo",14.0)
	give(w7,"leite",9.0)
	Social.bump(w7.state.moradores,"tobias","helena",0.0,0.0,0.6)
	Op.daily(w7.state,day)
	check(w7.state.oportunidades.abertas.size()<=Op.MAX_OPEN,"no máximo %d abertas ao mesmo tempo (%d)" % [Op.MAX_OPEN,w7.state.oportunidades.abertas.size()])
	var first: Array=w7.state.oportunidades.abertas.keys()
	var combos: Dictionary={}
	for k in range(9):
		var w8=make()
		give(w8,"cenoura",9.0)
		give(w8,"ovo",14.0)
		give(w8,"leite",9.0)
		Social.bump(w8.state.moradores,"tobias","helena",0.0,0.0,0.6)
		Op.daily(w8.state,day+k)
		var ks: Array=w8.state.oportunidades.abertas.keys()
		ks.sort()
		combos[",".join(ks)]=true
	check(combos.size()>=3,"a rotação diária varia quais aparecem primeiro (%d combinações em 9 dias)" % combos.size())
	var seen: Dictionary={}
	var w9=make()
	give(w9,"cenoura",9.0)
	give(w9,"ovo",14.0)
	give(w9,"leite",9.0)
	Social.bump(w9.state.moradores,"tobias","helena",0.0,0.0,0.6)
	for k in range(14):
		Op.daily(w9.state,day+k)
		for g in w9.state.oportunidades.abertas.keys():
			seen[g]=true
		for g in w9.state.oportunidades.abertas.keys():
			Op.decide(w9.state,g,w9.state.oportunidades.abertas[g].opcoes.back().id,day+k,4)
	check(seen.size()>=4,"ao longo de 14 dias aparecem pelo menos 4 oportunidades diferentes (%d)" % seen.size())
	# matéria: nenhuma decisão cria C/N do nada
	check(Campaign.validate(w9.state)=="","validate da campanha continua válido depois das decisões: %s" % Campaign.validate(w9.state))
	print("M14_OPORTUNIDADES ",JSON.stringify({"failures":failures.size(),"tipos":seen.keys()}))
	if failures.is_empty():
		print("M14_OPORTUNIDADES_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
