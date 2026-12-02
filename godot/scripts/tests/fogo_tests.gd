extends SceneTree
## M13 fogão e lenha: godot --headless --path godot -s res://scripts/tests/fogo_tests.gd
## A fumaça tem causa real: cozinhar acende o fogão por 3 h; num dia frio com a casa habitada o fogão queima lenha do estoque (carbono sai como queimado, balanço fecha).
const Campaign=preload("res://scripts/sim/campaign.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	return w

func wood(w,kg: float) -> void:
	var guard=0
	while Campaign.qty(w.camp(),"madeira")<kg and guard<120:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(w.state.farm.world.cells.size()):
			var v=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not w.collect_wood(best).ok:
			break

func _init() -> void:
	var w=make()
	check(not Campaign.stove_lit(w.state),"fogão apagado no começo")
	check(Campaign.heat_house(w.state,2.0)=="","sem a casa habitada não se gasta lenha")
	w.camp().structures.casa.state="habitavel"
	Campaign.Progress.ensure(w.camp()).stats.nights=1
	check(Campaign.house_lived_in(w.state),"casa habitada depois da primeira noite")
	check(Campaign.heat_house(w.state,15.0)=="" and not Campaign.stove_lit(w.state),"dia ameno: não acende")
	var msg=Campaign.heat_house(w.state,2.0)
	check(msg.contains("sem lenha") and not Campaign.stove_lit(w.state),"frio sem lenha: avisa e não acende (%s)" % msg)
	wood(w,1.2)
	var c: Dictionary=w.camp()
	check(Campaign.qty(c,"madeira")>=Campaign.HEAT_WOOD,"lenha realmente coletada da terra (%.2f)" % Campaign.qty(c,"madeira"))
	var q0: float=Campaign.qty(c,"madeira")
	var m2=Campaign.heat_house(w.state,2.0)
	check(m2.contains("queimou") and Campaign.stove_lit(w.state),"frio com lenha: acende e queima (%s)" % m2)
	check(absf((q0-Campaign.qty(c,"madeira"))-Campaign.HEAT_WOOD)<1e-9,"queima exatamente %.2f kg C do estoque" % Campaign.HEAT_WOOD)
	check(absf(float(c.counters.burnedC)-Campaign.HEAT_WOOD)<1e-9,"o carbono queimado é contabilizado")
	check(w.validate()=="","a identidade da madeira continua válida com a queima: "+w.validate())
	# the fire fades: lit for ~13 h, then out
	w.advance(14.0*60.0)
	check(not Campaign.stove_lit(w.state),"depois de 14 h o fogão está apagado")
	# cooking lights the stove for 3 h
	Campaign._add_lot(c,"feijao",3.0,0.3,0.006,"market")
	c.counters.boughtC+=0.3
	c.counters.boughtN+=0.006
	c.structures.deposito.state="reparado"
	c.needs.energy=1.0
	c.progress=Campaign.Progress.ensure(c)
	var r=w.process_food("conserva_feijao",1.0)
	if r.ok:
		check(Campaign.stove_lit(w.state),"cozinhar acende o fogão")
		w.advance(4.0*60.0)
		check(not Campaign.stove_lit(w.state),"o fogão apaga 3 h depois")
	# sleeping in a cold unheated house rests worse than in a heated one
	var a=make()
	var b=make()
	for x in [a,b]:
		x.camp().needs.energy=0.2
	Campaign.tick_needs(a.camp(),100.0,true,true)
	Campaign.tick_needs(b.camp(),100.0,true,false)
	check(float(a.camp().needs.energy)<float(b.camp().needs.energy),"casa fria sem fogo restaura menos energia (%.2f contra %.2f)" % [float(a.camp().needs.energy),float(b.camp().needs.energy)])
	print("M13_FOGO ",JSON.stringify({"failures":failures.size()}))
	if failures.is_empty():
		print("M13_FOGO_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
