extends CanvasLayer
## Despensa doméstica. Controles funcionais sobre o painel PixelLab já existente.
## O móvel é reutilizado provisoriamente; não há geração de imagem neste lote.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
const LARG: float = 350.0
const ALT: float = 232.0
const POR_PAG: int = 5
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
	_refazer()

func _alternar() -> void:
	tudo = not tudo
	modo.text = "Mover: tudo" if tudo else "Mover: 1"
	_refazer()

func _pagina(d: int) -> void:
	pagina += d
	_refazer()

func _refazer() -> void:
	for c in corpo.get_children():
		corpo.remove_child(c)
		c.queue_free()
	var ids: Array = []
	for id in Defs.ITENS:
		if int(sim.inv.get(id, 0)) > 0 or int(sim.despensa.get(id, 0)) > 0:
			ids.append(id)
	var paginas: int = maxi(1, ceili(float(ids.size()) / POR_PAG))
	pagina = clampi(pagina, 0, paginas - 1)
	pg.text = "%d / %d" % [pagina + 1, paginas]
	prev.disabled = pagina == 0
	prox.disabled = pagina + 1 >= paginas
	var y: float = 0.0
	for i in range(pagina * POR_PAG, mini(ids.size(), (pagina + 1) * POR_PAG)):
		var id: String = String(ids[i])
		var bolso: int = int(sim.inv.get(id, 0))
		var guardado: int = int(sim.despensa.get(id, 0))
		Estilo.rotulo(corpo, fonte, Vector2(0, y), String(Defs.ITENS[id].nome))
		Estilo.rotulo(corpo, fonte, Vector2(0, y + 12), "Mochila: %d   Casa: %d" % [bolso, guardado])
		var g: Button = Estilo.botao(corpo, fonte, Vector2(184, y + 2), Vector2(68, 22), "Guardar", func() -> void: _mover_item(id, true), false)
		g.name = "guardar_" + id
		g.disabled = bolso <= 0
		var r: Button = Estilo.botao(corpo, fonte, Vector2(258, y + 2), Vector2(68, 22), "Retirar", func() -> void: _mover_item(id, false), false)
		r.name = "retirar_" + id
		r.disabled = guardado <= 0
		y += 29.0
	if ids.is_empty():
		Estilo.rotulo(corpo, fonte, Vector2.ZERO, "Mochila e despensa vazias.")

func _mover_item(id: String, guardar: bool) -> void:
	if encerrando:
		return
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
