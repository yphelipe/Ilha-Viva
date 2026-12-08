extends CanvasLayer
## Catalogo da estrada (placa): compra paga na hora, entrega na manha seguinte. Lista dinamica (`sim.catalogo()`): itens fixos + proximo degrau das melhorias.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
var sim: Object
var fonte: Font
var status: Label
var ouro: Label
var botoes: Array = []
var painel: NinePatchRect
var entradas: Array = []
const LARG: float = 300.0

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.45)
	_monta("Entrega na manhã seguinte.")

## (Re)constroi o painel: depois de uma compra a melhoria some da lista ate chegar.
func _monta(msg: String) -> void:
	if painel != null:
		remove_child(painel)
		painel.queue_free()
	botoes.clear()
	entradas = sim.catalogo()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var alt: float = 48.0 + 21.0 * entradas.size() + 26.0
	painel = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	Estilo.rotulo(painel, fonte, Vector2(14, 10), "Catálogo da estrada")
	ouro = Estilo.rotulo(painel, fonte, Vector2(LARG - 84, 10), "", Color(1, 0.86, 0.45))
	var y: float = 26.0
	for e in entradas:
		var id: String = String(e.id)
		var b: Button = Estilo.botao(painel, fonte, Vector2(12, y), Vector2(LARG - 24, 19), "%s - %d" % [e.rotulo, e.preco], func() -> void: _comprar(id))
		b.name = "item_" + id
		botoes.append(b)
		y += 21.0
	status = Estilo.rotulo(painel, fonte, Vector2(14, y + 4), msg)
	status.size = Vector2(LARG - 100, 20)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Estilo.botao(painel, fonte, Vector2(LARG - 56, alt - 24), Vector2(44, 16), "Fechar", fechar_menu, false).name = "fechar"
	_atualiza()

func _comprar(id: String) -> void:
	var r: Dictionary = sim.comprar(id)
	if r.ok:
		_monta("Comprado! Chega amanhã.")
		return
	status.text = {"sem_moedas": "Moedas insuficientes.", "galinheiro_cheio": "O galinheiro está cheio.", "ampliacao_maxima": "Galinheiro já está no tamanho máximo.", "nivel_insuficiente": "Falta nível de perícia para esta melhoria."}.get(String(r.motivo), "Não foi possível.")
	_atualiza()

func _atualiza() -> void:
	ouro.text = "%d moedas" % sim.gold
	for i in range(botoes.size()):
		var e: Dictionary = entradas[i]
		var trava: bool = e.has("melhoria") and String(e.pericia) != "" and sim.nivel(String(e.pericia)) < int(e.nivel)
		botoes[i].disabled = sim.gold < int(e.preco) or trava
		if trava:
			botoes[i].text = "%s - %d (exige %s %d)" % [e.rotulo, e.preco, String(e.pericia), int(e.nivel)]

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
