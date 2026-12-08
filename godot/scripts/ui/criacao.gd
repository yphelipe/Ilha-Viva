extends CanvasLayer
## Criacao de personagem: nome da fazendeira e da fazenda (validados pela FarmSim). Aparencia (cabelo/pele/roupa) aguarda arte PixelLab: pendencia registrada.
const Estilo = preload("res://scripts/ui/estilo.gd")
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
signal concluido(nome: String, fazenda: String)
var fonte: Font
var campo_nome: LineEdit
var campo_fazenda: LineEdit
var aviso: Label
const LARG: float = 250.0
const ALT: float = 130.0

func abrir(f: Font, nome: String, fazenda: String) -> void:
	fonte = f
	layer = 50
	Estilo.fundo(self, 0.8)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var np: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	Estilo.rotulo(np, fonte, Vector2(14, 10), "Nova fazenda", Color(1, 0.86, 0.45))
	Estilo.rotulo(np, fonte, Vector2(14, 28), "Seu nome")
	campo_nome = _campo(np, Vector2(100, 25), nome)
	Estilo.rotulo(np, fonte, Vector2(14, 50), "Nome da fazenda")
	campo_fazenda = _campo(np, Vector2(100, 47), fazenda)
	aviso = Estilo.rotulo(np, fonte, Vector2(14, 72), "Até %d letras, números, espaço, ' ou -." % FarmSim.NOME_MAX, Color(0.8, 0.74, 0.6))
	Estilo.botao(np, fonte, Vector2(LARG - 84, ALT - 28), Vector2(72, 18), "Começar", confirmar, false).name = "comecar"

func _campo(pai: Control, pos: Vector2, texto: String) -> LineEdit:
	var l: LineEdit = LineEdit.new()
	l.position = pos
	l.size = Vector2(136, 16)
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
