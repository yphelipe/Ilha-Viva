extends SceneTree
## PF39: independent observation of actual Animal physics callbacks.
## These isolated lanes are explicit fixtures, not a campaign journey.
const AnimalScript=preload("res://scripts/animal.gd")
const Motion=preload("res://scripts/sim/movimento.gd")
const MINUTES: float=6.0
const DT: float=1.0/60.0
var checks: int=0
var failures: Array[String]=[]
var report: Dictionary={"scope":"isolated actual Animal physics at fixed 60 Hz","cases":[]}

class ClockWorld extends Node:
	var rate: float=1.0
	var positions: Dictionary={}
	func time_scale() -> float:
		return rate
	func game_hour() -> float:
		return 12.0
	func animal_moved(id: int,pos: Vector2) -> void:
		positions[id]=pos

func _init() -> void:
	_run.call_deferred()

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures.append(message)
		push_error("PF39_WORLD_TIME: "+message)

func _make_bird(scene: Node2D,rate: float,origin: Vector2):
	var clock=ClockWorld.new()
	clock.rate=rate
	scene.add_child(clock)
	var bird=AnimalScript.new()
	bird.kind="hen"
	bird.animal_id=int(rate)+100
	bird.world=clock
	bird.scripted=true
	bird.position=origin
	scene.add_child(bird)
	bird.state="forage"
	bird.state_time=1000.0
	bird.target=origin+Vector2(1000,0)
	bird.set_physics_process(false)
	return {"bird":bird,"clock":clock,"origin":origin,"frames":int(round(MINUTES/(DT*maxf(rate,1.0)))),"rate":rate}

func _run() -> void:
	var scene=Node2D.new()
	root.add_child(scene)
	var lanes: Array=[]
	for i in range(3):
		lanes.append(_make_bird(scene,[1.0,10.0,60.0][i],Vector2(100,100+i*100)))
	await physics_frame
	await process_frame
	for lane in lanes:
		lane.bird.set_physics_process(true)
	for frame in range(1,361):
		await physics_frame
		await process_frame
		for lane in lanes:
			if frame==lane.frames:
				lane.bird.set_physics_process(false)
				lane.distance=lane.bird.position.distance_to(lane.origin)
				lane.phase=float(lane.bird.rig_phase)
				lane.speed=float(lane.bird.speed)
				lane.clip=str(lane.bird.clip)
				report.cases.append({"rate":lane.rate,"frames":frame,"game_minutes":frame*DT*lane.rate,"distance":lane.distance,"phase":lane.phase,"speed":lane.speed,"clip":lane.clip,"missing_frames":lane.bird.missing_frames})
	var baseline: Dictionary=lanes[0]
	check(float(baseline.distance)>MINUTES*Motion.speed_px("hen","forage")*0.9,"1× moves along the lane over six simulated minutes")
	for lane in lanes:
		check(absf(float(lane.distance)-float(baseline.distance))<0.15,"%.0f×: same six minutes produce same physical distance (%.6f vs %.6f)" % [lane.rate,lane.distance,baseline.distance])
		check(absf(float(lane.phase)-float(baseline.phase))<0.03,"%.0f×: gait phase follows the same physical distance" % lane.rate)
		check(int(lane.bird.missing_frames)==0,"%.0f×: existing animal frames load" % lane.rate)
	report.checks=checks
	report.failures=failures
	report.failure_count=failures.size()
	print(JSON.stringify(report))
	var f=FileAccess.open("user://pf39_world_time.json",FileAccess.WRITE)
	if f!=null:
		f.store_string(JSON.stringify(report,"\t"))
		f.close()
	scene.queue_free()
	await process_frame
	await physics_frame
	if failures.is_empty():
		print("PF39_WORLD_TIME_OK")
	quit(0 if failures.is_empty() else 1)
