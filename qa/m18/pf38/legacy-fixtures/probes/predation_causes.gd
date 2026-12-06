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
	for mode in ["closed","open"]:
		for seed in [4801,17,903]:
			var w=make({"seed":seed})
			var c=w.camp()
			c.structures.galinheiro.state="reparado"
			c.doors.galinheiro=(mode=="open")
			var bought: Dictionary=w.buy("galinha",2.0,"hp")
			var tracked: Dictionary={}
			for i in range(60):
				care_day(w,mode=="closed")
				for a in w.state.fauna.animals:
					if PoultryCare.is_owned(a): tracked[int(a.id)]=a
			var birds: Array=[]
			for a in tracked.values(): birds.append({"id":a.id,"alive":a.alive,"cause":a.cause,"hungry":a.hungryDays,"reserve":a.reserve,"body":a.C})
			print("FOX_TRACE ",JSON.stringify({"mode":mode,"seed":seed,"day":w.day(),"bought":bought,"money":c.money,"feed":Campaign.qty(c,"racao"),"birds":birds,"deaths":w.state.fauna.deaths,"hens_lost":c.flags.hens_lost,"blocked":c.flags.fox_blocked,"attempts":w.state.fauna.attempts}))
	quit(0)
