extends SceneTree
## PF40 QA-contract regression. The real probe.run executes its selection,
## geometry, visibility metric, result propagation, writes and restoration.
## Explicit synthetic image acquisition avoids claiming a rendered game test.
const Probe=preload("res://scripts/qa_oclusao.gd")
var checks: int=0
var failures: Array[String]=[]
var cases: Array=[]
var output: String="user://pf40-occlusion-gate"

class FakeSim extends RefCounted:
	var state: Dictionary={"minute":223.5}

class FakeAnimal extends Node2D:
	var paused: bool=false

class FakeWorld extends Node2D:
	var hero: CharacterBody2D
	var actors: Node2D
	var fauna: Array=[]
	var rooms: Dictionary={}
	var data: Dictionary={"buildings":[{"id":"fixture"}]}
	var sim=FakeSim.new()
	var facade: Sprite2D
	var decor: Sprite2D
	var already_hidden: Sprite2D
	var mode: String="clear"
	var acquisition_count: int=0
	var hidden_non_facade_observed: bool=false
	var active_room: String=""
	var door_events: Array=[{"de":"seed","para":"start","som":false}]
	var _door_sfx_t: float=23.0
	var room_transitions: int=0
	func _update_room() -> void:
		var next: String="fixture" if Rect2(100,100,10,10).has_point(hero.position) else ""
		if next!=active_room:
			door_events.append({"de":active_room,"para":next,"som":true})
			_door_sfx_t=999.0
			room_transitions+=1
			active_room=next
			facade.visible=next==""
	func _update_light() -> void: pass
	func _update_hud() -> void: pass
	func _update_oclusao(_delta: float) -> void:
		facade.modulate.a=0.42
		facade.set_meta("occ_a",0.42)
		facade.set_meta("room_fade",0.25)
		decor.modulate.a=0.1
		decor.set_meta("occ_a",0.1)
	func image() -> Image:
		acquisition_count+=1
		hidden_non_facade_observed=not decor.visible and not already_hidden.visible
		if mode=="missing_reference" and hero.z_index==1000:
			return null
		var size: Vector2i=Vector2i(640,360)
		if mode=="mismatch" and hero.z_index==1000:
			size=Vector2i(32,32)
		var img: Image=Image.create(size.x,size.y,false,Image.FORMAT_RGB8)
		img.fill(Color.BLACK)
		if not hero.visible or mode=="empty_mask":
			return img
		var ctr: Vector2=get_viewport().get_camera_2d().get_screen_center_position()
		var foot: Vector2=(hero.position-ctr)*3.0+Vector2(size)*0.5
		var body: Rect2i=Rect2i(Vector2i(foot)+Vector2i(-10,-28),Vector2i(20,28))
		if hero.z_index!=1000:
			if mode=="occluded":
				return img
			if mode=="half":
				body.size.x=10
		img.fill_rect(body.intersection(Rect2i(Vector2i.ZERO,size)),Color.WHITE)
		return img

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="):
			output=arg.trim_prefix("--output-dir=")
	_run.call_deferred()

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		print("PF40_OCCLUSION_GATE_FAIL ",label)

func _make_world() -> FakeWorld:
	var world=FakeWorld.new()
	world.actors=Node2D.new()
	world.add_child(world.actors)
	world.hero=CharacterBody2D.new()
	world.hero.position=Vector2(60,80)
	world.hero.z_index=7
	world.hero.set_physics_process(false)
	var shape=CollisionShape2D.new()
	var circle=CircleShape2D.new()
	circle.radius=1.0
	shape.shape=circle
	world.hero.add_child(shape)
	world.actors.add_child(world.hero)
	var cam=Camera2D.new()
	cam.zoom=Vector2(1.25,1.25)
	world.hero.add_child(cam)
	world.facade=Sprite2D.new()
	world.facade.position=Vector2(104,110)
	world.facade.modulate=Color(0.7,0.8,0.9,0.75)
	world.facade.set_meta("occ_a",0.8)
	world.facade.set_meta("room_fade",0.9375)
	world.actors.add_child(world.facade)
	world.decor=Sprite2D.new()
	world.decor.modulate.a=0.73
	world.actors.add_child(world.decor)
	world.already_hidden=Sprite2D.new()
	world.already_hidden.visible=false
	world.actors.add_child(world.already_hidden)
	world.rooms={"fixture":{"polygon":PackedVector2Array([Vector2(100,100),Vector2(110,100),Vector2(110,110),Vector2(100,110)]),"closed":[world.facade]}}
	for paused in [false,true]:
		var animal=FakeAnimal.new()
		animal.paused=paused
		world.add_child(animal)
		world.fauna.append(animal)
	root.add_child(world)
	cam.make_current()
	return world

func _state(world: FakeWorld) -> Dictionary:
	return {"minute":world.sim.state.minute,"position":world.hero.position,"hero_visible":world.hero.visible,"hero_z":world.hero.z_index,"hero_physics":world.hero.is_physics_processing(),"camera_zoom":world.get_viewport().get_camera_2d().zoom,"animal_pause":[world.fauna[0].paused,world.fauna[1].paused],"facade_visible":world.facade.visible,"facade_color":world.facade.modulate,"facade_occ":world.facade.get_meta("occ_a"),"facade_room":world.facade.get_meta("room_fade"),"decor_visible":world.decor.visible,"decor_color":world.decor.modulate,"decor_has_occ":world.decor.has_meta("occ_a"),"already_hidden_visible":world.already_hidden.visible,"active_room":world.active_room,"door_events":world.door_events.duplicate(true),"door_sfx_t":world._door_sfx_t}

func _case(name: String,mode: String,expected: bool,setup: String="") -> void:
	var world: FakeWorld=_make_world()
	world.mode=mode
	var folder: String=output+"/"+name
	DirAccess.make_dir_recursive_absolute(folder)
	var only: String=""
	if setup=="empty":
		world.data.buildings=[]
	elif setup=="unknown":
		only="not_a_building"
	elif setup=="missing_room":
		world.rooms.clear()
	elif setup=="invalid_polygon":
		world.rooms.fixture.polygon=PackedVector2Array()
	elif setup=="report_write":
		DirAccess.make_dir_recursive_absolute(folder+"/oclusao.json")
	elif setup=="png_write":
		DirAccess.make_dir_recursive_absolute(folder+"/oclusao_fixture_94_84.png")
	elif setup=="output_file":
		folder+="/existing_file"
		var f=FileAccess.open(folder,FileAccess.WRITE)
		f.store_string("fixture\n")
		f.close()
	elif setup=="blocked":
		var body=StaticBody2D.new()
		var collision=CollisionShape2D.new()
		var rectangle=RectangleShape2D.new()
		rectangle.size=Vector2(500,500)
		collision.shape=rectangle
		body.add_child(collision)
		body.position=Vector2(100,100)
		world.add_child(body)
	elif setup=="hidden_hero":
		world.hero.visible=false
	elif setup=="inside":
		world.hero.position=Vector2(105,105)
		world.active_room="fixture"
		world.facade.visible=false
	await physics_frame
	await process_frame
	var before: Dictionary=_state(world)
	var accepted: bool=await Probe.run(world,folder,only,func(_world: Node2D): return world.image())
	var after: Dictionary=_state(world)
	check(accepted==expected,name+": boolean acceptance")
	check(before==after,name+": staged state restored exactly")
	if setup=="inside":
		check(world.room_transitions>=2,name+": exit and return exercised door side effects")
	var report: Dictionary={}
	if FileAccess.file_exists(folder+"/oclusao.json"):
		var parsed=JSON.parse_string(FileAccess.get_file_as_string(folder+"/oclusao.json"))
		check(parsed is Dictionary,name+": report parses")
		if parsed is Dictionary:
			report=parsed
	if setup not in ["output_file","report_write"]:
		check(not report.is_empty(),name+": report persisted")
	if not report.is_empty():
		check(report.rendered==false and report.image_provider=="injected_fixture",name+": injected images explicitly identified")
		check(report.scope=="architectural_facades_only" and report.other_actors_hidden,name+": bounded scope declared")
		check(report.passed==expected,name+": persisted acceptance agrees")
		if expected:
			check(report.valid and report.errors.is_empty() and report.pontos.size()>0 and report.defeitos==0,name+": nonempty valid evidence")
			check(world.hidden_non_facade_observed,name+": architectural isolation exercised")
		elif mode=="occluded" and setup=="":
			check(report.valid and report.defeitos>0 and report.pontos.size()>0,name+": known visibility defect rejected")
		else:
			check(not report.errors.is_empty() and not report.valid,name+": invalid evidence rejected")
		if setup=="png_write":
			check(report.errors.any(func(e): return str(e).begins_with("png_write:")),name+": failed PNG write reported")
		if setup=="blocked":
			check(report.skipped_collision_points>0 and report.pontos.is_empty(),name+": physically blocked points cannot prove visibility")
	cases.append({"name":name,"accepted":accepted,"expected":expected,"restored":before==after,"acquisitions":world.acquisition_count,"report_points":report.get("pontos",[]).size(),"defects":report.get("defeitos",0),"errors":report.get("errors",[]),"report_present":not report.is_empty()})
	world.queue_free()
	await process_frame
	await physics_frame

func _run() -> void:
	root.size=Vector2i(640,360)
	DirAccess.make_dir_recursive_absolute(output)
	await _case("visible","clear",true)
	await _case("threshold_half","half",true)
	await _case("hidden_initial_hero","clear",true,"hidden_hero")
	await _case("interior_initial_room","clear",true,"inside")
	await _case("known_occlusion","occluded",false)
	await _case("empty_hero_mask","empty_mask",false)
	await _case("missing_reference","missing_reference",false)
	await _case("image_size_mismatch","mismatch",false)
	await _case("empty_buildings","clear",false,"empty")
	await _case("unknown_building","clear",false,"unknown")
	await _case("missing_room","clear",false,"missing_room")
	await _case("invalid_polygon","clear",false,"invalid_polygon")
	await _case("all_points_blocked","clear",false,"blocked")
	await _case("report_write_failure","clear",false,"report_write")
	await _case("png_write_failure","occluded",false,"png_write")
	await _case("output_is_file","clear",false,"output_file")
	var result: Dictionary={"checks":checks,"failures":failures,"cases":cases,"rendered":false,"image_acquisition":"explicit synthetic provider","production_scene_tested":false,"scope":"real architectural probe control flow and pixel criterion with known synthetic images"}
	var file=FileAccess.open(output+"/pf40_occlusion_gate.json",FileAccess.WRITE)
	check(file!=null,"summary file opened")
	if file!=null:
		result.checks=checks
		file.store_string(JSON.stringify(result,"\t")+"\n")
		file.close()
	print("PF40_OCCLUSION_GATE ",JSON.stringify({"checks":checks,"failures":failures,"cases":cases.size(),"rendered":false}))
	if failures.is_empty():
		print("PF40_OCCLUSION_GATE_OK")
	quit(0 if failures.is_empty() else 1)
