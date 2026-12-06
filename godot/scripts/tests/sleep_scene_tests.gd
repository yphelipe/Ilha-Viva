extends SceneTree
## PF-37: dois toques rápidos na cama não podem simular duas noites.
## Usa o método assíncrono real; a fixture substitui somente a apresentação.
const World=preload("res://scripts/sim/world_sim.gd")

class SleepFixture extends "res://scripts/campaign_scene.gd":
	func refresh() -> void:
		pass

class HeroFixture extends Node2D:
	var frozen: bool=false
	var atlas: Dictionary={"idle":{"right":[{"id":"qa"}]}}
	var frames: Dictionary={}

class ValeFixture extends Node2D:
	var hero: Node2D
	var actors: Node2D
	var sim: RefCounted
	var interior: Dictionary={}
	var smoke: bool=false
	var nights_notified: int=0
	func _capture_mode() -> bool:
		return false
	func _on_new_day(_events: Array) -> void:
		nights_notified+=1
	func _say(_message: String) -> void:
		pass
	func _refresh_world_visuals(_force: bool) -> void:
		pass
	func _sync_world_modal() -> void:
		pass

var checks: int=0
var failures: int=0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("PF37_SLEEP: "+label)

func run() -> void:
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	var aquatic: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/aquatic_fixture.json"))
	var v:=ValeFixture.new()
	v.sim=World.new()
	v.sim.setup(World.create(data.animals,aquatic.initial,[],{"profile":"campaign"}))
	v.hero=HeroFixture.new()
	var img:=Image.create(1,1,false,Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	v.hero.frames={"qa":ImageTexture.create_from_image(img)}
	v.actors=Node2D.new()
	v.add_child(v.hero)
	v.add_child(v.actors)
	root.add_child(v)
	var cs:=SleepFixture.new()
	cs.vale=v
	cs.bed_pos=Vector2.ZERO
	var day0: int=v.sim.day()
	cs.perform({"kind":"sleep"})
	cs.perform({"kind":"sleep"})
	check(not v.hero.visible and v.hero.frozen,"animação mantém personagem oculto e imóvel antes da noite")
	await create_timer(1.8).timeout
	check(v.sim.day()==day0+1,"dois toques na mesma animação avançam somente uma noite")
	check(v.nights_notified==1,"conclusão e gravação diária são notificadas uma vez")
	check(v.hero.visible and not v.hero.frozen,"controle e personagem restaurados após acordar")
	check(v.sim.validate()=="","estado continua válido após acordar")
	print("PF37_SLEEP ",JSON.stringify({"checks":checks,"failures":failures,"start_day":day0,"end_day":v.sim.day(),"nights_notified":v.nights_notified}))
	v.free()
	cs=null
	if failures==0:
		print("PF37_SLEEP_OK")
	quit(0 if failures==0 else 1)
