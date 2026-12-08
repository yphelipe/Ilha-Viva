extends CanvasLayer
## Despensa doméstica. Controles funcionais sobre o painel PixelLab já existente.
## O móvel é reutilizado provisoriamente; não há geração de imagem neste lote.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
signal fechado
const LARG: float = 350.0
const ALT: float = 232.0
const COLS: int = 12
const POR_PAG: int = 24                      # 12 x 2 slots por grade
var sel_id: String = ""
var sim: Object
var fonte: Font
var corpo: Control
var status: Label
var pg: Label
var modo: Button
var prev: Button
var prox: Button
var pagina: int = 0
var tudo: bool = false
var encerrando: bool = false

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var painel: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	Estilo.rotulo(painel, fonte, Vector2(12, 8), "Despensa da casa", Color(1, 0.86, 0.45))
	Estilo.rotulo(painel, fonte, Vector2(12, 22), "Itens guardados não vão para a venda.")
	modo = Estilo.botao(painel, fonte, Vector2(248, 8), Vector2(90, 24), "Mover: 1", _alternar, false)
	modo.name = "modo"
	corpo = Control.new()
	corpo.position = Vector2(12, 38)
	corpo.size = Vector2(LARG - 24, 145)
	painel.add_child(corpo)
	status = Estilo.rotulo(painel, fonte, Vector2(12, 185), "")
	prev = Estilo.botao(painel, fonte, Vector2(12, 204), Vector2(65, 20), "Anterior", func() -> void: _pagina(-1), false)
	prev.name = "anterior"
	pg = Estilo.rotulo(painel, fonte, Vector2(87, 209), "")
	prox = Estilo.botao(painel, fonte, Vector2(140, 204), Vector2(65, 20), "Próxima", func() -> void: _pagina(1), false)
	prox.name = "seguinte"
	Estilo.botao(painel, fonte, Vector2(248, 204), Vector2(90, 20), "Fechar", fechar_menu, false).name = "fechar"
	Estilo.entrada(painel)
	_refazer()

func _alternar() -> void:
	tudo = not tudo
	modo.text = "Mover: tudo" if tudo else "Mover: 1"
	_refazer()

func _pagina(d: int) -> void:
	pagina += d
	_refazer()

## Duas grades 12x2 (Mochila em cima, Casa embaixo). Tocar num slot da Mochila guarda; tocar num da Casa retira (1 ou tudo, conforme o modo).
func _refazer() -> void:
	for c in corpo.get_children():
		corpo.remove_child(c)
		c.queue_free()
	var bolso: Array = ItensUi.ids_ordenados(sim.inv)
	var casa: Array = ItensUi.ids_ordenados(sim.despensa)
	var paginas: int = maxi(1, ceili(float(maxi(bolso.size(), casa.size())) / POR_PAG))
	pagina = clampi(pagina, 0, paginas - 1)
	pg.text = "%d / %d" % [pagina + 1, paginas]
	prev.disabled = pagina == 0
	prox.disabled = pagina + 1 >= paginas
	_grade("Mochila", bolso, sim.inv, 0.0, true)
	_grade("Casa", casa, sim.despensa, 66.0, false)
	if bolso.is_empty() and casa.is_empty():
		Estilo.rotulo(corpo, fonte, Vector2(0, 132), "Mochila e despensa vazias.")
	elif sel_id != "":
		Estilo.rotulo(corpo, fonte, Vector2(0, 132), "%s   Mochila: %d   Casa: %d" % [Defs.ITENS[sel_id].nome, int(sim.inv.get(sel_id, 0)), int(sim.despensa.get(sel_id, 0))], Color(1, 0.86, 0.45))

func _grade(titulo: String, ids: Array, origem: Dictionary, y0: float, guardar: bool) -> void:
	Estilo.rotulo(corpo, fonte, Vector2(0, y0), titulo, Color(0.9, 0.84, 0.7))
	for n in range(POR_PAG):
		var gi: int = pagina * POR_PAG + n
		var pos: Vector2 = Vector2((n % COLS) * 26, y0 + 11 + (n / COLS) * 26)
		if gi < ids.size():
			var id: String = String(ids[gi])
			var sl: Button = Estilo.slot(corpo, fonte, pos, Vector2(24, 24), ("guardar_" if guardar else "retirar_") + id, func() -> void: _mover_item(id, guardar))
			sl.mostrar(ItensUi.dados_slot(id, int(origem[id]), id == sel_id))
			sl.tooltip_text = String(Defs.ITENS[id].nome)
		else:
			var vz: Button = Estilo.slot(corpo, fonte, pos, Vector2(24, 24), "vazio_%s_%d" % [titulo, n], func() -> void: pass)
			vz.mostrar({"vazio": true})
			vz.disabled = true

func _mover_item(id: String, guardar: bool) -> void:
	if encerrando:
		return
	sel_id = id
	var origem: Dictionary = sim.inv if guardar else sim.despensa
	var qtd: int = int(origem.get(id, 0)) if tudo else 1
	var r: Dictionary = sim.transferir_despensa(id, qtd, guardar)
	if r.ok:
		status.text = "%d item(ns) %s." % [int(r.quantidade), "guardado(s)" if guardar else "retirado(s)"]
	else:
		status.text = "Não foi possível mover os itens."
	_refazer()

func fechar_menu() -> void:
	if encerrando:
		return
	encerrando = true
	fechado.emit()
	queue_free()
