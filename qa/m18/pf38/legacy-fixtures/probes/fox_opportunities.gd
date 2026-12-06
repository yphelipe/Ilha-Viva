extends SceneTree
## M06 campaign tests (headless, real WorldSim): godot --headless --path godot -s res://scripts/tests/campaign_tests.gd
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const PoultryCare=preload("res://scripts/sim/poultry_care.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make(extra: Dictionary={}):
	var home: Vector2=PoultryCare.shelter_point({})
	var o={"profile":"campaign","coop":{"x":home.x,"y":home.y},"delivery":{"x":735.0,"y":438.0}}
	o.merge(extra)
	return S.make(o)

func care_day(w,close_at_night: bool=true) -> void:
	# Rotina da fixture: dá acesso ao cocho e aguarda o retorno espontâneo pelo LOD.
	# Não altera posições nem acrescenta alimento ao estoque comprado.
	w.camp().doors.galinheiro=true
	var until_evening: float=1200.0-float(w.state.minute)
	w.advance(until_evening)
	var present: int=0
	var inside: bool=true
	for a in w.state.fauna.animals:
		if bool(a.alive) and PoultryCare.is_owned(a):
			present+=1
			inside=inside and PoultryCare.inside_coop(w.camp(),Vector2(float(a.x),float(a.y)))
	if close_at_night and present>0:
		check(inside,"aves recolhidas antes de fechar a porta na fixture de campanha")
		w.camp().doors.galinheiro=false
	w.advance(1440.0-until_evening)

func balances(w,label: String) -> void:
	var v=w.validate()
	check(v=="","%s: validação %s" % [label,v])
	var r=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,"%s: balanço terrestre C=%s N=%s" % [label,r.landResidualC,r.landResidualN])
	check(absf(r.faunaResidualC)<1e-6 and absf(r.faunaResidualN)<1e-6,"%s: balanço fauna %s %s" % [label,r.faunaResidualC,r.faunaResidualN])

func wood_up(w,kg: float) -> void:
	# gather wood from the richest cells until `kg` kg C is in the inventory
	var guard=0
	while Campaign.qty(w.camp(),"madeira")<kg and guard<80:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(w.state.farm.world.cells.size()):
			var v=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or w.collect_wood(best).ok==false:
			break

func _init() -> void:
	for seed in [4801,17,903]:
		Fauna.pf38_trace={}
		var w=make({"seed":seed})
		var c=w.camp()
		c.structures.galinheiro.state="reparado"
		c.doors.galinheiro=true
		check(w.buy("galinha",2.0,"hp").ok,"hens")
		check(w.buy("racao",100.0,"rp").ok,"feed")
		for i in range(260):
			if not c.delivered.is_empty(): check(w.collect_delivered().ok,"pickup")
			var ration: float=minf(0.4,minf(Campaign.qty(c,"racao"),maxf(0.0,6.0-float(c.trough.C)/Campaign.FEED_C_PER_KG)))
			if ration>1e-6: check(w.fill_trough(ration).ok,"fill")
			care_day(w,false)
		balances(w,"trace")
		print("FOX_OPPORTUNITIES ",JSON.stringify({"seed":seed,"trace":Fauna.pf38_trace,"attempts":w.state.fauna.attempts,"kills":w.state.fauna.kills,"deaths":w.state.fauna.deaths,"hens_lost":c.flags.hens_lost,"living_hens":w.owned_hens(),"day":w.day()}))
	quit(0 if failures.is_empty() else 1)
