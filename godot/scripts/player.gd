extends CharacterBody2D
## Approved frames remain unchanged. Positions use the original foot anchors.
var atlas: Dictionary
var images: Dictionary
var touch_control: Control
var frames: Dictionary = {}
var sprite: Sprite2D
var shadow: Sprite2D
var hair_sprite: Sprite2D         # hairstyle layer (replaces the body's head: the head pixels are cleared in the tint frames); below the hat
var hair: Dictionary={}           # {tex:{view:Texture2D}, pos:{frame_id:Vector2}}
var hat_sprite: Sprite2D          # equipped hat layer (follows the head anchor per frame; never baked into the body frames)
var hat: Dictionary={}            # {tex:{dir:Texture2D}, pos:{frame_id:Vector2}}
const HAT_DIR={"down":"south","up":"north","left":"west","right":"east"}
var tint_frames: Dictionary={}   # recolored PixelLab frames (appearance profile) that override the base textures
var dir: String = "down"
var gait: float = 0.0            # legacy cumulative index (kept for compatibility with reload_art)
var phase: float = 0.0           # gait phase in cycles [0,1): continuous across walk<->run and direction changes
var anim: String = "idle"        # idle | walk | run
var run_state: bool = false      # run/walk after hysteresis
var run_timer: float = 0.0
var stop_timer: float = 0.0
var cur_frame_id: String = ""
var acting: bool = false         # a timed action clip (pick up, hoe...) is playing
var action_name: String = ""
var action_t: float = 0.0
var action_dur: float = 0.0
## M16 movimento humano em unidades físicas (20,6 px/m): passeio 1,0 m/s (inclinação leve do direcional), caminhada 1,5 m/s, corrida 3,4 m/s.
## A passada vem da distância percorrida (ciclo D da arte), então cadência e deslocamento ficam sincronizados: caminhada ~1,2 ciclos/s, corrida ~1,9 ciclos/s (antes 4 m/s e 6,6 m/s).
const PX_M := 20.6
const STROLL_MS := 1.0
const WALK_MS := 1.5
const RUN_MS := 3.4
const WALK_PX := WALK_MS*PX_M
const RUN_PX := RUN_MS*PX_M
const STROLL_PX := STROLL_MS*PX_M
const ACCEL_PX := 150.0          ## px/s^2: ~0,25 s até a velocidade de caminhada
const DECEL_PX := 260.0
const RUN_HOLD := 0.10           # s before the gait switches (no flicker on edge input)
const STOP_HOLD := 0.09          # s without travel before dropping to the idle pose
var assets_ok: bool = true
var running: bool = false
var frozen: bool = false
var cinematic: bool = false      # a cutscene drives position/visuals: the physics step does nothing
var speed_scale: float = 1.0
var water_mult: float = 1.0         # wading/swimming slows the body (set by the valley from sim/agua_hero.gd)
var water_sub: float = 0.0          # fraction of the body below the waterline (visual clip, no new art)
var water_t: float = 0.0
var water_state_prev: String="terra"
var swim_phase: float=0.0
var wake_t: float=0.0
var bob: float=0.0
var splash: Array=[]
signal stepped(run: bool)             # a foot touched the ground (walk/run frames 0 and 4): footstep sound hook
var last_step_idx: int = -1

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 2.5
	collision.shape = circle
	add_child(collision)
	# contact shadow under the feet (soft ellipse, scales with the figure; sits below the sprite)
	var sh_img := Image.create(24,10,false,Image.FORMAT_RGBA8)
	for y in range(10):
		for x in range(24):
			var d: float = pow((x-11.5)/12.0,2)+pow((y-4.5)/5.0,2)
			sh_img.set_pixel(x,y,Color(0.05,0.07,0.04,clampf(0.34*(1.0-d),0.0,0.34)))
	shadow = Sprite2D.new()
	shadow.texture = ImageTexture.create_from_image(sh_img)
	shadow.centered = true
	shadow.position = Vector2(0,0)
	shadow.z_index = -1
	shadow.scale = Vector2(0.85,0.7)
	add_child(shadow)
	sprite = Sprite2D.new()
	sprite.centered = false
	add_child(sprite)
	hair_sprite = Sprite2D.new()
	hair_sprite.centered = false
	hair_sprite.visible = false
	add_child(hair_sprite)
	hat_sprite = Sprite2D.new()
	hat_sprite.centered = false
	hat_sprite.visible = false
	add_child(hat_sprite)
	for id in images:
		var t = load("res://data/"+images[id])
		if t is Texture2D:
			frames[id]=t
		else:
			assets_ok=false
	for id in tint_frames:
		frames[id]=tint_frames[id]
	for action in atlas:
		for direction in atlas[action]:
			for f in atlas[action][direction]:
				if not frames.has(f.id):
					assets_ok=false
	_set_frame("idle",0)

func set_hat(pack: Dictionary) -> void:
	hat=pack
	_refresh_hat()

func _refresh_hat() -> void:
	_refresh_layer(hat_sprite,hat)
	_refresh_layer(hair_sprite,hair)

func set_hair(pack: Dictionary) -> void:
	hair=pack
	_refresh_layer(hair_sprite,hair)

func _refresh_layer(spr: Sprite2D,pack: Dictionary) -> void:
	if spr==null:
		return
	spr.visible=false
	if pack.is_empty() or sprite.texture==null:
		return
	var key: String=str(HAT_DIR.get(dir,"south"))
	if not pack.tex.has(key) or not pack.pos.has(cur_frame_id):
		return
	spr.texture=pack.tex[key]
	spr.position=pack.pos[cur_frame_id]+(position.round()-position)
	spr.visible=true

func set_tint(new_tint: Dictionary) -> void:
	tint_frames=new_tint
	reload_art(atlas,images)       # restores the base textures first, then applies the recolored ones (identity -> original art)

func reload_art(new_atlas: Dictionary,new_images: Dictionary) -> void:
	atlas=new_atlas
	images=new_images
	frames.clear()
	for id in images:
		var t = load("res://data/"+images[id])
		if t is Texture2D:
			frames[id]=t
	for id in tint_frames:
		frames[id]=tint_frames[id]
	if anim=="idle" or not atlas.has(anim) or not atlas[anim].has(dir):
		_set_frame("idle",0)
	else:
		_set_frame(anim,frame_at(atlas[anim][dir],phase))

func _physics_process(delta: float) -> void:
	if cinematic:
		return
	var input = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var wasd = Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	input = (input+wasd).limit_length(1.0)
	var run = Input.is_physical_key_pressed(KEY_SHIFT)
	if is_instance_valid(touch_control):
		input = (input+touch_control.get("axis")).limit_length(1.0)
		run = run or touch_control.get("running")
	if input.length()>0.08 and not acting:
		if absf(input.x)>absf(input.y)*1.15:
			dir = "right" if input.x>0 else "left"
		elif absf(input.y)>absf(input.x)*1.15:
			dir = "down" if input.y>0 else "up"
	running=run and input.length()>0.08
	if frozen or acting:
		input=Vector2.ZERO
	# alvo físico: corrida fixa; caminhada proporcional à inclinação do direcional entre passeio e caminhada (analógico), com aceleração/desaceleração (sem arrancar nem parar de uma vez)
	var mag: float=input.length()
	var top: float=RUN_PX if run else lerpf(STROLL_PX,WALK_PX,clampf((mag-0.35)/0.55,0.0,1.0))
	var target: Vector2=input.normalized()*top*speed_scale*water_mult if mag>0.05 else Vector2.ZERO
	var rate: float=ACCEL_PX if target.length()>velocity.length() else DECEL_PX
	if run:
		rate*=1.6
	velocity=velocity.move_toward(target,rate*delta)
	var before = position
	move_and_slide()
	var travel = before.distance_to(position)
	if acting:
		_action_step(delta)
	else:
		visual_step(travel,running,delta)

## Visual state machine (public so tests can drive it): idle/walk/run with a continuous distance-driven phase.
## Walk<->run keeps the phase (no pose pop), run/walk changes need RUN_HOLD seconds, stopping needs STOP_HOLD.
func visual_step(travel: float,want_run: bool,delta: float) -> void:
	# swimming (M13): in deep water the PixelLab breaststroke clip plays (arms sweep out and back); the waterline clip hides the legs
	if water_sub>=0.36 and atlas.has("nadar") and not acting and atlas.nadar.has(dir):
		var sq: Array=atlas.nadar[dir]
		swim_phase=fposmod(swim_phase+delta*(0.85 if travel>0.02 else 0.3),1.0)
		anim="nadar"
		_set_frame("nadar",clampi(int(swim_phase*float(sq.size())),0,sq.size()-1))
		return
	if anim=="nadar":
		anim="idle"
	if travel>0.02:
		stop_timer=0.0
		if want_run!=run_state:
			run_timer+=delta
			if run_timer>=RUN_HOLD:
				run_state=want_run
				run_timer=0.0
		else:
			run_timer=0.0
		var act: String="run" if run_state else "walk"
		var seq: Array=atlas[act][dir]
		# a full cycle covers `cyc` px (measured from the art's foot contact; legacy art: 13/12 px per frame)
		var cyc: float=float(seq[0].get("cyc",(12.0 if run_state else 13.0)*seq.size()))
		if anim=="idle":
			phase=0.0
		phase=fposmod(phase+travel/cyc,1.0)
		anim=act
		_set_frame(act,frame_at(seq,phase))
	else:
		stop_timer+=delta
		if anim!="idle" and stop_timer>=STOP_HOLD:
			anim="idle"
			phase=0.0
			run_timer=0.0
		if anim=="idle":
			_set_frame("idle",0)

## Frame shown at a phase: contact-driven art carries `cum` (cumulative cycle fractions, longer where the planted foot travels more);
## legacy art is uniform.
static func frame_at(seq: Array,ph: float) -> int:
	var cum=seq[0].get("cum")
	if cum is Array:
		for i in range(cum.size()):
			if ph<float(cum[i]):
				return i
		return seq.size()-1
	return mini(int(ph*seq.size()),seq.size()-1)

## Plays a timed action clip if the active art has it. Returns false when the clip is missing
## (caller shows feedback instead): never mixes another art style in.
func play_action(name: String,dur: float) -> bool:
	if not atlas.has(name) or not atlas[name].has(dir) or atlas[name][dir].is_empty():
		return false
	acting=true
	action_name=name
	action_t=0.0
	action_dur=maxf(dur,0.2)
	velocity=Vector2.ZERO
	_set_frame(name,0)
	return true

func has_action(name: String) -> bool:
	return atlas.has(name) and atlas[name].has(dir) and not atlas[name][dir].is_empty()

func _action_step(delta: float) -> void:
	action_t+=delta
	var seq: Array=atlas[action_name][dir]
	var idx: int=mini(int(action_t/action_dur*seq.size()),seq.size()-1)
	_set_frame(action_name,idx)
	if action_t>=action_dur:
		acting=false
		anim="idle"
		phase=0.0
		stop_timer=0.0
		_set_frame("idle",0)

func _set_frame(action: String,index: int) -> void:
	if not atlas.has(action) or not atlas[action].has(dir):
		action="idle"
	var sequence: Array = atlas[action][dir]
	var f: Dictionary = sequence[posmod(index,sequence.size())]
	if not frames.has(f.id):
		return
	sprite.texture = frames[f.id]
	cur_frame_id = str(f.id)
	var sc: float=float(f.get("s",0.45))
	sprite.scale = Vector2(-sc if f.mirror else sc,sc)
	sprite.offset = Vector2(-(f.w-f.ax if f.mirror else f.ax),-f.ay)
	# Whole-pixel feet anchor on screen-space grid (prevents sub-pixel shimmer).
	sprite.position = position.round()-position+Vector2(0,bob)
	# waterline: hide the submerged lower part of the frame (the offset anchors the top-left, so cutting the bottom is exact)
	sprite.region_enabled = water_sub>0.01
	if sprite.region_enabled and sprite.texture!=null:
		var th: float=float(sprite.texture.get_height())
		sprite.region_rect = Rect2(0,0,float(sprite.texture.get_width()),maxf(4.0,th-roundf(th*water_sub)))
	_refresh_hat()
	queue_redraw()

## Ripples at the waterline (code-drawn, no art): two expanding ellipses while in water, stronger when moving.
func _draw() -> void:
	for d in splash:
		draw_rect(Rect2(d.p.round(),Vector2(1,1)),Color(0.85,0.95,1.0,clampf(d.life*2.4,0.0,0.9)),true)
	if water_sub<=0.01:
		return
	var ph: float=fposmod(water_t,1.0)
	var col: Color=Color(0.85,0.95,1.0,0.55*(1.0-ph))
	# rings spread on the surface AT the waterline (flattened ellipses), not at the feet
	var wl: float=-40.0+41.0*(1.0-water_sub)
	draw_set_transform(Vector2(0,wl),0.0,Vector2(1.0,0.4))
	draw_arc(Vector2.ZERO,8.0+ph*13.0,0.0,TAU,24,col,1.2)
	var ph2: float=fposmod(water_t+0.5,1.0)
	draw_arc(Vector2.ZERO,8.0+ph2*13.0,0.0,TAU,24,Color(0.85,0.95,1.0,0.4*(1.0-ph2)),1.2)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

func set_water(depth_state: String,delta: float,depth: float=-1.0) -> void:
	var AguaH=preload("res://scripts/sim/agua_hero.gd")
	# M17: com a profundidade real, velocidade e linha d'água variam continuamente (entrada progressiva); sem ela, valores discretos do estado
	water_mult=float(AguaH.SPEED[depth_state]) if depth<0.0 else (AguaH.speed_of(depth) if depth_state!="terra" else 1.0)
	var target: float=float(AguaH.SUBMERGE[depth_state]) if depth<0.0 else (AguaH.submerge_of(depth) if depth_state!="terra" else 0.0)
	# entering/leaving: the waterline climbs and falls over ~0.35 s instead of snapping, with a splash burst when the state changes
	if depth_state!=water_state_prev:
		if depth_state!="terra" or water_state_prev!="terra":
			_splash(8 if depth_state=="nado" or water_state_prev=="nado" else 5)
		water_state_prev=depth_state
	water_sub=move_toward(water_sub,target,delta*3.0)
	if water_sub>0.01:
		water_t+=delta*(0.9 if velocity.length()>5.0 else 0.4)
		if depth_state=="nado":
			bob=sin(water_t*5.5)*0.9            # head and shoulders bob with the stroke
		else:
			bob=0.0
		# esteira (M17): ao se mover, gotas curtas saem da linha d'água para trás; mais fortes ao nadar
		wake_t-=delta
		if velocity.length()>5.0 and wake_t<=0.0:
			wake_t=0.16 if depth_state=="nado" else 0.24
			var back: Vector2=-velocity.normalized()
			splash.append({"p":Vector2(0,-40.0+41.0*(1.0-water_sub)),"v":back*18.0+Vector2(0,-12.0),"life":0.35})
	else:
		bob=0.0
	for d in splash:
		d.life-=delta
		d.p+=d.v*delta
		d.v.y+=70.0*delta
	splash=splash.filter(func(d): return d.life>0.0)
	if water_sub>0.01 or not splash.is_empty():
		queue_redraw()
	elif sprite!=null and sprite.region_enabled:
		sprite.region_enabled=false
		queue_redraw()

func _splash(n: int) -> void:
	for i in range(n):
		var a: float=-PI*0.5+(float(i)/float(maxi(n-1,1))-0.5)*1.9
		splash.append({"p":Vector2(0,-40.0+41.0*(1.0-water_sub)),"v":Vector2(cos(a),sin(a))*(28.0+float(i%3)*9.0),"life":0.45})
