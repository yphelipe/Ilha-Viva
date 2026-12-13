extends RefCounted
## Helpers de UI compartilhados pelas telas (menu, dialogo, cozinha, catalogo): painel 9 fatias PixelLab, rotulos e botoes planos com toque nativo.
const Art = preload("res://scripts/art.gd")
static var som_clique: Callable = Callable()

# Régua de UI (pixels lógicos, sem redimensionar os PNGs).
const SLOT_ITEM: int = 32
const PASSO_SLOT: int = SLOT_ITEM + 2
const SLOT_COMPACTO: int = 21
const MARGEM_ICONE: int = 2

static func cabe_icone(ic: Texture2D, tam: Vector2) -> bool:
	return ic != null and ic.get_width() <= tam.x - MARGEM_ICONE * 2 and ic.get_height() <= tam.y - MARGEM_ICONE * 2

static func pos_icone(ic: Texture2D, r: Rect2) -> Vector2:
	return r.position + ((r.size - ic.get_size()) * 0.5).floor()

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

static func botao(pai: Node, fonte: Font, pos: Vector2, tam: Vector2, t: String, ao_pressionar: Callable, esquerda: bool = true, trocar_pagina: bool = false) -> Button:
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
			# Trocar a página dentro de gui_input retira o próprio botão da
			# árvore durante o despacho no Godot 4.6. Adiar só a navegação.
			if trocar_pagina:
				b.disabled = true
				var navegar := func() -> void:
					if is_instance_valid(b) and b.is_inside_tree() and not b.is_queued_for_deletion():
						b.disabled = false
						if b.is_visible_in_tree() and ao_pressionar.is_valid():
							acionar.call()
				navegar.call_deferred()
			else:
				acionar.call())
	pai.add_child(b)
	return b

## Slot de inventario (Stardew melhorado): caixa 9 fatias do painel PixelLab + etiqueta de categoria + icone/sigla + quantidade; selecionado = moldura dourada.
## `p`: sel, vazio, desab, hover, icone (Texture2D), sigla, cor (tile da categoria), qtd (<0 oculta), tecla ("1".."4"), rotulo_baixo.
static func desenha_slot(ci: CanvasItem, fonte: Font, r: Rect2, p: Dictionary) -> void:
	var tx: Texture2D = Art.tex("ui/painel")
	var sel: bool = bool(p.get("sel", false))
	var tom: Color = Color(1.0, 0.95, 0.7) if sel else (Color(0.62, 0.55, 0.5) if bool(p.get("vazio", false)) else Color(0.78, 0.7, 0.62))
	if bool(p.get("hover", false)) and not sel:
		tom = tom.lightened(0.18)
	if bool(p.get("desab", false)):
		tom = tom.darkened(0.3)
	if tx != null:
		var sb: StyleBoxTexture = StyleBoxTexture.new()
		sb.texture = tx
		for lado in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
			sb.set_texture_margin(lado, 8.0)
		sb.modulate_color = tom
		ci.draw_style_box(sb, r)
	var cor: Color = p.get("cor", Color(0, 0, 0, 0))
	if cor.a > 0.0:
		ci.draw_rect(Rect2(r.position + Vector2(4, 4), r.size - Vector2(8, 8)), cor)
	var ic: Texture2D = p.get("icone", null)
	if cabe_icone(ic, r.size):
		ci.draw_texture(ic, pos_icone(ic, r))
	var sg: String = String(p.get("sigla", ""))
	if sg != "" and fonte != null:
		var y: float = r.position.y + r.size.y * 0.5 + 3.0
		ci.draw_string_outline(fonte, Vector2(r.position.x, y), sg, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 8, 2, Color(0.18, 0.1, 0.06))
		ci.draw_string(fonte, Vector2(r.position.x, y), sg, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 8, Color(0.99, 0.95, 0.8))
	var q: int = int(p.get("qtd", -1))
	if q > 1 and fonte != null:
		var t: String = str(q)
		var pos: Vector2 = Vector2(r.position.x, r.position.y + r.size.y - 3.0)
		ci.draw_string_outline(fonte, pos, t, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 3.0, 8, 2, Color(0.18, 0.1, 0.06))
		ci.draw_string(fonte, pos, t, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 3.0, 8, Color(1, 1, 1))
	var nv: int = int(p.get("nivel", 0))                       # H1: ferramenta melhorada mostra "+N" (a arte do icone e a mesma em todos os niveis)
	if nv > 0 and fonte != null:
		var tn: String = "+%d" % nv
		var pn: Vector2 = Vector2(r.position.x, r.position.y + 9.0)
		ci.draw_string_outline(fonte, pn, tn, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 3.0, 8, 2, Color(0.18, 0.1, 0.06))
		ci.draw_string(fonte, pn, tn, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 3.0, 8, Color(0.55, 0.95, 0.5))
	var tecla: String = String(p.get("tecla", ""))
	if tecla != "" and fonte != null:
		var pt: Vector2 = Vector2(r.position.x + 3.0, r.position.y + 9.0)
		ci.draw_string_outline(fonte, pt, tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, Color(0.18, 0.1, 0.06))
		ci.draw_string(fonte, pt, tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.86, 0.45))
	if sel:
		ci.draw_rect(Rect2(r.position + Vector2(1, 1), r.size - Vector2(2, 2)), Color(1.0, 0.82, 0.25), false, 2.0)

## Slot clicavel (Button: `disabled`, `pressed` e toque funcionam como nos demais botoes da UI).
static func slot(pai: Node, fonte: Font, pos: Vector2, tam: Vector2, nome: String, ao_pressionar: Callable) -> Button:
	var b: Button = preload("res://scripts/ui/slot.gd").new()
	b.position = pos
	b.size = tam
	b.name = nome
	b.fonte = fonte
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

## Entrada suave sem alterar a geometria interativa. O painel pode mudar de altura
## enquanto o fade roda (presentes/concurso); um tween de position:y brigava com a ancora.
static func entrada(no: Control) -> void:
	if not no.is_inside_tree():
		return
	no.modulate.a = 0.0
	var tw: Tween = no.create_tween()
	tw.tween_property(no, "modulate:a", 1.0, 0.12)
