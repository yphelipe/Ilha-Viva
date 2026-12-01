extends CanvasLayer
## M08 title screen on top of the REAL valley (no video): slow camera pan along the property at the current time of day, animated logo, soft
## fade transitions, Continue / New game (with a safe backup of the existing save) / Settings (independent volumes). The world is paused while open.
var vale: Node
var root: Control
var fade: ColorRect
var logo: Label
var sub: Label
var box: VBoxContainer
var center: CenterContainer
var panel_cfg: PanelContainer
var panel_confirm: PanelContainer
var cam: Camera2D
var prev_cam: Camera2D
var t: float=0.0
var closing: bool=false
var has_save: bool=false
var stops: Array=[]
var stop_i: int=0
var stop_t: float=0.0

func setup(v: Node,save_exists: bool) -> void:
	vale=v
	has_save=save_exists
	layer=80
	root=Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(root)
	# soft vignette bands (top and bottom) so the logo and buttons read over any scenery
	var vig: VBoxContainer=VBoxContainer.new()
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.mouse_filter=Control.MOUSE_FILTER_IGNORE
	vig.add_theme_constant_override("separation",0)
	root.add_child(vig)
	for spec in [[0.34,0.55],[0.0,0.0],[0.30,0.55]]:
		var g: ColorRect=ColorRect.new()
		g.mouse_filter=Control.MOUSE_FILTER_IGNORE
		g.color=Color(0.05,0.04,0.03,spec[1])
		g.size_flags_vertical=Control.SIZE_EXPAND_FILL
		g.size_flags_stretch_ratio=maxf(spec[0],0.36) if spec[0]>0.0 else 1.0
		vig.add_child(g)
	var main: VBoxContainer=VBoxContainer.new()
	main.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,24)
	main.mouse_filter=Control.MOUSE_FILTER_IGNORE
	main.add_theme_constant_override("separation",6)
	root.add_child(main)
	logo=Label.new()
	logo.text="ILHA VIVA"
	logo.add_theme_font_size_override("font_size",58)
	logo.add_theme_color_override("font_color",Color(0.99,0.9,0.62))
	logo.add_theme_color_override("font_outline_color",Color(0.2,0.1,0.05))
	logo.add_theme_constant_override("outline_size",14)
	logo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	main.add_child(logo)
	sub=Label.new()
	sub.text="Vale do Amieiro  •  YNOVIQ Studios"
	sub.add_theme_font_size_override("font_size",18)
	sub.add_theme_color_override("font_color",Color(0.95,0.93,0.85))
	sub.add_theme_color_override("font_outline_color",Color(0,0,0))
	sub.add_theme_constant_override("outline_size",6)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	main.add_child(sub)
	var spacer: Control=Control.new()
	spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	spacer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	main.add_child(spacer)
	var bc: CenterContainer=CenterContainer.new()
	bc.mouse_filter=Control.MOUSE_FILTER_IGNORE
	main.add_child(bc)
	box=VBoxContainer.new()
	box.custom_minimum_size=Vector2(300,0)
	box.add_theme_constant_override("separation",8)
	bc.add_child(box)
	if has_save:
		_add_btn("Continuar",_on_continue)
	_add_btn("Novo jogo",_on_new)
	_add_btn("Configurações",func(): panel_cfg.visible=true; box.visible=false)
	center=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(center)
	_build_cfg()
	_build_confirm()
	fade=ColorRect.new()
	fade.color=Color(0,0,0,1)
	fade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(fade)
	# camera pan along real places of the property
	prev_cam=vale.get_viewport().get_camera_2d()
	cam=Camera2D.new()
	cam.zoom=Vector2(1.6,1.6)
	cam.limit_left=0
	cam.limit_top=0
	cam.limit_right=int(vale.data.size[0])
	cam.limit_bottom=int(vale.data.size[1])
	stops=[Vector2(800,340),Vector2(930,330),Vector2(760,420),Vector2(560,430),Vector2(800,340)]
	cam.global_position=stops[0]
	vale.add_child(cam)
	cam.make_current()
	vale.title_open=true
	vale.hero.visible=false
	vale.ui_layer.visible=false

func _add_btn(text: String,cb: Callable) -> Button:
	var b: Button=Button.new()
	b.text=text
	b.custom_minimum_size=Vector2(300,46)
	b.add_theme_font_size_override("font_size",20)
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(func():
		if vale.audio!=null:
			vale.audio.play_sfx("ui_confirmar",-4.0,0.02,"Interface")
		cb.call())
	box.add_child(b)
	return b

func _panel(w: float,h: float) -> PanelContainer:
	var p: PanelContainer=PanelContainer.new()
	p.custom_minimum_size=Vector2(w,0)
	var sb: StyleBoxFlat=StyleBoxFlat.new()
	sb.bg_color=Color(0.09,0.07,0.05,0.93)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(16)
	p.add_theme_stylebox_override("panel",sb)
	p.visible=false
	center.add_child(p)
	return p

func _build_cfg() -> void:
	panel_cfg=_panel(440,360)
	var vb: VBoxContainer=VBoxContainer.new()
	vb.add_theme_constant_override("separation",8)
	panel_cfg.add_child(vb)
	var h: Label=Label.new()
	h.text="Configurações de som"
	h.add_theme_font_size_override("font_size",22)
	vb.add_child(h)
	build_volume_sliders(vb,vale)
	var back: Button=Button.new()
	back.text="Voltar"
	back.custom_minimum_size=Vector2(0,40)
	back.pressed.connect(func(): panel_cfg.visible=false; box.visible=true)
	vb.add_child(back)

## Shared with the in-game menu: one slider per independent bus, persisted by the audio manager.
static func build_volume_sliders(parent: Control,vale_ref: Node) -> void:
	if vale_ref.audio==null:
		var l: Label=Label.new()
		l.text="(áudio indisponível neste modo)"
		parent.add_child(l)
		return
	for k in vale_ref.audio.LABELS:
		var row: HBoxContainer=HBoxContainer.new()
		var l: Label=Label.new()
		l.text=str(vale_ref.audio.LABELS[k])
		l.custom_minimum_size=Vector2(110,0)
		var s: HSlider=HSlider.new()
		s.min_value=0.0
		s.max_value=1.0
		s.step=0.05
		s.value=float(vale_ref.audio.vol[k])
		s.custom_minimum_size=Vector2(240,28)
		s.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var key: String=k
		s.value_changed.connect(func(v): vale_ref.audio.set_volume(key,v))
		s.drag_ended.connect(func(_c): vale_ref.audio.play_sfx("ui_click",-6.0,0.0,"Interface"))
		row.add_child(l)
		row.add_child(s)
		parent.add_child(row)

func _build_confirm() -> void:
	panel_confirm=_panel(480,190)
	var vb: VBoxContainer=VBoxContainer.new()
	vb.add_theme_constant_override("separation",10)
	panel_confirm.add_child(vb)
	var l: Label=Label.new()
	l.text="Começar um novo jogo substitui a partida salva.\nUma cópia de segurança fica guardada (ilha_viva.save.bak)."
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size=Vector2(440,0)
	vb.add_child(l)
	var ok: Button=Button.new()
	ok.text="Começar novo jogo"
	ok.custom_minimum_size=Vector2(0,42)
	ok.pressed.connect(func(): panel_confirm.visible=false; _begin(true))
	var no: Button=Button.new()
	no.text="Cancelar"
	no.custom_minimum_size=Vector2(0,42)
	no.pressed.connect(func(): panel_confirm.visible=false; box.visible=true)
	vb.add_child(ok)
	vb.add_child(no)

func _on_continue() -> void:
	_begin(false)

func _on_new() -> void:
	if has_save:
		panel_confirm.visible=true
		box.visible=false
	else:
		_begin(true)

func _begin(new_game: bool) -> void:
	if closing:
		return
	closing=true
	var tw: Tween=create_tween()
	tw.tween_property(fade,"color:a",1.0,0.5)
	await tw.finished
	if new_game:
		vale.new_game()
	if is_instance_valid(prev_cam):
		prev_cam.make_current()
		prev_cam.reset_smoothing()
	cam.queue_free()
	vale.hero.visible=true
	vale.ui_layer.visible=true
	vale.title_open=false
	box.visible=false
	logo.visible=false
	sub.visible=false
	var tw2: Tween=create_tween()
	tw2.tween_property(fade,"color:a",0.0,0.7)
	await tw2.finished
	vale.after_title()
	queue_free()

func _process(delta: float) -> void:
	t+=delta
	if fade.color.a>0.0 and not closing:
		fade.color.a=maxf(0.0,fade.color.a-delta*0.7)        # fade in from black
	logo.pivot_offset=logo.size/2.0
	logo.scale=Vector2.ONE*(1.0+0.012*sin(t*1.3))
	var a: float=clampf(t/1.4,0.0,1.0)
	box.modulate.a=a
	sub.modulate.a=a
	# slow pan between stops (smooth ease)
	stop_t+=delta
	var dur: float=9.0
	if stop_t>=dur:
		stop_t=0.0
		stop_i=(stop_i+1)%(stops.size()-1)
	var k: float=stop_t/dur
	k=k*k*(3.0-2.0*k)
	if is_instance_valid(cam):
		cam.global_position=stops[stop_i].lerp(stops[stop_i+1],k)
