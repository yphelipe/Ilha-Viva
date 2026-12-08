extends CanvasLayer
## Catalogo da estrada (placa): compra paga na hora, entrega na manha seguinte. Botoes aceitam mouse e toque nativo (emulacao de mouse por toque esta desligada).
const Defs = preload("res://scripts/sim/defs.gd")
const Art = preload("res://scripts/art.gd")
signal fechado
var sim: Object
var fonte: Font
var status: Label
var ouro: Label
var botoes: Array = []

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var fundo: ColorRect = ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.45)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var larg: float = 232.0
	var alt: float = 54.0 + 22.0 * Defs.CATALOGO.size() + 22.0
	var np: NinePatchRect = NinePatchRect.new()
	np.texture = Art.tex("ui/painel")
	for lado in ["left", "right", "top", "bottom"]:
		np.set("patch_margin_" + lado, 11)
	np.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	np.size = Vector2(larg, alt)
	np.position = ((vp - np.size) * 0.5).round()
	add_child(np)
	_rotulo(np, Vector2(14, 10), "Catálogo da estrada")
	ouro = _rotulo(np, Vector2(larg - 80, 10), "")
	var y: float = 26.0
	for e in Defs.CATALOGO:
		var id: String = String(e.id)
		var b: Button = _botao(np, Vector2(12, y), Vector2(larg - 24, 20), "%s - %d" % [e.rotulo, e.preco])
		b.pressed.connect(func() -> void: _comprar(id))
		b.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventScreenTouch and ev.pressed and not ev.canceled:
				b.accept_event()
				_comprar(id))
		botoes.append(b)
		y += 22.0
	status = _rotulo(np, Vector2(14, y + 2), "Entrega na manhã seguinte.")
	var fechar: Button = _botao(np, Vector2(larg - 76, alt - 24), Vector2(64, 18), "Fechar")
	fechar.pressed.connect(fechar_menu)
	fechar.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventScreenTouch and ev.pressed and not ev.canceled:
			fechar.accept_event()
			fechar_menu())
	_atualiza()

func _rotulo(pai: Control, p: Vector2, t: String) -> Label:
	var l: Label = Label.new()
	l.position = p
	l.text = t
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", Color(0.98, 0.93, 0.78))
	l.add_theme_color_override("font_outline_color", Color(0.18, 0.1, 0.06))
	l.add_theme_constant_override("outline_size", 2)
	pai.add_child(l)
	return l

func _botao(pai: Control, p: Vector2, sz: Vector2, t: String) -> Button:
	var b: Button = Button.new()
	b.position = p
	b.size = sz
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", fonte)
	b.add_theme_font_size_override("font_size", 8)
	b.add_theme_color_override("font_color", Color(0.98, 0.93, 0.78))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 0.9))
	b.add_theme_color_override("font_disabled_color", Color(0.98, 0.93, 0.78, 0.45))
	var cores := {"normal": Color(0.45, 0.30, 0.18), "hover": Color(0.56, 0.38, 0.22), "pressed": Color(0.66, 0.46, 0.26), "disabled": Color(0.27, 0.19, 0.13), "focus": Color(0.56, 0.38, 0.22)}
	for estado in cores.keys():
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = cores[estado]
		sb.border_color = Color(0.17, 0.10, 0.06)
		sb.set_border_width_all(1)
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		b.add_theme_stylebox_override(estado, sb)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pai.add_child(b)
	return b

func _comprar(id: String) -> void:
	var r: Dictionary = sim.comprar(id)
	status.text = "Comprado! Chega amanhã." if r.ok else {"sem_moedas": "Moedas insuficientes.", "galinheiro_cheio": "O galinheiro está cheio.", "ampliacao_maxima": "Galinheiro já está no tamanho máximo."}.get(String(r.motivo), "Não foi possível.")
	_atualiza()

func _atualiza() -> void:
	ouro.text = "%d moedas" % sim.gold
	for i in range(botoes.size()):
		botoes[i].disabled = sim.gold < int(Defs.CATALOGO[i].preco)

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
