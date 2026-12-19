extends CanvasLayer
## M08 · Duas grades sobre o painel PixelLab. A prévia não reserva itens
## nem entra no save. Só FarmSim pode efetivar a transferência.
const Defs = preload("res://scripts/sim/defs.gd")
const Estoque = preload("res://scripts/sim/estoque_tx.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
signal fechado
const LARG: float = 440.0
const ALT: float = 258.0
const COLS: int = 12
const POR_PAG: int = 24
const DESTAQUE := Color(1, 0.87, 0.51)
var sel_id: String = ""
var sim: Object
var fonte: Font
var corpo: Control
var mochila_slots: Array[Button] = []
var casa_slots: Array[Button] = []
var status: Label
var resumo: Label
var pg: Label
var modo: Button
var previa: Button
var confirmar: Button
var cancelar: Button
var horta: Button
var prev: Button
var prox: Button
var pagina: int = 0
var tudo: bool = false
var conferir: bool = false
var pendente: Dictionary = {}
var encerrando: bool = false

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var painel: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	Estilo.rotulo(painel, fonte, Vector2(16, 8), "Despensa da casa", DESTAQUE)
	Estilo.rotulo(painel, fonte, Vector2(16, 20), "Itens guardados não vão para a venda.")
	previa = Estilo.botao(painel, fonte, Vector2(222, 9), Vector2(99, 24), "Prévia: não", _conferir, false)
	previa.name = "previa"
	modo = Estilo.botao(painel, fonte, Vector2(327, 9), Vector2(99, 24), "Mover: 1", _alternar, false)
	modo.name = "modo"
	corpo = Control.new()
	corpo.position = Vector2(16, 34)
	corpo.size = Vector2(LARG - 32, 160)
	painel.add_child(corpo)
	_criar_grade("Mochila   ·   Toque para guardar", 0, true)
	_criar_grade("Casa   ·   Toque para retirar", 81, false)
	resumo = Estilo.rotulo(painel, fonte, Vector2(16, 196), "", DESTAQUE)
	status = Estilo.rotulo(painel, fonte, Vector2(16, 209), "")
	prev = Estilo.botao(painel, fonte, Vector2(16, 223), Vector2(76, 25), "Anterior", func() -> void: _pagina(-1), false)
	prev.name = "anterior"
	pg = Estilo.rotulo(painel, fonte, Vector2(104, 230), "")
	prox = Estilo.botao(painel, fonte, Vector2(145, 223), Vector2(76, 25), "Próxima", func() -> void: _pagina(1), false)
	prox.name = "seguinte"
	cancelar = Estilo.botao(painel, fonte, Vector2(16, 223), Vector2(94, 25), "Cancelar", _cancelar, false)
	cancelar.name = "cancelar"
	confirmar = Estilo.botao(painel, fonte, Vector2(123, 223), Vector2(154, 25), "", _confirmar, false)
	confirmar.name = "confirmar"
	if sim.lay.ESTANTE.has_point(sim.alvo()) and sim.lay.ala_despensa():
		horta = Estilo.botao(painel, fonte, Vector2(227,223), Vector2(94,25), "Colheitas", _horta, false)
		horta.name = "colheitas"
	Estilo.botao(painel, fonte, Vector2(327, 223), Vector2(99, 25), "Fechar", fechar_menu, false).name = "fechar"
	Estilo.entrada(painel)
	_refazer()

func _alternar() -> void:
	tudo = not tudo
	_refazer()

func _conferir() -> void:
	conferir = not conferir
	_refazer()

func _pagina(d: int) -> void:
	pagina += d
	sel_id = ""
	_refazer()

func _refazer() -> void:
	var bolso: Array = ItensUi.ids_ordenados(sim.inv)
	var casa: Array = ItensUi.ids_ordenados(sim.despensa)
	var paginas: int = maxi(1, ceili(float(maxi(bolso.size(), casa.size())) / POR_PAG))
	pagina = clampi(pagina, 0, paginas - 1)
	pg.text = "%d / %d" % [pagina + 1, paginas]
	prev.disabled = pagina == 0
	prox.disabled = pagina + 1 >= paginas
	var em_previa := not pendente.is_empty()
	for controle in [prev, pg, prox]:
		controle.visible = not em_previa
	if horta != null:
		horta.visible = not em_previa
		horta.disabled = sim.lote_da_horta().is_empty()
	confirmar.visible = em_previa
	cancelar.visible = em_previa
	modo.text = "Mover: tudo" if tudo else "Mover: 1"
	previa.text = "Prévia: sim" if conferir or em_previa else "Prévia: não"
	modo.disabled = em_previa
	previa.disabled = em_previa
	_grade(bolso, sim.inv, true)
	_grade(casa, sim.despensa, false)
	resumo.text = ""
	status.text = "A prévia mostra o saldo antes de mover." if not conferir else "Toque no item para conferir. Depois confirme ou cancele."
	if bolso.is_empty() and casa.is_empty():
		resumo.text = "Mochila e despensa vazias."
	elif sel_id != "":
		resumo.text = "%s   Mochila: %s   Casa: %s" % [Defs.ITENS[sel_id].nome, _numero(sim.inv.get(sel_id, 0)), _numero(sim.despensa.get(sel_id, 0))]
		var a: int = sim.selecionados_em("inv", sel_id)
		var b: int = sim.selecionados_em("despensa", sel_id)
		if a + b > 0:
			resumo.text += "   Seleção: %s / %s" % [_numero(a), _numero(b)]

## Os botões ficam na árvore até o fim do gesto, inclusive quando uma pilha
## some e a próxima muda de posição. Removê-los em gui_input quebra o toque.
func _criar_grade(titulo: String, y: int, guardar: bool) -> void:
	Estilo.rotulo(corpo, fonte, Vector2(0, y), titulo)
	for n in range(POR_PAG):
		var pos := Vector2((n % COLS) * Estilo.PASSO_SLOT, y + 12 + (n / COLS) * Estilo.PASSO_SLOT)
		var sl := Estilo.slot(corpo, fonte, pos, Vector2.ONE * Estilo.SLOT_ITEM, "slot%d" % corpo.get_child_count(), _tocar_slot.bind(n, guardar))
		(mochila_slots if guardar else casa_slots).append(sl)
		var abreviado := Estilo.rotulo(sl, fonte, Vector2(2, 20), "999+")
		abreviado.name = "abreviado"
		abreviado.size.x = 27
		abreviado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func _slot(n: int, guardar: bool) -> Button:
	return mochila_slots[n] if guardar else casa_slots[n]

func _tocar_slot(n: int, guardar: bool) -> void:
	var sl := _slot(n, guardar)
	if not sl.disabled:
		_mover_item(sl.dados.id, guardar)

func _grade(ids: Array, origem: Dictionary, guardar: bool) -> void:
	# Libera os nomes antes de reordenar pilhas para manter os alvos por ID.
	var prefixo := "guardar_" if guardar else "retirar_"
	for n in range(POR_PAG):
		_slot(n, guardar).name = prefixo + str(n)
	for n in range(POR_PAG):
		var gi := pagina * POR_PAG + n
		var sl := _slot(n, guardar)
		var preenchido := gi < ids.size()
		var id := String(ids[gi]) if preenchido else ""
		var qtd := int(origem.get(id, 0))
		sl.disabled = not preenchido
		sl.get_node("abreviado").visible = qtd > 999
		if preenchido:
			sl.name = prefixo + id
			sl.mostrar(ItensUi.dados_slot(id, 0 if qtd > 999 else qtd, id == sel_id))
			sl.tooltip_text = "%s × %d" % [Defs.ITENS[id].nome, qtd]
		else:
			sl.mostrar({"vazio": true})
			sl.tooltip_text = ""

func _numero(n: int) -> String:
	var texto := str(n)
	for i in range(texto.length() - 3, 0, -3):
		texto = texto.insert(i, ".")
	return texto

func _plano(id: String, guardar: bool) -> Dictionary:
	var bolso := int(sim.inv.get(id, 0))
	var casa := int(sim.despensa.get(id, 0))
	var pedido := (bolso if guardar else casa) if tudo else 1
	var cabe := mini(pedido, Estoque.MAX_PILHA - (casa if guardar else bolso))
	return {"id":id, "guardar":guardar, "bolso":bolso, "casa":casa, "pedido":pedido, "cabe":cabe}

func _mover_item(id: String, guardar: bool) -> void:
	if encerrando or not pendente.is_empty():
		return
	sel_id = id
	var p := _plano(id, guardar)
	if not conferir and p.cabe == p.pedido and p.pedido <= 999:
		_efetivar(p)
		return
	# Um lote parcial ou abreviado na grade exige confirmação, mesmo no modo rápido.
	pendente = p
	_refazer()
	var delta := int(p.cabe) if guardar else -int(p.cabe)
	var saldo := "Depois: mochila %s, casa %s." % [_numero(p.bolso - delta), _numero(p.casa + delta)]
	if p.cabe == 0:
		status.text = "Pilha cheia %s. Nada foi movido." % ("na casa" if guardar else "na mochila")
	else:
		var capacidade := "Cabe 1" if p.cabe == 1 else "Cabem %s" % _numero(p.cabe)
		status.text = "%s de %s.   %s" % [capacidade, _numero(p.pedido), saldo]
	confirmar.disabled = p.cabe == 0
	confirmar.text = "%s %s" % ["Guardar" if guardar else "Retirar", _numero(p.cabe)] if p.cabe > 0 else "Pilha cheia"

func _horta() -> void:
	var lote: Dictionary = sim.lote_da_horta()
	if encerrando or not pendente.is_empty() or lote.is_empty():
		return
	pendente = {"lote":lote}
	_refazer()
	var total := 0
	for q in lote.values():
		total += int(q)
	resumo.text = "Guardar todas as colheitas que cabem na despensa?"
	status.text = "%d tipos   ·   %s unidades. As sementes ficam na mochila." % [lote.size(), _numero(total)]
	confirmar.disabled = false
	confirmar.text = "Guardar colheitas"

func _cancelar() -> void:
	pendente = {}
	_refazer()
	status.text = "Transferência cancelada. Nada foi movido."

func _confirmar() -> void:
	if encerrando or pendente.is_empty():
		return
	var p := pendente
	pendente = {}
	if p.has("lote"):
		var guardou: bool = sim.guardar_horta(p.lote)
		_refazer()
		status.text = "Colheitas guardadas." if guardou else "O estoque ou o acesso mudou."
		return
	if p != _plano(p.id, p.guardar) or p.cabe <= 0:
		_refazer()
		status.text = "O estoque mudou. Confira a pilha novamente."
		return
	_efetivar(p)

func _efetivar(p: Dictionary) -> void:
	var r: Dictionary = sim.transferir_despensa(p.id, p.cabe, p.guardar)
	_refazer()
	if r.ok:
		status.text = "%s %s." % ["Guardado na casa:" if p.guardar else "Retirado para a mochila:", _numero(r.quantidade)]
	else:
		status.text = "Não foi possível mover os itens. Confira o estoque e o acesso."

func fechar_menu() -> void:
	if encerrando:
		return
	encerrando = true
	pendente = {}
	fechado.emit()
	queue_free()
