extends RefCounted
## Helpers de UI compartilhados pelas telas (menu, dialogo, cozinha, catalogo): painel 9 fatias PixelLab, rotulos e botoes planos com toque nativo.
const Art = preload("res://scripts/art.gd")
static var som_clique: Callable = Callable()

static func painel(pai: Node, pos: Vector2, tam: Vector2) -> NinePatchRect:
	var np: NinePatchRect = NinePatchRect.new()
	np.texture = Art.tex("ui/painel")
	for lado in ["left", "right", "top", "bottom"]:
		np.set("patch_margin_" + lado, 11)
	np.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	np.position = pos
	np.size = tam
	pai.add_child(np)
	return np

static func fundo(pai: Node, alfa: float = 0.45) -> ColorRect:
	var f: ColorRect = ColorRect.new()
	f.color = Color(0, 0, 0, alfa)
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	pai.add_child(f)
	return f

static func rotulo(pai: Node, fonte: Font, pos: Vector2, t: String, cor: Color = Color(0.98, 0.93, 0.78)) -> Label:
	var l: Label = Label.new()
	l.position = pos
	l.text = t
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.18, 0.1, 0.06))
	l.add_theme_constant_override("outline_size", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	return l

static func botao(pai: Node, fonte: Font, pos: Vector2, tam: Vector2, t: String, ao_pressionar: Callable, esquerda: bool = true) -> Button:
	var b: Button = Button.new()
	b.position = pos
	b.size = tam
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT if esquerda else HORIZONTAL_ALIGNMENT_CENTER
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
	var acionar: Callable = func() -> void:
		if som_clique.is_valid():
			som_clique.call()
		ao_pressionar.call()
	b.pressed.connect(acionar)
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventScreenTouch and ev.pressed and not ev.canceled and not b.disabled:
			b.accept_event()
			acionar.call())
	pai.add_child(b)
	return b
