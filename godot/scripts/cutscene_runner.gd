extends Node
## M07 cutscene executor. Runs the steps of a cutscene (design/cutscenes_m07.json) over the live world: camera, captions, hero movement,
## expressions, lighting, ambient sound, flags/events. Contract: skippable at any moment (button, Esc, Enter), ends in ONE place (_finish),
## always returns control to the player (camera, freeze, cinematic flag, overlays) even on skip, error or watchdog timeout.
const Cutscenes=preload("res://scripts/sim/cutscenes.gd")
signal finished(id: String,skipped: bool)

var vale: Node
var id: String=""
var def: Dictionary={}
var replay: bool=false
var speed: float=1.0            # tests/demos may speed time up; 1.0 in the game
var skip: bool=false
var running: bool=false
var layer: CanvasLayer
var fade_rect: ColorRect
var light_rect: ColorRect
var bar_top: ColorRect
var bar_bot: ColorRect
var box: PanelContainer
var who_label: Label
var text_label: Label
var skip_btn: Button
var cam: Camera2D
var prev_cam: Camera2D
var bubble: Label
var player: AudioStreamPlayer
var log: Array=[]               # executed step types (tests)
var sounds_pending: Array=[]
var events_emitted: Array=[]
var advance_req: bool=false
var elapsed: float=0.0
var max_seconds: float=150.0    # watchdog
var final_pos: Vector2=Vector2.ZERO
var final_dir: String=""
var ended_skipped: bool=false
var messages: Array=[]

func setup(v: Node) -> void:
	vale=v

## Named points of the world used by data ("casa", "galinheiro", ...): resolved from the live scene, never hard-coded in the runner.
func points() -> Dictionary:
	var out: Dictionary={}
	var data: Dictionary=vale.data
	out["inicio"]=Vector2(float(data.player.x),float(data.player.y))
	for b in data.buildings:
		# building x,y is the base centre: the visual centre sits half the depth above it
		out[str(b.id)]=Vector2(float(b.x),float(b.y)-float(b.get("depth",0.0))*0.5)
		out[str(b.id)+"_porta"]=_door_of(b)
	out["horta"]=Vector2(748,392)
	return out

func _door_of(b: Dictionary) -> Vector2:
	var minx: float=1e9
	var maxx: float=-1e9
	for c in b.corners:
		var cx: float=float(c[0]) if c is Array else float(c.x)
		minx=minf(minx,cx)
		maxx=maxf(maxx,cx)
	var d=b.get("door",[0.5,0.7])
	return Vector2(minx+float(d[0])*(maxx-minx),float(b.y)+7.0)

func _resolve(p) -> Vector2:
	if p is Array:
		return Vector2(float(p[0]),float(p[1]))
	if str(p)=="heroi":
		return vale.hero.position
	var pts: Dictionary=points()
	return pts.get(str(p),vale.hero.position)

func play(cutscene_id: String,is_replay: bool=false) -> void:
	if running:
		return
	id=cutscene_id
	def=Cutscenes.get_def(id)
	replay=is_replay
	if def.is_empty():
		push_error("cutscene desconhecida: "+id)
		return
	running=true
	skip=false
	_build()
	_precompute_final()
	vale.hero.frozen=true
	vale.hero.cinematic=true
	vale.hero.acting=false
	_set_ui_hidden(true)
	await _run()
	_finish()

func _build() -> void:
	layer=CanvasLayer.new()
	layer.layer=60
	add_child(layer)
	light_rect=ColorRect.new()
	light_rect.color=Color(0,0,0,0)
	light_rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	light_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(light_rect)
	bar_top=ColorRect.new()
	bar_bot=ColorRect.new()
	for b in [bar_top,bar_bot]:
		b.color=Color(0,0,0,1)
		b.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.add_child(b)
	bar_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar_top.custom_minimum_size=Vector2(0,34)
	bar_top.offset_bottom=34
	bar_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_bot.custom_minimum_size=Vector2(0,34)
	bar_bot.offset_top=-34
	box=PanelContainer.new()
	box.visible=false
	box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	box.offset_top=-150
	box.offset_bottom=-40
	box.offset_left=70
	box.offset_right=-70
	box.mouse_filter=Control.MOUSE_FILTER_STOP
	var sb=StyleBoxFlat.new()
	sb.bg_color=Color(0.07,0.06,0.05,0.86)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12)
	box.add_theme_stylebox_override("panel",sb)
	var vb=VBoxContainer.new()
	who_label=Label.new()
	who_label.add_theme_color_override("font_color",Color(0.98,0.84,0.45))
	who_label.add_theme_font_size_override("font_size",20)
	text_label=Label.new()
	text_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_font_size_override("font_size",22)
	text_label.custom_minimum_size=Vector2(200,0)
	text_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	vb.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	vb.add_child(who_label)
	vb.add_child(text_label)
	box.add_child(vb)
	layer.add_child(box)
	fade_rect=ColorRect.new()
	fade_rect.color=Color(0,0,0,0)
	fade_rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(fade_rect)
	skip_btn=Button.new()
	skip_btn.text="Pular ▶▶"
	skip_btn.focus_mode=Control.FOCUS_NONE
	skip_btn.custom_minimum_size=Vector2(150,48)
	skip_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skip_btn.offset_left=-170
	skip_btn.offset_top=44
	skip_btn.offset_right=-16
	skip_btn.pressed.connect(func(): skip=true)
	layer.add_child(skip_btn)
	# world camera that the cutscene owns (the hero camera is restored in _finish)
	prev_cam=vale.get_viewport().get_camera_2d()
	cam=Camera2D.new()
	cam.limit_left=0
	cam.limit_top=0
	cam.limit_right=int(vale.data.size[0])
	cam.limit_bottom=int(vale.data.size[1])
	cam.zoom=prev_cam.zoom if prev_cam!=null else Vector2(1.35,1.35)
	cam.position_smoothing_enabled=false
	cam.offset=Vector2(0,26)       # subject sits above the caption box
	vale.add_child(cam)
	cam.global_position=vale.hero.global_position
	cam.make_current()
	bubble=Label.new()
	bubble.visible=false
	bubble.z_index=200
	bubble.add_theme_font_size_override("font_size",18)
	bubble.add_theme_color_override("font_color",Color(1,0.95,0.6))
	bubble.add_theme_color_override("font_outline_color",Color(0,0,0))
	bubble.add_theme_constant_override("outline_size",6)
	vale.add_child(bubble)
	player=AudioStreamPlayer.new()
	add_child(player)

func _set_ui_hidden(hide: bool) -> void:
	if vale.get("ui_layer")!=null:
		vale.ui_layer.visible=not hide

func _input(event: InputEvent) -> void:
	if not running:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			skip=true
			get_viewport().set_input_as_handled()
		elif event.keycode in [KEY_ENTER,KEY_SPACE,KEY_E]:
			advance_req=true
			get_viewport().set_input_as_handled()   # the advance key must not also trigger a world action
	elif event is InputEventScreenTouch and event.pressed:
		advance_req=true

## The final hero position/direction after the last 'mover'/'olhar' step (applied immediately when skipping).
func _precompute_final() -> void:
	final_pos=vale.hero.position
	final_dir=str(vale.hero.dir)
	for s in def.passos:
		if str(s.tipo)=="mover" and str(s.ator)=="heroi":
			final_pos=_resolve(s.para)
		elif str(s.tipo)=="olhar" and str(s.ator)=="heroi":
			final_dir=str(s.dir)

func _tick(dt_real: float) -> float:
	var dt: float=dt_real*speed
	elapsed+=dt
	if elapsed>max_seconds:
		skip=true            # watchdog: a cutscene can never hold the player forever
	return dt

func _wait(dur: float) -> void:
	var t: float=0.0
	while t<dur and not skip:
		await get_tree().process_frame
		t+=_tick(get_process_delta_time())

func _run() -> void:
	for s in def.passos:
		if skip:
			_instant(s)
			continue
		log.append(str(s.tipo))
		await _exec(s)
		if skip:
			pass

func _exec(s: Dictionary) -> void:
	match str(s.tipo):
		"fade":
			var to: float=1.0 if str(s.para)=="preto" else 0.0
			var from: float=fade_rect.color.a
			var dur: float=maxf(float(s.dur),0.01)
			var t: float=0.0
			while t<dur and not skip:
				await get_tree().process_frame
				t+=_tick(get_process_delta_time())
				fade_rect.color.a=lerpf(from,to,clampf(t/dur,0.0,1.0))
			fade_rect.color.a=to
		"espera":
			await _wait(float(s.dur))
		"camera":
			var target: Vector2=_resolve(s.para)
			if s.has("zoom"):
				var z: float=float(s.zoom)
				cam.zoom=Vector2(z,z) if float(s.dur)<=0.0 else cam.zoom
			var from_p: Vector2=cam.global_position
			var from_z: Vector2=cam.zoom
			var to_z: Vector2=Vector2(float(s.zoom),float(s.zoom)) if s.has("zoom") else cam.zoom
			var dur2: float=maxf(float(s.dur),0.01)
			var t2: float=0.0
			while t2<dur2 and not skip:
				await get_tree().process_frame
				t2+=_tick(get_process_delta_time())
				var k: float=clampf(t2/dur2,0.0,1.0)
				k=k*k*(3.0-2.0*k)
				cam.global_position=from_p.lerp(target,k)
				cam.zoom=from_z.lerp(to_z,k)
			cam.global_position=target
			cam.zoom=to_z
		"dialogo":
			who_label.text=str(s.quem)
			text_label.text=str(s.texto)
			box.visible=true
			advance_req=false
			var need: float=float(s.get("dur",Cutscenes.reading_time(str(s.texto))))
			var t3: float=0.0
			while t3<need and not skip and not (advance_req and t3>0.3):
				await get_tree().process_frame
				t3+=_tick(get_process_delta_time())
			box.visible=false
		"mover":
			await _move(s)
		"olhar":
			vale.hero.dir=str(s.dir)
			vale.hero.call("visual_step",0.0,false,0.2)
		"expressao":
			await _emote(str(s.nome),float(s.get("dur",1.2)))
		"som":
			_sound(s)
		"luz":
			var c: Array=s.cor
			var to_c: Color=Color(float(c[0]),float(c[1]),float(c[2]),float(c[3]))
			var from_c: Color=light_rect.color
			var dur4: float=maxf(float(s.dur),0.01)
			var t4: float=0.0
			while t4<dur4 and not skip:
				await get_tree().process_frame
				t4+=_tick(get_process_delta_time())
				light_rect.color=from_c.lerp(to_c,clampf(t4/dur4,0.0,1.0))
			light_rect.color=to_c
		"flag":
			pass            # persisted by Cutscenes.complete (same transaction as the reward) so a skip applies it too
		"evento":
			events_emitted.append(str(s.nome))
			if vale.has_method("on_cutscene_event"):
				vale.call("on_cutscene_event",str(s.nome))
		"nota":
			vale._say(str(s.texto))

func _instant(s: Dictionary) -> void:
	match str(s.tipo):
		"fade":
			fade_rect.color.a=1.0 if str(s.para)=="preto" else 0.0
		"luz":
			var c: Array=s.cor
			light_rect.color=Color(float(c[0]),float(c[1]),float(c[2]),float(c[3]))
		"evento":
			events_emitted.append(str(s.nome))
			if vale.has_method("on_cutscene_event"):
				vale.call("on_cutscene_event",str(s.nome))
		"som":
			_sound(s)

func _move(s: Dictionary) -> void:
	var hero: CharacterBody2D=vale.hero
	var target: Vector2=_resolve(s.para)
	var vel: float=float(s.get("vel",52.0))
	var run: bool=bool(s.get("correr",false))
	if run:
		vel=maxf(vel,110.0)
	var follow: bool=bool(s.get("camera_segue",true))
	while hero.position.distance_to(target)>1.0 and not skip:
		await get_tree().process_frame
		var dt: float=_tick(get_process_delta_time())
		var d: Vector2=target-hero.position
		var step: float=minf(vel*dt,d.length())
		if absf(d.x)>absf(d.y)*1.15:
			hero.dir="right" if d.x>0 else "left"
		elif absf(d.y)>absf(d.x)*1.15:
			hero.dir="down" if d.y>0 else "up"
		hero.position+=d.normalized()*step
		hero.call("visual_step",step,run,dt)
		if follow:
			cam.global_position=hero.global_position
	if not skip:
		hero.call("visual_step",0.0,false,0.2)

func _emote(name: String,dur: float) -> void:
	bubble.text=str(Cutscenes.EXPRESSIONS.get(name,"!"))
	bubble.visible=true
	var t: float=0.0
	while t<dur and not skip:
		await get_tree().process_frame
		t+=_tick(get_process_delta_time())
		bubble.global_position=vale.hero.global_position+Vector2(-4,-52-3.0*sin(t*9.0))
	bubble.visible=false

func _sound(s: Dictionary) -> void:
	var path: String="res://audio/%s.wav" % str(s.id)
	var stream=load(path) if ResourceLoader.exists(path) else null
	if stream is AudioStream:
		player.stream=stream
		player.volume_db=float(s.get("db",-8.0))
		player.play()
	else:
		sounds_pending.append(str(s.id))

## The single exit: control, camera and overlays are restored on every path (finished, skipped, watchdog).
func _finish() -> void:
	ended_skipped=skip
	running=false
	var hero: CharacterBody2D=vale.hero
	if skip:
		hero.position=final_pos
		hero.dir=final_dir
	hero.cinematic=false
	hero.frozen=false
	hero.acting=false
	hero.call("visual_step",0.0,false,0.2)
	if is_instance_valid(prev_cam):
		prev_cam.make_current()
		prev_cam.reset_smoothing()
	if is_instance_valid(cam):
		cam.queue_free()
	if is_instance_valid(bubble):
		bubble.queue_free()
	if player!=null:
		player.stop()
	_set_ui_hidden(false)
	if is_instance_valid(layer):
		layer.queue_free()
	if vale.get("sim")!=null:
		messages=Cutscenes.complete(vale.sim.state,id,skip,replay)
		for m in messages:
			vale._say(m)
	finished.emit(id,skip)
