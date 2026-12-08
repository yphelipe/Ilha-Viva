extends CanvasLayer
## Cena narrativa em paginas (carta do tio, apresentacao): caixa de dialogo na base da tela, "Continuar" avanca, ultima pagina fecha.
## O texto vem da FarmSim/Progresso (dados); esta tela so mostra. Marcos ja vistos nao reaparecem (progresso.historia_vista).
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
var fonte: Font
var paginas: Array = []
var idx: int = 0
var quem: Label
var texto: Label
var botao: Button
var contador: Label
const LARG: float = 380.0
const ALT: float = 100.0

## paginas: [{quem, texto}]
func abrir(f: Font, pags: Array) -> void:
	fonte = f
	paginas = pags
	layer = 30
	Estilo.fundo(self, 0.55)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var caixa: NinePatchRect = Estilo.painel(self, Vector2((vp.x - LARG) * 0.5, vp.y - ALT - 14).round(), Vector2(LARG, ALT))
	quem = Estilo.rotulo(caixa, fonte, Vector2(14, 9), "", Color(1, 0.86, 0.45))
	texto = Estilo.rotulo(caixa, fonte, Vector2(14, 24), "")
	texto.size = Vector2(LARG - 28, 46)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contador = Estilo.rotulo(caixa, fonte, Vector2(14, ALT - 20), "", Color(0.8, 0.74, 0.6))
	botao = Estilo.botao(caixa, fonte, Vector2(LARG - 88, ALT - 28), Vector2(76, 18), "Continuar", avancar, false)
	botao.name = "continuar"
	_mostra()

func _mostra() -> void:
	var p: Dictionary = paginas[idx]
	quem.text = String(p.quem)
	texto.text = String(p.texto)
	contador.text = "%d / %d" % [idx + 1, paginas.size()]
	botao.text = "Continuar" if idx + 1 < paginas.size() else "Começar"

func avancar() -> void:
	if idx + 1 < paginas.size():
		idx += 1
		_mostra()
	else:
		fechado.emit()
		queue_free()
