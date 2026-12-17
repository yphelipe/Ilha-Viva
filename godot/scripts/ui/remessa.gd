extends CanvasLayer
## Caixa de remessa: edição de um rascunho reversível, pagamento só na virada.
## Usa apenas o painel PixelLab já existente e controles funcionais de Godot.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
const LARG: float = 320.0
const ALT: float = 222.0
const POR_PAG: int = 5
var sim: Object
var fonte: Font
var plano: Dictionary = {}
var ids: Array = []
var corpo: Control
var total_lbl: Label
var pag_lbl: Label
var erro_lbl: Label
var anterior: Button
var seguinte: Button
var pagina: int = 0
var encerrando: bool = false

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	plano = sim.remessa.duplicate()
	ids = sim.remessa_disponiveis().keys()
	Estilo.fundo(self, 0.5)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var p: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	Estilo.rotulo(p, fonte, Vector2(12, 8), "Caixa de remessa")
	Estilo.rotulo(p, fonte, Vector2(12, 19), "Escolha o que vender. Receba amanhã.")
	corpo = Control.new()
	corpo.position = Vector2(12, 34)
	corpo.size = Vector2(LARG - 24, 125)
	p.add_child(corpo)
	total_lbl = Estilo.rotulo(p, fonte, Vector2(12, 162), "")
	pag_lbl = Estilo.rotulo(p, fonte, Vector2(144, 177), "")
	erro_lbl = Estilo.rotulo(p, fonte, Vector2(12, 185), "", Color(1.0, 0.72, 0.48))
	anterior = Estilo.botao(p, fonte, Vector2(12, 175), Vector2(60, 12), "Anterior", func() -> void: _pagina(-1), false)
	seguinte = Estilo.botao(p, fonte, Vector2(248, 175), Vector2(60, 12), "Próxima", func() -> void: _pagina(1), false)
	anterior.name = "anterior"
	seguinte.name = "seguinte"
	Estilo.botao(p, fonte, Vector2(12, 199), Vector2(140, 16), "Cancelar", fechar_menu, false).name = "cancelar"
	Estilo.botao(p, fonte, Vector2(164, 199), Vector2(144, 16), "Confirmar remessa", confirmar, false).name = "confirmar"
	_refazer()

func _pagina(delta: int) -> void:
	pagina = clampi(pagina + delta, 0, maxi(0, ceili(float(ids.size()) / POR_PAG) - 1))
	_refazer()

func _refazer() -> void:
	for c in corpo.get_children():
		corpo.remove_child(c)
		c.queue_free()
	var disp: Dictionary = sim.remessa_disponiveis()
	var fim: int = mini(ids.size(), (pagina + 1) * POR_PAG)
	var y: float = 0.0
	for i in range(pagina * POR_PAG, fim):
		var id: String = String(ids[i])
		var maximo: int = int(disp.get(id, 0))
		var q: int = int(plano.get(id, 0))
		Estilo.rotulo(corpo, fonte, Vector2(0, y), _quantidade(id, q, maximo)).name = "quantia_" + id
		var preco: int = sim.preco_venda(id)
		var feira := "  (feira)" if preco > sim.preco_base_venda(id) else ""
		var livre: int = sim.demanda_cheia(id)
		var detalhe := "%d moedas por unidade%s" % [preco, feira]
		if livre >= 0:
			detalhe = "%d/un.%s · %s" % [preco, feira, "preço cheio até %d" % livre if livre > 0 else "mercado saturado"]
		Estilo.rotulo(corpo, fonte, Vector2(0, y + 11), detalhe)
		var menos: Button = Estilo.botao(corpo, fonte, Vector2(192, y + 1), Vector2(24, 20), "-", func() -> void: _ajustar(id, -1), false)
		menos.name = "menos_" + id
		menos.disabled = q <= 0
		var mais: Button = Estilo.botao(corpo, fonte, Vector2(220, y + 1), Vector2(24, 20), "+", func() -> void: _ajustar(id, 1), false)
		mais.name = "mais_" + id
		mais.disabled = q >= maximo
		var tudo: Button = Estilo.botao(corpo, fonte, Vector2(248, y + 1), Vector2(48, 20), "Tudo", func() -> void: _definir(id, int(sim.remessa_disponiveis().get(id, 0))), false)
		tudo.name = "tudo_" + id
		tudo.disabled = q >= maximo
		y += 25.0
	if ids.is_empty():
		Estilo.rotulo(corpo, fonte, Vector2.ZERO, "Nenhum produto vendável.")
	_total()
	var paginas: int = maxi(1, ceili(float(ids.size()) / POR_PAG))
	pag_lbl.text = "%d / %d" % [pagina + 1, paginas]
	anterior.disabled = pagina == 0
	seguinte.disabled = pagina + 1 >= paginas

func _quantidade(id: String, q: int, maximo: int) -> String:
	var nome := "%s: %d / %d" % [Defs.ITENS[id].nome, q, maximo]
	if sim.selecionados_em("inv", id) + sim.selecionados_em("remessa", id) > 0:
		nome += " · %d sel. (+10%%)" % sim.selecao_prevista(plano, id)
	return nome

func _total() -> void:
	var valor: int = sim.cotar_remessa(plano)
	total_lbl.text = "Previsão da venda: %d moedas" % maxi(0, valor)
	var base := 0
	for id in plano:
		base += sim.valor_item(id,plano[id])
	if valor > base:
		total_lbl.text += " (inclui +%d de seleção)" % (valor - base)

func _ajustar(id: String, delta: int) -> void:
	_definir(id, int(plano.get(id, 0)) + delta)

func _definir(id: String, qtd: int) -> void:
	if encerrando or not id in ids:
		return
	# O botão ainda processa o toque. Manter a linha na árvore preserva foco e captura.
	var maximo := int(sim.remessa_disponiveis().get(id, 0))
	var q := clampi(qtd, 0, maximo)
	plano[id] = q
	if corpo.has_node("quantia_" + id):
		corpo.get_node("quantia_" + id).text = _quantidade(id, q, maximo)
		corpo.get_node("menos_" + id).disabled = q <= 0
		corpo.get_node("mais_" + id).disabled = q >= maximo
		corpo.get_node("tudo_" + id).disabled = q >= maximo
	_total()

func confirmar() -> void:
	if encerrando:
		return
	var r: Dictionary = sim.configurar_remessa(plano)
	if not r.ok:
		erro_lbl.text = "Não foi possível confirmar."
		return
	fechar_menu()

func fechar_menu() -> void:
	if encerrando:
		return
	encerrando = true
	fechado.emit()
	queue_free()
