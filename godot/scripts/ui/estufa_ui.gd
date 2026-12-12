extends CanvasLayer
## MM17-H1 | Estufa de mudas: 6 vasos que aceitam qualquer semente em qualquer estacao, sem regar. Lista so as culturas para as quais ha semente.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
signal fechado
var sim: Object
var fonte: Font
var status: Label
var painel: NinePatchRect
var lista: Control
var corte: Button
const LARG: float = 360.0
const ALT: float = 230.0
const PASSO: float = 32.0
const MOTIVOS := {"estufa_cheia": "Todos os vasos estão ocupados.", "sem_sementes": "Sem sementes dessa cultura.", "estufa_fechada": "A estufa ainda não foi construída.", "longe_da_estufa": "Fique de frente para a porta."}

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	Estilo.rotulo(painel, fonte, Vector2(14, 10), "Estufa de mudas")
	corte = Estilo.botao(painel,fonte,Vector2(150,5),Vector2(198,20),"Enraizar tomate · 6 dias",_corte,false)
	corte.name = "enraizar"
	lista = Control.new()
	lista.position = Vector2(0, 28)
	painel.add_child(lista)
	status = Estilo.rotulo(painel, fonte, Vector2(14, ALT - 22), "")
	status.size = Vector2(LARG - 90, 16)
	Estilo.botao(painel, fonte, Vector2(LARG - 62, ALT - 24), Vector2(50, 18), "Fechar", fechar_menu, false).name = "fechar"
	_monta()

func _corte() -> void:
	if ObrasProp.enraizar(sim):
		status.text = "Estaca plantada sem gastar sementes."
		_monta()

func _monta() -> void:
	corte.visible = ObrasProp.pode_enraizar(sim)
	for c in lista.get_children():
		lista.remove_child(c)
		c.queue_free()
	var y: float = 0.0
	var algum: bool = false
	for cid in Defs.CROPS.keys():
		var cr: Dictionary = Defs.CROPS[cid]
		var n: int = int(sim.inv.get(String(cr.semente_item), 0))
		if n <= 0:
			continue
		algum = true
		var ic: Texture2D = ItensUi.icone(String(cr.item))
		if ic != null:
			var tr: TextureRect = TextureRect.new()
			tr.texture = ic
			tr.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			tr.size = Vector2(30, 30)
			tr.position = Vector2(12, y)
			lista.add_child(tr)
		Estilo.rotulo(lista, fonte, Vector2(48, y + 3), "%s | %d dias" % [String(cr.nome), int(cr.dias)])
		Estilo.rotulo(lista, fonte, Vector2(48, y + 13), "%d semente(s) | rende %d moedas" % [n, int(cr.venda)], Color(0.8, 0.74, 0.6))
		var b: Button = Estilo.botao(lista, fonte, Vector2(LARG - 78, y + 6), Vector2(66, 18), "Plantar", func() -> void: _plantar(String(cid)), false)
		b.name = "plantar_" + String(cid)
		b.disabled = ObrasProp.est_motivo(sim, String(cid)) != ""
		y += PASSO
	if not algum:
		Estilo.rotulo(lista, fonte, Vector2(14, 4), "Sem sementes no inventário. Compre na mercearia.", Color(0.8, 0.74, 0.6))
		y += PASSO
	var vasos: Array = []
	for e in sim.estufa:
		var falta: int = int(e.pronto) - sim.day
		vasos.append("%s (%s)" % [String(Defs.CROPS[String(e.c)].nome), "pronto" if falta <= 0 else "%d d" % falta])
	var vl: Label = Estilo.rotulo(lista, fonte, Vector2(14, y + 4), "Vasos %d/%d: %s" % [sim.estufa.size(), ObrasProp.est_cap(), ", ".join(vasos) if not vasos.is_empty() else "livres"], Color(0.98, 0.93, 0.78))
	vl.size = Vector2(LARG - 56, 28)
	vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _plantar(cid: String) -> void:
	var r: Dictionary = ObrasProp.est_plantar(sim, cid)
	status.text = "Plantado no vaso." if r.ok else String(MOTIVOS.get(String(r.motivo), "Não deu."))
	_monta()

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
