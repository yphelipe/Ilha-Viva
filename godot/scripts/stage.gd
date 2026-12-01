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
