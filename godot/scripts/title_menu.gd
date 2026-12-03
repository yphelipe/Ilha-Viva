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
	for spec in [[0.34,0.22],[0.0,0.0],[0.30,0.28]]:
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
	var placa=preload("res://scripts/ui_placa.gd").new()
	placa.subtitle="Vale do Amieiro  •  YNOVIQ Studios"
	var pc: CenterContainer=CenterContainer.new()
	pc.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pc.add_child(placa)
	main.add_child(pc)
	logo=Label.new()          # kept (invisible) so the existing fade/animation code that references the logo keeps working
	logo.visible=false
	main.add_child(logo)
	sub=Label.new()
	sub.visible=false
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
	box.add_theme_constant_override("separation",6)
	bc.add_child(box)
	if has_save:
		_add_btn("Continuar",_on_continue)
		var info: String=_save_summary()
		if info!="":
			var sl: Label=Label.new()
			sl.text=info
			sl.add_theme_font_size_override("font_size",13)
			sl.add_theme_color_override("font_color",Color("#d9b665"))
			sl.add_theme_color_override("font_outline_color",Color(0,0,0))
			sl.add_theme_constant_override("outline_size",5)
			sl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(sl)
	_add_btn("Novo jogo",_on_new)
	_add_btn("Configurações",func(): panel_cfg.visible=true; box.visible=false)
	var credit: Label=Label.new()
	credit.text="Versão de teste • arte, música e simulação originais"
	credit.add_theme_font_size_override("font_size",11)
	credit.add_theme_color_override("font_color",Color(0.85,0.83,0.75,0.8))
	credit.add_theme_color_override("font_outline_color",Color(0,0,0))
	credit.add_theme_constant_override("outline_size",4)
	credit.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	main.add_child(credit)
	_stagger_in()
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
	b.custom_minimum_size=Vector2(300,40)
	b.add_theme_font_size_override("font_size",18)
	preload("res://scripts/ui_kit.gd").style_button(b,"primary")
	b.pressed.connect(func():
		if vale.audio!=null:
			vale.audio.play_sfx("ui_confirmar",-4.0,0.02,"Interface")
		cb.call())
	box.add_child(b)
	return b

func _panel(w: float,h: float) -> PanelContainer:
	var p: PanelContainer=PanelContainer.new()
	p.custom_minimum_size=Vector2(w,0)
	var Kit=preload("res://scripts/ui_kit.gd")
	var sb: StyleBoxFlat=Kit.box(Color(Kit.WOOD.r,Kit.WOOD.g,Kit.WOOD.b,0.96),Kit.GOLD,8,2,true)
	sb.set_content_margin_all(16)
	p.add_theme_stylebox_override("panel",sb)
	p.visible=false
	center.add_child(p)
	return p

## One-line summary of the existing save (date, money) so "Continuar" says what it continues.
func _save_summary() -> String:
	var path: String=str(vale.get("SAVE_PATH")) if vale.get("SAVE_PATH")!=null else ""
	if path=="" or not FileAccess.file_exists(path):
		return ""
	var dec=preload("res://scripts/sim/save_store.gd").decode(FileAccess.get_file_as_string(path))
	if not dec.has("state"):
		return ""
	var st: Dictionary=dec.state
	var day: int=int(st.farm.world.day)
	var d: Dictionary=preload("res://scripts/sim/catalogo.gd").date_of(day)
	var money: String=""
	if st.farm.has("campaign"):
		money=" • %d moedas" % int(st.farm.campaign.money)
	return "Dia %d, %02d/%02d do ano %d%s" % [day-99,int(d.dia),int(d.mes),int(d.ano),money]

## Buttons slide/fade in one after another (140 ms apart, 200 ms each); skipped with "reduzir movimento". Never blocks input.
func _stagger_in() -> void:
	if preload("res://scripts/ui_kit.gd").ambiente_reduce():
		return
	var i: int=0
	for ch in box.get_children():
		if ch is Button:
			ch.modulate.a=0.0
			var tw=ch.create_tween()
			tw.tween_interval(0.35+0.14*float(i))
			tw.tween_property(ch,"modulate:a",1.0,0.2)
			i+=1

func _build_cfg() -> void:
	panel_cfg=_panel(440,470)
	var vb: VBoxContainer=VBoxContainer.new()
	vb.add_theme_constant_override("separation",8)
	panel_cfg.add_child(vb)
	var h: Label=Label.new()
	h.text="Configurações"
	h.add_theme_font_size_override("font_size",22)
	h.add_theme_color_override("font_color",Color("#d9b665"))
	vb.add_child(h)
	build_volume_sliders(vb,vale)
	build_camera_option(vb,vale)
	build_motion_option(vb,vale)
	build_control_options(vb,vale)
	var back: Button=Button.new()
	back.text="Voltar"
	preload("res://scripts/ui_kit.gd").style_button(back,"primary")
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

## Camera zoom presets (M11). 4/3, 5/3 and 2 give exact 4x, 5x and 6x pixels on a 1080p-class phone (viewport 640x360 = 3x base); persisted in user://config.cfg.
const ZOOMS=[["Padrão (1,35x)",1.35],["Longe (4/3 = 4x exato)",1.3333],["Perto (5/3 = 5x exato)",1.6667],["Muito perto (2x = 6x exato)",2.0]]
## Zoom efetivo em razao INTEIRA de pixels de tela por pixel de arte (M18 sprint final): o viewport 640x360 escala por min(janela/640, janela/360);
## 1,35 x 3,0 = 4,05 no S23 (e 2,03 na captura 1170x540) repete colunas de pixel em larguras desiguais = serrilhado. Aqui o zoom vira inteiro/escala.
static func snap_zoom(z: float,win: Vector2=Vector2.ZERO) -> float:
	var w: Vector2=win if win!=Vector2.ZERO else Vector2(DisplayServer.window_get_size())
	var sc: float=minf(w.x/640.0,w.y/360.0)
	if sc<=0.5:
		return z
	return maxf(1.0,roundf(z*sc))/sc

static func load_zoom() -> float:
	var cf=ConfigFile.new()
	if cf.load("user://config.cfg")==OK:
		return float(cf.get_value("camera","zoom",1.35))
	return 1.35

static func build_camera_option(parent: Control,vale_ref: Node) -> void:
	var row: HBoxContainer=HBoxContainer.new()
	var l: Label=Label.new()
	l.text="Aproximação"
	l.custom_minimum_size=Vector2(110,0)
	var ob: OptionButton=OptionButton.new()
	ob.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var cur: float=load_zoom()
	var sel: int=0
	for i in range(ZOOMS.size()):
		ob.add_item(str(ZOOMS[i][0]),i)
		if absf(float(ZOOMS[i][1])-cur)<0.01:
			sel=i
	ob.select(sel)
	preload("res://scripts/ui_kit.gd").style_button(ob,"primary")
	ob.item_selected.connect(func(i: int):
		var z: float=float(ZOOMS[i][1])
		var cf=ConfigFile.new()
		cf.load("user://config.cfg")
		cf.set_value("camera","zoom",z)
		cf.save("user://config.cfg")
		var cam=vale_ref.hero.get_node_or_null("Camera2D") if vale_ref.hero!=null else null
		if cam==null and vale_ref.hero!=null:
			for ch in vale_ref.hero.get_children():
				if ch is Camera2D:
					cam=ch
		if cam!=null:
			cam.zoom=Vector2.ONE*snap_zoom(z))
	row.add_child(l)
	row.add_child(ob)
	parent.add_child(row)

## M14: controles de toque e acessibilidade (escala, canhoto, texto, alto contraste); vale na hora e é persistido.
static func build_control_options(parent: Control,vale_ref: Node) -> void:
	var Prefs=preload("res://scripts/prefs.gd")
	var rows: Array=[["Botões de toque","escala",Prefs.SCALES],["Tamanho do texto","texto",Prefs.TEXTS]]
	for r in rows:
		var row: HBoxContainer=HBoxContainer.new()
		var l: Label=Label.new()
		l.text=str(r[0])
		l.custom_minimum_size=Vector2(110,0)
		var ob: OptionButton=OptionButton.new()
		ob.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var sel: int=0
		var key: String=str(r[1])
		for i in range(r[2].size()):
			ob.add_item(str(r[2][i][0]),i)
			if absf(float(r[2][i][1])-float(Prefs.get_pref(key)))<0.01:
				sel=i
		ob.select(sel)
		preload("res://scripts/ui_kit.gd").style_button(ob,"primary")
		var opts: Array=r[2]
		ob.item_selected.connect(func(i: int):
			Prefs.set_pref(key,float(opts[i][1]))
			vale_ref.apply_text_scale()
			if vale_ref.touch!=null:
				vale_ref.touch.queue_redraw())
		row.add_child(l)
		row.add_child(ob)
		parent.add_child(row)
	for t in [["Modo canhoto (controles espelhados)","canhoto"],["Alto contraste nos controles","contraste"]]:
		var cb: CheckBox=CheckBox.new()
		cb.text=str(t[0])
		cb.button_pressed=bool(Prefs.get_pref(str(t[1])))
		cb.add_theme_font_size_override("font_size",16)
		var k2: String=str(t[1])
		cb.toggled.connect(func(on: bool):
			Prefs.set_pref(k2,on)
			if vale_ref.touch!=null:
				vale_ref.touch.queue_redraw())
		parent.add_child(cb)

## "Reduzir movimento" (M12): turns the atmospheric layer off (smoke, insects, fireflies, leaves) without touching the simulation.
static func build_motion_option(parent: Control,vale_ref: Node) -> void:
	var cb: CheckBox=CheckBox.new()
	cb.text="Reduzir movimento e efeitos"
	var cf=ConfigFile.new()
	cf.load("user://config.cfg")
	cb.button_pressed=bool(cf.get_value("motion","reduce",false))
	cb.add_theme_font_size_override("font_size",16)
	cb.toggled.connect(func(on: bool):
		var c2=ConfigFile.new()
		c2.load("user://config.cfg")
		c2.set_value("motion","reduce",on)
		c2.save("user://config.cfg"))
	parent.add_child(cb)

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
