extends SceneTree
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Care=preload("res://scripts/sim/poultry_care.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const OUT="/workspace/scratch/7630c5cc7a67/qa-pf38/progress-failure/probe-result.json"

func snapshot(label: String,w) -> Dictionary:
	var birds: Array=[]
	for a in w.state.fauna.animals:
		if str(a.kind)=="hen" and str(a.get("owner",""))!="":
			var target: Vector2=Care.desired_target(w.state.farm,a,float(w.state.minute)/60.0,Fauna.poultry_needs_food(a))
			birds.append({"id":a.id,"alive":a.alive,"age":a.age,"position":[a.x,a.y],"home":a.home,"reserve":a.reserve.duplicate(true),"fedToday":a.fedToday,"intake_target":Fauna.intake_target(a),"hunger":a.hunger,"needs_food":Fauna.poultry_needs_food(a),"inside":Care.inside_coop(w.camp(),Vector2(a.x,a.y)),"sheltered":Care.sheltered(w.state.farm,a),"can_feed":Care.can_feed(w.state.farm,a),"target":[target.x,target.y] if target.is_finite() else null})
	var report: Dictionary=w.report()
	return {"label":label,"day":w.day(),"minute":w.state.minute,"temp":w.air_temp(),"door_open":w.camp().doors.galinheiro,"coop":w.camp().coop.duplicate(true),"welfare":Campaign.welfare(w.state),"birds":birds,"trough":w.camp().trough.duplicate(true),"ration_inventory":Campaign.qty(w.camp(),"racao"),"purchasedC":w.state.fauna.ledger.purchasedC,"sources":w.state.fauna.sources.duplicate(true),"validation":w.validate(),"residuals":{"landC":report.landResidualC,"landN":report.landResidualN,"faunaC":report.faunaResidualC,"faunaN":report.faunaResidualN}}

func _init() -> void:
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	var result: Dictionary={"original":[],"paired":[],"actions":[]}
	w.camp().money=500
	w.camp().structures.galinheiro.state="reparado"
	result.actions.append(w.buy("galinha",1.0,"wh-1"))
	for i in range(2):
		w.advance(1440.0)
		result.original.append(snapshot("hen_day_%d"%i,w))
	var wf1: Dictionary=Campaign.welfare(w.state)
	result.actions.append(w.buy("racao",20.0,"wh-2"))
	for i in range(2):
		w.advance(1440.0)
		result.original.append(snapshot("ration_wait_%d"%i,w))
	result.actions.append(w.collect_delivered())
	var shared: Dictionary=w.state.duplicate(true)
	result.original.append(snapshot("before_fill",w))
	result.actions.append(w.fill_trough(5.0))
	result.original.append(snapshot("after_fill",w))
	for i in range(3):
		w.advance(1440.0)
		result.original.append(snapshot("after_fill_day_%d"%i,w))
	var wf2: Dictionary=Campaign.welfare(w.state)
	result.original_assertion={"before":wf1,"after":wf2,"passes":float(wf2.fed)>float(wf1.fed)-1e-9}
	var fed=WorldSim.new()
	fed.setup(shared.duplicate(true))
	var control=WorldSim.new()
	control.setup(shared.duplicate(true))
	result.actions.append(fed.fill_trough(5.0))
	result.paired.append({"elapsed":0,"fed":snapshot("paired_fed_start",fed),"control":snapshot("paired_control_start",control)})
	for i in range(78):
		fed.advance(10.0)
		control.advance(10.0)
		result.paired.append({"elapsed":(i+1)*10,"fed":snapshot("paired_fed",fed),"control":snapshot("paired_control",control)})
	var file=FileAccess.open(OUT,FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"\t")+"\n")
	file.close()
	print("PF38_PROGRESS_PROBE ",JSON.stringify({"original_assertion":result.original_assertion,"original_final":result.original[-1],"paired_final":result.paired[-1],"output":OUT}))
	quit(0)
