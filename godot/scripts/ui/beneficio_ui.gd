extends CanvasLayer
## MM17-H1 | Casa de Beneficiamento (a cabana reformada): maquina generica de entrada -> tempo -> saida com capacidade. Receitas em data/projetos_propriedade.json.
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
var lotes := 1
var seletor: Button
var botoes: Dictionary = {}
const LARG: float = 360.0
const PASSO: float = 34.0       # linha com icone 32 em 1:1
const MOTIVOS := {"maquina_cheia": "Todas as bancadas estão em uso.", "faltam_ingredientes": "Faltam ingredientes.", "casa_fechada": "A casa ainda não foi reformada.", "longe_da_maquina": "Fique de frente para a porta."}

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var rec: Dictionary = ObrasProp.receitas()
	var alt: float = 96.0 + PASSO * rec.size()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	Estilo.rotulo(painel, fonte, Vector2(14, 10), "Casa de Beneficiamento")
	seletor = Estilo.botao(painel, fonte, Vector2(LARG - 118, 6), Vector2(106, 18), "Lotes: 1", _alternar, false)
	seletor.name = "bancadas_lotes"
	lista = Control.new()
	lista.position = Vector2(0, 30)
	painel.add_child(lista)
	status = Estilo.rotulo(painel, fonte, Vector2(14, alt - 22), "")
	status.size = Vector2(LARG - 90, 16)
	Estilo.botao(painel, fonte, Vector2(LARG - 62, alt - 24), Vector2(50, 18), "Fechar", fechar_menu, false).name = "fechar"
	_monta()

func _alternar() -> void:
	lotes = 1 + lotes % ObrasProp.capacidade_beneficio()
	seletor.text = "Lotes: %d" % lotes
	status.text = ""
	_monta()

func _monta() -> void:
	for c in lista.get_children():
		lista.remove_child(c)
		c.queue_free()
	botoes.clear()
	var livres: int = ObrasProp.capacidade_beneficio() - sim.beneficio.size()
	seletor.disabled = livres < 2
	lotes = clampi(lotes, 1, maxi(1,livres))
	seletor.text = "%d lote(s) | %d livres" % [lotes,livres] if livres else "Sem vagas"
	var y: float = 0.0
	var rec: Dictionary = ObrasProp.receitas()
	if status.text=="":
		status.text = "Vola · Após 4 farinhas ou fubás, use 5 insumos por 2 lotes."
	for rid in rec.keys():
		var r: Dictionary = rec[rid]
		var ing: Array = []
		for k in r.ing.keys():
			var precisa := ObrasProp.insumo(sim,rid,k,lotes)
			var falta := maxi(0, precisa - int(sim.inv.get(k,0)))
			var texto := "%s ×%d" % [Defs.ITENS[k].nome,precisa]
			ing.append(texto + (" · faltam %d" % falta if falta > 1 else (" · falta 1" if falta else " disponível")))
		var ic: Texture2D = ItensUi.icone(String(rid))
		if ic != null:                                  # icone PixelLab em 1:1, centrado numa celula 32x32 (nunca escalado)
			var tr: TextureRect = TextureRect.new()
			tr.texture = ic
			tr.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			tr.size = Vector2(32, 32)
			tr.position = Vector2(12, y)
			lista.add_child(tr)
		var titulo := "%s x%d" % [String(r.rotulo), int(r.qtd) * lotes]
		var motivo := ObrasProp.ben_motivo(sim,String(rid),lotes)
		if motivo.is_empty():
			var saldo: int = sim.valor_item(rid,int(r.qtd)*lotes)
			for k in r.ing:
				saldo -= sim.valor_na_mochila(k,ObrasProp.insumo(sim,rid,k,lotes))
			titulo += " · Dif. hoje: %+d" % saldo
		Estilo.rotulo(lista, fonte, Vector2(50, y + 4), titulo)
		Estilo.rotulo(lista, fonte, Vector2(50, y + 14), ", ".join(ing) + (" | Dia %d" % (sim.day + int(r.dias)) if motivo.is_empty() else " | %d dia(s)" % int(r.dias)), Color(0.8, 0.74, 0.6))
		var b: Button = Estilo.botao(lista, fonte, Vector2(LARG - 78, y + 7), Vector2(66, 18), "Processar", func() -> void: _iniciar(String(rid)), false)
		b.name = "proc_" + String(rid)
		b.disabled = not motivo.is_empty()
		botoes[String(rid)] = b
		y += PASSO
	var fila: Array = []
	for e in sim.beneficio:
		fila.append("%d %s (%s)" % [ObrasProp.ben_saida(e), String(Defs.ITENS[e.r].nome), "pronto" if int(e.pronto) <= sim.day else "dia %d" % int(e.pronto)])
	Estilo.rotulo(lista, fonte, Vector2(14, y + 6), "Bancadas %d/%d: %s" % [sim.beneficio.size(), ObrasProp.capacidade_beneficio(), ", ".join(fila) if not fila.is_empty() else "livres"], Color(0.98, 0.93, 0.78))
	if ObrasProp.ben_prontos(sim) > 0:
		var rb: Button = Estilo.botao(lista, fonte, Vector2(14, y + 20), Vector2(96, 16), "Recolher", _recolher, false)
		rb.name = "recolher"

func _iniciar(rid: String) -> void:
	var r: Dictionary = ObrasProp.ben_iniciar(sim, rid, lotes)
	status.text = "Na bancada: %d un. para o dia %d." % [r.qtd, r.pronto] if r.ok else String(MOTIVOS.get(String(r.motivo), "Não deu."))
	_monta()

func _recolher() -> void:
	var r: Dictionary = ObrasProp.ben_recolher(sim)
	if r.ok:
		var t: Array = []
		for k in r.itens.keys():
			t.append("%d %s" % [int(r.itens[k]), String(Defs.ITENS[k].nome).to_lower()])
		status.text = "Recolhido: " + ", ".join(t)
	else:
		status.text = "Libere espaço para todo o lote." if r.motivo == "limite_quantidade" else "Nada pronto."
	_monta()

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
