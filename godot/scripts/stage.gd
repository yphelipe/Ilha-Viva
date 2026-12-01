extends Node2D
## Locomotion stage for videos: godot --path godot res://scenes/stage.tscn --write-movie out.avi -- --kind=fox
## The real animal script moves through speed ramps and turns; ground ticks every
## 16 px let the viewer see that planted feet stay put while the body passes.
const AnimalScript=preload("res://scripts/animal.gd")
const RigDb=preload("res://scripts/sim/rig_db.gd")
var kind="fox"
var animal: CharacterBody2D
var label: Label
var seq: Array=[]

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--kind="):
			kind=arg.trim_prefix("--kind=")
	if kind.begins_with("hero"):
		_hero_stage()
		return
	RigDb.ensure()
	var sp: Dictionary=RigDb.species(kind)
	var bg=ColorRect.new()
	bg.color=Color("#6f8a4a")
	bg.position=Vector2(-400,-300)
	bg.size=Vector2(1600,900)
	bg.z_index=-10
	add_child(bg)
	for gx in range(-400,1200,16):
		var t=ColorRect.new()
		t.color=Color("#c9d8a0") if gx%64==0 else Color("#5f7a3e")
		t.position=Vector2(gx,-300)
		t.size=Vector2(1,900)
		t.z_index=-9
		add_child(t)
	var field=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	animal=CharacterBody2D.new()
	animal.set_script(AnimalScript)
	animal.set("kind",kind)
	animal.set("animal_id",1)
	animal.set("clips",{})
	animal.set("scripted",true)
	animal.position=Vector2(0,0)
	add_child(animal)
	var cam=Camera2D.new()
	cam.zoom=Vector2(4,4)
	animal.add_child(cam)
	cam.make_current()
	var ui=CanvasLayer.new()
	add_child(ui)
	label=Label.new()
	label.position=Vector2(10,8)
	label.add_theme_font_size_override("font_size",16)
	label.add_theme_color_override("font_color",Color("#fff1ce"))
	label.add_theme_color_override("font_outline_color",Color("#243629"))
	label.add_theme_constant_override("outline_size",5)
	ui.add_child(label)
	var names: Array=sp.gaits.keys()
	names.sort_custom(func(p,q): return float(sp.gaits[p].vmin)<float(sp.gaits[q].vmin))
	# script: [direction, state, length px]
	seq=[[Vector2.RIGHT,"wander",90.0],[Vector2.RIGHT,"leave",110.0]]
	if names.size()>2:
		seq.append([Vector2.RIGHT,"chase",190.0])
	else:
		seq.append([Vector2.RIGHT,"flee",170.0])
	seq.append([Vector2.DOWN,"wander",70.0])
	seq.append([Vector2.LEFT,"flee",190.0])
	seq.append([Vector2.UP,"wander",70.0])
	seq.append([Vector2.RIGHT,"wander",60.0])
	_run.call_deferred()

func _process(_delta: float) -> void:
	if animal==null:
		return
	if kind.begins_with("hero"):
		label.text="%s | %s | %d px/s | direção %s | fase %.2f%s" % [kind,animal.anim,int(animal.velocity.length()),animal.dir,animal.phase," | ação "+animal.action_name if animal.acting else ""]
		return
	label.text="%s | marcha: %s | %d px/s | vista %s | fase %.2f | quadros/ciclo 8" % [kind,animal.rig_gait if animal.rig_gait!="" else animal.clip,int(animal.velocity.length()),animal.face,animal.rig_phase]

func _run() -> void:
	for step in seq:
		animal.target=animal.position+step[0]*step[2]
		animal.state=step[1]
		var t=0.0
		while animal.position.distance_to(animal.target)>5.0 and t<9.0:
			await get_tree().physics_frame
			t+=1.0/60.0
		animal.state="idle"
		for i in range(24):
			await get_tree().physics_frame
	for pose in ["alert","eat","sleep"]:
		animal.state=pose
		for i in range(70):
			await get_tree().physics_frame
	print("STAGE_OK ",kind)
	get_tree().quit()


## Hero stage (video): the real Player state machine moved through the real input map: walk, run, turns, stop, pick up.
func _hero_stage() -> void:
	var sex: String="fem" if kind=="hero_fem" else "masc"
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	var bg=ColorRect.new()
	bg.color=Color("#6f8a4a")
	bg.position=Vector2(-400,-300)
	bg.size=Vector2(1600,900)
	bg.z_index=-10
	add_child(bg)
	for gx in range(-400,1200,16):
		var t=ColorRect.new()
		t.color=Color("#c9d8a0") if gx%64==0 else Color("#5f7a3e")
		t.position=Vector2(gx,-300)
		t.size=Vector2(1,900)
		t.z_index=-9
		add_child(t)
	var pl=CharacterBody2D.new()
	pl.set_script(load("res://scripts/player.gd"))
	pl.set("atlas",ha.bodies[sex].atlas)
	pl.set("images",ha.bodies[sex].images)
	pl.position=Vector2(0,0)
	add_child(pl)
	animal=pl
	var cam=Camera2D.new()
	cam.zoom=Vector2(4,4)
	pl.add_child(cam)
	cam.make_current()
	var ui=CanvasLayer.new()
	add_child(ui)
	label=Label.new()
	label.position=Vector2(10,8)
	label.add_theme_font_size_override("font_size",16)
	label.add_theme_color_override("font_color",Color("#fff1ce"))
	label.add_theme_color_override("font_outline_color",Color("#243629"))
	label.add_theme_constant_override("outline_size",5)
	ui.add_child(label)
	_hero_run.call_deferred(pl)

func _hero_run(pl) -> void:
	var steps=[["ui_right",false,1.4],["ui_right",true,1.6],["ui_down",false,1.2],["ui_down",true,1.0],["ui_left",false,1.2],["ui_left",true,1.0],["ui_up",false,1.2],["ui_up",true,1.0],["",false,0.6]]
	for st in steps:
		if st[0]!="":
			Input.action_press(st[0])
		if st[1]:
			Input.action_press("ui_accept") if false else null
		pl.set("touch_control",null)
		var t=0.0
		while t<st[2]:
			if st[1]:
				Input.parse_input_event(_shift(true))
			await get_tree().physics_frame
			t+=1.0/60.0
		if st[1]:
			Input.parse_input_event(_shift(false))
		if st[0]!="":
			Input.action_release(st[0])
		for i in range(20):
			await get_tree().physics_frame
	pl.set("dir","right")
	pl.call("play_action","pickup",0.9)
	for i in range(70):
		await get_tree().physics_frame
	print("STAGE_OK hero ",kind)
	get_tree().quit()

func _shift(down: bool) -> InputEventKey:
	var e=InputEventKey.new()
	e.physical_keycode=KEY_SHIFT
	e.keycode=KEY_SHIFT
	e.pressed=down
	return e
