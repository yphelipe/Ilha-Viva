extends Node2D
## Native visual and collision slice imported from Campo 20. Not an ecology port.
const DATA = "res://data/field.json"
const PlayerScript = preload("res://scripts/player.gd")
const TouchScript = preload("res://scripts/touch.gd")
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
		_make_sprite(actors,a)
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
	_update_room()
	if smoke:
		_smoke.call_deferred()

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
	status.text = "Ilha Viva | M01\n"+(rooms[active_room].label if not active_room.is_empty() else "Vale do Amieiro")+"\nMigração visual • fauna estática"

func _smoke() -> void:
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
	print("M01_SMOKE_OK rooms=",rooms.size()," textures=",textures.size()," animals=",data.animals.size())
	get_tree().quit()
