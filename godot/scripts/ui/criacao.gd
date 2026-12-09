extends CanvasLayer
## Criacao de personagem: nome da fazendeira e da fazenda (validados pela FarmSim) e cor da roupa (recolor seletivo PROVISORIO, world/aparencia.gd).
## Cabelo/rosto/corpo aguardam arte PixelLab: pendencia registrada (PLANO_LOTE_B_PIXELLAB.md).
const Estilo = preload("res://scripts/ui/estilo.gd")
const Aparencia = preload("res://scripts/world/aparencia.gd")
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
signal concluido(nome: String, fazenda: String)
var fonte: Font
var campo_nome: LineEdit
var campo_fazenda: LineEdit
var aviso: Label
var roupa: int = 0
var previa: TextureRect
var _amostras: Array = []
const LARG: float = 250.0
const ALT: float = 244.0
## MM17: modo, dificuldade e introducao da nova carreira (perfis_carreira.gd). Criativo nao aparece: so entra quando for funcional.
var modo: String = "historia"
var dificuldade: String = "classico"
var pular_intro: bool = false
var _bt_modo: Dictionary = {}
var _bt_dif: Dictionary = {}
var _bt_intro: Button
var _desc: Label

func abrir(f: Font, nome: String, fazenda: String, tex_previa: Texture2D = null, roupa_ini: int = 0) -> void:
	fonte = f
	roupa = roupa_ini if Aparencia.valida(roupa_ini) else 0
	layer = 50
	Estilo.fundo(self, 0.8)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var np: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	Estilo.rotulo(np, fonte, Vector2(14, 10), "Nova fazenda", Color(1, 0.86, 0.45))
	Estilo.rotulo(np, fonte, Vector2(14, 28), "Seu nome")
	campo_nome = _campo(np, Vector2(100, 24), nome)
	Estilo.rotulo(np, fonte, Vector2(14, 60), "Nome da fazenda")
	campo_fazenda = _campo(np, Vector2(100, 56), fazenda)
	aviso = Estilo.rotulo(np, fonte, Vector2(14, 88), "Até %d letras, números, espaço, ' ou -." % FarmSim.NOME_MAX, Color(0.8, 0.74, 0.6))
	Estilo.rotulo(np, fonte, Vector2(14, 104), "Cor da roupa")
	for i in range(Aparencia.total()):
		var b: Button = Estilo.botao(np, fonte, Vector2(14 + i * 22, 117), Vector2(18, 18), "", func() -> void: escolher_roupa(i), false)
		b.name = "roupa_%d" % i
		for estado in ["normal", "hover", "pressed", "focus"]:
			var sb: StyleBoxFlat = b.get_theme_stylebox(estado).duplicate()
			sb.bg_color = Aparencia.PALETAS[i].cor
			b.add_theme_stylebox_override(estado, sb)
		_amostras.append(b)
	previa = TextureRect.new()
	previa.texture = tex_previa
	previa.position = Vector2(LARG - 62, 96)
	previa.stretch_mode = TextureRect.STRETCH_KEEP
	previa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	previa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	np.add_child(previa)
	Estilo.rotulo(np, fonte, Vector2(14, 140), "Cabelo e rosto: em breve (aguardam arte).", Color(0.8, 0.74, 0.6))
	Estilo.rotulo(np, fonte, Vector2(14, 156), "Modo")
	var x: float = 56.0
	for id in ["historia", "vida_livre"]:
		var b: Button = Estilo.botao(np, fonte, Vector2(x, 153), Vector2(86, 16), String(Perfis.MODOS[id].nome), func() -> void: escolher_modo(id), false)
		b.name = "modo_" + id
		_bt_modo[id] = b
		x += 90.0
	Estilo.rotulo(np, fonte, Vector2(14, 176), "Ritmo")
	x = 56.0
	for id in ["tranquilo", "classico", "desafio"]:
		var b: Button = Estilo.botao(np, fonte, Vector2(x, 173), Vector2(58, 16), String(Perfis.DIFICULDADES[id].nome), func() -> void: escolher_dificuldade(id), false)
		b.name = "dif_" + id
		_bt_dif[id] = b
		x += 62.0
	_desc = Estilo.rotulo(np, fonte, Vector2(14, 194), "", Color(0.8, 0.74, 0.6))
	_bt_intro = Estilo.botao(np, fonte, Vector2(14, 210), Vector2(110, 16), "", alternar_intro, false)
	_bt_intro.name = "intro"
	_atualizar_perfil()
	escolher_roupa(roupa)
	Estilo.botao(np, fonte, Vector2(LARG - 84, ALT - 28), Vector2(72, 18), "Começar", confirmar, false).name = "comecar"

func escolher_modo(id: String) -> void:
	if Perfis.MODOS.has(id):
		modo = id
		pular_intro = id == "vida_livre"          # Vida livre comeca sem texto obrigatorio; o jogador pode reativar a introducao
		_atualizar_perfil()

func escolher_dificuldade(id: String) -> void:
	if Perfis.DIFICULDADES.has(id):
		dificuldade = id
		_atualizar_perfil()

func alternar_intro() -> void:
	pular_intro = not pular_intro
	_atualizar_perfil()

func perfil() -> Dictionary:
	return Perfis.criar(modo, dificuldade, pular_intro)

func _atualizar_perfil() -> void:
	for id in _bt_modo:
		_bt_modo[id].text = ("• " if id == modo else "") + String(Perfis.MODOS[id].nome)
	for id in _bt_dif:
		_bt_dif[id].text = ("• " if id == dificuldade else "") + String(Perfis.DIFICULDADES[id].nome)
	var d: Dictionary = Perfis.DIFICULDADES[dificuldade]
	_desc.text = "%d moedas, %d sementes, sem galinhas. Dia: %s." % [int(d.ouro), int(d.sementes), "mais longo" if float(d.min_por_segundo) < 5.0 else "normal"]
	_bt_intro.text = "Introdução: " + ("pular" if pular_intro else "ver")

func escolher_roupa(i: int) -> void:
	if not Aparencia.valida(i):
		return
	roupa = i
	if previa != null:
		previa.material = Aparencia.material(i)
	for k in range(_amostras.size()):
		var sel: bool = k == i
		_amostras[k].text = "•" if sel else ""

func _campo(pai: Control, pos: Vector2, texto: String) -> LineEdit:
	var l: LineEdit = LineEdit.new()
	l.position = pos
	l.size = Vector2(136, 16)
	l.custom_minimum_size = Vector2(136, 16)
	l.text = texto
	l.max_length = FarmSim.NOME_MAX
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", Color(0.98, 0.93, 0.78))
	l.add_theme_color_override("caret_color", Color(1, 0.9, 0.4))
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.20, 0.12, 0.07)
	sb.border_color = Color(0.5, 0.36, 0.2)
	sb.set_border_width_all(1)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	for e in ["normal", "focus", "read_only"]:
		l.add_theme_stylebox_override(e, sb)
	pai.add_child(l)
	return l

func confirmar() -> void:
	var n: String = FarmSim.nome_valido(campo_nome.text)
	var f: String = FarmSim.nome_valido(campo_fazenda.text)
	if n == "":
		aviso.text = "Seu nome não é válido."
		return
	if f == "":
		aviso.text = "O nome da fazenda não é válido."
		return
	concluido.emit(n, f)
	queue_free()
