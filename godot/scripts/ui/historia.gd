extends CanvasLayer
## Cena narrativa em paginas (carta do tio, apresentacao): caixa de dialogo na base da tela, "Continuar" avanca, ultima pagina fecha.
## O texto vem da FarmSim/Progresso (dados); esta tela so mostra. Marcos ja vistos nao reaparecem (progresso.historia_vista).
const Estilo = preload("res://scripts/ui/estilo.gd")
const Art = preload("res://scripts/art.gd")
const Prologo = preload("res://scripts/ui/prologo.gd")
signal fechado
var prologo: Prologo
var fonte: Font
var paginas: Array = []
var idx: int = 0
var _encerrada: bool = false
var quem: Label
var texto: Label
var botao: Button
var contador: Label
var retrato: TextureRect
var moldura: ColorRect
var larg: float = LARG
const RETRATO_X: float = 66.0
const LARG: float = 380.0
const ALT: float = 100.0

## paginas: [{quem, texto}]
func abrir(f: Font, pags: Array, pode_pular: bool = false, mundo: Node2D = null) -> void:
	fonte = f
	paginas = pags
	layer = 30
	var fundo := Estilo.fundo(self, 0.55)
	if pode_pular and mundo != null:
		var plano := Prologo.new()
		if plano.iniciar(self, mundo, fundo):
			prologo = plano
	set_process(prologo != null)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	for p in paginas:
		if _arq_retrato(String(p.quem)) != "":
			larg = LARG + RETRATO_X                                  # caixa mais larga quando alguma pagina tem retrato
	var caixa: NinePatchRect = Estilo.painel(self, Vector2((vp.x - larg) * 0.5, vp.y - ALT - 14).round(), Vector2(larg, ALT))
	moldura = ColorRect.new()
	moldura.color = Color(0.17, 0.10, 0.06)
	moldura.position = Vector2(9, 12)
	moldura.size = Vector2(54, 70)
	caixa.add_child(moldura)
	retrato = TextureRect.new()
	retrato.stretch_mode = TextureRect.STRETCH_KEEP
	retrato.position = Vector2(11, 16)
	retrato.name = "retrato"
	caixa.add_child(retrato)
	quem = Estilo.rotulo(caixa, fonte, Vector2(14, 9), "", Color(1, 0.86, 0.45))
	texto = Estilo.rotulo(caixa, fonte, Vector2(14, 24), "")
	texto.size = Vector2(larg - 28, 46)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# O contador ocupa a faixa dos botões, acima das 11 linhas da borda inferior.
	contador = Estilo.rotulo(caixa, fonte, Vector2(14, ALT - 26), "", Color(0.8, 0.74, 0.6))
	botao = Estilo.botao(caixa, fonte, Vector2(larg - 88, ALT - 28), Vector2(76, 18), "Continuar", avancar, false)
	botao.name = "continuar"
	if pode_pular:
		Estilo.botao(caixa, fonte, Vector2(larg - 158, ALT - 28), Vector2(64, 18), "Pular", encerrar, false).name = "pular_intro"
	_mostra()

func _process(dt: float) -> void:
	if prologo != null:
		prologo.atualizar(dt)

func _mostra() -> void:
	var p: Dictionary = paginas[idx]
	if prologo != null and idx == 2:
		prologo.receber_chave()
		set_process(false)
	quem.text = String(p.quem)
	texto.text = String(p.texto)
	var arq: String = _arq_retrato(String(p.quem))
	retrato.texture = Art.tex(arq) if arq != "" else null
	retrato.visible = arq != ""
	moldura.visible = arq != ""
	var dx: float = RETRATO_X if arq != "" else 0.0
	quem.position.x = 14.0 + dx
	texto.position.x = 14.0 + dx
	texto.size.x = larg - 28.0 - dx
	contador.position.x = texto.position.x
	contador.text = "%d / %d" % [idx + 1, paginas.size()]
	botao.text = "Continuar" if idx + 1 < paginas.size() else "Começar"

func avancar() -> void:
	if idx + 1 < paginas.size():
		idx += 1
		_mostra()
	else:
		encerrar()

func encerrar() -> void:
	if _encerrada:
		return
	_encerrada = true
	if prologo != null:
		prologo.concluir()
		prologo = null
		set_process(false)
	fechado.emit()
	queue_free()

## Retrato PixelLab do falante (por nome: "Teo" -> sprites/retrato_teo_b); "" se nao ha (cartas e dicas ficam sem retrato).
func _arq_retrato(nome: String) -> String:
	var id: String = nome.to_lower().strip_edges()
	var arq: String = "sprites/retrato_%s_b" % id
	return arq if ResourceLoader.exists("res://art/%s.png" % arq) else ""
