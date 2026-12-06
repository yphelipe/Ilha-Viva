extends SceneTree
const FirstDay=preload("res://scripts/qa_first_day.gd")
const Capture=preload("res://scripts/field_capture.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")

class ProbeVale extends "res://scripts/vale.gd":
	func _capture_mode() -> bool:
		return true

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var out: String="/workspace/scratch/7630c5cc7a67/qa-pf38/baseline-arrival"
	DirAccess.make_dir_recursive_absolute(out)
	var world=ProbeVale.new()
	root.add_child(world)
	for i in range(4):
		await process_frame
	if not await FirstDay.run(world,out+"/setup"):
		quit(3)
		return
	world.menu.toggle(false)
	while world.menu.visible:
		await process_frame
	world.hero.set_physics_process(false)
	world.hero.position=world.camps.door_mid+Vector2(0,140)
	world.set_process(false)
	Capture._pause(world,false)
	var hen=null
	for a in world.fauna:
		var ind=world.fauna_individual(int(a.eco_id))
		if a.kind=="hen" and ind!=null and str(ind.get("owner",""))!="":
			hen=a
	if hen==null:
		quit(4)
		return
	var c: Dictionary=world.sim.camp()
	var center: Vector2=world.camps.coop_center
	var mid: Vector2=world.camps.door_mid
	var outward: Vector2=(mid-center).normalized()
	var samples: Array=[]
	var report: Dictionary={"source":"cd21c4b230e708315c996f307a91732fb880fe71","animal_id":hen.eco_id,"start":str(hen.position),"scene_home":str(hen.home),"model_home":world.fauna_individual(hen.eco_id).home.duplicate(),"coop_center":str(center),"door_mid":str(mid),"door_open":c.doors.galinheiro,"collision_mask":hen.collision_mask,"open_door_sweep_blocked":hen.test_move(Transform2D(0,mid+outward*14.0),-outward*28.0),"food_here":world.food_here(hen.eco_id),"food_site_near":str(world.food_site_near(hen.eco_id,260.0)),"initial_trough_C":c.trough.C,"hen_position_forced":false,"physics_steps":7200,"step_seconds":1.0/60.0,"simulated_minutes":120.0,"mode":"headless; real production body/AI on fixed physics frames; hero staged away from route"}
	var nearest: float=hen.position.distance_to(center)
	var walked: float=0.0
	var last: Vector2=hen.position
	for frame in range(7200):
		await physics_frame
		world.sim.advance(1.0/60.0)
		if frame%60==0:
			world._sync_fauna()
		nearest=minf(nearest,hen.position.distance_to(center))
		walked+=hen.position.distance_to(last)
		last=hen.position
		if frame%600==0:
			var sample: Dictionary={"elapsed_minutes":frame/60.0,"position":str(hen.position),"state":hen.state,"target":str(hen.target),"model_x":world.fauna_individual(hen.eco_id).x,"model_y":world.fauna_individual(hen.eco_id).y,"trough_C":c.trough.C,"fedToday":world.fauna_individual(hen.eco_id).fedToday}
			samples.append(sample)
			print("PF38_ARRIVAL_SAMPLE ",JSON.stringify(sample))
	report.end=str(hen.position)
	report.min_coop_distance=nearest
	report.walked_px=walked
	report.final_trough_C=c.trough.C
	report.samples=samples
	report.state_valid=world.sim.validate()
	var file=FileAccess.open(out+"/report.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	file.close()
	print("PF38_ARRIVAL_PROBE ",JSON.stringify(report))
	world.queue_free()
	for i in range(3):
		await process_frame
	quit()
