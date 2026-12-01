extends Node2D
## Native visual and collision slice imported from Campo 20. Not an ecology port.
const DATA = "res://data/field.json"
const PlayerScript = preload("res://scripts/player.gd")
const TouchScript = preload("res://scripts/touch.gd")
const AnimalScript = preload("res://scripts/animal.gd")
const Aquatic = preload("res://scripts/aquatic.gd")
const Capture = preload("res://scripts/field_capture.gd")
var aquatic: Dictionary = {}
var fixture: Dictionary = {}
var sample_index: int = 0
var water_label: Label
var fauna: Array = []
var data: Dictionary = {}
var textures: Dictionary = {}
var actors: Node2D
var ground: Node2D
var hero: CharacterBody2D
var rooms: Dictionary = {}
var active_room: String = ""
var status: Label
var smoke: bool = false
var failed: bool = false

func _ready() -> void:
	smoke = "--smoke" in OS.get_cmdline_user_args()
	var file = FileAccess.open(DATA, FileAccess.READ)
	if file == null:
		push_error("Execute tools/import_campo20_godot.py antes de abrir o projeto.")
		get_tree().quit(2)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		get_tree().quit(2)
		return
	data = parsed
	ground = Node2D.new()
	ground.name = "Terrain"
	ground.z_index = -2
	add_child(ground)
	actors = Node2D.new()
	actors.name = "YSortedWorld"
	actors.y_sort_enabled = true
	add_child(actors)
	_make_sprite(ground, {"file":"ground.png","x":0,"y":0,"left":0,"top":0})
	for room in data["buildings"]:
		var polygon = PackedVector2Array()
		for p in room["corners"]:
			polygon.append(_v(p))
		rooms[room["id"]] = {"polygon":polygon,"closed":[],"open":[],"label":room["label"]}
		for wall in room["walls"]:
			_segment(_v(wall[0]), _v(wall[1]))
		for o in room["objects"]:
			_box(Vector2(o.x, o.y - o.h / 4.0), Vector2(o.w + 4, o.h / 2.0 + 4))
	for e in data["sprites"]:
		var layer: Node2D = ground if e.get("floor",false) else actors
		var node = _make_sprite(layer,e)
		if e.has("room"):
			var group: String = "open" if e.get("open",false) else "closed"
			rooms[e.room][group].append(node)
			node.visible = group == "closed"
	for e in data["solid"]:
		_box(Vector2(e.x,e.y-e.depth/2.0),Vector2(2*e.hw+6,e.depth+6))
	for poly in data["river_polys"]:
		var points = PackedVector2Array()
		for p in poly:
			points.append(_v(p))
		var body = StaticBody2D.new()
		var shape = CollisionPolygon2D.new()
		shape.polygon = points
		body.add_child(shape)
		add_child(body)
	var size: Vector2 = _v(data["size"])
	_box(Vector2(size.x/2,2),Vector2(size.x,4))
	_box(Vector2(size.x/2,size.y-2),Vector2(size.x,4))
	_box(Vector2(2,size.y/2),Vector2(4,size.y))
	_box(Vector2(size.x-2,size.y/2),Vector2(4,size.y))
	hero = CharacterBody2D.new()
	hero.name = "Player"
	hero.set_script(PlayerScript)
	hero.set("atlas",data["hero_atlas"])
	hero.set("images",data["hero_images"])
	hero.position = Vector2(data.player.x,data.player.y)
	actors.add_child(hero)
	for a in data["animals"]:
		var animal=CharacterBody2D.new()
		animal.name="%s_%s" % [a.kind,a.id]
		animal.set_script(AnimalScript)
		animal.set("kind",a.kind)
		animal.set("animal_id",int(a.id))
		animal.set("clips",data["animal_clips"][a.kind])
		animal.set("direction",-1 if a.get("flip",false) else 1)
		animal.set("player",hero)
		animal.position=Vector2(a.x,a.y)
		actors.add_child(animal)
		fauna.append(animal)
	for animal in fauna:
		animal.set("peers",fauna)
	var cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(size.x)
	cam.limit_bottom = int(size.y)
	cam.zoom = Vector2(1.35,1.35)
	hero.add_child(cam)
	cam.make_current()
	var ui = CanvasLayer.new()
	add_child(ui)
	var touch = Control.new()
	touch.set_script(TouchScript)
	ui.add_child(touch)
	hero.set("touch_control",touch)
	status = Label.new()
	status.position = Vector2(12,10)
	status.add_theme_color_override("font_color",Color("#fff1ce"))
	status.add_theme_color_override("font_outline_color",Color("#243629"))
	status.add_theme_constant_override("outline_size",6)
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(status)
	var source=FileAccess.open("res://data/aquatic_fixture.json",FileAccess.READ)
	if source==null:
		push_error("Fixture aquática ausente")
		get_tree().quit(20)
		return
	fixture=JSON.parse_string(source.get_as_text())
	aquatic=fixture.initial.duplicate(true)
	var box=VBoxContainer.new()
	box.position=Vector2(410,10)
	ui.add_child(box)
	water_label=Label.new()
	water_label.add_theme_color_override("font_outline_color",Color("#243629"))
	water_label.add_theme_constant_override("outline_size",6)
	box.add_child(water_label)
	var next=Button.new()
	next.text="Dia +1 • água"
	next.pressed.connect(_advance_water)
	box.add_child(next)
	_refresh_water()
	_update_room()
	if smoke:
		_smoke.call_deferred()
	else:
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--capture-dir="):
				_capture.call_deferred(arg.trim_prefix("--capture-dir="))


func _process(_delta: float) -> void:
	if is_instance_valid(hero):
		_update_room()

func _v(a: Array) -> Vector2:
	return Vector2(a[0],a[1])

func _texture(path: String) -> Texture2D:
	if not textures.has(path):
		var tex = load("res://data/"+path)
		if not tex is Texture2D:
			failed = true
			push_error("Texture ausente: "+path)
			return null
		textures[path] = tex
	return textures[path]

func _make_sprite(parent: Node2D,e: Dictionary) -> Node2D:
	var node = Node2D.new()
	node.position = Vector2(e.x,e.y)
	parent.add_child(node)
	var sp = Sprite2D.new()
	var tex: Texture2D = _texture(e.file)
	if e.has("region"):
		var r: Array = e.region
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(r[0],r[1],r[2],r[3])
		atlas.filter_clip = true
		tex = atlas
	sp.texture = tex
	sp.centered = false
	sp.position = Vector2(e.left-e.x,e.top-e.y)
	if e.get("flip",false):
		sp.flip_h = true
	node.add_child(sp)
	return node

func _box(center: Vector2,size: Vector2) -> void:
	var body = StaticBody2D.new()
	body.position = center
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	add_child(body)

func _segment(a: Vector2,b: Vector2) -> void:
	var body = StaticBody2D.new()
	var shape = CollisionShape2D.new()
	var wall = SegmentShape2D.new()
	wall.a = a
	wall.b = b
	shape.shape = wall
	body.add_child(shape)
	add_child(body)

func room_at(point: Vector2) -> String:
	for id in rooms:
		if Geometry2D.is_point_in_polygon(point,rooms[id].polygon):
			return id
	return ""

func _update_room() -> void:
	var next: String = room_at(hero.position)
	if next != active_room:
		for id in rooms:
			for n in rooms[id].closed:
				n.visible = id != next
			for n in rooms[id].open:
				n.visible = id == next
		active_room = next
	status.text = "Ilha Viva | M03\n"+(rooms[active_room].label if not active_room.is_empty() else "Vale do Amieiro")+"\nFauna em movimento • protótipo"

func _smoke() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if failed or rooms.size()!=4 or textures.size()<6 or not hero.get("assets_ok"):
		push_error("M01: falha ao importar sprites/geometria")
		get_tree().quit(3)
		return
	var original: Vector2 = hero.position
	for id in rooms:
		var center = Vector2.ZERO
		var points: PackedVector2Array = rooms[id].polygon
		for p in points:
			center += p
		center /= points.size()
		hero.position = center
		_update_room()
		if active_room!=id or rooms[id].open.is_empty() or rooms[id].closed.is_empty():
			get_tree().quit(4)
			return
		for n in rooms[id].closed:
			if n.visible:
				get_tree().quit(5)
				return
		for n in rooms[id].open:
			if not n.visible:
				get_tree().quit(6)
				return
	hero.position = original
	_update_room()
	if active_room!="":
		get_tree().quit(7)
		return
	# Actual collision query through the entrance of each room, not just visibility.
	for b in data["buildings"]:
		var a: Vector2=_v(b.corners[0])
		var f: Vector2=_v(b.corners[1])
		var door: Vector2=a.lerp(f,(float(b.door[0])+float(b.door[1]))*0.5)
		var normal: Vector2=Vector2(f.y-a.y,a.x-f.x).normalized()
		var outside: Vector2=door-normal*8
		var inside: Vector2=door+normal*8
		hero.position=outside
		await get_tree().physics_frame
		if hero.test_move(hero.global_transform,inside-outside):
			push_error("Porta bloqueada: "+b.id)
			get_tree().quit(8)
			return
		hero.position=inside
		_update_room()
		if active_room!=b.id:
			push_error("Gatilho interior: "+b.id)
			get_tree().quit(9)
			return
		hero.position=outside
		_update_room()
		if active_room==b.id:
			get_tree().quit(10)
			return
	hero.position=original
	_update_room()
	var starts: Dictionary={}
	var fox: Node2D=null
	for a in fauna:
		starts[a.name]=a.position
		if a.kind=="fox":
			fox=a
	# Observe native physics and animation for 180 frames.
	for i in range(180):
		await get_tree().physics_frame
	var moved: int=0
	var frames: int=0
	for a in fauna:
		if a.missing_frames!=0 or a.sprite.texture==null or not a.sprite.visible or a.frame_count<2:
			push_error("Animal com falha de quadro: "+str(a.name))
			get_tree().quit(11)
			return
		frames+=a.frame_count
		if a.position.distance_to(starts[a.name])>1:
			moved+=1
	if moved==0 or fox==null:
		get_tree().quit(12)
		return
	# Sated predator must not pursue prey, independent from UI rendering.
	fox.force_sated=true
	fox._decide()
	if fox.state!="idle":
		get_tree().quit(13)
		return
	var check: Dictionary=fixture.initial.duplicate(true)
	var count=0
	var max_error=0.0
	for i in range(fixture.inputs.size()):
		check=Aquatic.step(check,fixture.inputs[i],int(check.day)+1)
		if not Aquatic.validate(check):
			push_error("Balanço água "+str(i))
			get_tree().quit(21)
			return
		for expected in fixture.checkpoints:
			if int(expected.index)==i+1:
				var target: Dictionary=expected.state
				for r in range(check.reaches.size()):
					for key in Aquatic.KEYS+["temp","shade"]:
						var diff=absf(check.reaches[r][key]-target.reaches[r][key])
						max_error=maxf(max_error,diff)
						count+=1
				for key in check.ledger:
					max_error=maxf(max_error,absf(check.ledger[key]-target.ledger[key]))
					count+=1
	if max_error>0.00001:
		push_error("Divergência JS/GDScript "+str(max_error))
		get_tree().quit(22)
		return
	print("M03_SMOKE_OK rooms=",rooms.size()," fauna=",fauna.size()," moved=",moved," frames=",frames," missing=0 aquatic_days=",fixture.inputs.size()," comparisons=",count," max_error=",max_error)
	get_tree().quit()

func _advance_water() -> void:
	if sample_index>=fixture.inputs.size():
		return
	var next: Dictionary=Aquatic.step(aquatic,fixture.inputs[sample_index],int(aquatic.day)+1)
	if next.is_empty() or not Aquatic.validate(next):
		push_error("Tick aquático rejeitado")
		return
	aquatic=next
	sample_index+=1
	_refresh_water()

func _refresh_water() -> void:
	var r: Dictionary=Aquatic.report(aquatic)
	water_label.text="Água • cenário de teste\nDia %d | O₂ %.1f mg/L" % [sample_index,r.minDO]

func _capture(folder: String) -> void:
	if await Capture.run(self,folder):
		print("M03_CAPTURE_OK")
		get_tree().quit()
	else:
		push_error("Capturas falharam")
		get_tree().quit(23)
