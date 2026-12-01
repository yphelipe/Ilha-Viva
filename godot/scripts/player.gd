extends CharacterBody2D
## Approved frames remain unchanged. Positions use the original foot anchors.
var atlas: Dictionary
var images: Dictionary
var touch_control: Control
var frames: Dictionary = {}
var sprite: Sprite2D
var dir: String = "down"
var gait: float = 0.0
var assets_ok: bool = true
var running: bool = false
var frozen: bool = false
var speed_scale: float = 1.0

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 2.5
	collision.shape = circle
	add_child(collision)
	sprite = Sprite2D.new()
	sprite.centered = false
	add_child(sprite)
	for id in images:
		var t = load("res://data/"+images[id])
		if t is Texture2D:
			frames[id]=t
		else:
			assets_ok=false
	for action in atlas:
		for direction in atlas[action]:
			for f in atlas[action][direction]:
				if not frames.has(f.id):
					assets_ok=false
	_set_frame("idle",0)

func _physics_process(delta: float) -> void:
	var input = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var wasd = Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	input = (input+wasd).limit_length(1.0)
	var run = Input.is_physical_key_pressed(KEY_SHIFT)
	if is_instance_valid(touch_control):
		input = (input+touch_control.get("axis")).limit_length(1.0)
		run = run or touch_control.get("running")
	if input.length()>0.08:
		if absf(input.x)>absf(input.y)*1.15:
			dir = "right" if input.x>0 else "left"
		elif absf(input.y)>absf(input.x)*1.15:
			dir = "down" if input.y>0 else "up"
	running=run and input.length()>0.08
	if frozen:
		input=Vector2.ZERO
	velocity=input*(135.0 if run else 82.0)*speed_scale
	var before = position
	move_and_slide()
	var travel = before.distance_to(position)
	if travel>0.02:
		var act: String="run" if run else "walk"
		var seq: Array=atlas[act][dir]
		# distance-driven phase: a full cycle covers `cyc` px (measured from the art's foot contact; legacy art: 13/12 px per frame)
		var cyc: float=float(seq[0].get("cyc",(12.0 if run else 13.0)*seq.size()))
		gait+=travel/(cyc/float(seq.size()))
		_set_frame(act,int(gait))
	else:
		_set_frame("idle",0)

func _set_frame(action: String,index: int) -> void:
	var sequence: Array = atlas[action][dir]
	var f: Dictionary = sequence[posmod(index,sequence.size())]
	if not frames.has(f.id):
		return
	sprite.texture = frames[f.id]
	var sc: float=float(f.get("s",0.45))
	sprite.scale = Vector2(-sc if f.mirror else sc,sc)
	sprite.offset = Vector2(-(f.w-f.ax if f.mirror else f.ax),-f.ay)
	# Whole-pixel feet anchor on screen-space grid (prevents sub-pixel shimmer).
	sprite.position = position.round()-position
