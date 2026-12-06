extends CharacterBody2D
## M04 animal: behaviour + anti-flicker animation. Every meal, kill and death
## goes through WorldSim/fauna_eco stocks (no visual-only consumption).
## Perception: sight radius with line-of-sight ray, hearing of a running player.
## Memory: food spots and last threat position, both decaying in game minutes.
const RigDb = preload("res://scripts/sim/rig_db.gd")
## Legacy speeds (px/s) only for species without a rig (cardinal).
const SPEEDS = {"fox":38.0,"rabbit":58.0,"hen":30.0,"rooster":30.0,"cow":15.0,"squirrel":46.0,"cardinal":52.0}
const LEGACY_TURN = 8.0
const AgentAI=preload("res://scripts/sim/agent_ai.gd")
const AnimalRoute=preload("res://scripts/animal_route.gd")
const WorldTime=preload("res://scripts/sim/world_time.gd")
const DECISION_MINUTES: float=0.12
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
var skin: String = ""            # art key when it differs from the behaviour kind (chicks use the chick art while behaving as hens)
# --- M05 gait model (rig species)
var rig_ok: bool = false
var rig_sp: Dictionary = {}
var heading: Vector2 = Vector2.RIGHT
var speed: float = 0.0
var face: String = "e"
var rig_gait: String = ""
var rig_phase: float = 0.0
var rig_feet: Array = []
var rig_clip_name: String = "idle"
var rig_path: String = ""
var shadow: Sprite2D
var dir_timer: float = 0.0
var distance_total: float = 0.0
var gait_changes: int = 0
var scripted: bool = false   ## QA/video stage drives state and target externally
var care_route: PackedVector2Array=PackedVector2Array()
var care_goal: Vector2=Vector2.INF
var care_route_index: int=0
var care_route_revision: int=-1
var care_retry: float=0.0
var care_stuck: float=0.0
var following_care: bool=false
var care_plans: int=0
# Runtime clocks only: the authoritative position/stocks remain in the save.
# Every multiplier consumes the same fixed game-minute steps. Rendering runs
# once per engine frame, including 60x (normally 60 motion steps per frame).
var pending_minutes: float=0.0
var elapsed_minutes: float=0.0
var last_substeps: int=0
var max_substeps: int=0
var decision_elapsed: float=0.0

func _ready() -> void:
	home=position
	target=position
	rng.seed=4201+animal_id*117+kind.hash()
	state_time=rng.randf_range(0.5,2.0)
	collision_layer=2
	collision_mask=5      # Terreno/prédios + lacres. O Vale autoriza somente o lacre do galinheiro para aves próprias. A água, camada 2, mantém o contrato anterior (PF-08).
	motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	var shape=CollisionShape2D.new()
	var circle=CircleShape2D.new()
	circle.radius=3.5 if kind=="cow" else 2.0
	shape.shape=circle
	add_child(shape)
	sprite=Sprite2D.new()
	sprite.centered=false
	add_child(sprite)
	rig_ok = RigDb.has(skin if skin!="" else kind)
	if rig_ok:
		rig_sp = RigDb.species(skin if skin!="" else kind)
		heading = Vector2.RIGHT if direction>=0 else Vector2.LEFT
		face = "e" if direction>=0 else "w"
		_make_shadow()
	for action in clips:
		var frames: Array = []
		for filename in clips[action]["frames"]:
			var tex=load("res://data/"+filename)
			if not tex is Texture2D:
				missing_frames+=1
			else:
				frames.append(tex)
		cache[action]=frames
	if rig_ok:
		_show_rig("idle",0)
	else:
		_show("idle",0)

func _make_shadow() -> void:
	var rx: float=float(rig_sp.shadow[0])
	var ry: float=float(rig_sp.shadow[1])
	var w: int=int(ceil(rx*2.0))+4
	var h: int=int(ceil(ry*2.0))+4
	var img=Image.create(w,h,false,Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			var dx: float=(x+0.5-w/2.0)/rx
			var dy: float=(y+0.5-h/2.0)/ry
			var d: float=dx*dx+dy*dy
			if d<=0.55:
				img.set_pixel(x,y,Color(0.07,0.09,0.06,0.34))
			elif d<=1.0:
				img.set_pixel(x,y,Color(0.07,0.09,0.06,0.17))
	shadow=Sprite2D.new()
	shadow.texture=ImageTexture.create_from_image(img)
	shadow.centered=true
	shadow.position=Vector2(0,0.5)
	add_child(shadow)
	move_child(shadow,0)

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

## Decision trace for the debug inspector (F9): every state change records what the animal perceived/needed (see _explain).
var decisions: Array=[]
var ctx_threat: String=""
var harmless_timer: float=0.0
var habituation: float=0.0         ## 0..1: learned tolerance to the player (harmless encounters); see AgentAI.habituate

func _set_state(next: String, duration: float) -> void:
	if state!=next:
		# the explanation text is only built while the F9 inspector is open (no string work per decision on Android)
		AgentAI.trace(decisions,{"t":Time.get_ticks_msec()/1000.0,"from":state,"to":next,"why":_explain(next) if (world!=null and bool(world.get("inspector_on"))) else ""})
		if world!=null and world.has_method("animal_sound"):
			world.animal_sound(kind,position,next)
		state=next
	state_time=duration

func _explain(next: String) -> String:
	var me=eco()
	var hunger: float=me.hunger if me is Dictionary else 0.3
	match next:
		"alert":
			return "percebeu %s e ficou em alerta" % (ctx_threat if ctx_threat!="" else "uma ameaça")
		"flee":
			return "fugiu de %s (distância de fuga ×%.2f pela habituação %.2f)" % [ctx_threat if ctx_threat!="" else "ameaça",AgentAI.flee_distance_scale(habituation),habituation]
		"home":
			return "período inativo: volta ao abrigo"
		"sleep","rest":
			return "período inativo no abrigo" if not active_now() else "sem necessidade urgente (fome %.2f)" % hunger
		"eat":
			return "fome %.2f e há comida aqui" % hunger
		"forage":
			return "fome %.2f; busca comida (%d locais lembrados, ameaça lembrada %.0f)" % [hunger,food_spots.size(),threat_memory]
		"wander":
			return "evita o perigo lembrado (%.0f)" % threat_memory if threat_memory>0 else "passeio sem necessidade urgente"
		"investigate","pounce","chase","stalk","leave","eat_meat":
			return "caça/investigação (fome %.2f)" % hunger
	return "mudança de estado"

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
	var near: float=(28.0 if kind=="cow" else 40.0)*AgentAI.flee_distance_scale(habituation)
	var d_player: float=position.distance_to(player.position)
	if d_player<near*2.4 and not player.get("running"):
		harmless_timer+=decision_elapsed
		if harmless_timer>=3.0 and d_player>near*0.9:
			habituation=AgentAI.habituate(habituation,true)   # the player kept walking calmly nearby: learns it is harmless
			harmless_timer=0.0
	var heard: bool=player.get("running") and position.distance_to(player.position)<near*2.2
	if heard or _visible_to(player,near):
		return player
	# residents walking by: a smaller, seen-only stimulus (they do not run); habituation to people applies to them too
	if world!=null and world.has_method("residents_scaring") and kind!="cow":
		for n in world.residents_scaring(position,near*0.65):
			if _visible_to(n,near*0.65):
				return n
	return null

func _decide() -> void:
	following_care=false
	var me=eco()
	var hunger: float=me.hunger if me is Dictionary else 0.3
	if kind=="fox":
		_decide_fox(me,hunger)
		return
	# Prey and livestock: perception first.
	var threat=_threat_from()
	if threat!=null:
		ctx_threat=("o jogador (%s)" % ("correndo" if player.get("running") else "a pé")) if threat==player else ("o morador %s" % str(threat.name) if threat.get("rid")!=null else str(threat.name))
		if threat==player:
			habituation=AgentAI.habituate(habituation,false)   # a scare resets most of the tolerance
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
	# Purchased poultry shares its feeding/shelter contract with the model.
	# Threat perception still has priority; a route never moves the body itself.
	if world!=null and world.has_method("poultry_intent"):
		var intent: Dictionary=world.poultry_intent(eco_id)
		if not intent.is_empty():
			if bool(intent.get("eat",false)):
				_set_state("eat",0.25)
				return
			if bool(intent.get("rest",false)):
				_set_state("sleep",0.25)
				return
			target=intent.target
			following_care=true
			_set_state(str(intent.get("state","forage")),0.25)
			return
	if state_time>0 and state in ["eat","rest","sleep","wander","forage","idle","home"]:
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
	if wants_food and world!=null and threat_memory<=0 and food_spots.is_empty():
		var site=world.food_site_near(eco_id,260.0)
		if site!=Vector2.INF and site.distance_to(position)>10.0:
			target=site+Vector2((rng.randf()-0.5)*50.0,(rng.randf()-0.5)*30.0)
			_set_state("forage",3.5)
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
	if prey==null and hunger>0.3 and world!=null:
		# Omnivore: wild fruit when no prey is in sight (stored in the berry pool).
		if world.food_here(eco_id)>0.02:
			_set_state("eat",2.5)
			return
		var fruit=world.food_site_near(eco_id,300.0)
		if fruit!=Vector2.INF and position.distance_to(fruit)>8.0:
			target=fruit
			_set_state("investigate",1.0)
			return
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
	if memory_time>0 and position.distance_to(last_seen)>8:
		target=last_seen
		_set_state("investigate",0.4)
		return
	if state_time<=0:
		target=home+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(20.0,120.0)*(0.4 if skin=="chick" else 1.0)
		_set_state("wander",rng.randf_range(1.6,3.5))

## Target ground speed for a behaviour state, from the species' gait table
## (nominal speed of a gait = stride length x natural cadence).
func _target_speed() -> float:
	# M16: velocidade física da espécie (m/s) em vez de um múltiplo da cadência genérica
	var phys: float=preload("res://scripts/sim/movimento.gd").speed_px(kind,state)
	if phys>0.0 and rig_ok:
		return phys
	if not rig_ok:
		var legacy: float=SPEEDS[kind]
		if state in ["wander","investigate","forage","home"]:
			legacy*=0.42
		elif state=="stalk":
			legacy*=0.52
		return legacy
	var slow=""
	var fast=""
	var mid=""
	var names: Array=rig_sp.gaits.keys()
	names.sort_custom(func(p,q): return float(rig_sp.gaits[p].vmin)<float(rig_sp.gaits[q].vmin))
	slow=names[0]
	fast=names[names.size()-1]
	mid=names[names.size()/2]
	var single: bool=names.size()==1
	match state:
		"wander","investigate","forage","home":
			return RigDb.nominal(rig_sp,slow)*0.9
		"stalk":
			return RigDb.nominal(rig_sp,slow)*0.62
		"leave":
			return RigDb.nominal(rig_sp,mid)
		"chase":
			return RigDb.nominal(rig_sp,fast)*(1.7 if single else 0.95)
		"flee":
			return RigDb.nominal(rig_sp,fast)*(1.6 if single else 0.92)
	return 0.0

func _physics_process(delta: float) -> void:
	if paused:
		return
	var minutes: float=world.world_minutes(delta) if world!=null and world.has_method("world_minutes") else WorldTime.minutes(delta,minutes_per_second())
	advance_minutes(minutes)

## Integrates the same trajectory per game minute at 1x, 10x and 60x.
## No time is clamped or thrown away: fractions remain for the next frame.
## A normal 60 Hz frame needs at most 60 substeps at the supported speeds.
func advance_minutes(minutes: float) -> void:
	last_substeps=0
	if paused or not is_finite(minutes) or minutes<=0.0:
		return
	pending_minutes+=minutes
	var count: int=floori((pending_minutes+1e-10)/WorldTime.STEP_MINUTES)
	for i in range(count):
		_step_minutes(WorldTime.STEP_MINUTES,i==count-1)
		elapsed_minutes+=WorldTime.STEP_MINUTES
		last_substeps+=1
	pending_minutes=maxf(0.0,pending_minutes-float(count)*WorldTime.STEP_MINUTES)
	max_substeps=maxi(max_substeps,last_substeps)

func _age_memory(minutes: float) -> void:
	threat_memory=maxf(0.0,threat_memory-minutes)
	memory_time=maxf(0.0,memory_time-minutes)
	for i in range(food_spots.size()-1,-1,-1):
		food_spots[i].t-=minutes
		if float(food_spots[i].t)<=0.0:
			food_spots.remove_at(i)

## Consumption belongs to time actually spent in an eating state, independent
## of the decision cadence. Fauna still owns diet, access, limits and C/N.
func _consume_minutes(minutes: float) -> void:
	if state!="eat" and state!="eat_meat":
		return
	var me=eco()
	if world==null or not me is Dictionary:
		return
	if state=="eat":
		var consumed: float=world.animal_feed(eco_id,minutes)
		if consumed<=0.0 and float(me.hunger)<0.2:
			state_time=0.0
	elif state=="eat_meat":
		if world.fox_eat(eco_id,minutes)<=0.0:
			carcass_pos=Vector2.INF
			_set_state("rest",4.0)

func _step_minutes(delta: float,render: bool) -> void:
	care_retry=maxf(0.0,care_retry-delta)
	state_time-=delta
	decision_time-=delta
	decision_elapsed+=delta
	cooldown=maxf(0,cooldown-delta)
	_age_memory(delta)
	if decision_time<=0 and not scripted:
		_decide()
		decision_time+=DECISION_MINUTES
		decision_elapsed=0.0
	var moving=state in ["wander","flee","stalk","chase","investigate","forage","home","leave"]
	var want_heading=Vector2.ZERO
	var want_speed: float=0.0
	if moving and position.distance_to(target)>3:
		want_speed=_target_speed()
		if following_care and not scripted:
			var waypoint: Vector2=_care_waypoint()
			if waypoint!=Vector2.INF:
				want_heading=position.direction_to(waypoint)
				want_speed=minf(want_speed,position.distance_to(waypoint)/maxf(delta,0.0001))
		else:
			var h0=position.direction_to(target)
			for angle in [0.0,0.65,-0.65,1.3,-1.3]:
				var v=h0.rotated(angle)
				if not test_move(global_transform,v*maxf(5.0,maxf(speed,8.0)*delta)):
					want_heading=v
					break
		if want_heading==Vector2.ZERO:
			want_speed=0.0
	# Turning: limited angular rate, speed drops while the body is misaligned.
	var turn: float=float(rig_sp.get("turn",LEGACY_TURN)) if rig_ok else LEGACY_TURN
	if want_heading!=Vector2.ZERO:
		var ang=heading.angle_to(want_heading)
		heading=heading.rotated(clampf(ang,-turn*delta,turn*delta)).normalized()
		var align=maxf(0.0,cos(heading.angle_to(want_heading)))
		want_speed*=lerpf(0.3,1.0,align*align)
	# A hop that has left the ground is completed before the animal can stop.
	if rig_ok and rig_gait!="" and _airborne():
		want_speed=maxf(want_speed,RigDb.nominal(rig_sp,rig_gait)*0.55)
	var accel: float=float(rig_sp.get("accel",180.0)) if rig_ok else 180.0
	var brake: float=float(rig_sp.get("brake",360.0)) if rig_ok else 360.0
	if want_speed>speed:
		speed=minf(want_speed,speed+accel*delta)
	else:
		speed=maxf(want_speed,speed-brake*delta)
	velocity=heading*speed
	var before=position
	_move_minutes(delta)
	var displacement=position-before
	if following_care and want_speed>0.1 and position.distance_to(target)>4.0:
		care_stuck=care_stuck+delta if displacement.length()<0.01 else 0.0
		if care_stuck>0.75:
			care_route=PackedVector2Array()
			care_retry=0.0
			care_stuck=0.0
	else:
		care_stuck=0.0
	if world!=null and displacement.length()>0.01:
		world.animal_moved(eco_id,position)
	_consume_minutes(delta)
	if rig_ok:
		_animate_rig(delta,displacement,render)
	else:
		_animate(delta,displacement,render)

## move_and_slide() takes the engine physics delta implicitly. Here motion
## must use each explicit game-time substep, so sweep the complete body and
## slide the unspent motion against the collision normal instead.
## https://docs.godotengine.org/en/4.6/classes/class_physicsbody2d.html
func _move_minutes(minutes: float) -> void:
	var motion: Vector2=velocity*minutes
	for _slide in range(max_slides):
		var collision: KinematicCollision2D=move_and_collide(motion,false,safe_margin)
		if collision==null:
			break
		var normal: Vector2=collision.get_normal()
		motion=collision.get_remainder().slide(normal)
		velocity=velocity.slide(normal)
		if motion.length_squared()<1e-10:
			break

func _care_waypoint() -> Vector2:
	var revision: int=world.poultry_route_revision() if world!=null else 0
	if care_goal==Vector2.INF or care_goal.distance_to(target)>1.0 or revision!=care_route_revision:
		care_goal=target
		care_route=PackedVector2Array()
		care_route_index=0
		care_route_revision=revision
		care_retry=0.0
	if care_route.is_empty() and care_retry<=0.0:
		var bounds: Rect2=world.poultry_route_bounds(position,target)
		care_route=AnimalRoute.plan(self,target,bounds)
		care_plans+=1
		care_route_index=1 if care_route.size()>1 else 0
		care_retry=3.0
	while care_route_index<care_route.size() and position.distance_to(care_route[care_route_index])<2.5:
		care_route_index+=1
	if care_route_index>=care_route.size():
		return Vector2.INF
	return care_route[care_route_index]

func _airborne() -> bool:
	if rig_gait=="" or not rig_ok:
		return false
	var g: Dictionary=rig_sp.gaits[rig_gait]
	if not (rig_gait in ["hop","sprint"]):
		return false
	return rig_phase>0.3 and rig_phase<0.92

## Rig animation: the gait phase advances with the distance actually travelled
## (stride-locked), so planted feet cannot slide. Direction uses the heading with
## hysteresis; non-locomotion poses come from the species clip table.
func _animate_rig(delta: float,displacement: Vector2,render: bool=true) -> void:
	var dist: float=displacement.length()
	var inst: float=dist/maxf(delta,1e-4)
	speed_ema=lerpf(speed_ema,inst,clampf(delta*12.0,0.0,1.0))
	if moving_visual:
		moving_visual=speed_ema>2.0
	else:
		moving_visual=speed_ema>4.0
	distance_total+=dist
	# facing: horizontal dominance -> e/w, vertical -> s/n, with a hold time
	if inst>3.0:
		var vel=displacement/maxf(delta,1e-4)
		var want: String
		var ax=absf(vel.x)
		var ay=absf(vel.y)
		var horizontal: bool=face in ["e","w"]
		var dirs: Array=rig_sp.get("dirs",["e","w","s","n"])
		var has_s: bool=dirs.has("s")
		var has_n: bool=dirs.has("n")
		if horizontal:
			want=face
			if ax<ay*0.8:
				if vel.y>0 and has_s:
					want="s"
				elif vel.y<0 and has_n:
					want="n"
		else:
			want=face if ay>=ax*0.8 else ("e" if vel.x>0 else "w")
		if horizontal and want==face:
			want="e" if vel.x>0.5 else ("w" if vel.x<-0.5 else face)
		if not horizontal and not (want in ["s","n"]) and not dirs.has(want):
			want="e" if vel.x>0 else "w"
		if want!=face:
			dir_timer+=delta
			if dir_timer>=FLIP_HOLD:
				face=want
				dir_timer=0.0
				flips+=1
		else:
			dir_timer=0.0
	var wanted_clip="idle"
	var gn=""
	if moving_visual and speed_ema>2.0:
		gn=RigDb.pick_gait(rig_sp,speed_ema,rig_gait)
		if gn!=rig_gait:
			gait_changes+=1
			rig_gait=gn
		var g: Dictionary=rig_sp.gaits[gn]
		rig_phase=fposmod(rig_phase+dist/float(g.D),1.0)
		wanted_clip="gait"
	else:
		if rig_gait!="":
			rig_gait=""
		rig_phase=0.0
		match state:
			"eat","eat_meat":
				wanted_clip="peck" if rig_sp.clips.has("peck") else "eat"
			"alert":
				wanted_clip="alert"
			"pounce":
				wanted_clip="pounce"
			"sleep":
				wanted_clip="sleep" if rig_sp.clips.has("sleep") else ("rest" if rig_sp.clips.has("rest") else "idle")
			"rest":
				wanted_clip="rest" if rig_sp.clips.has("rest") else "idle"
	clip_time+=delta
	if wanted_clip!="gait" and wanted_clip!=clip:
		if clip_time>=HOLD or clip=="gait":
			if clip_time<HOLD:
				short_clips+=1
			clip=wanted_clip
			clip_time=0.0
			clip_changes+=1
	elif wanted_clip=="gait" and clip!="gait":
		if clip_time<HOLD:
			pass
		clip="gait"
		clip_time=0.0
		clip_changes+=1
	if clip=="gait" and wanted_clip!="gait":
		clip=wanted_clip
		clip_time=0.0
	if not render:
		return
	if clip=="gait":
		var g2: Dictionary=rig_sp.gaits[rig_gait if rig_gait!="" else gn]
		var n: int=int(g2.N)
		_show_rig_gait(rig_gait if rig_gait!="" else gn,int(roundf(rig_phase*n))%n)
	else:
		var ms: float=LOOP_MS.get(clip,0.0)
		var idx=0
		if ms>0:
			idx=int(clip_time*1000.0/ms)
		_show_rig(clip,idx)

func _dir_key() -> String:
	return face if face!="w" or rig_sp.get("dirs",["e"]).has("w") else "e"

func _mirrored() -> bool:
	return face=="w" and not rig_sp.get("dirs",["e"]).has("w")

func _set_rig_sprite(entry: Dictionary) -> void:
	var tex: Texture2D=RigDb.texture(entry.file)
	if tex==null:
		missing_frames+=1
		return
	rig_feet=entry.feet
	rig_path=entry.file
	sprite.texture=tex
	sprite.flip_h=_mirrored()
	sprite.scale=Vector2(age_scale,age_scale)
	var a: Array=rig_sp.get("anchors",{}).get(_dir_key(),rig_sp.anchor)
	var offset=Vector2(-float(a[0]),-float(a[1]))*age_scale
	sprite.position=(offset+position).round()-position
	var planted=false
	for f in entry.feet:
		if f[f.size()-1]:
			planted=true
	if shadow!=null:
		shadow.modulate.a=1.0 if planted else 0.6
		shadow.scale=Vector2(age_scale,age_scale)*(1.0 if planted else 0.85)
	frame_count+=1

func _show_rig_gait(gait: String,index: int) -> void:
	var frames: Array=rig_sp.gaits[gait].get(_dir_key(),rig_sp.gaits[gait].e)
	_set_rig_sprite(frames[posmod(index,frames.size())])

func _show_rig(action: String,index: int) -> void:
	var dk: String=_dir_key()
	var frames: Array
	var suffix: String="" if dk=="e" else "_"+dk
	if rig_sp.clips.has(action+suffix):
		frames=rig_sp.clips[action+suffix]
	elif dk in ["s","n"] and rig_sp.clips.has("idle"+suffix):
		frames=rig_sp.clips["idle"+suffix]
	elif rig_sp.clips.has(action):
		frames=rig_sp.clips[action]
	elif rig_sp.clips.has("idle"+suffix):
		frames=rig_sp.clips["idle"+suffix]
	else:
		frames=rig_sp.clips["idle"]
	_set_rig_sprite(frames[posmod(index,frames.size())])

## Legacy (approved Campo 20 frames, used when a species has no rig).
## Anti-flicker controller: smoothed speed with hysteresis decides walking,
## clips hold at least HOLD seconds, facing needs persistent motion to flip,
## and the sprite is snapped to whole pixels.
func _animate(delta: float,displacement: Vector2,render: bool=true) -> void:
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
	if render:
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
