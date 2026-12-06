extends SceneTree
## PF39: actual Animal physics callbacks in explicit isolated lanes.
## No campaign progression or biological calibration is claimed by this test.
## --negative-no-clock holds the adapter at 1x: the acceleration gates must fail.
const AnimalScript=preload("res://scripts/animal.gd")
const Motion=preload("res://scripts/sim/movimento.gd")
const MINUTES: float=6.0
const DT: float=1.0/60.0
var checks: int=0
var failures: Array[String]=[]
var report: Dictionary={"scope":"isolated actual Animal physics at fixed 60 Hz","movement":[],"collision":[]}
var negative: bool=false

class ClockWorld extends Node:
	var rate: float=1.0
	var ignore_rate: bool=false
	var positions: Dictionary={}
	func time_scale() -> float:
		return 1.0 if ignore_rate and rate>0.0 else rate
	func game_hour() -> float:
		return 12.0
	func animal_moved(id: int,pos: Vector2) -> void:
		positions[id]=pos

func _init() -> void:
	negative="--negative-no-clock" in OS.get_cmdline_user_args()
	_run.call_deferred()

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures.append(message)
		push_error("PF39_WORLD_TIME: "+message)

func _phase_delta(a: float,b: float) -> float:
	return minf(absf(a-b),1.0-absf(a-b))

func _make_bird(scene: Node2D,kind: String,rate: float,origin: Vector2,motion_state: String="forage") -> Dictionary:
	var clock=ClockWorld.new()
	clock.rate=rate
	clock.ignore_rate=negative
	scene.add_child(clock)
	var bird=AnimalScript.new()
	bird.kind=kind
	bird.animal_id=int(rate)+100
	bird.world=clock
	bird.scripted=true
	bird.position=origin
	scene.add_child(bird)
	bird.state=motion_state
	bird.state_time=1000.0
	bird.target=origin+Vector2(1000,0)
	bird.set_physics_process(false)
	return {"bird":bird,"clock":clock,"origin":origin,"kind":kind,"frames":int(round(MINUTES/(DT*maxf(rate,1.0)))),"rate":rate}

func _snapshot(lane: Dictionary) -> Dictionary:
	var bird=lane.bird
	return {"kind":lane.kind,"rate":lane.clock.rate,"effective_adapter_rate":lane.clock.time_scale(),"distance":bird.position.distance_to(lane.origin),"position":[bird.position.x,bird.position.y],"phase":float(bird.rig_phase),"speed":float(bird.speed),"clip":str(bird.clip),"state_time":float(bird.state_time),"missing_frames":int(bird.missing_frames),"elapsed_minutes":float(bird.get("elapsed_minutes") if bird.get("elapsed_minutes")!=null else -1.0),"pending_minutes":float(bird.get("pending_minutes") if bird.get("pending_minutes")!=null else -1.0)}

func _body_snapshot(lane: Dictionary) -> Dictionary:
	var result: Dictionary=_snapshot(lane)
	result.erase("rate")
	result.erase("effective_adapter_rate")
	return result

func _tick() -> void:
	await physics_frame
	await process_frame

func _dispose(scene: Node2D) -> void:
	scene.queue_free()
	await process_frame
	await physics_frame

func _movement() -> Dictionary:
	var scene=Node2D.new()
	root.add_child(scene)
	var lanes: Array=[]
	for kind in ["hen","cow","fox"]:
		for rate in [1.0,10.0,60.0]:
			lanes.append(_make_bird(scene,kind,rate,Vector2(100,100+lanes.size()*100)))
	await _tick()
	for lane in lanes:
		lane.bird.set_physics_process(true)
	for frame in range(1,361):
		await _tick()
		for lane in lanes:
			if frame==lane.frames:
				lane.bird.set_physics_process(false)
				lane.result=_snapshot(lane)
				lane.result.frames=frame
				lane.result.game_minutes=frame*DT*lane.rate
				report.movement.append(lane.result)
	var baselines: Dictionary={}
	for lane in lanes:
		if lane.rate==1.0:
			baselines[lane.kind]=lane.result
	for lane in lanes:
		var base: Dictionary=baselines[lane.kind]
		var value: Dictionary=lane.result
		check(float(value.distance)>MINUTES*Motion.speed_px(lane.kind,"forage")*0.9,"%s %.0f×: six minutes cover the configured species distance" % [lane.kind,lane.rate])
		check(absf(float(value.distance)-float(base.distance))<0.15,"%s %.0f×: equal time gives equal physical distance (%.6f vs %.6f)" % [lane.kind,lane.rate,value.distance,base.distance])
		check(_phase_delta(float(value.phase),float(base.phase))<0.03,"%s %.0f×: stride phase follows the same distance" % [lane.kind,lane.rate])
		check(int(value.missing_frames)==0,"%s %.0f×: existing animal frames load" % [lane.kind,lane.rate])
	await _dispose(scene)
	return baselines

func _switch_and_pause(baselines: Dictionary) -> void:
	var scene=Node2D.new()
	root.add_child(scene)
	var lane: Dictionary=_make_bird(scene,"hen",1.0,Vector2(100,200))
	await _tick()
	lane.bird.set_physics_process(true)
	for i in range(120):
		await _tick()
	var before: Dictionary=_body_snapshot(lane)
	lane.clock.rate=0.0
	for i in range(20):
		await _tick()
	check(_body_snapshot(lane)==before,"clock at zero freezes body, animation, state and accumulated time")
	lane.clock.rate=60.0
	lane.bird.paused=true
	for i in range(20):
		await _tick()
	check(_body_snapshot(lane)==before,"explicit body pause also freezes a 60× clock")
	lane.bird.paused=false
	lane.clock.rate=10.0
	for i in range(12):
		await _tick()
	lane.clock.rate=60.0
	for i in range(2):
		await _tick()
	lane.bird.set_physics_process(false)
	var result: Dictionary=_snapshot(lane)
	report.switch_pause={"segments":[[1.0,2.0],[0.0,0.0],[10.0,2.0],[60.0,2.0]],"result":result}
	check(absf(float(result.distance)-float(baselines.hen.distance))<0.15,"1×→pause→10×→60× preserves six-minute displacement")
	check(_phase_delta(float(result.phase),float(baselines.hen.phase))<0.03,"speed changes and pause preserve stride phase")
	check(absf(float(result.state_time)-994.0)<0.00001,"state timers spend six game minutes across rate changes")
	await _dispose(scene)

func _box(parent: Node2D,position_: Vector2,size: Vector2) -> StaticBody2D:
	var body=StaticBody2D.new()
	body.position=position_
	body.collision_layer=1
	body.collision_mask=0
	var shape=CollisionShape2D.new()
	var rect=RectangleShape2D.new()
	rect.size=size
	shape.shape=rect
	body.add_child(shape)
	parent.add_child(body)
	return body

func _door_collision(open: bool) -> void:
	var scene=Node2D.new()
	root.add_child(scene)
	var origin=Vector2(100,100)
	# Thin wall and a twelve-pixel opening, with the actual species body radius.
	_box(scene,Vector2(150,-1153),Vector2(2,2494))
	_box(scene,Vector2(150,1353),Vector2(2,2494))
	if not open:
		_box(scene,Vector2(150,100),Vector2(2,12))
	var lane: Dictionary=_make_bird(scene,"fox",60.0,origin,"chase")
	await _tick()
	lane.bird.set_physics_process(true)
	var max_x: float=origin.x
	for i in range(6):
		await _tick()
		max_x=maxf(max_x,lane.bird.position.x)
	lane.bird.set_physics_process(false)
	var result: Dictionary=_snapshot(lane)
	result.door_open=open
	result.max_x=max_x
	report.collision.append(result)
	if open:
		check(max_x>170.0,"60× fast animal passes through an open physical gap")
	else:
		check(max_x<=147.01,"60× fast animal cannot cross a closed two-pixel wall")
		check(float(result.distance)>20.0,"closed-wall test actually reaches the obstacle")
		# Native floating-point contact may overlap this analytic wall by <0.001 px.
		# A zero-motion recovery query also reports mere contact, so measure depth.
		check(maxf(0.0,lane.bird.position.x+2.0-149.0)<0.01,"closed-wall penetration remains below 0.01 px numeric contact tolerance")
	check(int(lane.bird.missing_frames)==0,"collision sequence preserves animal animation resources")
	await _dispose(scene)

func _run() -> void:
	var started: int=Time.get_ticks_usec()
	var baselines: Dictionary=await _movement()
	await _switch_and_pause(baselines)
	await _door_collision(false)
	await _door_collision(true)
	report.checks=checks
	report.failures=failures
	report.failure_count=failures.size()
	report.negative_no_clock=negative
	report.elapsed_ms=(Time.get_ticks_usec()-started)/1000.0
	print(JSON.stringify(report))
	var f=FileAccess.open("user://pf39_world_time.json",FileAccess.WRITE)
	if f!=null:
		f.store_string(JSON.stringify(report,"\t"))
		f.close()
	if failures.is_empty():
		print("PF39_WORLD_TIME_OK")
	quit(0 if failures.is_empty() else 1)
