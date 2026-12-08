extends Node
## M07 cutscene executor. Runs the steps of a cutscene (design/cutscenes_m07.json) over the live world: camera, captions, hero movement,
## expressions, lighting, ambient sound, flags/events. Contract: skippable at any moment (button, Esc, Enter), ends in ONE place (_finish),
## always returns control to the player (camera, freeze, cinematic flag, overlays) even on skip, error or watchdog timeout.
const Cutscenes=preload("res://scripts/sim/cutscenes.gd")
const Retratos=preload("res://scripts/retratos.gd")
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
var portrait: TextureRect
var portrait_frame: PanelContainer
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
var grabbed: Dictionary={}      # residents under cutscene control (released in _finish)
var quiet: bool=false          # dialogue-only runs keep the hero camera (no takeover)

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

func _is_res(a) -> bool:
	return str(a)!="heroi" and vale.get("npcs")!=null and vale.npcs.has(str(a))

func _res(a) -> Dictionary:
	return vale.Moradores.ensure(vale.sim.state).res[str(a)]

func _grab(a) -> void:
	if _is_res(a):
		_res(a).controlled=true
		grabbed[str(a)]=true

func _actor_pos(a) -> Vector2:
	return _res(a).pos if _is_res(a) else vale.hero.position

func _resolve(p) -> Vector2:
	if p is String and (p in vale.npcs if vale.get("npcs")!=null else false):
		return _res(p).pos
	if p is String and p=="perto_heroi":
		return vale.hero.position+Vector2(-30,6)
	if p is Array:
		return Vector2(float(p[0]),float(p[1]))
	if str(p)=="heroi":
		return vale.hero.position
	var pts: Dictionary=points()
	return pts.get(str(p),vale.hero.position)

func play_def(d: Dictionary,is_replay: bool=true) -> void:
	await _play(str(d.get("titulo","dialogo")),d,is_replay)

func play(cutscene_id: String,is_replay: bool=false) -> void:
	await _play(cutscene_id,Cutscenes.get_def(cutscene_id),is_replay)

func _play(cutscene_id: String,d: Dictionary,is_replay: bool) -> void:
	if running:
		return
	id=cutscene_id
	def=d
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
	box.grow_vertical=Control.GROW_DIRECTION_BEGIN      # texto longo cresce para cima, nunca para fora da tela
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
	# retrato do falante (M18): moldura de dois tons quentes, busto 64 px em escala 1:1 do canvas (nearest), a esquerda do texto
	var hb: HBoxContainer=HBoxContainer.new()
	hb.add_theme_constant_override("separation",14)
	portrait_frame=PanelContainer.new()
	portrait_frame.visible=false
	portrait_frame.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	var fsb: StyleBoxFlat=StyleBoxFlat.new()
	fsb.bg_color=Color(0.16,0.12,0.09,1.0)
	fsb.border_color=Color(0.86,0.68,0.36,1.0)
	fsb.set_border_width_all(3)
	fsb.set_corner_radius_all(4)
	fsb.set_content_margin_all(3)
	portrait_frame.add_theme_stylebox_override("panel",fsb)
	portrait=TextureRect.new()
	portrait.custom_minimum_size=Vector2(64,64)
	portrait.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait_frame.add_child(portrait)
	hb.add_child(portrait_frame)
	hb.add_child(vb)
	box.add_child(hb)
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
	if quiet:
		bar_top.visible=false
		bar_bot.visible=false
		skip_btn.visible=false
	else:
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
		elif str(s.tipo)=="posicionar" and str(s.ator)=="heroi":
			final_pos=_resolve(s.para)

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
			var emo: String=str(s.get("emocao",""))
			var rt: Texture2D=Retratos.textura(str(s.quem),emo)
			portrait.texture=rt
			portrait_frame.visible=rt!=null
			box.visible=true
			advance_req=false
			var need: float=float(s.get("dur",Cutscenes.reading_time(str(s.texto))))
			var t3: float=0.0
			var fala_ate: float=minf(need,0.35+0.05*float(str(s.texto).length()))
			var boca_ant: String="rest"
			while t3<need and not skip and not (advance_req and t3>0.3):
				await get_tree().process_frame
				t3+=_tick(get_process_delta_time())
				if emo!="" and rt!=null:
					var bc: String=Retratos.boca_no_tempo(t3,fala_ate)
					if bc!=boca_ant:
						boca_ant=bc
						portrait.texture=Retratos.textura(str(s.quem),emo,bc)
			box.visible=false
		"mover":
			await _move(s)
		"olhar":
			if _is_res(s.ator):
				vale.npcs[str(s.ator)].call("drive",0.0,str(s.dir))
			else:
				vale.hero.dir=str(s.dir)
				vale.hero.call("visual_step",0.0,false,0.2)
		"aparecer":
			_appear(s)
		"posicionar":
			if not _is_res(s.ator):
				vale.hero.position=_resolve(s.para)
		"expressao":
			await _emote(str(s.nome),float(s.get("dur",1.2)),s.ator)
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
		"mover":
			if _is_res(s.ator):
				_grab(s.ator)
				_res(s.ator).pos=_resolve(s.para)
		"aparecer":
			_appear(s)
		"posicionar":
			if not _is_res(s.ator):
				vale.hero.position=_resolve(s.para)

func _move(s: Dictionary) -> void:
	var is_npc: bool=_is_res(s.ator)
	var hero: CharacterBody2D=vale.hero
	var target: Vector2=_resolve(s.para)
	var vel: float=float(s.get("vel",52.0))
	var run: bool=bool(s.get("correr",false))
	if run:
		vel=maxf(vel,110.0)
	var follow: bool=bool(s.get("camera_segue",true)) and not quiet and cam!=null
	if is_npc:
		_grab(s.ator)
		follow=false
	while _actor_pos(s.ator).distance_to(target)>1.0 and not skip:
		await get_tree().process_frame
		var dt: float=_tick(get_process_delta_time())
		var cur: Vector2=_actor_pos(s.ator)
		var d: Vector2=target-cur
		var step: float=minf(vel*dt,d.length())
		var ndir: String=str(hero.dir) if not is_npc else str(vale.npcs[str(s.ator)].dir)
		if absf(d.x)>absf(d.y)*1.15:
			ndir="right" if d.x>0 else "left"
		elif absf(d.y)>absf(d.x)*1.15:
			ndir="down" if d.y>0 else "up"
		var np_: Vector2=cur+d.normalized()*step
		if is_npc:
			_res(s.ator).pos=np_
			vale.npcs[str(s.ator)].call("drive",step,ndir)
		else:
			hero.dir=ndir
			hero.position=np_
			hero.call("visual_step",step,run,dt)
			if follow:
				cam.global_position=hero.global_position
	if not skip:
		if is_npc:
			vale.npcs[str(s.ator)].call("drive",0.0,str(vale.npcs[str(s.ator)].dir))
		else:
			hero.call("visual_step",0.0,false,0.2)

func _appear(s: Dictionary) -> void:
	if _is_res(s.ator):
		_grab(s.ator)
		var r: Dictionary=_res(s.ator)
		r.on_map=true
		r.pos=vale.Moradores.node_pos(str(s.em))
		r.dest=""
		r.path=[]
		vale.npcs[str(s.ator)].call("snap")

func _emote(name: String,dur: float,ator="heroi") -> void:
	bubble.text=str(Cutscenes.EXPRESSIONS.get(name,"!"))
	bubble.visible=true
	var t: float=0.0
	while t<dur and not skip:
		await get_tree().process_frame
		t+=_tick(get_process_delta_time())
		bubble.global_position=_actor_pos(ator)+Vector2(-4,-52-3.0*sin(t*9.0))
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
	for g in grabbed:
		if vale.get("npcs")!=null and vale.npcs.has(g):
			_res(g).controlled=false
	grabbed.clear()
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
	if vale.get("sim")!=null and not quiet:
		messages=Cutscenes.complete(vale.sim.state,id,skip,replay)
		for m in messages:
			vale._say(m)
	finished.emit(id,skip)
