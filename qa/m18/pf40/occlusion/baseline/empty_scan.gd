extends SceneTree
## PF40 baseline: real pre-fix QA entry point, empty architectural selection.
const Probe=preload("res://scripts/qa_oclusao.gd")
const OUTPUT="/workspace/scratch/ab16ca583daf/pf40-occlusion/baseline-empty"

class FakeSim extends RefCounted:
	var state: Dictionary={"minute":223.5}

class FakeAnimal extends Node2D:
	var paused: bool=false

class FakeWorld extends Node2D:
	var hero: CharacterBody2D
	var actors: Node2D
	var fauna: Array=[]
	var rooms: Dictionary={}
	var data: Dictionary={"buildings":[]}
	var sim=FakeSim.new()
	func _update_room() -> void: pass
	func _update_light() -> void: pass
	func _update_hud() -> void: pass
	func _update_oclusao(_delta: float) -> void: pass

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size=Vector2i(640,360)
	var world=FakeWorld.new()
	world.actors=Node2D.new()
	world.add_child(world.actors)
	world.hero=CharacterBody2D.new()
	world.hero.position=Vector2(60,80)
	world.hero.set_physics_process(false)
	world.actors.add_child(world.hero)
	var cam=Camera2D.new()
	cam.zoom=Vector2(1.25,1.25)
	world.hero.add_child(cam)
	var animal=FakeAnimal.new()
	world.add_child(animal)
	world.fauna.append(animal)
	root.add_child(world)
	cam.make_current()
	await process_frame
	var before: Dictionary={"minute":world.sim.state.minute,"hero_physics":world.hero.is_physics_processing(),"animal_paused":animal.paused}
	var accepted: bool=await Probe.run(world,OUTPUT)
	var after: Dictionary={"minute":world.sim.state.minute,"hero_physics":world.hero.is_physics_processing(),"animal_paused":animal.paused}
	var data=JSON.parse_string(FileAccess.get_file_as_string(OUTPUT+"/oclusao.json"))
	var report: Dictionary={"source":"e02a72f8ca214b8e29f44cdf82debae0d1521849","rendered":false,"scope":"actual QA run with no building points; no image acquisition reached","accepted":accepted,"points":data.pontos.size(),"defects":data.defeitos,"before":before,"after":after,"failures":int(accepted)+int(before!=after)}
	var file=FileAccess.open(OUTPUT+"/baseline_result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")+"\n")
	file.close()
	print("PF40_OCCLUSION_BASELINE ",JSON.stringify(report))
	world.queue_free()
	await process_frame
	quit(1 if int(report.failures)>0 else 0)
