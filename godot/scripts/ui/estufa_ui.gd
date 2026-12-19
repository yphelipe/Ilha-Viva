extends CanvasLayer
## Estufa de mudas. Cada cultura mantém seu botão mesmo quando acaba a semente.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
signal fechado
var sim: Object
var fonte: Font
var status: Label
var painel: NinePatchRect
var corte: Button
var ocupacao: Label
var vasos: Array[Label] = []
var plantar := {}
var estoque := {}
const TAM := Vector2(444,246)
const MOTIVOS := {"estufa_cheia": "Todos os vasos estão ocupados.", "sem_sementes": "Sem sementes dessa cultura.", "estufa_fechada": "A estufa ainda não foi construída.", "longe_da_estufa": "Fique de frente para os vasos."}

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - TAM) * 0.5).round(), TAM)
	Estilo.rotulo(painel, fonte, Vector2(14, 14), "Estufa de mudas · o ano inteiro, sem rega")
	corte = Estilo.botao(painel, fonte, Vector2(260,9), Vector2(170,22), "Enraizar tomate · 6 dias", _corte, false)
	corte.name = "enraizar"
	var i := 0
	for cid in Defs.CROPS:
		var cr: Dictionary = Defs.CROPS[cid]
		var p := Vector2(14 + 214 * (i % 2), 35 + 37 * (i / 2))
		i += 1
		var ic := ItensUi.icone(cr.item)
		if ic != null:
			var tr := TextureRect.new()
			tr.texture = ic
			tr.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			tr.size = Vector2(32,32)
			tr.position = p
			painel.add_child(tr)
		estoque[cid] = Estilo.rotulo(painel, fonte, p + Vector2(35,3), "")
		Estilo.rotulo(painel, fonte, p + Vector2(35,16), "%d dias · base %d moedas" % [cr.dias, sim.preco_base_venda(cr.item)])
		var b := Estilo.botao(painel, fonte, p + Vector2(141,3), Vector2(61,26), "Plantar", _plantar.bind(cid), false)
		b.name = "plantar_" + cid
		plantar[cid] = b
	ocupacao = Estilo.rotulo(painel, fonte, Vector2(14,148), "", Color(1,0.86,0.45))
	for k in ObrasProp.est_cap():
		var p := Vector2(14 + 140 * (k % 3), 165 + 17 * (k / 3))
		vasos.append(Estilo.rotulo(painel, fonte, p, ""))
	status = Estilo.rotulo(painel, fonte, Vector2(14,217), "")
	Estilo.botao(painel, fonte, Vector2(366,209), Vector2(64,26), "Fechar", fechar_menu, false).name = "fechar"
	_atualizar()

func _quando(dia: int) -> String:
	if dia <= sim.day: return "pronto"
	return "%d de %s" % [sim.dia_da_estacao(dia), Defs.ESTACOES[sim.estacao(dia)]]

func _atualizar() -> void:
	corte.visible = ObrasProp.pode_enraizar(sim)
	var algum := false
	for cid in Defs.CROPS:
		var cr: Dictionary = Defs.CROPS[cid]
		var n := int(sim.inv.get(cr.semente_item, 0))
		algum = algum or n > 0
		estoque[cid].text = "%s ×%d" % [cr.nome, n]
		plantar[cid].disabled = ObrasProp.est_motivo(sim, cid) != ""
	ocupacao.text = "Vasos · %d/%d    Colha com a mão na data indicada" % [sim.estufa.size(), vasos.size()]
	for i in vasos.size():
		var texto := "Livre"
		if i < sim.estufa.size():
			var e: Dictionary = sim.estufa[i]
			texto = "%s · %s" % [Defs.CROPS[e.c].nome, _quando(e.pronto)]
		vasos[i].text = "%d. %s" % [i + 1, texto]
	if status.text.is_empty():
		if sim.estufa.size() == vasos.size():
			status.text = MOTIVOS.estufa_cheia
		elif not algum:
			status.text = "Sem sementes na mochila. Procure a mercearia."
		else:
			status.text = "Cada vaso usa uma semente."

func _corte() -> void:
	if ObrasProp.enraizar(sim):
		status.text = "Estaca plantada sem gastar sementes."
		_atualizar()

func _plantar(cid: String) -> void:
	var r: Dictionary = ObrasProp.est_plantar(sim, cid)
	if r.ok:
		status.text = "%s · colha em %s" % [Defs.CROPS[cid].nome, _quando(sim.estufa.back().pronto)]
	else:
		status.text = MOTIVOS.get(r.motivo, "Não deu.")
	_atualizar()

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
