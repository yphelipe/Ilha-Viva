extends CharacterBody2D
## M04 animal: behaviour + anti-flicker animation. Every meal, kill and death
## goes through WorldSim/fauna_eco stocks (no visual-only consumption).
## Perception: sight radius with line-of-sight ray, hearing of a running player.
## Memory: food spots and last threat position, both decaying in game minutes.
const SPEEDS = {"fox":38.0,"rabbit":58.0,"hen":30.0,"rooster":30.0,"cow":15.0,"squirrel":46.0,"cardinal":52.0}
const SIGHT = {"fox":165.0,"rabbit":80.0,"hen":70.0,"rooster":75.0,"cow":48.0,"squirrel":95.0,"cardinal":85.0}
const HOLD = 0.22            ## minimum seconds a pose (clip) stays on screen
const FLIP_HOLD = 0.18       ## horizontal velocity must persist this long to turn
const MOVE_ON = 6.0          ## px/s smoothed speed to enter the walk clip
const MOVE_OFF = 2.5         ## px/s to leave it (hysteresis band)
const LOOP_MS = {"eat":260.0,"rest":700.0,"sleep":0.0,"idle":0.0,"alert":0.0,"stalk":0.0,"pounce":0.0}
var kind: String = ""
var animal_id: int = 0
var eco_id: int = -1
var clips: Dictionary = {}
var peers: Array = []
var player: Node2D
var world: Node = null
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
var threat_pos: Vector2 = Vector2.INF
var threat_memory: float = 0.0
var food_spots: Array = []
var gait: float = 0.0
var direction: int = 1
var missing_frames: int = 0
var frame_count: int = 0
var rng = RandomNumberGenerator.new()
var paused: bool = false
var force_sated: bool = false
var hidden_away: bool = false
var prey_target: Node2D = null
var carcass_pos: Vector2 = Vector2.INF
# Animation controller state (pure presentation).
var clip: String = "idle"
var clip_time: float = 0.0
var clip_frame: int = 0
var speed_ema: float = 0.0
var moving_visual: bool = false
var flip_timer: float = 0.0
var clip_changes: int = 0
var short_clips: int = 0
var flips: int = 0
var age_scale: float = 1.0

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
	_show("idle",0)

func eco() -> Variant:
	if world==null or eco_id<0:
		return null
	return world.fauna_individual(eco_id)

func minutes_per_second() -> float:
	return world.time_scale() if world!=null else 1.0

func game_hour() -> float:
	return world.game_hour() if world!=null else 12.0

## Diel activity. Cottontails and gray foxes are crepuscular/nocturnal;
## poultry, cattle, squirrels and cardinals are diurnal.
func active_now() -> bool:
	var h: float=game_hour()
	match kind:
		"rabbit":
			return h>=17.0 or h<9.5
		"fox":
			return h>=18.0 or h<7.5
		_:
			return h>=6.0 and h<19.5

func _visible_to(other: Node2D, radius: float) -> bool:
	if not is_instance_valid(other) or other==self or not other.visible or position.distance_to(other.position)>radius:
		return false
	var query=PhysicsRayQueryParameters2D.create(global_position,other.global_position,1,[get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _nearest(kinds: Array,radius: float) -> Node2D:
	var found: Node2D=null
	var nearest_dist: float=radius
	for a in peers:
		if not is_instance_valid(a) or a==self or not a.visible or not kinds.has(a.kind):
			continue
		var d: float=position.distance_to(a.position)
		if d<nearest_dist and _visible_to(a,radius):
			found=a
			nearest_dist=d
	return found

func _set_state(next: String, duration: float) -> void:
	if state!=next:
		state=next
	state_time=duration

func _remember_food() -> void:
	for s in food_spots:
		if s.pos.distance_to(position)<24:
			s.t=480.0
			return
	food_spots.push_front({"pos":position,"t":480.0})
	if food_spots.size()>6:
		food_spots.pop_back()

func _threat_from() -> Node2D:
	var fox=_nearest(["fox"],SIGHT[kind]*(1.3 if state in ["flee","alert"] else 1.0))
	if fox!=null:
		return fox
	if kind in ["fox"] or not is_instance_valid(player):
		return null
	var near: float=28.0 if kind=="cow" else 40.0
	var heard: bool=player.get("running") and position.distance_to(player.position)<near*2.2
	if heard or _visible_to(player,near):
		return player
	return null

func _decide() -> void:
	var me=eco()
	var hunger: float=me.hunger if me is Dictionary else 0.3
	var dt_game: float=0.12*minutes_per_second()
	threat_memory=maxf(0.0,threat_memory-dt_game)
	for s in food_spots:
		s.t-=dt_game
	food_spots=food_spots.filter(func(s): return s.t>0)
	if kind=="fox":
		_decide_fox(me,hunger)
		return
	# Prey and livestock: perception first.
	var threat=_threat_from()
	if threat!=null:
		threat_pos=threat.position
		threat_memory=90.0
		if state!="alert" and state!="flee":
			_set_state("alert",0.3)
		if state=="alert" and state_time>0:
			return
		var away=position-threat.position
		if away.length()<0.1:
			away=Vector2.RIGHT.rotated(rng.randf()*TAU)
		target=position+away.normalized()*70.0
		_set_state("flee",1.2)
		return
	if state in ["flee","alert"] and state_time>0:
		return
	if state_time>0 and state in ["eat","rest","sleep","wander","forage","idle","home"]:
		if state=="eat" and world!=null and me is Dictionary:
			var got: float=world.animal_feed(eco_id,dt_game)
			if got<=0 and hunger<0.2:
				state_time=0
		return
	if not active_now():
		# Inactive period: rest at home (warren, roost, den), sleeping when there.
		if position.distance_to(home)>14:
			target=home
			_set_state("home",3.0)
		else:
			_set_state("sleep" if kind in ["hen","rooster","rabbit","squirrel","cardinal"] else "rest",rng.randf_range(4.0,9.0))
		return
	var wants_food: bool=hunger>0.25 or (me is Dictionary and float(me.fedToday)<0.5*_daily_ration())
	if wants_food and world!=null and world.food_here(eco_id)>0.02:
		_remember_food()
		_set_state("eat",rng.randf_range(1.8,4.0))
		return
	if wants_food and not food_spots.is_empty() and threat_memory<=0:
		target=food_spots[0].pos
		_set_state("forage",3.0)
		return
	if threat_memory>0 and threat_pos!=Vector2.INF:
		# Avoid the remembered danger: wander on the side away from it.
		var away=(home-threat_pos).normalized()
		target=home+away*rng.randf_range(10.0,40.0)
		_set_state("wander",rng.randf_range(1.4,3.0))
		return
	if rng.randf()<0.35:
		_set_state("rest" if cache.has("rest") else "idle",rng.randf_range(1.5,4.0))
	else:
		target=home+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(10.0,60.0)
		_set_state("forage" if wants_food else "wander",rng.randf_range(1.4,3.0))

func _daily_ration() -> float:
	var sp: Dictionary=preload("res://scripts/sim/fauna_eco.gd").SPECIES[kind]
	return minf(sp.bite,sp.need*4.0)

func _decide_fox(me,hunger: float) -> void:
	var dt_game: float=0.12*minutes_per_second()
	if me is Dictionary and me.away:
		# Off the farm: walk to the east edge and leave the visible map.
		target=Vector2(1530,position.y)
		_set_state("leave",1.0)
		return
	if state=="pounce" and state_time>0:
		return
	if carcass_pos!=Vector2.INF:
		if position.distance_to(carcass_pos)>6:
			target=carcass_pos
			_set_state("investigate",0.6)
			return
		var ate: float=world.fox_eat(eco_id,dt_game) if world!=null else 0.0
		if ate<=0:
			carcass_pos=Vector2.INF
			_set_state("rest",4.0)
		else:
			_set_state("eat_meat",0.5)
		return
	if force_sated or cooldown>0 or (me is Dictionary and hunger<0.15):
		if not active_now():
			_set_state("sleep",6.0)
		elif state_time<=0:
			_set_state("idle",0.7)
		return
	if not active_now() and hunger<0.6:
		_set_state("sleep",6.0)
		return
	var prey=_nearest(["rabbit"],SIGHT[kind])
	if prey!=null:
		prey_target=prey
		last_seen=prey.position
		memory_time=180.0
		var distance=position.distance_to(prey.position)
		if distance<10:
			_set_state("pounce",0.5)
			var killed: bool=world.fox_attempt(eco_id,prey) if world!=null else false
			cooldown=4.0
			if killed:
				carcass_pos=prey.position
			return
		target=prey.position
		# Hysteresis: stalk far, chase near; no oscillation at the boundary.
		if state=="chase":
			_set_state("chase" if distance<70 else "stalk",0.4)
		else:
			_set_state("chase" if distance<45 else "stalk",0.4)
		return
	if world!=null:
		var c=world.carcass_near(position,220.0)
		if c!=Vector2.INF:
			carcass_pos=c
			return
	memory_time=maxf(0.0,memory_time-dt_game)
	if memory_time>0 and position.distance_to(last_seen)>8:
		target=last_seen
		_set_state("investigate",0.4)
		return
	if state_time<=0:
		target=home+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(20.0,120.0)
		_set_state("wander",rng.randf_range(1.6,3.5))

func _physics_process(delta: float) -> void:
	if paused:
		return
	state_time-=delta
	decision_time-=delta
	cooldown=maxf(0,cooldown-delta)
	if decision_time<=0:
		_decide()
		decision_time=0.12
	var moving=state in ["wander","flee","stalk","chase","investigate","forage","home","leave"]
	var desired=Vector2.ZERO
	if moving and position.distance_to(target)>3:
		var speed: float=SPEEDS[kind]
		if state in ["wander","investigate","forage","home"]:
			speed*=0.42
		elif state=="stalk":
			speed*=0.52
		var heading=position.direction_to(target)
		for angle in [0.0,0.65,-0.65,1.3,-1.3]:
			var v=heading.rotated(angle)
			if not test_move(global_transform,v*maxf(5.0,speed*delta)):
				desired=v*speed
				break
	velocity=velocity.move_toward(desired,180.0*delta)
	var before=position
	move_and_slide()
	var displacement=position-before
	if world!=null and displacement.length()>0.01:
		world.animal_moved(eco_id,position)
	_animate(delta,displacement)

## Anti-flicker controller: smoothed speed with hysteresis decides walking,
## clips hold at least HOLD seconds, facing needs persistent motion to flip,
## and the sprite is snapped to whole pixels.
func _animate(delta: float,displacement: Vector2) -> void:
	var inst_speed: float=displacement.length()/maxf(delta,1e-4)
	speed_ema=lerpf(speed_ema,inst_speed,clampf(delta*10.0,0.0,1.0))
	if moving_visual:
		moving_visual=speed_ema>MOVE_OFF
	else:
		moving_visual=speed_ema>MOVE_ON
	if absf(displacement.x)>0.05 and signi(int(signf(displacement.x)))!=direction:
		flip_timer+=delta
		if flip_timer>=FLIP_HOLD:
			direction=1 if displacement.x>0 else -1
			flip_timer=0.0
			flips+=1
	else:
		flip_timer=0.0
	var wanted: String
	if moving_visual:
		wanted="stalk" if state=="stalk" and cache.has("stalk") else "walk"
	else:
		match state:
			"eat":
				wanted="eat"
			"eat_meat":
				wanted="eat"
			"rest":
				wanted="rest" if cache.has("rest") else "idle"
			"sleep":
				wanted="sleep" if cache.has("sleep") else ("rest" if cache.has("rest") else "idle")
			"alert":
				wanted="alert"
			"pounce":
				wanted="pounce"
			_:
				wanted="idle"
	if not cache.has(wanted) or cache[wanted].is_empty():
		wanted="idle"
	clip_time+=delta
	if wanted!=clip and (clip_time>=HOLD or wanted in ["walk","alert"] and state=="flee"):
		if clip_time<HOLD:
			short_clips+=1
		clip=wanted
		clip_time=0.0
		clip_changes+=1
		if clip!="walk" and clip!="stalk":
			clip_frame=0
	if clip=="walk" or clip=="stalk":
		gait+=displacement.length()
		clip_frame=int(gait/4.0)
	else:
		var ms: float=LOOP_MS.get(clip,0.0)
		if ms>0:
			clip_frame=int(clip_time*1000.0/ms)
	_show(clip,clip_frame)

func _show(action: String,index: int) -> void:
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
	sprite.scale=Vector2(age_scale,age_scale)
	# Whole-pixel placement: the body never shimmers between texel rows.
	var offset=Vector2(-float(a[0]),-float(a[1]))*age_scale
	sprite.position=(offset+position).round()-position
	frame_count+=1
