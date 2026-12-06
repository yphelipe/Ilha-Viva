extends SceneTree
## Read-only production probe: real world _process advances time.
## Preparation opens New Game/creator through callbacks and directs only time.
## No manual sim.advance, disabled animal, or fixed animal destination in sample.
const Appearance=preload("res://scripts/sim/appearance.gd")
const Cutscenes=preload("res://scripts/sim/cutscenes.gd")
const FRAMES: int=120
const OUTPUT: String="/workspace/scratch/ab16ca583daf/pf39-runtime-probe/report.json"
var failures: Array[String]=[]
var result: Dictionary={"scope":"normal full-scene headless runtime; all existing animals active","frames":FRAMES,"engine":"4.6.3","rendered":false,"physical_device_tested":false,"manual_sim_advance_in_sample":false,"hero_input":"none","preparation":{"title":"real New Game callback","creator":"real confirmation button","arrival_cutscene_speed":40.0,"minute_directed":1139.0,"resident_clock_aligned_to_directed_minute":true},"samples":[]}

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	if not ok:
		failures.append(label)
		push_error("PF39_RUNTIME_PROBE: "+label)

func stats(world) -> Dictionary:
	var kinds: Dictionary={}
	var states: Dictionary={}
	var processed: int=0
	var unpaused: int=0
	var visible: int=0
	var scripted: int=0
	var missing: int=0
	var elapsed: Dictionary={}
	var max_substeps: int=0
	for a in world.fauna:
		if not is_instance_valid(a):
			continue
		kinds[a.kind]=int(kinds.get(a.kind,0))+1
		states[a.state]=int(states.get(a.state,0))+1
		processed+=1 if a.is_physics_processing() else 0
		unpaused+=1 if not a.paused else 0
		visible+=1 if a.is_visible_in_tree() else 0
		scripted+=1 if a.scripted else 0
		missing+=int(a.missing_frames)
		elapsed[str(a.eco_id)]=float(a.elapsed_minutes)
		max_substeps=maxi(max_substeps,int(a.max_substeps))
	var visitors: int=0
	for a in world.visit_nodes:
		if is_instance_valid(a):
			visitors+=1
	return {"day":world.sim.day(),"minute":world.sim.state.minute,"fauna_nodes":world.fauna.size(),"physics_enabled":processed,"unpaused":unpaused,"visible":visible,"scripted":scripted,"kinds":kinds,"states":states,"npc_nodes":world.npcs.size(),"visitor_nodes":visitors,"missing_frames":missing,"animal_elapsed_minutes":elapsed,"max_substeps":max_substeps,"world_process_enabled":world.is_processing(),"blocked":world._world_input_blocked(),"hero_position":[world.hero.position.x,world.hero.position.y]}

func write_report() -> void:
	result.failures=failures
	var file=FileAccess.open(OUTPUT,FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify(result,"\t")+"\n")
		file.close()

func run() -> void:
	var scene: PackedScene=load("res://scenes/vale.tscn")
	var world=scene.instantiate()
	root.add_child(world)
	for i in range(600):
		if is_instance_valid(world.title_node) and world.title_open:
			break
		await process_frame
	check(is_instance_valid(world.title_node) and world.title_open,"title opened normally")
	if not failures.is_empty():
		write_report();quit(1);return
	world.cutscene_speed=40.0
	await world.title_node._begin(true)
	var confirm: Button=null
	for control in world.menu.body.find_children("*","Button",true,false):
		if control.text=="Confirmar aparência e começar":
			confirm=control
			break
	check(confirm!=null,"real creator confirmation button exists")
	if confirm==null:
		write_report();quit(1);return
	confirm.pressed.emit()
	for i in range(1200):
		await process_frame
		if Appearance.ensure(world.sim.state).confirmed and Cutscenes.status(world.sim.state,"chegada_propriedade")=="vista" and not world._world_input_blocked() and not world.hero.cinematic:
			break
	check(Appearance.ensure(world.sim.state).confirmed and Cutscenes.status(world.sim.state,"chegada_propriedade")=="vista","creator and arrival completed through real flow")
	check(not world._capture_mode() and not world.smoke and not world.title_open,"normal runtime rather than capture/smoke")
	check(world.is_processing() and not world._world_input_blocked(),"normal world process and control enabled before sample")
	# Explicit preparation only: no catch-up is charged to the observed interval.
	await process_frame
	world.sim.state.minute=1139.0
	world.npc_acc=float(world.sim.day())*1440.0+1139.0
	world.speed_index=2
	world.cutscene_speed=1.0
	result.start=stats(world)
	result.initial_validation=world.sim.validate()
	result.initial_balance=world.sim.report()
	result.time_multiplier=world.time_scale()
	result.physics_frames_before=Engine.get_physics_frames()
	var intervals: Array[float]=[]
	var previous: int=Time.get_ticks_usec()
	var started: int=previous
	var all_active: bool=true
	for frame in range(1,FRAMES+1):
		await process_frame
		var now: int=Time.get_ticks_usec()
		intervals.append((now-previous)/1000.0)
		previous=now
		var status: Dictionary=stats(world)
		all_active=all_active and status.physics_enabled==status.fauna_nodes and status.unpaused==status.fauna_nodes and int(status.scripted)==0 and bool(status.world_process_enabled)
		if frame in [1,30,31,60,90,120]:
			status.frame=frame
			result.samples.append(status)
	result.wall_ms=(Time.get_ticks_usec()-started)/1000.0
	result.frame_intervals_ms=intervals
	var sorted: Array=intervals.duplicate()
	sorted.sort()
	result.host_frame_mean_ms=intervals.reduce(func(a,b): return a+b,0.0)/float(FRAMES)
	result.host_frame_p50_ms=sorted[59]
	result.host_frame_p95_ms=sorted[113]
	result.host_frame_max_ms=sorted[-1]
	result.end=stats(world)
	result.physics_frames_after=Engine.get_physics_frames()
	result.all_existing_animals_active_every_sample=all_active
	result.final_validation=world.sim.validate()
	result.final_balance=world.sim.report()
	result.elapsed_game_minutes=(float(result.end.day)-float(result.start.day))*1440.0+float(result.end.minute)-float(result.start.minute)
	result.animal_elapsed_delta={}
	for id in result.start.animal_elapsed_minutes:
		if result.end.animal_elapsed_minutes.has(id):
			result.animal_elapsed_delta[id]=float(result.end.animal_elapsed_minutes[id])-float(result.start.animal_elapsed_minutes[id])
	check(all_active,"all existing animals kept physics enabled and unpaused throughout sample")
	check(absf(float(result.elapsed_game_minutes)-120.0)<1e-6,"normal clock advanced 120 game minutes in 120 frames at 60×")
	check(result.initial_validation=="" and result.final_validation=="","world state valid before and after normal runtime sample")
	check(int(result.end.missing_frames)==int(result.start.missing_frames),"no additional missing animation frames")
	var residual_max: float=0.0
	for key in ["landResidualC","landResidualN","faunaResidualC","faunaResidualN"]:
		residual_max=maxf(residual_max,absf(float(result.final_balance[key])))
	result.maximum_cn_residual=residual_max
	check(residual_max<1e-6,"existing C/N conservation tolerance remains satisfied")
	result.note="Fixed-fps headless host intervals include probe overhead and do not measure graphical rendering, battery use, mobile thermals, or S23 performance. Initial time is directed, not a full simulation of the skipped day. No bitwise ecological equivalence is claimed."
	world.set_process(false)
	for a in world.fauna:
		a.paused=true
	result.audio_shutdown=await world.audio.shutdown()
	world.queue_free()
	await process_frame
	await process_frame
	write_report()
	print("PF39_RUNTIME_PROBE ",JSON.stringify({"frames":FRAMES,"game_minutes":result.elapsed_game_minutes,"fauna":result.start.fauna_nodes,"active_all":all_active,"mean_ms":result.host_frame_mean_ms,"p95_ms":result.host_frame_p95_ms,"max_ms":result.host_frame_max_ms,"failures":failures}))
	if failures.is_empty():
		print("PF39_RUNTIME_PROBE_OK")
	quit(0 if failures.is_empty() else 1)
