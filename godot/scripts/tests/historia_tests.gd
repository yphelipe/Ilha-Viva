extends SceneTree
## M14 histórias pessoais: cenas de Tobias e Clara disparam por FATOS reais (gestos do jogador via oportunidades), nunca por sorteio, e não aprovam família/relações novas.
const Cut=preload("res://scripts/sim/cutscenes.gd")
const Op=preload("res://scripts/sim/oportunidades.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const Cat=preload("res://scripts/sim/catalogo.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var fails: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		fails.append(m)
		push_error("FALHA: "+m)
func _init() -> void:
	Cut.reset_cache()
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	Mor.ensure(w.state)
	var c: Dictionary=w.camp()
	c.needs.energy=1.0
	Campaign._add_lot(c,"ovo",14.0,0.7,0.07,"market")
	c.counters.boughtC+=0.7
	c.counters.boughtN+=0.07
	var pg=preload("res://scripts/sim/progress.gd").ensure(c)
	pg.stats.nights=12
	Cut.ensure(w.state).played["visita_de_helena"]={"day":5,"skipped":false,"reward":true}
	w.state.minute=12*60
	var ctx: Dictionary=Cut.ctx_from_state(w.state)
	check(not Cut.eligible(w.state,"tobias_memoria",ctx),"sem o gesto, Tobias não conta a memória")
	check(not Cut.eligible(w.state,"clara_ficar",ctx),"sem o gesto, Clara não decide ficar")
	# o gesto real: ovos para o Tobias (oportunidade) e colheita repartida (Clara)
	var day: int=int(w.state.farm.world.day)
	Op.daily(w.state,day)
	check(w.state.oportunidades.abertas.has("excedente_ovos"),"o excedente de ovos abre a oportunidade")
	Op.decide(w.state,"excedente_ovos","presente_tobias",day,4)
	ctx=Cut.ctx_from_state(w.state)
	check(Cut.eligible(w.state,"tobias_memoria",ctx),"depois do presente, a cena de Tobias fica elegível (fato -> história)")
	check(not Cut.eligible(w.state,"clara_ficar",ctx),"a cena da Clara depende do gesto dela, não do dele")
	w.state.moradores.res.clara.know["jogador_generoso"]={"dia":day,"fonte":"jogador"}
	w.state.moradores.res.clara.rel_player.value=3
	check(Cut.eligible(w.state,"clara_ficar",ctx),"gesto + amizade liberam a cena da Clara")
	w.state.minute=3*60
	check(not Cut.eligible(w.state,"clara_ficar",Cut.ctx_from_state(w.state)),"só em horário diurno")
	# validade dos dados e nada de aprovação automática
	var cat=Cat.data()
	check(Cat.policy("romance")=="desligado" and Cat.policy("casamento")=="desligado","as cenas não ligam romance/casamento (continuam desligados)")
	for id in ["tobias_memoria","clara_ficar"]:
		var d: Dictionary=Cut.get_def(id)
		var flags: Array=d.get("recompensa",{}).get("flags",[])
		check(d.get("recompensa",{}).get("dinheiro",0)==0 and flags.size()==1,"%s: só uma flag narrativa, sem dinheiro" % id)
	print("M14_HISTORIA ",JSON.stringify({"failures":fails.size()}))
	if fails.is_empty():
		print("M14_HISTORIA_OK")
	else:
		for f in fails:
			print("  - ",f)
	quit(0 if fails.is_empty() else 1)
