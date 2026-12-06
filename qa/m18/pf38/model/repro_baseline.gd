extends SceneTree
const S=preload("res://scripts/tests/scenarios.gd")
const C=preload("res://scripts/sim/campaign.gd")
const F=preload("res://scripts/sim/fauna_eco.gd")
const W=preload("res://scripts/sim/world_sim.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const WT=preload("res://scripts/tests/world_tests.gd")

func must(result: Dictionary,label: String) -> void:
	if not result.ok:
		push_error("SETUP "+label+": "+str(result))
		quit(1)

func prepare():
	var w=S.make({"profile":"campaign","regional_atlas":true})
	must(w.plant_crop(36,"lettuce"),"plant lettuce")
	must(w.collect_stream(434.0),"water source")
	must(w.water_crop(36),"water crop")
	must(w.buy("racao",10.0,"pf38-feed"),"buy feed")
	must(w.buy("muda_alface",1.0,"pf38-seed"),"buy seed")
	while C.qty(w.camp(),"madeira")<6.0:
		var best: int=-1
		var amount: float=0.0
		for cell in [27,28,35,43,44,45]:
			var available: float=float(w.state.farm.world.cells[cell].soil.get("woodC",0.0))*100.0
			if available>amount:
				best=cell
				amount=available
		must(w.collect_wood(best),"gather wood")
	must(w.repair("galinheiro"),"repair coop")
	w.advance(float(w.camp().work.remaining))
	must(w.plant_crop(37,"bean"),"plant bean at noon")
	must(w.buy("galinha",1.0,"pf38-hen"),"buy hen")
	print("FIRST_DAY ",JSON.stringify({"day":w.day(),"minute":w.state.minute,"money":w.camp().money,"expenses":w.camp().fin.expenses,"orders":w.camp().orders}))
	w.sleep_until_morning()
	must(w.collect_delivered(),"pickup")
	must(w.fill_trough(1.0),"fill trough")
	return w

func owned(w):
	for a in w.state.fauna.animals:
		if a.kind=="hen" and a.get("owner","")=="player":
			return a
	return null

func sample(w,hen: Dictionary) -> Dictionary:
	return {"day":w.day(),"minute":w.state.minute,"alive":hen.alive,"position":[hen.x,hen.y],"home":hen.home,
		"reserveC":hen.reserve.C,"fedToday":hen.fedToday,"trough_kg":float(w.camp().trough.C)/C.FEED_C_PER_KG,
		"managed_feed_C":w.state.fauna.sources.get("hen",{}).get("purchased",0.0),"deaths":w.state.fauna.deaths.duplicate(),
		"eggs":w.camp().counters.eggsLaid,"fox_blocked":w.camp().flags.fox_blocked,"valid":w.validate()}

func run_case(start: Dictionary,name: String,open: bool,observed: bool) -> void:
	var w=W.new()
	w.setup(start.duplicate(true))
	w.observed=observed
	if open:
		must(w.toggle_door(),"open coop")
	var hen: Dictionary=owned(w)
	var samples: Array=[sample(w,hen)]
	var distance: float=Vector2(hen.x,hen.y).distance_to(Vector2(w.camp().coop.x,w.camp().coop.y))
	var moved: float=0.0
	var min_distance: float=distance
	var dead_day: int=-1
	var max_land: float=0.0
	var max_fauna: float=0.0
	for day in range(36):
		var old: Vector2=Vector2(hen.x,hen.y)
		w.sleep_until_morning()
		moved+=old.distance_to(Vector2(hen.x,hen.y))
		min_distance=minf(min_distance,Vector2(hen.x,hen.y).distance_to(Vector2(w.camp().coop.x,w.camp().coop.y)))
		var report: Dictionary=w.report()
		max_land=maxf(max_land,maxf(absf(report.landResidualC),absf(report.landResidualN)))
		max_fauna=maxf(max_fauna,maxf(absf(report.faunaResidualC),absf(report.faunaResidualN)))
		samples.append(sample(w,hen))
		if not hen.alive and dead_day<0:
			dead_day=w.day()
	var result: Dictionary={"case":name,"observed":observed,"door_open":open,"start_distance":distance,"min_distance":min_distance,"moved_px":moved,"dead_day":dead_day,
		"max_land_residual":max_land,"max_fauna_residual":max_fauna,"final":samples[-1],"samples":samples}
	print("CASE ",JSON.stringify(result))

func _init() -> void:
	var w=prepare()
	var hen: Dictionary=owned(w)
	print("ARRIVAL ",JSON.stringify({"hen":sample(w,hen),"coop":w.camp().coop,"delivery":w.camp().delivery,"reach":F.COOP_REACH,"paddock":F.SPECIES.hen.paddock,"home_cell":F.cell_at(hen.home[0],hen.home[1]),"coop_cell":F.cell_at(w.camp().coop.x,w.camp().coop.y)}))
	run_case(w.state,"closed_lod",false,false)
	run_case(w.state,"open_lod",true,false)
	run_case(w.state,"open_observed_without_scene",true,true)
	quit(0)
