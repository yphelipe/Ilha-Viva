extends CharacterBody2D
## QA only: frozen M03 behaviour, used to measure the flicker regression. Not used in game.
## M02 local behavior prototype. It does not modify the Campo 20 mass ledger.
const SPEEDS = {"fox":38.0,"rabbit":58.0,"hen":34.0,"rooster":34.0,"cow":17.0,"squirrel":48.0,"cardinal":55.0}
const SIGHT = {"fox":165.0,"rabbit":75.0,"hen":72.0,"rooster":72.0,"cow":48.0,"squirrel":90.0,"cardinal":80.0}
var kind: String = ""
var animal_id: int = 0
var clips: Dictionary = {}
var peers: Array = []
var player: Node2D
var sprite: Sprite2D
var cache: Dictionary = {}
var home: Vector2
var target: Vector2
var state: String = "idle"
var state_time: float = 0.0
var decision_time: float = 0.0
var cooldown: float = 0.0
var last_seen: Vector2
var memory_time: float = 0.0
var gait: float = 0.0
var direction: int = 1
var missing_frames: int = 0
var frame_count: int = 0
var rng = RandomNumberGenerator.new()
var paused: bool = false
var force_sated: bool = false

func _ready() -> void:
	home=position
	target=position
	rng.seed=4201+animal_id*117+kind.hash()
	state_time=rng.randf_range(0.5,2.0)
	collision_layer=2
	collision_mask=1
	motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	var shape=CollisionShape2D.new()
	var circle=CircleShape2D.new()
	circle.radius=3.5 if kind=="cow" else 2.0
	shape.shape=circle
	add_child(shape)
	sprite=Sprite2D.new()
	sprite.centered=false
	add_child(sprite)
	for action in clips:
		var frames: Array = []
		for filename in clips[action]["frames"]:
			var tex=load("res://data/"+filename)
			if not tex is Texture2D:
				missing_frames+=1
			else:
				frames.append(tex)
		cache[action]=frames
	_set_frame("idle",0)

func _visible_to(other: Node2D, radius: float) -> bool:
	if not is_instance_valid(other) or other==self or position.distance_to(other.position)>radius:
		return false
	var query=PhysicsRayQueryParameters2D.create(global_position,other.global_position,1,[get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _nearest(kinds: Array,radius: float) -> Node2D:
	var found: Node2D=null
	var nearest_dist: float=radius
	for a in peers:
		if not is_instance_valid(a) or a==self or not kinds.has(a.kind):
			continue
		var d: float=position.distance_to(a.position)
		if d<nearest_dist and _visible_to(a,radius):
			found=a
			nearest_dist=d
	return found

func _set_state(next: String, duration: float) -> void:
	if state!=next:
		state=next
		gait=0
	state_time=duration

func _decide() -> void:
	if kind=="fox":
		if force_sated or cooldown>0:
			_set_state("idle",0.7)
			return
		var prey=_nearest(["rabbit"],SIGHT[kind])
		if prey!=null:
			last_seen=prey.position
			memory_time=3.0
			var distance=position.distance_to(prey.position)
			if distance<9:
				# M02 has no native mortality/feeding ledger: stop, do not fake a kill.
				cooldown=5.0
				_set_state("alert",0.8)
				return
			target=prey.position
			_set_state("stalk" if distance>55 else "chase",0.4)
			return
		if memory_time>0 and position.distance_to(last_seen)>8:
			target=last_seen
			_set_state("investigate",0.4)
			return
	else:
		var fox=_nearest(["fox"],SIGHT[kind]*(1.3 if state=="flee" or state=="alert" else 1.0))
		var threat: Node2D=fox
		if threat==null and _visible_to(player,28.0 if kind=="cow" else 40.0):
			threat=player
		if threat!=null:
			if state!="alert" and state!="flee":
				_set_state("alert",0.28)
			if state=="alert" and state_time>0:
				return
			var away=position-threat.position
			if away.length()<0.1:
				away=Vector2.RIGHT.rotated(rng.randf()*TAU)
			target=position+away.normalized()*64.0
			_set_state("flee",1.1)
			return
		if (state=="flee" or state=="alert") and state_time>0:
			return
	if state_time>0:
		return
	if state=="wander" or state=="investigate" or state=="flee" or state=="chase" or state=="stalk":
		_set_state("eat" if clips.has("eat") else "idle",rng.randf_range(1.3,3.0))
	else:
		target=home+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(10.0,52.0)
		_set_state("wander",rng.randf_range(1.4,3.0))

func _physics_process(delta: float) -> void:
	if paused:
		return
	state_time-=delta
	decision_time-=delta
	cooldown=maxf(0,cooldown-delta)
	memory_time=maxf(0,memory_time-delta)
	if decision_time<=0:
		_decide()
		decision_time=0.12
	var moving=state in ["wander","flee","stalk","chase","investigate"]
	var desired=Vector2.ZERO
	if moving and position.distance_to(target)>3:
		var speed: float=SPEEDS[kind]
		if state=="wander" or state=="investigate":
			speed*=0.42
		elif state=="stalk":
			speed*=0.52
		var heading=position.direction_to(target)
		# Try local obstacle detours; never teleport or walk through a wall.
		for angle in [0.0,0.65,-0.65,1.3,-1.3]:
			var v=heading.rotated(angle)
			if not test_move(global_transform,v*maxf(5.0,speed*delta)):
				desired=v*speed
				break
	velocity=velocity.move_toward(desired,180.0*delta)
	var before=position
	move_and_slide()
	var displacement=position-before
	if absf(displacement.x)>0.08:
		direction=1 if displacement.x>0 else -1
	if displacement.length()>0.025:
		gait+=displacement.length()
		_set_frame("stalk" if state=="stalk" and cache.has("stalk") else "walk",int(gait/4.0))
	else:
		if moving:
			_set_frame("idle",0)
		elif state=="alert" and cache.has("alert"):
			_set_frame("alert",0)
		elif state=="eat" and cache.has("eat"):
			_set_frame("eat",int(maxf(0,state_time)*5.0))
		else:
			_set_frame("idle",0)

func _set_frame(action: String,index: int) -> void:
	var chosen=action if cache.has(action) and not cache[action].is_empty() else "idle"
	if not cache.has(chosen) or cache[chosen].is_empty():
		missing_frames+=1
		return
	var frames: Array=cache[chosen]
	var next: Texture2D=frames[posmod(index,frames.size())]
	if next==null:
		missing_frames+=1
		return
	var a: Array=clips[chosen]["anchor"]
	sprite.texture=next
	sprite.flip_h=direction<0
	sprite.position=Vector2(-float(a[0]),-float(a[1]))
	frame_count+=1
