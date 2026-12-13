extends CanvasLayer
## Catalogo da estrada (placa): compra paga na hora, entrega na manha seguinte. Lista dinamica (`sim.catalogo()`): itens fixos + proximo degrau das melhorias.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
const Art = preload("res://scripts/art.gd")
signal fechado
signal comprado
var sim: Object
var fonte: Font
var status: Label
var ouro: Label
var botoes: Array = []
var painel: NinePatchRect
var entradas: Array = []
var pagina: int = 0
var modo: String = "geral"
const POR_PAG: int = 5                       # MM17: 5 linhas de 36 px (icone PixelLab 32x32 inteiro, sem sigla): o painel cabe nos 270 px de altura
const LINHA: float = 36.0
const LARG: float = 340.0
const SIGLAS_EXTRA := {"galinha": "Gal", "ampliacao": "Amp", "mel_vara": "Var", "mel_casa": "Cas", "mel_vigor": "Vig", "mel_lagoa": "Lag", "mel_cozinha": "Coz"}

func abrir(s: Object, f: Font, servico: String = "geral") -> void:
	sim = s
	fonte = f
	modo = servico
	layer = 20
	Estilo.fundo(self, 0.45)
	_monta({"mercearia": "Sementes e ração: na mochila na hora. Galinha: encomenda, chega amanhã.", "oficina": "Obras: entrega na manhã seguinte.", "teo": "Equipamento de pesca: entrega na manhã seguinte."}.get(modo, "Entrega na manhã seguinte."))
	Estilo.entrada(painel)

## (Re)constroi o painel: depois de uma compra a melhoria some da lista ate chegar.
func _monta(msg: String) -> void:
	if painel != null:
		remove_child(painel)
		painel.queue_free()
	botoes.clear()
	entradas = sim.catalogo_oficina() if modo == "oficina" else sim.catalogo_teo() if modo == "teo" else (sim.catalogo_mercearia() if modo == "mercearia" else sim.catalogo())
	var paginas: int = maxi(1, ceili(float(entradas.size()) / POR_PAG))
	pagina = clampi(pagina, 0, paginas - 1)
	var todas: Array = entradas
	entradas = todas.slice(pagina * POR_PAG, (pagina + 1) * POR_PAG)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var alt: float = 48.0 + LINHA * entradas.size() + 26.0
	painel = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	var titulo: String = {"oficina": "Encomendas de Bento", "mercearia": "Mercearia da Lúcia", "teo": "Equipamento do Teo"}.get(modo, "Catálogo da estrada")
	Estilo.rotulo(painel, fonte, Vector2(14, 10), titulo)
	ouro = Estilo.rotulo(painel, fonte, Vector2(LARG - 84, 10), "", Color(1, 0.86, 0.45))
	var y: float = 26.0
	for e in entradas:
		var id: String = String(e.id)
		var tile: Button = Estilo.slot(painel, fonte, Vector2(12, y), Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM), "tile_" + id, func() -> void: pass)
		tile.disabled = true
		tile.mostrar(_dados_tile(e))
		var b: Button = Estilo.botao(painel, fonte, Vector2(48, y + 4), Vector2(LARG - 60, 24), String(e.rotulo), func() -> void: _comprar(id))
		b.name = "item_" + id
		if e.has("estoque_restante"):
			var restantes: int = int(e.estoque_restante)
			b.text = "%s (%d lotes)" % [String(e.rotulo), restantes] if restantes > 0 else "%s (esgotado)" % String(e.rotulo)
		if e.has("bloqueio_rotulo"):
			b.text = "Zebu: " + String(e.bloqueio_rotulo) if id == "zebu" else String(e.bloqueio_rotulo)
		var preco: Label = Estilo.rotulo(b, fonte, Vector2(LARG - 60 - 46, 7), "%d" % int(e.preco), Color(1, 0.86, 0.45))
		preco.name = "preco"
		preco.visible = int(e.preco) > 0 or not e.has("servico")      # retirada/prazo nao mostram "0"
		preco.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		preco.size = Vector2(40, 10)
		botoes.append(b)
		y += LINHA
	status = Estilo.rotulo(painel, fonte, Vector2(14, y + 4), msg)
	status.size = Vector2(LARG - 230 if paginas > 1 else LARG - 100, 20)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Estilo.botao(painel, fonte, Vector2(LARG - 56, alt - 24), Vector2(44, 16), "Fechar", fechar_menu, false).name = "fechar"
	if paginas > 1:
		var ant: Button = Estilo.botao(painel, fonte, Vector2(LARG - 216, alt - 24), Vector2(50, 16), "Anterior", func() -> void: _pag(-1), false)
		ant.name = "anterior"
		ant.disabled = pagina == 0
		Estilo.rotulo(painel, fonte, Vector2(LARG - 160, alt - 21), "%d/%d" % [pagina + 1, paginas])
		var seg: Button = Estilo.botao(painel, fonte, Vector2(LARG - 130, alt - 24), Vector2(60, 16), "Próxima", func() -> void: _pag(1), false)
		seg.name = "seguinte"
		seg.disabled = pagina + 1 >= paginas
	_atualiza()

func _pag(d: int) -> void:
	pagina += d
	_monta("")

func _dados_tile(e: Dictionary) -> Dictionary:
	var id: String = String(e.id)
	if Defs.ITENS.has(id):
		return ItensUi.dados_slot(id, -1, false, Estilo.SLOT_ITEM)
	var ferr: String = String(e.get("icone_de", e.get("melhoria", "")))      # servico do Bento (pedido/retirada/prazo) usa o icone da ferramenta
	if ferr != "" and Art.existe("ui/icone_" + ferr):
		var ic: Texture2D = Art.tex("ui/icone_" + ferr)
		if Estilo.cabe_icone(ic, Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM)):
			return {"icone": ic}
	if Art.existe("sprites/icone32_" + id):                # animal (galinha): icone PixelLab do proprio catalogo
		var ia: Texture2D = Art.tex("sprites/icone32_" + id)
		if Estilo.cabe_icone(ia, Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM)):
			return {"icone": ia}
	return {"sigla": String(SIGLAS_EXTRA.get(id, id.substr(0, 3))), "cor": ItensUi.CORES_TIPO["insumo"] if id.begins_with("mel_") or id == "ampliacao" else ItensUi.CORES_TIPO["animal"]}

func _comprar(id: String) -> void:
	var r: Dictionary = sim.comprar(id) if modo == "geral" else sim.comprar_servico(id, modo)
	if r.ok:
		comprado.emit()
		var no_balcao: bool = modo == "mercearia" and id in sim.INSUMOS_MERCEARIA
		if modo == "oficina" and id.begins_with("retirar_"):
			_monta("Retirada! Já está nas suas mãos.")
			return
		if modo == "oficina" and r.has("prazo"):
			_monta("Combinado! Fica pronta em %d dia(s); até lá o Bento empresta uma ferramenta simples." % int(r.prazo))
			return
		_monta("Encomendado! Chega amanhã." if modo in ["oficina", "teo"] else ("Comprado! Já está na sua mochila." if no_balcao else "Comprado! Chega amanhã."))
		return
	status.text = {"limite_quantidade": "Limite atingido. Compra cancelada.", "estoque_esgotado": "Estoque esgotado. Reposição amanhã.", "sem_moedas": "Moedas insuficientes.", "galinheiro_cheio": "O galinheiro está cheio.", "sem_celeiro": "Sem celeiro pronto não há baia para o zebu.", "baias_cheias": "As baias do celeiro estão cheias.", "ampliacao_maxima": "Galinheiro já está no tamanho máximo.", "nivel_insuficiente": "Falta nível de perícia para esta melhoria.", "loja_fechada": "Atendimento fechado.", "longe_do_atendimento": "Aproxime-se do balcão.", "fora_do_servico": "Item fora deste serviço.", "fora_de_epoca": "Fora de época: a Lúcia não tem estas sementes agora.", "servico_em_curso": "Essa ferramenta já está na oficina.", "servico_nao_pronto": "Ainda não ficou pronta."}.get(String(r.motivo), "Não foi possível.")
	_atualiza()

func _atualiza() -> void:
	ouro.text = "%d moedas" % sim.gold
	for i in range(botoes.size()):
		var e: Dictionary = entradas[i]
		var trava: bool = e.has("melhoria") and String(e.pericia) != "" and sim.nivel(String(e.pericia)) < int(e.nivel)
		botoes[i].disabled = sim.gold < int(e.preco) or trava or bool(e.get("desabilitado", false))
		if trava:
			botoes[i].text = "%s (exige %s %d)" % [e.rotulo, String(e.pericia), int(e.nivel)]
			(botoes[i].get_node("preco") as Label).visible = false

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
