extends CanvasLayer
const Duelo = preload("res://scripts/sim/pesca_duelo.gd")
const Divisoria = preload("res://scripts/sim/divisoria.gd")
## Menu do jogo (pausa): Mochila (comer), Pericias, Amigos e Opcoes (volume, salvar). Todas as acoes passam pela FarmSim; esta tela so mostra e despacha.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
const Art = preload("res://scripts/art.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Colecoes = preload("res://scripts/sim/colecoes.gd")
const Calendario = preload("res://scripts/sim/calendario_vila.gd")
const Safra = preload("res://scripts/sim/previsao_safra.gd")
const Pastagem = preload("res://scripts/sim/pastagem.gd")
const MemoriasLugar = preload("res://scripts/sim/memorias_lugar.gd")
const MemoriaPresentes = preload("res://scripts/sim/memoria_presentes.gd")
const Cancoes = preload("res://scripts/sim/cancoes_ilha.gd")
signal ouvir_cancao(id: String)
signal fechado
signal volume_mudou(bus: String, valor: float)
signal salvar_pedido
signal titulo_pedido
var sim: Object
var fonte: Font
var cfg: Dictionary = {}
var aba: String = "mochila"
var mochila_pagina: int = 0
var mochila_grupo: int = 0
var planejamento_pagina: int = 0
var aves_pagina: int = 0
var colecao_grupo: int = 0
var colecao_pagina: int = 0
var correio_pagina: int = 0
var carta_selecionada: String = ""
var pericia_profissional: String = "agricultura"
var profissao_confirmar: String = ""
const COLECAO_CAP: int = 8
const PLANEJAMENTO_CAP: int = 3
const MOCHILA_COLS: int = 12
const MOCHILA_CAP: int = 24                  # 12 x 2; apresentação, NÃO limite de estoque
const MOCHILA_GRUPOS := [
	["Todos", []],
	["Insumos", ["semente", "racao", "insumo"]],
	["Fazenda", ["cultura", "animal"]],
	["Coleta", ["coleta", "material"]],
	["Pesca", ["peixe"]],
	["Ofícios", ["processado", "prato"]]
]
var sel_item: String = ""
var corpo: Control
var botoes_abas := {}
var status: Label
const DiarioOrigem = preload("res://scripts/ui/diario_origem.gd")
const MapaIlha = preload("res://scripts/ui/mapa_ilha.gd")
var mapa_base: Texture2D
var vista_mapa := {}
var _origem_rotas := "planejar"
var rotas_pagina: int = 0
var caminhos_alterados := false
var gravar_caminhos: Callable
const ABAS := [["mochila", "Mochila"], ["diario", "Diário"], ["mapa", "Mapa"], ["planejar", "Planejar"], ["pericias", "Perícias"], ["amigos", "Amigos"], ["aves", "Animais"], ["opcoes", "Opções"]]
const LARG: float = 440.0
const ALT: float = 260.0
const NOMES_PERICIA := {"agricultura": "Agricultura", "pesca": "Pesca", "coleta": "Coleta", "culinaria": "Culinária"}
const NOMES_TIER := {"desconhecido": "Desconhecido", "conhecido": "Conhecido", "amigo": "Amigo", "proximo": "Próximo"}

func abrir(s: Object, f: Font, config: Dictionary) -> void:
	sim = s
	fonte = f
	cfg = config
	layer = 20
	Estilo.fundo(self, 0.5)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var np: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	var x: float = 12.0
	for a in ABAS:
		var id: String = a[0]
		var larg := 36.0 if id=="mapa" else (43.0 if id in ["diario","amigos","opcoes"] else 47.0)
		var b: Button = Estilo.botao(np, fonte, Vector2(x, 5), Vector2(larg, 20), a[1], func() -> void: _ir(id), false)
		for estilo in ["normal","hover","pressed","disabled","focus"]:
			var caixa := b.get_theme_stylebox(estilo)
			caixa.content_margin_left=2
			caixa.content_margin_right=2
		b.name = "aba_" + id
		b.toggle_mode = true
		_marcar(b, "pressed")
		botoes_abas[id] = b
		x += larg + 2.0
	Estilo.botao(np, fonte, Vector2(LARG - 56, 5), Vector2(44, 20), "Fechar", fechar_menu, false).name = "fechar"
	corpo = Control.new()
	corpo.position = Vector2(12, 30)
	corpo.size = Vector2(LARG - 24, ALT - 56)
	np.add_child(corpo)
	status = Estilo.rotulo(np, fonte, Vector2(14, ALT - 20), "")
	_ir("mochila")
	Estilo.entrada(np)

## Moldura do mesmo painel PixelLab do inventário, sem redimensionar
## seus cantos. A seleção permanece visível mesmo sem foco do mouse.
func _marcar(b: Button, estado: String) -> void:
	var quadro := StyleBoxTexture.new()
	quadro.texture = Art.tex("ui/painel")
	quadro.set_texture_margin_all(6)
	quadro.set_content_margin_all(2)
	b.add_theme_stylebox_override(estado, quadro)
	b.add_theme_constant_override("outline_size", 2)
	b.add_theme_color_override("font_outline_color", Color("371c10"))
	b.add_theme_color_override("font_" + estado + "_color", Color("fff1ba"))
	if estado == "pressed":
		b.add_theme_stylebox_override("hover_pressed", quadro)

func _marcar_aba(id: String) -> void:
	var destino := id
	if id in ["hoje","semana","origem","calendario","colecoes","cancoes","memorias_lugar","vigia","correio"]:
		destino = "diario"
	elif id in ["safra","caminhos","pesqueiros","voltas","composto","irrigacao"]:
		destino = "planejar"
	elif id in ["rotas","trilhas_ilha"]:
		destino = _origem_rotas
	elif id in ["gado","pastagem"]:
		destino = "aves"
	elif id == "profissoes":
		destino = "pericias"
	if botoes_abas.has(destino):
		for chave in botoes_abas:
			botoes_abas[chave].set_pressed_no_signal(chave == destino)

func _limpa() -> void:
	for c in corpo.get_children():
		corpo.remove_child(c)          # sai da arvore na hora: nomes dos novos botoes nao colidem com os antigos
		c.queue_free()

## Uma gravação ao sair do editor preserva o conjunto de toques mesmo se o
## Android suspender a atividade antes da próxima notificação do jogo.
func _guardar_caminhos() -> bool:
	if not caminhos_alterados or not gravar_caminhos.is_valid():
		return true
	if not gravar_caminhos.call():
		status.text = "Falha ao salvar os caminhos. Tente sair de novo."
		return false
	caminhos_alterados = false
	return true

func _ir(id: String) -> void:
	if aba=="caminhos" and id!=aba and not _guardar_caminhos():
		return
	if aba == "cancoes" and id != aba:
		_parar_cancao()
	if id != "ria":
		confirmar_flor = false
	if id in ["rotas","trilhas_ilha"] and aba not in ["mares","redes","secador","queijaria","trilhas_ilha","rotas"]:
		_origem_rotas = "mapa" if aba == "mapa" else "planejar"
	aba = id
	_marcar_aba(id)
	_limpa()
	status.text = ""
	match id:
		"mochila": _mochila()
		"diario": _diario()
		"semana": preload("res://scripts/ui/diario_semana.gd").abrir(self)
		"origem": DiarioOrigem.abrir(self)
		"calendario": _calendario()
		"hoje": _hoje()
		"encontros": _encontros()
		"lar": _lar()
		"reformas": _reformas()
		"refugios": _refugios()
		"vola": _circuito(0)
		"tovo": _circuito(1)
		"colecoes": _colecoes()
		"cancoes": _cancoes()
		"memorias_lugar": _memorias_lugar()
		"vigia": _vigia()
		"correio": _correio()
		"planejar": _planejar()
		"caminhos": preload("res://scripts/ui/passagens_ui.gd").abrir(self)
		"safra": _safra()
		"pesqueiros": _pesqueiros()
		"mapa":
			var mapa := MapaIlha.new()
			corpo.add_child(mapa)
			mapa.montar(self,mapa_base)
		"trilhas_ilha": preload("res://scripts/ui/trilhas_ilha.gd").abrir(self)
		"rotas": _rotas()
		"mares": preload("res://scripts/ui/guia_mares.gd").abrir(self)
		"secador": preload("res://scripts/ui/guia_secador.gd").abrir(self)
		"queijaria": preload("res://scripts/ui/guia_queijaria.gd").abrir(self)
		"redes": preload("res://scripts/ui/guia_redes.gd").abrir(self)
		"voltas": _voltas()
		"composto": _compostagem()
		"irrigacao": _irrigacao()
		"pericias": _pericias()
		"profissoes": _profissoes()
		"amigos": _amigos()
		"presentes_mem": _presentes_mem()
		"ria": _ria()
		"visitas": _visitas()
		"familia": _familia()
		"aves": _aves()
		"pastagem": _pastagem()
		"gado": _gado()
		"opcoes": _opcoes()
	# O emulador só deve tocar na próxima aba depois de um quadro desta.
	if OS.has_feature("android") and OS.is_debug_build() and id in ["mochila","diario","colecoes","memorias_lugar","vigia"]:
		RenderingServer.frame_post_draw.connect(_confirmar_aba.bind(id), CONNECT_ONE_SHOT)

func _confirmar_aba(id: String) -> void:
	if aba == id and is_inside_tree() and corpo.is_visible_in_tree():
		if id=="vigia":
			print("ILHA_VIVA_VIGIA t=%d valor=diario"%Time.get_ticks_usec())
		else:
			print("ILHA_VIVA_PAINEL t=%d valor=%s"%[Time.get_ticks_usec(),id])

## Mochila: barra de ferramentas (a mesma do HUD) + grade paginada 12x2 de slots + painel de informacao do item selecionado (Stardew melhorado).
func _mochila() -> void:
	# --- barra de ferramentas integrada: tocar equipa (igual ao HUD)
	for i in range(Defs.TOOLS.size()):
		var idx: int = i
		var t: Button = Estilo.slot(corpo, fonte, Vector2(i * Estilo.PASSO_SLOT, 0), Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM), "ferr_" + Defs.TOOLS[i], func() -> void: _equipar.call_deferred(idx))
		_mostrar_pilha(t, _dados_ferramenta(i))
	var x_txt: float = Defs.TOOLS.size() * Estilo.PASSO_SLOT + 6.0
	# Cada nome legal (até 14 letras) tem sua própria linha, mesmo com
	# sete ferramentas e nomes largos. Não abreviar o nome da fazenda.
	Estilo.rotulo(corpo, fonte, Vector2(x_txt, 0), sim.nome, Color("ffe594")).name = "mochila_nome"
	Estilo.rotulo(corpo, fonte, Vector2(x_txt, 12), sim.fazenda).name = "mochila_fazenda"
	Estilo.rotulo(corpo, fonte, Vector2(x_txt, 24), "%d moedas  ·  Energia %d/%d" % [sim.gold, sim.energy, sim.energia_max()], Color("ccf0d1")).name = "mochila_estado"
	# Filtros e páginas não alteram o estoque. Seleção acompanha o item se a lista mudar.
	mochila_grupo = clampi(mochila_grupo, 0, MOCHILA_GRUPOS.size() - 1)
	var itens: Array = ItensUi.ids_filtrados(sim.inv, MOCHILA_GRUPOS[mochila_grupo][1])
	var idx_sel: int = itens.find(sel_item)
	if idx_sel >= 0:
		mochila_pagina = idx_sel / MOCHILA_CAP
	var recorte: Dictionary = ItensUi.recorte_pagina(itens, mochila_pagina, MOCHILA_CAP)
	mochila_pagina = int(recorte.pagina)
	var visiveis: Array = recorte.ids
	if not sel_item in visiveis:
		sel_item = String(visiveis[0]) if not visiveis.is_empty() else ""
	for i in range(MOCHILA_GRUPOS.size()):
		var g: int = i
		var filtro: Button = Estilo.botao(corpo, fonte, Vector2(i * 52, 37), Vector2(50, 22), String(MOCHILA_GRUPOS[i][0]), func() -> void: _filtrar_mochila(g), false, true)
		filtro.name = "mochila_grupo_%d" % i
		filtro.disabled = i == mochila_grupo
		if i == mochila_grupo:
			_marcar(filtro, "disabled")
	var prev: Button = Estilo.botao(corpo, fonte, Vector2(316, 37), Vector2(31, 22), "<", func() -> void: _mudar_mochila(-1), false, true)
	prev.name = "mochila_anterior"
	prev.disabled = mochila_pagina == 0
	var contador: Label = Estilo.rotulo(corpo, fonte, Vector2(348, 42), "%d/%d" % [mochila_pagina + 1, int(recorte.total)])
	contador.name = "mochila_contador"
	contador.size.x = 34
	contador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var next: Button = Estilo.botao(corpo, fonte, Vector2(383, 37), Vector2(31, 22), ">", func() -> void: _mudar_mochila(1), false, true)
	next.name = "mochila_seguinte"
	next.disabled = mochila_pagina + 1 >= int(recorte.total)
	for n in range(MOCHILA_CAP):
		var pos: Vector2 = Vector2((n % MOCHILA_COLS) * Estilo.PASSO_SLOT, 62 + (n / MOCHILA_COLS) * Estilo.PASSO_SLOT)
		if n < visiveis.size():
			var id: String = String(visiveis[n])
			var sl: Button = Estilo.slot(corpo, fonte, pos, Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM), "slot_" + id, func() -> void: _selecionar.call_deferred(id))
			_mostrar_pilha(sl, ItensUi.dados_slot(id, int(sim.inv[id]), id == sel_item))
			sl.tooltip_text = String(Defs.ITENS[id].nome)
		else:
			var vz: Button = Estilo.slot(corpo, fonte, pos, Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM), "vazio_%d" % n, func() -> void: pass)
			vz.mostrar({"vazio": true})
			vz.disabled = true
	_info_item()
	var pedido: Dictionary = sim.pedido_ativo()
	if not pedido.is_empty() and pedido.item == sel_item:
		status.text = _prazo_pedido(pedido)

## A grade usa a mesma convenção da despensa. O painel de seleção
## continua exibindo o valor integral, até os dez dígitos da pilha.
func _mostrar_pilha(slot: Button, dados: Dictionary) -> void:
	if int(dados.get("qtd",0)) > 999:
		dados.erase("qtd")
		var abreviado := Estilo.rotulo(slot, fonte, Vector2(2,20), "999+")
		abreviado.name = "abreviado"
		abreviado.size.x = 27
		abreviado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slot.mostrar(dados)

func _dados_ferramenta(i: int) -> Dictionary:
	var d: Dictionary = {"sel": i == sim.tool_idx, "icone": Art.tex("sprites/r92_uso_" + Defs.TOOLS[i]), "tecla": str(i + 1)}
	if Defs.MELHORIAS.has(Defs.TOOLS[i]):
		d["nivel"] = sim.prog.nivel_efetivo(Defs.TOOLS[i])
	if Defs.TOOLS[i] == "sementes":
		d["qtd"] = int(sim.inv.get("semente_" + sim.semente_sel, 0))
	return d

func _equipar(i: int) -> void:
	if aba != "mochila" or is_queued_for_deletion(): return
	sim.tool_idx = i
	_ir("mochila")
	status.text = {"enxada": "Enxada: ara a terra.", "regador": "Regador: rega os canteiros.", "sementes": "Sementes: planta no solo arado.", "mao": "Mão: colhe, coleta e interage.", "machado": "Machado: arranca tocos de árvores já caídas.", "picareta": "Picareta: quebra afloramentos soltos.", "foice": "Foice: ceifa capim alto, que rebrota."}.get(Defs.TOOLS[i], "")

func _selecionar(id: String) -> void:
	if aba != "mochila" or is_queued_for_deletion(): return
	sel_item = id
	_ir("mochila")

## Painel de informacao: icone/sigla grande, nome, categoria, valores e o botao de comer do item SELECIONADO.
func _info_item() -> void:
	var y0: float = 135.0
	var caixa: NinePatchRect = NinePatchRect.new()
	caixa.texture = Art.tex("ui/painel")
	for lado in ["left", "right", "top", "bottom"]:
		caixa.set("patch_margin_" + lado, 11)
	caixa.position = Vector2(0, y0)
	caixa.size = Vector2(corpo.size.x, 68)
	caixa.modulate = Color(0.68, 0.60, 0.53)
	caixa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corpo.add_child(caixa)
	if sel_item == "":
		Estilo.rotulo(corpo, fonte, Vector2(10, y0 + 8), "A mochila está vazia." if mochila_grupo == 0 else "Nenhum item neste grupo.")
		Estilo.rotulo(corpo, fonte, Vector2(10, y0 + 22), "Colha, pesque ou compre para encher." if mochila_grupo == 0 else "Escolha Todos para ver os outros itens.", Color(0.8, 0.74, 0.6))
		return
	var it: Dictionary = Defs.ITENS[sel_item]
	var grande: Button = Estilo.slot(corpo, fonte, Vector2(8, y0 + 14), Vector2(40, 40), "info_icone", func() -> void: pass)
	grande.disabled = true
	var ic: Texture2D = ItensUi.icone(sel_item)
	grande.mostrar({"icone": ic, "sigla": "" if ic != null else ItensUi.sigla(sel_item), "cor": Color(0, 0, 0, 0) if ic != null else ItensUi.cor(sel_item), "sel": false})
	var titulo := Estilo.rotulo(corpo, fonte, Vector2(56, y0 + 8), "%s  x%d" % [it.nome, int(sim.inv[sel_item])], Color(1, 0.86, 0.45))
	titulo.name = "info_titulo"
	titulo.add_theme_font_size_override("font_size", 10)
	var linha: Array = [String(ItensUi.NOMES_TIPO.get(it.tipo, ""))]
	if int(it.get("venda", 0)) > 0:
		var preco: int = sim.preco_venda(sel_item)
		linha.append("vale %d%s" % [preco, " (feira)" if preco > int(it.venda) else ""])
	var e: int = sim.energia_do_item(sel_item)
	if e > 0:
		linha.append("energia +%d" % e)
	Estilo.rotulo(corpo, fonte, Vector2(56, y0 + 23), "  ·  ".join(linha), Color("d3f1d8"))
	var d: Label = Estilo.rotulo(corpo, fonte, Vector2(56, y0 + 36), ItensUi.descricao(sel_item), Color("ffefcf"))
	if Defs.CROPS.has(sel_item):
		d.text = "Solo 80+ rende +10% na remessa."
		if sim.selecionados_em("inv", sel_item) > 0:
			d.text = "%d sel. +10%% · Normal sai antes." % sim.selecionados_em("inv", sel_item)
	d.name = "info_descricao"
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var largura: float = corpo.size.x - 56.0 - (80.0 if e > 0 else 10.0)
	d.custom_minimum_size = Vector2(largura, 0)
	d.size = Vector2(largura, 25)
	d.max_lines_visible = 2
	if e > 0:
		var item: String = sel_item
		var b: Button = Estilo.botao(corpo, fonte, Vector2(corpo.size.x - 74, y0 + 34), Vector2(66, 25), "Comer +%d" % e, func() -> void: _comer(item), false)
		b.disabled = sim.energy >= sim.energia_max()
		b.name = "comer_" + item

func _filtrar_mochila(grupo: int) -> void:
	mochila_grupo = clampi(grupo, 0, MOCHILA_GRUPOS.size() - 1)
	mochila_pagina = 0
	sel_item = ""
	_ir("mochila")

func _mudar_mochila(delta: int) -> void:
	mochila_pagina += delta
	sel_item = ""
	_ir("mochila")

func _comer(item: String) -> void:
	# O consumo ocorre no toque. Remontar a grade durante gui_input
	# removeria o botão no próprio despacho do Godot 4.6.
	var botao: Button = corpo.get_node("comer_" + item)
	if botao.disabled: return
	botao.disabled = true
	var r: Dictionary = sim.comer(item)
	_apos_comer.call_deferred(botao, r)

func _apos_comer(botao: Button, r: Dictionary) -> void:
	if not is_instance_valid(botao) or not botao.is_inside_tree() or is_queued_for_deletion():
		return
	_ir("mochila")
	status.text = ("Energia +%d" % int(r.ganho)) if r.ok else {"energia_cheia": "Energia já está cheia.", "sem_item": "Você não tem mais isso.", "nao_comestivel": "Não dá para comer."}.get(String(r.motivo), "Não deu.")

## A data é absoluta na simulação. No calendário da ilha o dia reinicia
## a cada estação. A consulta mantém o prazo inclusive na virada do ano.
func _prazo_pedido(p: Dictionary) -> String:
	var dia: int = p.prazo
	var quando := "%d de %s" % [sim.dia_da_estacao(dia), Defs.ESTACOES[sim.estacao(dia)]]
	if dia == sim.day:
		quando = "hoje, " + quando
	elif dia == sim.day + 1:
		quando = "amanhã, " + quando
	return "%s · %dx %s até %s · %d moedas" % [Moradores.DADOS[sim.dono_pedido(p)].nome, p.qtd, Defs.ITENS[p.item].nome, quando, sim.recompensa_pedido(p)]

func _ver_prazo(dia: int) -> void:
	cal_ano = sim.ano(dia)
	cal_est = sim.estacao(dia)
	cal_dia = sim.dia_da_estacao(dia)
	_ir("calendario")

## Diario: missoes ativas com progresso, total cumprido e o estado das melhorias de ferramenta.
func _diario() -> void:
	if sim.prog.stats.has("fibra_pedido") or sim.prog.stats.has("fibra_ultima"):
		status.text="Faixa de Kanto · "+sim.Fibras.pista(sim)
	var y: float = 0.0
	var ativas: Array = sim.prog.ativas(sim)
	var feitas: int = sim.prog.missoes_ok.size()
	Estilo.rotulo(corpo, fonte, Vector2(0, 5), "Objetivos   %d / %d cumpridos" % [feitas, Progresso.MISSOES.size()], Color(1, 0.86, 0.45))
	if not sim.carreira.is_empty():
		Estilo.botao(corpo,fonte,Vector2(132,0),Vector2(48,21),"Hoje",func() -> void: _ir("hoje"), false, true).name = "abrir_hoje"
		Estilo.botao(corpo, fonte, Vector2(256, 0), Vector2(70, 21), "Cartas (%d)" % sim.cartas_novas(), func() -> void: _abrir_correio(), false, true).name = "abrir_correio"
	Estilo.botao(corpo,fonte,Vector2(184,0),Vector2(68,21),"Calendário",_abrir_calendario, false, true).name = "abrir_calendario"
	Estilo.botao(corpo, fonte, Vector2(330, 0), Vector2(84, 21), "Descobertas", func() -> void: _ir("colecoes"), false, true).name = "abrir_colecoes"
	y += 24.0
	# O rodapé permanece tocável, mesmo com quatro rotas em andamento.
	var painel:=ScrollContainer.new()
	painel.name="PistasEObjetivos"
	painel.position=Vector2(0,y)
	painel.size=Vector2(corpo.size.x,136-y)
	painel.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	corpo.add_child(painel)
	var lista:=Control.new()
	lista.size.x=corpo.size.x-14
	painel.add_child(lista)
	y=0
	var pedido: Dictionary = sim.pedido_ativo()
	if not pedido.is_empty():
		var prazo := Estilo.rotulo(lista, fonte, Vector2(0,y+4), _prazo_pedido(pedido), Color("ffe598"))
		prazo.name = "diario_pedido"
		Estilo.botao(lista, fonte, Vector2(315,y), Vector2(80,21), "Ver prazo", _ver_prazo.bind(int(pedido.prazo)), false, true).name = "ver_prazo"
		y += 24
	if not sim.carreira.is_empty():
		var fio:String=sim.Primeiros.pesca(sim)
		if fio!="":
			Estilo.rotulo(lista,fonte,Vector2(0,y+4),fio,Color("a7e6ef"))
			if not sim.pesca_liberada():
				Estilo.botao(lista,fonte,Vector2(315,y),Vector2(80,21),"Achar Teo",func():
					sim.Primeiros.guiar(sim)
					fechar_menu(),false).name="achar_teo"
			y+=24
		if not sim.prog.stats.has(sim.Primeiros.OVO) or sim.ovos_prontos:
			Estilo.rotulo(lista,fonte,Vector2(0,y),sim.Primeiros.aves(sim),Color("f5d892"))
			y+=16
	var rede:int=sim.RedesTeo.fase(sim)
	if rede>0 and rede<sim.RedesTeo.FEITO:
		Estilo.rotulo(lista,fonte,Vector2(0,y),"Rede do Teo · "+sim.RedesTeo.PASSOS[rede],Color(1,0.86,0.45))
		y+=16
	if sim.prog.stats.has(sim.Natureza.VISTA):
		Estilo.rotulo(lista,fonte,Vector2(0,y),"Serra · "+sim.Natureza.trilha(sim),Color("ffda80"))
		y+=16
	if sim.prog.stats.has(sim.Natureza.VISTA) or sim.prog.stats.has("orquidea_poente") or sim.prog.stats.has("orquidea_leste") or sim.inv.get("vagem_verde",0)>0 or sim.prog.stats.has("corte_poente") or sim.prog.stats.has("corte_leste"):
		Estilo.rotulo(lista,fonte,Vector2(0,y),"Baunilha · "+sim.Natureza.V.pista(sim),Color("b8e9bc"))
		y+=16
	if sim.prog.stats.has(sim.Viveiro.ABERTURA) or sim.inv.get("salicornia",0)>0:
		Estilo.rotulo(lista,fonte,Vector2(0,y),"Mudas · "+sim.Natureza.R.pista(sim),Color("b8e9bc"))
		y+=16
	if sim.inv.get("salicornia",0)>0 or sim.prog.stats.get(sim.Natureza.ENTREGA,0)==sim.day:
		Estilo.rotulo(lista,fonte,Vector2(0,y),"Foz · "+sim.Natureza.pedido(sim),Color("abe7cc"))
		y+=16
	if ativas.is_empty() and y==0:
		Estilo.rotulo(lista, fonte, Vector2(0, y), "Sem objetivos no momento. Continue cuidando da fazenda.")
		y += 14.0
	for a in ativas:
		Estilo.rotulo(lista, fonte, Vector2(0, y), "%s   %d/%d" % [a.titulo, int(a.atual), int(a.meta)])
		y += 11.0
		var barra: ColorRect = ColorRect.new()
		barra.position = Vector2(0, y)
		barra.size = Vector2(lista.size.x, 4)
		barra.color = Color(0.17, 0.10, 0.06)
		lista.add_child(barra)
		var cheia: ColorRect = ColorRect.new()
		cheia.position = Vector2(1, y + 1)
		cheia.size = Vector2((lista.size.x - 2) * float(a.atual) / float(maxi(1, a.meta)), 2)
		cheia.color = Color(0.85, 0.7, 0.25)
		lista.add_child(cheia)
		y += 6.0
		var dica:=Estilo.rotulo(lista,fonte,Vector2(0,y),String(a.texto),Color(0.8,0.74,0.6))
		dica.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		dica.size=Vector2(lista.size.x,24)
		y += 24.0
	lista.custom_minimum_size=Vector2(corpo.size.x-14,y)
	if Progresso.Origens.guiada(sim):
		Estilo.botao(corpo,fonte,Vector2(0,143),Vector2(100,22),"Minha história",_ir.bind("origem"), false, true).name="abrir_origem"
		Estilo.rotulo(corpo,fonte,Vector2(109,149),Progresso.Origens.TITULOS[sim.avatar],Color("ffdf90"))
	var chamada: String = preload("res://scripts/ui/diario_semana.gd").chamada(sim)
	Estilo.botao(corpo,fonte,Vector2(266,143),Vector2(148,22),chamada,_ir.bind("semana"),false,true).name="abrir_semana_diario"
	var mel: Array = []
	for id in Defs.MELHORIAS.keys():
		if id=="vara" and not sim.pesca_liberada(): continue
		mel.append(String(Defs.MELHORIAS[id].niveis[sim.prog.nivel_mel(id)].nome))
	var pf: Dictionary = sim.proxima_feira()
	var quando: String = "hoje" if int(pf.dias) == 0 else ("em %d dia%s" % [int(pf.dias), "" if int(pf.dias) == 1 else "s"])
	Estilo.rotulo(corpo, fonte, Vector2(0, ALT - 56 - 36), "%s %s: +%d%% em %s" % [pf.feira.nome, quando, int(pf.feira.bonus), pf.feira.premia], Color(1, 0.86, 0.45))
	_dica(Vector2(0, ALT - 56 - 24), "Equipamento: " + ", ".join(mel))

## Consulta do calendário; apenas estado transitório do menu.
var cal_ano: int = 1
var cal_est: int = 0
var cal_dia: int = 1

func _abrir_calendario() -> void:
	cal_ano = sim.ano()
	cal_est = sim.estacao()
	cal_dia = sim.dia_da_estacao()
	_ir("calendario")

func _cal_mudar(delta: int) -> void:
	var mes := clampi((cal_ano-1)*4+cal_est+delta,0,sim.ano()*4+3)
	cal_ano = mes/4+1
	cal_est = mes%4
	cal_dia = 1
	_ir("calendario")

func _cal_selecionar(dia: int) -> void:
	cal_dia = clampi(dia,1,Defs.DIAS_ESTACAO)
	_ir("calendario")

func _cal_linha(y: int, texto: String, cor: Color = Color(0.98,0.93,0.78)) -> void:
	var l: Label = Estilo.rotulo(corpo,fonte,Vector2(0,y),texto,cor)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size.x = 412

func _calendario() -> void:
	var ouro := Color(1,0.86,0.45)
	var verde := Color(0.73,0.94,0.84)
	Estilo.rotulo(corpo,fonte,Vector2(0,3),"%s · Ano %d" % [Defs.ESTACOES[cal_est],cal_ano],ouro)
	var anterior := Estilo.botao(corpo,fonte,Vector2(174,-2),Vector2(33,19),"<",_cal_mudar.bind(-1), false, true)
	anterior.name = "cal_anterior"
	anterior.disabled = cal_ano==1 and cal_est==0
	var seguinte := Estilo.botao(corpo,fonte,Vector2(211,-2),Vector2(33,19),">",_cal_mudar.bind(1), false, true)
	seguinte.name = "cal_seguinte"
	seguinte.disabled = cal_ano==sim.ano()+1 and cal_est==3
	Estilo.botao(corpo,fonte,Vector2(248,-2),Vector2(72,19),"Hoje",_abrir_calendario, false, true).name = "cal_hoje"
	Estilo.botao(corpo,fonte,Vector2(324,-2),Vector2(88,19),"Diário",func() -> void: _ir("diario"), false, true).name = "cal_voltar"
	for col in range(7):
		Estilo.rotulo(corpo,fonte,Vector2(17+59*col,18),Defs.SEMANA[col])
	for i in range(Defs.DIAS_ESTACAO):
		var dia := i+1
		var info: Dictionary = Calendario.info(sim,Calendario.absoluto(cal_ano,cal_est,dia))
		var marcas: String = Calendario.marcas(info)
		var rotulo := str(dia) if marcas.is_empty() else "%d %s" % [dia,marcas]
		var p := Vector2((i%7)*59,30+(i/7)*25)
		var b: Button = Estilo.botao(corpo,fonte,p,Vector2(56,22),rotulo,_cal_selecionar.bind(dia), false, true)
		b.name = "cal_dia_"+str(dia)
		b.disabled = dia==cal_dia
		if b.disabled: _marcar(b, "disabled")
		var cor := verde if info.hoje else (ouro if not marcas.is_empty() else Color(0.98,0.93,0.78))
		b.add_theme_color_override("font_color",cor)
		b.add_theme_color_override("font_disabled_color",cor)
	# Todas as linhas de uma data compartilham a rolagem. Quando várias
	# oficinas e colheitas coincidem, nenhum nome vira reticências.
	var detalhe := ScrollContainer.new()
	detalhe.name = "DetalhesDaData"
	detalhe.position = Vector2(0,132)
	detalhe.size = Vector2(corpo.size.x,74)
	detalhe.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	corpo.add_child(detalhe)
	var linhas := VBoxContainer.new()
	linhas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linhas.add_theme_constant_override("separation",2)
	detalhe.add_child(linhas)
	var d: Dictionary = Calendario.info(sim,Calendario.absoluto(cal_ano,cal_est,cal_dia))
	_detalhe_data(linhas,"%s %d · %s · F Feira / A Aniv. / P Pedido / O Oficina / B Bancada" % [Defs.ESTACOES[cal_est],cal_dia,d.semana],ouro)
	if not String(d.prazo).is_empty():
		_detalhe_data(linhas,"Pedido: "+String(d.prazo),ouro)
	if not d.feira.is_empty():
		var f: Dictionary = d.feira
		_detalhe_data(linhas,"%s · %s–%s · +%d%% em %s" % [f.nome,Calendario.hora(int(f.evento.abre)),Calendario.hora(int(f.evento.fecha)),f.bonus,f.premia],verde)
	else:
		_detalhe_data(linhas,"Sem feira neste dia.")
	_detalhe_data(linhas,"Aniversários: "+(", ".join(d.aniversarios) if not d.aniversarios.is_empty() else "nenhum"))
	if not d.oficina.is_empty():
		_detalhe_data(linhas,"Oficina: "+", ".join(d.oficina))
	elif String(d.prazo).is_empty():
		_detalhe_data(linhas,"Sem prazos registrados.")
	var producao: Array=[]
	for k in d.producao:
		producao.append("%dx %s" % [int(d.producao[k]),Defs.ITENS[k].nome])
	if not producao.is_empty():
		_detalhe_data(linhas,"Bancadas: "+", ".join(producao),verde)
	_detalhe_data(linhas,"Plantio seguro com rega diária: "+(", ".join(d.seguras) if not d.seguras.is_empty() else "nenhuma cultura ao ar livre"),verde)

func _detalhe_data(linhas: VBoxContainer, texto: String, cor := Color("ffefcf")) -> void:
	var l := Estilo.rotulo(linhas, fonte, Vector2.ZERO, texto, cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _abrir_correio() -> void:
	carta_selecionada = ""
	_ir("correio")

func _correio() -> void:
	var cartas: Array = sim.correspondencias()
	Estilo.rotulo(corpo, fonte, Vector2(0,0), "Correspondência | %d nova(s)" % sim.cartas_novas(), Color(1,0.86,0.45))
	Estilo.botao(corpo, fonte, Vector2(326,0), Vector2(88,18), "Diário", func() -> void: _ir("diario"), false).name = "correio_voltar"
	if carta_selecionada != "":
		for carta in cartas:
			if String(carta.id) != carta_selecionada:
				continue
			Estilo.rotulo(corpo, fonte, Vector2(0,25), String(carta.titulo), Color(1,0.86,0.45))
			Estilo.rotulo(corpo, fonte, Vector2(0,39), "%s | Dia %d" % [carta.remetente, int(carta.dia)])
			var texto: Label = Estilo.rotulo(corpo, fonte, Vector2(0,60), "")
			texto.name = "carta_texto"
			texto.size = Vector2(410,100)
			texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			texto.text = String(carta.texto)
			if carta.remetente == "Ria":
				_campo_ria(carta.id)
			var itens: Array[String] = []
			for k in carta.get("anexo", {}):
				itens.append("%s x%d" % [Defs.ITENS[k].nome,int(carta.anexo[k])])
			if not itens.is_empty():
				Estilo.rotulo(corpo, fonte, Vector2(0,165), "Anexo recebido: " + ", ".join(itens), Color(0.65,0.95,0.65))
			Estilo.botao(corpo, fonte, Vector2(0,185), Vector2(105,18), "Todas as cartas", func() -> void: _abrir_correio(), false).name = "correio_lista"
			return
		carta_selecionada = ""
	if cartas.is_empty():
		Estilo.rotulo(corpo, fonte, Vector2(0,32), "Ainda não há correspondência. Confira após o amanhecer.")
		return
	var paginas: int = maxi(1, ceili(float(cartas.size())/5.0))
	correio_pagina = clampi(correio_pagina,0,paginas-1)
	for i in range(5):
		var idx: int = correio_pagina*5+i
		if idx >= cartas.size():
			break
		var carta: Dictionary = cartas[idx]
		var id: String = String(carta.id)
		var y: float = 27.0 + i*29.0
		Estilo.rotulo(corpo, fonte, Vector2(0,y), "%s | %s" % [carta.remetente,carta.titulo], Color(1,0.86,0.45) if not carta.lida else Color.WHITE)
		Estilo.rotulo(corpo, fonte, Vector2(0,y+12), "%s | Dia %d" % ["Lida" if carta.lida else "Nova",int(carta.dia)])
		Estilo.botao(corpo, fonte, Vector2(330,y+2), Vector2(84,20), "Reler" if carta.lida else "Ler", func() -> void: _ler_carta(id), false).name = "carta_" + id
	if paginas > 1:
		var ant: Button = Estilo.botao(corpo, fonte, Vector2(0,185), Vector2(76,18), "Anterior", func() -> void: _pagina_correio(-1), false)
		ant.disabled = correio_pagina == 0
		var prox: Button = Estilo.botao(corpo, fonte, Vector2(330,185), Vector2(84,18), "Próxima", func() -> void: _pagina_correio(1), false)
		prox.disabled = correio_pagina+1 >= paginas
		Estilo.rotulo(corpo, fonte, Vector2(180,188), "%d/%d" % [correio_pagina+1,paginas])

func _pagina_correio(delta: int) -> void:
	correio_pagina += delta
	_ir("correio")

func _ler_carta(id: String) -> void:
	var r: Dictionary = sim.ler_carta(id)
	if not r.ok:
		status.text = "Libere espaço e releia para receber o anexo." if r.motivo == "limite_quantidade" else "Correspondência indisponível."
		return
	carta_selecionada = id
	_ir("correio")
	if bool(r.nova):
		salvar_pedido.emit()

## Caderno opcional de descobertas, com grupos e paginas; sem acoes economicas.
func _colecoes() -> void:
	var st: Dictionary = sim.prog.stats
	var total: Vector2i = Colecoes.progresso(st)
	var grupo: Vector2i = Colecoes.progresso(st, colecao_grupo)
	Estilo.rotulo(corpo, fonte, Vector2(0, 2), "Descobertas   %d/%d registradas" % [total.x, total.y], Color(1, 0.86, 0.45))
	if not sim.carreira.is_empty():
		Estilo.botao(corpo,fonte,Vector2(158,0),Vector2(74,16),"Canções",_abrir_cancoes,false).name = "abrir_cancoes"
	Estilo.botao(corpo,fonte,Vector2(236,0),Vector2(84,16),"Memórias",_abrir_memorias,false, true).name = "abrir_memorias"
	Estilo.botao(corpo, fonte, Vector2(326, 0), Vector2(88, 16), "Voltar", func() -> void: _ir("diario"), false, true).name = "colecoes_voltar"
	for i in range(Colecoes.GRUPOS.size()):
		var g: int = i
		var b: Button = Estilo.botao(corpo, fonte, Vector2(i * 83, 22), Vector2(79, 18), String(Colecoes.GRUPOS[i]), func() -> void: _grupo_colecao(g), false)
		b.name = "colecao_grupo_" + str(i)
		b.disabled = i == colecao_grupo
	var entradas: Array = Colecoes.entradas(colecao_grupo, st)
	var paginas: int = maxi(1, ceili(float(entradas.size()) / COLECAO_CAP))
	colecao_pagina = clampi(colecao_pagina, 0, paginas - 1)
	Estilo.rotulo(corpo, fonte, Vector2(0, 43), "%d/%d  %s" % [grupo.x, grupo.y, Colecoes.DICAS[colecao_grupo]])
	for n in range(COLECAO_CAP):
		var idx: int = colecao_pagina * COLECAO_CAP + n
		if idx >= entradas.size():
			break
		var e: Dictionary = entradas[idx]
		var id: String = String(e.id)
		var p := Vector2((n % 2) * 208, 55 + floori(float(n) / 2.0) * 35)
		var slot: Button = Estilo.slot(corpo, fonte, p, Vector2(34, 34), "descoberta_" + id, func() -> void: pass)
		var dados: Dictionary = ItensUi.dados_slot(id, 0, false, 34) if e.visto else {"sigla": "?", "cor": Color(0.32, 0.27, 0.22)}
		slot.mostrar(dados)
		slot.disabled = true
		var nome: Label = Estilo.rotulo(corpo, fonte, p + Vector2(39, 3), String(e.nome))
		nome.size.x = 164
		nome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		Estilo.rotulo(corpo, fonte, p + Vector2(39, 16), "Registrado" if e.visto else "Não registrado", Color(0.73, 0.92, 0.59) if e.visto else Color(0.8, 0.74, 0.6))
	if paginas > 1:
		var ant: Button = Estilo.botao(corpo, fonte, Vector2(0, 195), Vector2(74, 16), "Anterior", func() -> void: _pagina_colecao(-1), false)
		ant.name = "colecoes_anterior"
		ant.disabled = colecao_pagina == 0
		var prox: Button = Estilo.botao(corpo, fonte, Vector2(340, 195), Vector2(74, 16), "Próxima", func() -> void: _pagina_colecao(1), false)
		prox.name = "colecoes_proxima"
		prox.disabled = colecao_pagina + 1 >= paginas
		Estilo.rotulo(corpo, fonte, Vector2(175, 196), "%d/%d" % [colecao_pagina + 1, paginas])

## Memórias do mapa: o diário mostra pistas, não entrega descobertas remotamente.
var memoria_escolhida := ""
var memoria_pagina := 0
const MEMORIAS_CAP := 8

func _abrir_memorias() -> void:
	memoria_pagina = 0
	_voltar_memorias()

func _voltar_memorias() -> void:
	memoria_escolhida = ""
	_ir("memorias_lugar")

func _pagina_memoria(delta: int) -> void:
	memoria_pagina += delta
	_ir("memorias_lugar")

func _selecionar_memoria(id: String) -> void:
	if not MemoriasLugar.ler(sim.prog.stats,id).is_empty():
		memoria_escolhida = id
		_ir("memorias_lugar")

func _ir_vigia() -> void:
	sim.guia.marcar(sim,sim.Vigia.POSTO+Vector2i.DOWN,"Vigia","Mão para cima")
	fechar_menu()
	if OS.has_feature("android") and OS.is_debug_build() and sim.guia.distancias.has(sim.celula()):
		print("ILHA_VIVA_VIGIA t=%d valor=rota"%Time.get_ticks_usec())

func _vigia() -> void:
	var st:Dictionary=sim.prog.stats
	var v=sim.Vigia
	var cor:=Color(1,0.86,0.45)
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Vigia das correntes · "+("alta" if sim.Mares.alta(sim) else "baixa"),cor)
	Estilo.botao(corpo,fonte,Vector2(326,0),Vector2(88,18),"Memórias",_voltar_memorias,false, true).name="vigia_voltar"
	var dica:=Estilo.rotulo(corpo,fonte,Vector2(0,23),v.pista(sim),Color(0.73,0.94,0.84))
	dica.size=Vector2(410,32)
	dica.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var passos:=[
		[st.has(v.INICIO),"Três placas · Mão para cima na baixa (6–12h ou após 18h)"],
		[st.has(v.OBRA),"Outro dia · Bento precisa de 2 madeiras e 1 aloe"],
		[st.has(v.ALTA),"Após a obra · anote a alta na mesa (12–18h)"],
		[v.entrega(st),"Mesa pronta · entregue peixe seco na Casa das Redes"],
		[st.has(v.FIM),"Teo · abra o livro para todos os barcos"]]
	for i in passos.size():
		Estilo.rotulo(corpo,fonte,Vector2(0,54+16*i),("Feito   " if passos[i][0] else "  %d     "%(i+1))+passos[i][1],cor if passos[i][0] else Color.WHITE)
	var ajuda:="Casa das Redes · 2 madeiras, 1 pedra e uma noite."
	if sim.Redes.estado(sim)!="terreno":
		ajuda="Mão no secador à esquerda · deixe um peixe por uma noite."
	if not sim.pesca_liberada():
		ajuda="Fale com Teo a partir do dia 2 para receber a vara."
	Estilo.rotulo(corpo,fonte,Vector2(0,141),ajuda)
	Estilo.botao(corpo,fonte,Vector2(0,170),Vector2(112,23),"Ir à Vigia",_ir_vigia,false).name="vigia_rota"
	Estilo.botao(corpo,fonte,Vector2(118,170),Vector2(148,23),"Casa das Redes",_guiar.bind("casa_redes"),false)
	Estilo.botao(corpo,fonte,Vector2(272,170),Vector2(122,23),"Baixio",_guiar.bind("baixio"),false)

func _memorias_lugar() -> void:
	var ouro := Color(1,0.86,0.45)
	var verde := Color(0.73,0.94,0.84)
	var st: Dictionary = sim.prog.stats
	var nota: Dictionary = MemoriasLugar.ler(st,memoria_escolhida)
	if not nota.is_empty():
		Estilo.rotulo(corpo,fonte,Vector2.ZERO,String(nota.titulo),ouro)
		Estilo.botao(corpo,fonte,Vector2(326,0),Vector2(88,18),"Memórias",_voltar_memorias,false).name = "memorias_lista"
		var d: int = int(nota.dia)
		Estilo.rotulo(corpo,fonte,Vector2(0,27),"Anotada em %s %d · ano %d" % [Defs.ESTACOES[sim.estacao(d)],sim.dia_da_estacao(d),sim.ano(d)],verde)
		var texto: Label = Estilo.rotulo(corpo,fonte,Vector2(0,51),"")
		texto.name = "memoria_texto"
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto.size = Vector2(410,107)
		texto.text = String(nota.texto)
		Estilo.botao(corpo,fonte,Vector2(0,173),Vector2(150,23),"Seguir pista",_guiar.bind(String(nota.destino)),false).name = "memoria_rota"
		return
	var ponta:int=sim.PontaCosta.lidas(st)
	var lidas:int=MemoriasLugar.total(st)
	var total:int=MemoriasLugar.NOTAS.size()
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Memórias %d/%d · Ilha %d/%d · Ponta %d/3"%[lidas,total,lidas-ponta,total-3,ponta],ouro)
	Estilo.botao(corpo,fonte,Vector2(252,0),Vector2(67,18),"Vigia",_ir.bind("vigia"),false, true).name="vigia_abrir"
	Estilo.botao(corpo,fonte,Vector2(326,0),Vector2(88,18),"Descobertas",func() -> void: _ir("colecoes"),false, true).name = "memorias_voltar"
	var recorte: Dictionary = ItensUi.recorte_pagina(MemoriasLugar.NOTAS.keys(),memoria_pagina,MEMORIAS_CAP)
	memoria_pagina = int(recorte.pagina)
	var y: int = 24
	for id in recorte.ids:
		var n: Dictionary = MemoriasLugar.NOTAS[id]
		var feita: bool = not MemoriasLugar.pendente(st,String(id))
		var l: Label = Estilo.rotulo(corpo,fonte,Vector2(0,y+4),String(n.titulo) if feita else "? · "+String(n.pista),verde if feita else Color(0.8,0.74,0.6))
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.size.x = 310
		var b: Button = Estilo.botao(corpo,fonte,Vector2(326,y),Vector2(88,18),"Ler" if feita else "Falta",_selecionar_memoria.bind(String(id)),false)
		b.name = "memoria_"+String(id)
		b.disabled = not feita
		y += 20
	Estilo.rotulo(corpo,fonte,Vector2(0,188),"Pág. %d/%d · Observe com a mão livre." % [memoria_pagina+1,int(recorte.total)],ouro)
	var anterior: Button = Estilo.botao(corpo,fonte,Vector2(236,186),Vector2(84,18),"Anterior",_pagina_memoria.bind(-1),false)
	anterior.name = "memorias_anterior"
	anterior.disabled = memoria_pagina == 0
	var proxima: Button = Estilo.botao(corpo,fonte,Vector2(326,186),Vector2(88,18),"Próxima",_pagina_memoria.bind(1),false)
	proxima.name = "memorias_proxima"
	proxima.disabled = memoria_pagina+1 >= int(recorte.total)

func _grupo_colecao(id: int) -> void:
	colecao_grupo = clampi(id, 0, Colecoes.GRUPOS.size() - 1)
	colecao_pagina = 0
	_ir("colecoes")

func _pagina_colecao(delta: int) -> void:
	colecao_pagina += delta
	_ir("colecoes")

## Calendario agricola, previsao de sete dias e risco sazonal de cada cultura.
const Manejo = preload("res://scripts/sim/manejo_solo.gd")

func _voltas() -> void:
	const V = preload("res://scripts/sim/voltas_estacao.gd")
	var e: int = sim.estacao()
	var v: Dictionary = V.VOLTAS[e]
	var st: Dictionary = sim.prog.stats
	var ouro := Color(1,0.86,0.45)
	var verde := Color(0.73,0.94,0.84)
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Voltas da ilha   ·   "+sim.data_texto(),ouro)
	Estilo.rotulo(corpo,fonte,Vector2(0,17),V.progresso(sim)+"   ·   "+V.PREMIOS[e],verde)
	for i in 3:
		var feito := V.mesma(int(st.get(v.pontos[i],0)),sim.day)
		Estilo.rotulo(corpo,fonte,Vector2(0,39+i*17),("Feito    " if feito else "Falta    ")+V.TAREFAS[e][i],verde if feito else Color.WHITE)
	var dicas := ["Regue o nabo por quatro dias. Alimente as aves antes de dormir.",
		"A cozinha abre das 8h às 18h, exceto em dias de feira.",
		"Procure a cerca do pasto, o tamarindo da vila e o pomar do Vale.",
		"No gelo, vá à Nascente da vila ou à correnteza no nordeste da Mata."]
	Estilo.rotulo(corpo,fonte,Vector2(0,93),dicas[e])
	Estilo.rotulo(corpo,fonte,Vector2(0,109),"Converse no balcão antes da próxima estação. Os selos ficam.")
	Estilo.rotulo(corpo,fonte,Vector2(0,130),"Selos  %d/4    " % V.selos(st)+"    ".join(PackedStringArray(_nomes_selos())),ouro)
	Estilo.rotulo(corpo,fonte,Vector2(0,147),"Medida pronta · 7 rações por trio na praça." if st.has(V.MEDIDA) else "Com os quatro selos, use o torno da oficina para ganhar mais ração.")
	Estilo.botao(corpo,fonte,Vector2(0,174),Vector2(120,22),"Ir à "+v.local,func() -> void: _guiar(v.local),false)
	Estilo.botao(corpo,fonte,Vector2(150,174),Vector2(110,22),"Rotas",func() -> void: _ir("rotas"),false)
	Estilo.botao(corpo,fonte,Vector2(300,174),Vector2(110,22),"Voltar",func() -> void: _ir("planejar"),false)

func _nomes_selos() -> Array:
	var nomes := []
	for e in sim.Voltas.VOLTAS:
		if sim.prog.stats.has(sim.Voltas.VOLTAS[e].marca):
			nomes.append(Defs.ESTACOES[e])
	return nomes

func _planejar() -> void:
	Estilo.botao(corpo,fonte,Vector2(155,-4),Vector2(68,16),"Voltas",func() -> void: _ir("voltas"),false).name = "abrir_voltas"
	Estilo.botao(corpo,fonte,Vector2(230,-4),Vector2(86,16),"Rotas",func() -> void: _ir("rotas"),false,true).name = "abrir_rotas"
	Estilo.botao(corpo,fonte,Vector2(324,-4),Vector2(84,16),"Pesca",func() -> void: _ir("pesqueiros"),false).name = "abrir_pesca"
	var destaque := Color(1, 0.86, 0.45)
	Estilo.rotulo(corpo, fonte, Vector2(0, 0), "Previsão: próximos 7 dias", destaque)
	var semana: Array = sim.previsao_semana()
	var climas := {"sol": "Sol", "nublado": "Nublado", "chuva": "Chuva", "neve": "Neve"}
	for i in range(semana.size()):
		var d: Dictionary = semana[i]
		var x: float = i * 59.0
		Estilo.rotulo(corpo, fonte, Vector2(x, 14), "%s %d %s" % [d.semana, int(d.dia_estacao), String(Defs.ESTACOES[int(d.estacao)]).substr(0, 3)])
		var cor: Color = Color(0.65, 0.85, 1.0) if d.clima == "chuva" or d.clima == "neve" else Color.WHITE
		Estilo.rotulo(corpo, fonte, Vector2(x, 27), String(climas.get(d.clima, d.clima)), cor)
	var r: Dictionary = sim.resumo_lavoura()
	Estilo.rotulo(corpo, fonte, Vector2(0, 44), "Hoje: %s | restam %d dias" % [sim.data_texto(), Defs.DIAS_ESTACAO - sim.dia_da_estacao()], destaque)
	Estilo.botao(corpo,fonte,Vector2(218,41),Vector2(76,16),"Caminhos",func() -> void: _ir("caminhos"),false,true).name="abrir_caminhos"
	Estilo.botao(corpo,fonte,Vector2(300,41),Vector2(112,16),"Prever colheitas",_abrir_safra,false).name="abrir_safra"
	Estilo.rotulo(corpo, fonte, Vector2(0, 57), "Plantadas: %d  |  Maduras: %d  |  Regar: %d  |  Livres: %d" % [r.plantadas, r.maduras, r.regar, r.livres])
	Estilo.rotulo(corpo, fonte, Vector2(0, 69), "Solo bem cuidado: %d  |  Plantas já úmidas: %d" % [r.solo_bem_cuidado, r.umidas], Color(0.65, 0.95, 0.65))
	Estilo.rotulo(corpo, fonte, Vector2(0, 83), "Plantio hoje: estimativa com rega diária, sem adubo", destaque)
	var alvo: Dictionary = sim.soil.get(sim.alvo(), {}) if sim.loc == "fazenda" else {}
	var livre: bool = alvo.get("lavrado",false) and alvo.get("cultura","") == ""
	var dica := "Mire um canteiro livre para comparar."
	if livre:
		dica = "Solo %d | Adubo na mochila: %d" % [Manejo.saude(alvo),sim.inv.get("adubo",0)]
	Estilo.rotulo(corpo, fonte, Vector2(246,83), dica, destaque)
	var culturas: Array = Defs.CROPS.keys()
	var paginas: int = maxi(1, ceili(float(culturas.size()) / PLANEJAMENTO_CAP))
	planejamento_pagina = clampi(planejamento_pagina, 0, paginas - 1)
	var inicio: int = planejamento_pagina * PLANEJAMENTO_CAP
	for i in range(inicio, mini(inicio + PLANEJAMENTO_CAP, culturas.size())):
		var id: String = String(culturas[i])
		var plano: Dictionary = sim.previsao_plantio(id)
		var y: float = 99.0 + (i - inicio) * 27.0
		Estilo.rotulo(corpo, fonte, Vector2(0, y), "%s | %d noites | sementes: %d" % [Defs.CROPS[id].nome, plano.noites, plano.sementes])
		var msg: String
		var cor: Color
		match String(plano.estado):
			"seguro":
				var dia: int = int(plano.colheita_dia)
				msg = "Colheita a partir de %s %d, ano %d" % [Defs.ESTACOES[sim.estacao(dia)], sim.dia_da_estacao(dia), sim.ano(dia)]
				cor = Color(0.65, 0.95, 0.65)
			"risco_estacao":
				msg = "Risco: não amadurece antes da mudança de estação."
				cor = Color(1.0, 0.72, 0.55)
			_:
				msg = "Fora de época para plantar."
				cor = Color(1.0, 0.72, 0.55)
		Estilo.rotulo(corpo, fonte, Vector2(0, y + 12), msg, cor)
		if livre and plano.estado == "seguro":
			var p := Manejo.planejar(alvo,id,sim.prog.stats.has(Campo.ROTACAO))
			var custo := "Repetir" if p.perda == 8 else "Colher"
			Estilo.rotulo(corpo, fonte, Vector2(246,y), "Rotação preserva o solo" if p.perda == 0 else "%s: -%d de solo" % [custo,p.perda])
			var grau := "Sem seleção neste ciclo"
			if p.possivel:
				grau = "+10%%: %d adubo(s), %d noites" % [p.doses,p.noites]
			Estilo.rotulo(corpo, fonte, Vector2(246,y+12), grau, cor)
	if paginas > 1:
		var anterior: Button = Estilo.botao(corpo, fonte, Vector2(0, 181), Vector2(68, 16), "Anterior", func() -> void: _mudar_planejamento(-1), false)
		anterior.disabled = planejamento_pagina == 0
		Estilo.rotulo(corpo, fonte, Vector2(80, 184), "%d / %d" % [planejamento_pagina + 1, paginas])
		var proxima: Button = Estilo.botao(corpo, fonte, Vector2(140, 181), Vector2(68, 16), "Próxima", func() -> void: _mudar_planejamento(1), false)
		proxima.disabled = planejamento_pagina + 1 >= paginas

	Estilo.botao(corpo, fonte, Vector2(213, 181), Vector2(73, 18), "Irrigação", func() -> void: _ir("irrigacao"), false).name = "abrir_irrigacao"
	Estilo.botao(corpo, fonte, Vector2(290, 181), Vector2(116, 18), "Compostagem", func() -> void: _ir("composto"), false).name = "abrir_composto"

## Agenda de resultados concretos, não apenas simulação de sementes novas.
var safra_dia: int=0
func _abrir_safra() -> void:
	safra_dia=0
	_ir("safra")
func _selecionar_safra(i: int) -> void:
	safra_dia=clampi(i,0,Safra.HORIZONTE)
	_ir("safra")
func _safra() -> void:
	var ouro:=Color(1,0.86,0.45)
	var verde:=Color(0.73,0.94,0.84)
	var p: Dictionary=Safra.consultar(sim)
	Estilo.rotulo(corpo,fonte,Vector2(0,0),"Colheitas e produção · 7 dias",ouro)
	Estilo.botao(corpo,fonte,Vector2(322,0),Vector2(90,16),"Planejar",_ir.bind("planejar"),false).name="safra_voltar"
	_cal_linha(15,"Hoje: %d plantadas · %d pedem rega. Sem novos plantios ou adubos." % [p.plantadas,p.regar])
	var xs: Array=[92,153,218,280,345]
	var titulos: Array=["C/ rega","S/ rega","Vasos","Eclosão","Produtos"]
	for j in range(xs.size()):
		Estilo.rotulo(corpo,fonte,Vector2(xs[j],28),titulos[j],ouro)
	for i in range(p.dias.size()):
		var d: Dictionary=p.dias[i]
		var y: int=40+i*14
		var data: int=int(d.data)
		var nome: String="Hoje" if i==0 else "%s %d" % [Defs.ESTACOES[sim.estacao(data)].substr(0,3),sim.dia_da_estacao(data)]
		var b: Button=Estilo.botao(corpo,fonte,Vector2(0,y),Vector2(76,13),nome,_selecionar_safra.bind(i),false)
		b.name="safra_dia_"+str(i)
		b.disabled=i==safra_dia
		var numeros: Array=[Safra.total(d.manual.prontas),Safra.total(d.auto.prontas),Safra.total(d.vasos),d.nascimentos,Safra.total(d.produtos)]
		for j in range(xs.size()):
			Estilo.rotulo(corpo,fonte,Vector2(xs[j]+9,y+1),str(numeros[j]),verde if int(numeros[j])>0 else Color(0.75,0.72,0.62))
	var detalhe: Dictionary=p.dias[safra_dia]
	_cal_linha(153,"C/ rega: "+Safra.nomes(detalhe.manual.prontas)+" | S/ rega: "+Safra.nomes(detalhe.auto.prontas),verde)
	_cal_linha(165,"Perdas por estação (rega / sem rega): %d / %d" % [Safra.total(detalhe.manual.perdidas),Safra.total(detalhe.auto.perdidas)])
	var l: Label=Estilo.rotulo(corpo,fonte,Vector2(0,177),"Vasos: "+Safra.nomes(detalhe.vasos)+" | Produtos: "+Safra.nomes(detalhe.produtos))
	l.name="safra_detalhe_vasos"
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size.x=412
	_cal_linha(190,"Após 7 dias, ainda crescendo: %d / %d. S/ rega inclui chuva e irrigação." % [p.pendentes_manual,p.pendentes_auto])

## Ficha do bando, sem substituir o manejo coletivo.
## Os botões do corpo reconstroem a página. Aguardar o fim do toque antes
## de retirar o controle da árvore, inclusive ao confirmar uma mamada.
func _estado_racao(especie:String, alimentada:bool, y:float) -> void:
	var estado:=TextureRect.new()
	estado.texture=Art.tex("sprites/r92_manejo_"+especie+("_ok" if alimentada else "_saco"))
	estado.position=Vector2(0,y)
	estado.mouse_filter=Control.MOUSE_FILTER_IGNORE
	corpo.add_child(estado)

func _aves() -> void:
	Estilo.botao(corpo,fonte,Vector2(0,159),Vector2(94,16),"Pastagem",_ir.bind("pastagem"),false, true).name="abrir_pastagem"
	Estilo.botao(corpo, fonte, Vector2(314, 0), Vector2(100, 18), "Ver zebus", func() -> void: _ir("gado"), false, true).name = "abrir_gado"
	var lista: Array = sim.status_aves()
	var paginas: int = maxi(1, ceili(float(lista.size()) / 4.0))
	aves_pagina = clampi(aves_pagina, 0, paginas - 1)
	var crias: Dictionary = sim.status_crias()
	var ocupadas: int = sim.galinhas + int(crias.pintos) + int(crias.chocando) + int(sim.entregas.get("galinha", 0))
	Estilo.rotulo(corpo, fonte, Vector2(0, 0), "Aves: %d/%d vagas | Adultas: %d/%d alimentadas" % [ocupadas, sim.vagas_galinheiro, sim.alimentadas, sim.galinhas], Color(1, 0.86, 0.45))
	var resumo := "Ninho · vínculo 12, bem-estar 50, carinho e ração reduzem uma noite."
	if sim.incubacao() < Defs.DIAS_CHOCAR:
		resumo = "Ninho acolhido · o próximo ovo choca em três noites."
	if sim.carreira.is_empty():
		resumo = "Cuidado opcional. Aproxime-se do galinheiro para interagir."
	if int(crias.pintos) > 0 or int(crias.chocando) > 0:
		resumo = "Chocando: %d | Pintos: %d" % [crias.chocando, crias.pintos]
		if int(crias.chocando)>0 and int(crias.pintos)==0:
			resumo += " · eclosão em %d noite(s)" % sim.chocando.min()
		if bool(crias.nutricao_ativa) and int(crias.pintos) > 0:
			resumo += " (%d alimentados), crescem em %d noite(s) com ração" % [crias.alimentados, crias.noites_ate_adulto]
	if int(sim.entregas.get("galinha",0)) > 0:
		resumo = "Chegam amanhã ao galinheiro · %d   |   Ninho %d   |   Pintos %d" % [sim.entregas.galinha,crias.chocando,crias.pintos]
	elif lista.is_empty() and crias.chocando == 0 and crias.pintos == 0:
		resumo = "Galinha na mercearia da Lúcia · %d moedas. Leve ração." % sim.previa_animal("galinha").preco
	Estilo.rotulo(corpo, fonte, Vector2(0, 13), resumo)
	var inicio: int = aves_pagina * 4
	for i in range(inicio, mini(inicio + 4, lista.size())):
		var a: Dictionary = lista[i]
		var id: int = int(a.id)
		var y: float = 31.0 + (i - inicio) * 34.0
		_estado_racao("galinha",a.alimentada,y)
		Estilo.rotulo(corpo, fonte, Vector2(26, y), "%s | %s | %d d. adulta | %s" % [a.nome, a.perfil, a.dias, a.rotina], Color(1, 0.86, 0.45))
		Estilo.rotulo(corpo, fonte, Vector2(26, y + 13), "%s | Bem-estar %d/100 | Vínculo %d/100" % ["Alimentada" if a.alimentada else "Aguarda ração", a.bem_estar, a.vinculo])
		var bt: Button = Estilo.botao(corpo, fonte, Vector2(316, y + 3), Vector2(94, 20), "Cuidar", func() -> void: _cuidar_ave(id), false, true)
		bt.name = "cuidar_ave_%d" % id
		bt.disabled = not bool(a.pode_cuidar)
	if paginas > 1:
		var anterior: Button = Estilo.botao(corpo, fonte, Vector2(0, 176), Vector2(68, 18), "Anterior", func() -> void: _pagina_aves(-1), false, true)
		anterior.disabled = aves_pagina == 0
		Estilo.rotulo(corpo, fonte, Vector2(80, 179), "%d / %d" % [aves_pagina + 1, paginas])
		var proxima: Button = Estilo.botao(corpo, fonte, Vector2(140, 176), Vector2(68, 18), "Próxima", func() -> void: _pagina_aves(1), false, true)
		proxima.disabled = aves_pagina + 1 >= paginas

	if not sim.carreira.is_empty():
		var st: Dictionary = sim.prog.stats
		if not st.has(Divisoria.KIT):
			_dica(Vector2(218,180),"Cocho: sirva Bento e fale na oficina.")
		else:
			var rot := "Instalar divisória"
			if st.has(Divisoria.INSTALADA):
				rot = "Prioridade: pintos" if Divisoria.crias_primeiro(sim) else "Prioridade: adultas"
			var pode := Divisoria.perto(sim)
			var bt := Estilo.botao(corpo,fonte,Vector2(218,174),Vector2(192,21),rot+(" · Trocar" if pode and st.has(Divisoria.INSTALADA) else ("" if pode else " · Na porta")), _ajustar_cocho,false, true)
			bt.disabled = not pode
			bt.name = "ajustar_cocho"

## A tela escolhe o regime de manejo, não alimenta animais remotamente.
func _pastagem() -> void:
	var r: Dictionary=Pastagem.ficha(sim)
	var ouro:=Color(1,0.86,0.45)
	var verde:=Color(0.73,0.94,0.84)
	Estilo.rotulo(corpo,fonte,Vector2(0,0),"Pastagem da propriedade",ouro)
	Estilo.botao(corpo,fonte,Vector2(228,0),Vector2(88,18),"Galinhas",_ir.bind("aves"),false, true)
	Estilo.botao(corpo,fonte,Vector2(322,0),Vector2(90,18),"Zebus",_ir.bind("gado"),false, true)
	if not r.liberada:
		_cal_linha(31,"Vola ensina a recuperar o capim após a ronda de cinco postos.",ouro)
		_cal_linha(48,"Conclua o circuito em Planejar > Rotas > Vola e Tovo.")
		Estilo.botao(corpo,fonte,Vector2(0,79),Vector2(145,22),"Ver rotas",_ir.bind("rotas"),false, true)
		return
	_cal_linha(30,"Terreiro das galinhas: %d/%d touceiras disponíveis." % [r.aves,r.total_aves],verde)
	_cal_linha(45,"Campina dos zebus: %d/%d touceiras disponíveis." % [r.zebu,r.total_zebu],verde)
	_cal_linha(60,"Rações ainda necessárias hoje: %d | Mochila: %d | Silo: %d" % [r.pendentes,sim.inv.get("racao",0),sim.silo])
	_cal_linha(75,"Uma porção por touceira. Galinha adulta: 1. Zebu: 2.")
	_cal_linha(90,"A foice disputa o mesmo capim. Rebrota em seis dias.")
	_cal_linha(105,"Animais só comem perto do capim, durante a rotina de pasto.")
	_cal_linha(120,"Sem pastagem no inverno, chuva, neve, noite ou calor forte do zebu.")
	_cal_linha(135,"Pintos e bezerra ainda exigem seu manejo próprio.")
	_cal_linha(150,"Porções comidas no pasto desde a liberação: %d" % r.consumidas)
	Estilo.botao(corpo,fonte,Vector2(0,172),Vector2(166,23),"Suspender pastagem" if r.ativa else "Permitir pastagem",_alternar_pastagem,false, true).name="alternar_pastagem"
	Estilo.rotulo(corpo,fonte,Vector2(181,179),"Ativa" if r.ativa else "Suspensa",verde if r.ativa else ouro)

func _alternar_pastagem() -> void:
	if Pastagem.alternar(sim):
		_ir("pastagem")
		salvar_pedido.emit()

func _ajustar_cocho() -> void:
	var ok := Divisoria.ajustar(sim)
	_ir("aves")
	status.text = "Vale para as próximas porções da mochila e do silo." if ok else "Fique diante da porta do galinheiro."

## Manejo leiteiro: consulta e acao fisica explicitamente separadas.
const Bercario = preload("res://scripts/sim/bercario.gd")
func _gado() -> void:
	Estilo.botao(corpo,fonte,Vector2(216,0),Vector2(94,18),"Pastagem",_ir.bind("pastagem"),false, true).name="gado_pastagem"
	var r: Dictionary = sim.status_gado()
	var ouro := Color(1, 0.86, 0.45)
	var verde := Color(0.65, 0.95, 0.65)
	Estilo.rotulo(corpo, fonte, Vector2(0, 0), "Zebus: %d/%d | Encomendados: %d" % [r.animais.size(), r.vagas, r.encomendados], ouro)
	Estilo.botao(corpo, fonte, Vector2(314, 0), Vector2(100, 18), "Ver galinhas", func() -> void: _ir("aves"), false, true).name = "voltar_aves"
	if int(r.vagas) == 0:
		Estilo.rotulo(corpo, fonte, Vector2(0, 26), "Construa o celeiro em um dos lotes do sul.")
		Estilo.rotulo(corpo, fonte, Vector2(0, 42), "Depois encomende zebus leiteiros na mercearia.")
		return
	Estilo.rotulo(corpo, fonte, Vector2(0, 25), "Ração: %d na mochila | Silo: %d/%d" % [r.racao_mochila, r.silo, r.silo_cap])
	Estilo.rotulo(corpo, fonte, Vector2(0, 40), "Consumo do rebanho e aves: %d/dia | Estoque: %s" % [r.racao_diaria, ("%d dias" % int(r.dias_racao)) if int(r.dias_racao) >= 0 else "sem consumo"])
	Estilo.rotulo(corpo, fonte, Vector2(0, 55), "Leite pronto: %d | Ração ainda necessária hoje: %d" % [r.leite_pronto, r.faltam_racao], verde)
	if r.animais.is_empty():
		var dica := "Encomende com Lúcia · %d moedas. Entrega amanhã." % sim.previa_animal("zebu").preco
		if r.encomendados > 0:
			dica = "Chegam amanhã ao celeiro · %d. De dia, procure na campina leste." % r.encomendados
		Estilo.rotulo(corpo, fonte, Vector2(0, 78), dica)
		return
	for i in range(r.animais.size()):
		var a: Dictionary = r.animais[i]
		var id: int = int(a.id)
		var y: float = 76.0 + float(i) * 44.0
		_estado_racao("zebu",a.alimentada,y)
		Estilo.rotulo(corpo, fonte, Vector2(26, y), "%s | Afeto %d/10 | Leite %d" % [a.nome, a.afeto, a.leite], ouro)
		Estilo.rotulo(corpo, fonte, Vector2(26, y + 12), "%s | %s | %s" % ["Alimentada" if a.alimentada else "Precisa de ração", "Escovada" if a.escovada else "Sem escovação", a.rotina])
		var c: Vector2i = a.celula
		var local := "Local não identificado"
		if c.x >= 0:
			local = "%s (%d, %d)" % [sim.rebanho.local_do_animal(c), c.x + 1, c.y + 1]
		if int(a.bem_estar) >= 0:
			local = "%s | Bem-estar %d/100" % [local, a.bem_estar]
		Estilo.rotulo(corpo, fonte, Vector2(26, y + 24), local)
		if int(a.bem_estar) >= 0:
			# Previsão considera o estado de cuidado atual e espaço de armazenamento.
			Estilo.rotulo(corpo, fonte, Vector2(220, y), "Amanhã +%d" % int(a.novo_leite), verde)
		var ctx: Dictionary = sim.contexto()
		var alvo: bool = int(ctx.get("zebu", -1)) == id
		var rot: String = {"alimentar_zebu": "Alimentar", "escovar_zebu": "Escovar", "ordenhar_zebu": "Ordenhar"}.get(String(ctx.get("tipo", "")), "Cuidar") if alvo else "Aproxime-se"
		var b: Button = Estilo.botao(corpo, fonte, Vector2(310, y + 4), Vector2(104, 20), rot, func() -> void: _manejar_zebu(id), false, true)
		b.name = "manejar_zebu_%d" % id
		b.disabled = not alvo or not bool(ctx.get("ok", false))
	var cria := Bercario.ficha(sim)
	if cria.texto!="":
		Estilo.rotulo(corpo,fonte,Vector2(0,153),cria.texto,ouro)
		if cria.acao!="":
			Estilo.botao(corpo,fonte,Vector2(294,147),Vector2(120,24),cria.acao,_criar_zebu.bind(cria.acao),false, true).name = "bercario"
	Estilo.rotulo(corpo, fonte, Vector2(0, 172), "Use a mão livre diante do animal para cuidar.")
	Estilo.rotulo(corpo, fonte, Vector2(0, 186), "2 leites + 1 dia na Casa de Beneficiamento = queijo.")

func _criar_zebu(acao: String) -> void:
	if Bercario.agir(sim,acao):
		_ir("gado")
		salvar_pedido.emit()

func _manejar_zebu(id: int) -> void:
	var r: Dictionary = sim.manejar_zebu(id)
	_ir("gado")
	status.text = "Manejo realizado." if r.ok else "Aproxime-se do animal."

func _pagina_aves(delta: int) -> void:
	aves_pagina += delta
	_ir("aves")

func _cuidar_ave(id: int) -> void:
	var r: Dictionary = sim.cuidar_ave(id)
	_ir("aves")
	status.text = "Vínculo fortalecido." if r.ok else "Cuidado indisponível."

## Configuracao localizada, sem agua magica ou rega instantanea.
func _irrigacao() -> void:
	var r: Dictionary = sim.status_irrigacao()
	Estilo.rotulo(corpo, fonte, Vector2(0, 0), "Irrigação da fazenda", Color(1, 0.86, 0.45))
	if int(r.nivel) == 0:
		Estilo.rotulo(corpo, fonte, Vector2(0, 24), "Compre a rede de gotejo no catálogo (agricultura 3).")
	else:
		Estilo.rotulo(corpo, fonte, Vector2(0, 20), "Reservatório: %d / %d unidades de água" % [r.agua, r.cap])
		Estilo.rotulo(corpo, fonte, Vector2(0, 34), "Área: %d x %d | até %d regas ao amanhecer" % [r.lado, r.lado, r.limite])
		var area: String = "Nenhum centro definido." if int(r.centro[0]) < 0 else "Centro (%d, %d) | %d canteiros na área" % [int(r.centro[0]) + 1, int(r.centro[1]) + 1, int(r.cobertura)]
		Estilo.rotulo(corpo, fonte, Vector2(0, 48), area)
		Estilo.rotulo(corpo, fonte, Vector2(0, 62), "Regadas hoje: %d" % int(r.regadas), Color(0.65, 0.95, 0.65))
		Estilo.rotulo(corpo, fonte, Vector2(0, 82), "Molha somente culturas em crescimento que precisam de água.")
		Estilo.rotulo(corpo, fonte, Vector2(0, 96), "Pausa na chuva, neve ou inverno; não usa água do regador.")
		Estilo.rotulo(corpo, fonte, Vector2(0, 112), "Olhe para um canteiro para definir o centro da área.")
		var marcar: Button = Estilo.botao(corpo, fonte, Vector2(0, 126), Vector2(118, 20), "Definir centro", func() -> void: _acao_irrigacao(false), false)
		marcar.name = "marcar_irrigacao"
		marcar.disabled = not bool(r.pode_marcar)
		var abastecer: Button = Estilo.botao(corpo, fonte, Vector2(126, 126), Vector2(162, 20), "Abastecer (-%d energia)" % int(r.custo_energia), func() -> void: _acao_irrigacao(true), false)
		abastecer.name = "abastecer_irrigacao"
		abastecer.disabled = not bool(r.pode_abastecer)
		Estilo.rotulo(corpo, fonte, Vector2(0, 151), "Encha na lagoa ou use a mão à direita do tanque.")
	Estilo.botao(corpo, fonte, Vector2(0, 175), Vector2(70, 20), "Voltar", func() -> void: _ir("planejar"), false).name = "voltar_planejar"

func _acao_irrigacao(abastecer: bool) -> void:
	var r: Dictionary = sim.abastecer_irrigacao() if abastecer else sim.definir_area_irrigacao()
	_ir("irrigacao")
	status.text = ("Reservatório abastecido." if abastecer else "Área definida para amanhã.") if r.ok else "Ação indisponível."

## Consulta em qualquer lugar; botoes ativos somente diante da porta do galinheiro.
func _compostagem() -> void:
	var r: Dictionary = sim.status_composto()
	var ouro := Color(1, 0.86, 0.45)
	Estilo.rotulo(corpo, fonte, Vector2(0, 0), "Compostagem da fazenda", ouro)
	Estilo.rotulo(corpo, fonte, Vector2(0, 16), "Folhas do outono também viram adubo. Voltam em cinco dias." if sim.estacao()==2 else "Transforme resíduos da colheita e cama das galinhas em adubo.")
	if sim.estacao() == 2:
		Estilo.rotulo(corpo,fonte,Vector2(80,180),sim.Voltas.progresso(sim),ouro)
		var locais := PackedStringArray()
		for c in sim.FOLHAS:
			if sim.folhas_em(c):
				locais.append(sim.FOLHAS[c])
		Estilo.rotulo(corpo, fonte, Vector2(0,160), "Folhas: "+", ".join(locais) if locais.size() else "Folhas recolhidas.",ouro)
	Estilo.rotulo(corpo, fonte, Vector2(0, 36), "Cama do galinheiro: %d / %d" % [r.cama, r.cap])
	Estilo.rotulo(corpo, fonte, Vector2(0, 50), "Resíduos de plantas: %d / %d" % [r.residuos, r.cap])
	Estilo.rotulo(corpo, fonte, Vector2(0, 70), "Cada lote: %d de cada material | %d noites | %d adubos" % [r.custo, r.duracao, r.rendimento], ouro)
	var msg: String = "Nenhum lote em preparo."
	if int(r.noites) > 0:
		msg = "Em decomposição: %d noite(s) restante(s)." % int(r.noites)
	elif int(r.pronto) > 0:
		msg = "Composto pronto: %d adubos." % int(r.pronto)
	Estilo.rotulo(corpo, fonte, Vector2(0, 91), msg, Color(0.65, 0.95, 0.65))
	var iniciar: Button = Estilo.botao(corpo, fonte, Vector2(0, 112), Vector2(116, 24), "Iniciar lote", func() -> void: _acao_composto(false), false)
	iniciar.name = "iniciar_composto"
	iniciar.disabled = not bool(r.pode_iniciar)
	var recolher: Button = Estilo.botao(corpo, fonte, Vector2(126, 112), Vector2(116, 24), "Recolher adubo", func() -> void: _acao_composto(true), false)
	recolher.name = "recolher_composto"
	recolher.disabled = not bool(r.pode_recolher)
	Estilo.rotulo(corpo, fonte, Vector2(0, 144), "Manejo disponível aqui." if r.perto else "Vá até a porta do galinheiro para iniciar ou recolher.")
	Estilo.botao(corpo, fonte, Vector2(0, 175), Vector2(70, 20), "Voltar", func() -> void: _ir("planejar"), false).name = "voltar_planejar"

func _acao_composto(recolher: bool) -> void:
	var r: Dictionary = sim.recolher_composto() if recolher else sim.iniciar_composto()
	_ir("composto")
	status.text = ("Adubo recolhido!" if recolher else "Lote iniciado!") if r.ok else "Ação indisponível."

func _mudar_planejamento(delta: int) -> void:
	planejamento_pagina += delta
	_ir("planejar")

func _pericias() -> void:
	var y: float = 0.0
	for p in Defs.PERICIAS:
		var nv: int = sim.nivel(p)
		var xp: int = int(sim.xp.get(p, 0))
		var maximo: bool = nv >= Defs.XP_NIVEL.size() - 1
		var prox: int = Defs.XP_NIVEL[nv] if maximo else Defs.XP_NIVEL[nv + 1]
		var base: int = Defs.XP_NIVEL[nv]
		Estilo.rotulo(corpo, fonte, Vector2(0, y), "%s  nível %d" % [NOMES_PERICIA[p], nv])
		var barra: ColorRect = ColorRect.new()
		barra.position = Vector2(0, y + 12)
		barra.size = Vector2(corpo.size.x, 5)
		barra.color = Color(0.17, 0.10, 0.06)
		corpo.add_child(barra)
		var f: float = 1.0 if maximo else float(xp - base) / float(maxi(1, prox - base))
		var cheia: ColorRect = ColorRect.new()
		cheia.position = Vector2(1, y + 13)
		cheia.size = Vector2((corpo.size.x - 2) * clampf(f, 0.0, 1.0), 3)
		cheia.color = Color(0.45, 0.78, 0.3)
		corpo.add_child(cheia)
		y += 26.0
	_dica(Vector2(0, y), "Agricultura: ferramentas gastam menos energia. Pesca: janela maior e mais truta. Coleta: mais flores por colheita. Culinária: pratos rendem mais energia.")
	if not sim.carreira.is_empty():
		Estilo.botao(corpo, fonte, Vector2(0,165), Vector2(150,22), "Especializações", func() -> void: _abrir_profissoes("agricultura"), false).name = "abrir_profissoes"

func _abrir_profissoes(p: String) -> void:
	pericia_profissional = p
	profissao_confirmar = ""
	_ir("profissoes")

func _profissoes() -> void:
	Estilo.rotulo(corpo, fonte, Vector2(0,0), "Especializações profissionais", Color(1,0.86,0.45))
	Estilo.botao(corpo, fonte, Vector2(326,0), Vector2(88,18), "Perícias", func() -> void: _ir("pericias"), false).name = "profissoes_voltar"
	for i in range(Defs.PERICIAS.size()):
		var p: String = Defs.PERICIAS[i]
		var bt: Button = Estilo.botao(corpo, fonte, Vector2(i*104,24), Vector2(100,20), String(NOMES_PERICIA[p]), func() -> void: _abrir_profissoes(p), false)
		bt.name = "profissao_pericia_" + p
		bt.disabled = p == pericia_profissional
	var nivel: int = sim.nivel(pericia_profissional)
	var escolhida: String = String(sim.profissoes.get(pericia_profissional,""))
	var resumo: String = "Nível %d | Escolha disponível no nível 5." % nivel
	if escolhida != "":
		resumo = "Nível %d | %s" % [nivel, "Especialista mestre" if nivel >= 10 else "Especialista"]
	elif nivel >= 5:
		resumo = "Nível %d | Escolha uma especialização." % nivel
	Estilo.rotulo(corpo, fonte, Vector2(0,51), resumo)
	var opcoes: Array = sim.opcoes_profissionais(pericia_profissional)
	for i in range(opcoes.size()):
		var e: Dictionary = opcoes[i]
		var id: String = String(e.id)
		var y: float = 70 + i*47
		Estilo.rotulo(corpo, fonte, Vector2(0,y), String(e.nome), Color(1,0.86,0.45))
		var l: Label = Estilo.rotulo(corpo, fonte, Vector2(0,y+15), String(e.descricao))
		l.size = Vector2(300,30)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var txt: String = "Ativa" if escolhida == id else ("Bloqueada" if nivel < 5 or escolhida != "" else "Escolher")
		var b: Button = Estilo.botao(corpo, fonte, Vector2(312,y+3), Vector2(102,20), txt, func() -> void: _preparar_profissao(id), false)
		b.name = "profissao_" + id
		b.disabled = escolhida != "" or nivel < 5
	if profissao_confirmar != "":
		var nome: String = ""
		for e in opcoes:
			if e.id == profissao_confirmar:
				nome = String(e.nome)
		Estilo.rotulo(corpo, fonte, Vector2(0,151), "Escolha: " + nome, Color(1,0.86,0.45))
		Estilo.rotulo(corpo, fonte, Vector2(0,166), "Confirmar? Não é possível trocar nesta versão.")
		Estilo.botao(corpo, fonte, Vector2(0,184), Vector2(96,19), "Confirmar", _confirmar_profissao, false).name = "profissao_confirmar"
		Estilo.botao(corpo, fonte, Vector2(104,184), Vector2(90,19), "Cancelar", func() -> void: _abrir_profissoes(pericia_profissional), false).name = "profissao_cancelar"
	else:
		Estilo.rotulo(corpo, fonte, Vector2(0,181), "O nível 10 melhora o benefício escolhido.")

func _preparar_profissao(id: String) -> void:
	profissao_confirmar = id
	_ir("profissoes")

func _confirmar_profissao() -> void:
	var r: Dictionary = sim.escolher_profissao(pericia_profissional,profissao_confirmar)
	profissao_confirmar = ""
	_ir("profissoes")
	if r.ok:
		salvar_pedido.emit()
	else:
		status.text = "Especialização indisponível."


func _dica(p: Vector2, t: String) -> void:
	var l: Label = Estilo.rotulo(corpo, fonte, p, t, Color(0.8, 0.74, 0.6))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(corpo.size.x, 0)
	l.size = Vector2(corpo.size.x, 24)

## A posição atual precede o horário nominal, inclusive na volta da feira.
func _local_amigo(id:String) -> String:
	if sim.vizinhos.presente(id):
		return sim.lay.regiao(sim.vizinhos.celula(id)).get("nome","Na rua")
	if id=="teo":
		return "Em casa na fazenda" if sim.vizinhos.em_casal else "Casa de Teo"
	var local:String=Moradores.DADOS[id].fixo.sala
	if not sim.lay.sala_aberta(local,sim.minute):
		return "Fora do expediente"
	return "Mercearia" if local=="mercearia" else "Oficina"

func _amigos() -> void:
	const Mesa = preload("res://scripts/sim/mesa_praca.gd")
	var y: float = 0.0
	for id in Moradores.DADOS.keys():
		if id == "ria":
			continue
		var d: Dictionary = Moradores.DADOS[id]
		var pts: int = int(sim.vizinhos.amizades[id].pontos)
		# Identidade e ofício no espaço entre as linhas, fora dos botões.
		if id in ["teo","bento","lucia"]:
			var expressao: String="_sorriso" if sim.vizinhos.amizades[id].falou_hoje else "_dia"
			var ator:=Art.tex("sprites/r92_perfil_"+id+expressao)
			for par in [[ator,Vector2(0,y+2)],[Art.tex("sprites/r21_oficio_"+id),Vector2(9,y+35)]]:
				var figura:=TextureRect.new()
				figura.texture=par[0]
				figura.position=par[1]
				figura.mouse_filter=Control.MOUSE_FILTER_IGNORE
				corpo.add_child(figura)
		Estilo.rotulo(corpo, fonte, Vector2(34, y), "%s - %s (%d)" % [d.nome, NOMES_TIER[sim.vizinhos.tier(id)], pts])
		var laco: Dictionary = sim.vizinhos.amizades[id]
		var presente := "Presente entregue" if laco.presenteou_hoje else ("Limite semanal" if laco.presentes_semana >= 2 else "Pode presentear")
		var conversa := "Conversaram" if laco.falou_hoje else "Por conversar"
		Estilo.rotulo(corpo,fonte,Vector2(190,y),conversa+" · "+presente,Color(0.73,0.94,0.84))
		var descricao: Label = Estilo.rotulo(corpo,fonte,Vector2(34,y+11),String(d.descricao),Color(0.8,0.74,0.6))
		descricao.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		descricao.name="perfil_"+String(id)
		descricao.size.x = 312
		var hoje:bool=d.aniversario==[sim.estacao(),sim.dia_da_estacao()]
		var data:= "Aniversário hoje" if hoje else "Aniversário: %s %d"%[Defs.ESTACOES[int(d.aniversario[0])],int(d.aniversario[1])]
		var gostos:Label=Estilo.rotulo(corpo,fonte,Vector2(34,y+24),"%s · Gostos: %d · %s"%[data,MemoriaPresentes.conhecidos(sim.prog.stats,id),_local_amigo(id)],Color(1,0.86,0.45) if hoje else Color(0.8,0.74,0.6))
		gostos.name="data_"+String(id)
		gostos.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		gostos.size.x = 286
		Estilo.botao(corpo,fonte,Vector2(322,y+20),Vector2(90,19),"Presentes",_abrir_presentes.bind(String(id)),false).name = "presentes_"+String(id)
		if Mesa.MENU.has(id):
			var servido := int(sim.prog.stats.get(Mesa.SERVIDO+id,0))
			var msg := "Cozinha da praça · "+String(Defs.ITENS[Mesa.MENU[id][sim.estacao()]].nome)
			if servido > 0 and not sim.prog.stats.has(Mesa.LIDO+id):
				msg = "Prato entregue · Converse com "+Mesa.NOMES[id]
			elif servido > 0 and Mesa.temporada(servido) == Mesa.temporada(sim.day):
				msg = "Refeição partilhada nesta estação"
			Estilo.rotulo(corpo,fonte,Vector2(34,y+37),msg,Color(1,0.86,0.45))
		y += 57.0

	if not sim.carreira.is_empty():
		Estilo.botao(corpo,fonte,Vector2(0,174),Vector2(170,22),"Caderno de família",func() -> void: _ir("familia"),false).name = "ver_caderno"

		var titulo := "2/2   Ria · campo %d/3" % Campo.total(sim)
		Estilo.botao(corpo,fonte,Vector2(232,174),Vector2(180,22),titulo,func() -> void: _ir("ria"),false).name = "abrir_ria"

## Caderno de gostos: consulta pura; nenhum presente é consumido ao navegar.
var presente_morador := "teo"
var presente_pagina := 0

func _abrir_presentes(id: String) -> void:
	if not Moradores.DADOS.has(id):
		return
	presente_morador = id
	presente_pagina = 0
	_ir("presentes_mem")

func _mudar_presentes(delta: int) -> void:
	presente_pagina += delta
	_ir("presentes_mem")

func _presentes_mem() -> void:
	var id := presente_morador
	var d: Dictionary = Moradores.DADOS[id]
	var st: Dictionary = sim.prog.stats
	var itens: Array = MemoriaPresentes.linhas(st,id)
	var recorte: Dictionary = ItensUi.recorte_pagina(itens,presente_pagina,4)
	presente_pagina = int(recorte.pagina)
	var ouro := Color(1,0.86,0.45)
	var verde := Color(0.73,0.94,0.84)
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Caderno de gostos · "+String(d.nome),ouro)
	Estilo.rotulo(corpo,fonte,Vector2(0,15),"%d presentes distintos descobertos · Dicas não são entregas." % MemoriaPresentes.conhecidos(st,id))
	var y := 34
	for row in recorte.ids:
		var item: String = String(row.item)
		var qtd: int = int(sim.inv.get(item,0))
		var sl := Estilo.slot(corpo,fonte,Vector2(0,y),Vector2(30,30),"mem_presente_"+item,func() -> void: pass)
		sl.mostrar(ItensUi.dados_slot(item,qtd,false,30))
		sl.disabled = true
		var dado := String(Defs.ITENS[item].nome)
		if int(row.n)>0:
			dado += " · "+String(MemoriaPresentes.NOMES[row.reacao])
		else:
			dado += " · Dica conhecida"
		Estilo.rotulo(corpo,fonte,Vector2(36,y+2),dado,verde if int(row.n)>0 else ouro)
		var linha := "Costuma gostar · Na mochila: %d" % qtd
		if int(row.n)>0:
			linha = "Entregas: %d · Último dia: %d · Na mochila: %d" % [row.n,row.dia,qtd]
		Estilo.rotulo(corpo,fonte,Vector2(36,y+16),linha)
		y += 34
	if itens.is_empty():
		Estilo.rotulo(corpo,fonte,Vector2(0,53),"Ainda não há gostos anotados. Conheça o morador.")
	Estilo.botao(corpo,fonte,Vector2(0,174),Vector2(116,22),"Voltar",func() -> void: _ir("ria" if id=="ria" else "amigos"),false).name = "voltar_presentes"
	var anterior := Estilo.botao(corpo,fonte,Vector2(232,174),Vector2(48,22),"<",_mudar_presentes.bind(-1),false)
	anterior.name = "presentes_anterior"
	anterior.disabled = presente_pagina==0
	Estilo.rotulo(corpo,fonte,Vector2(303,180),"%d/%d" % [presente_pagina+1,recorte.total])
	var proximo := Estilo.botao(corpo,fonte,Vector2(364,174),Vector2(48,22),">",_mudar_presentes.bind(1),false)
	proximo.name = "presentes_seguinte"
	proximo.disabled = presente_pagina+1>=int(recorte.total)

const Casa = preload("res://scripts/sim/convivencia.gd")
const Campo = preload("res://scripts/sim/campo_ria.gd")
const GuiaCampo = preload("res://scripts/sim/guia_mundo.gd")

func _ria() -> void:
	var vinculo: Dictionary = sim.vizinhos.amizades.ria
	var ouro := Color(1,0.86,0.45)
	var verde := Color(0.73,0.94,0.84)
	var titulo := "Ria · %s (%d) · Aniversário 8 de outono" % [NOMES_TIER[sim.vizinhos.tier("ria")],vinculo.pontos]
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,titulo,ouro)
	Estilo.botao(corpo,fonte,Vector2(315,-3),Vector2(97,20),"1/2   Vila",func() -> void: _ir("amigos"),false).name = "voltar_vila"
	Estilo.rotulo(corpo,fonte,Vector2(0,16),"Botânica no acampamento · Escolha uma trilha. Observe de mãos livres.")
	var y := 25
	for id in Campo.PONTOS:
		var situacao := Campo.condicao(sim,id)
		var feito := Campo.feito(sim,Campo.MARCA+id)
		var local: String = GuiaCampo.NOMES[id]
		var p: Array = Campo.PONTOS[id]
		var ic := Estilo.slot(corpo,fonte,Vector2(0,y),Vector2(34,34),"campo_"+id,func() -> void: pass)
		ic.mostrar(ItensUi.dados_slot({"clareira":"flor","pomar":"laranja","nascente":"carpa"}[id],0,false,34))
		ic.disabled = true
		Estilo.rotulo(corpo,fonte,Vector2(40,y),"%s · %s" % [local,p[0]],verde if feito else ouro)
		Estilo.rotulo(corpo,fonte,Vector2(40,y+12),p[3] if feito else situacao)
		var verbo := "Feito" if feito else ("Observar" if situacao=="Observar" else "Ir até lá")
		var b := Estilo.botao(corpo,fonte,Vector2(320,y+1),Vector2(92,23),verbo,func() -> void: _visitar(id),false)
		b.name = "observar_"+id
		b.disabled = feito
		y += 35
	var n := Campo.total(sim)
	var dica := "Registre os três habitats nesta estação para aprender rotação de culturas."
	if sim.prog.stats.has(Campo.ROTACAO):
		dica = "Rotação aprendida · Alterne culturas para preservar a saúde do solo."
	if sim.feira_aberta() and n > 0:
		dica = "Na praça, apresente suas anotações na banca de Ria."
	Estilo.rotulo(corpo,fonte,Vector2(0,131),dica,verde)
	var feira: bool = sim.feira_aberta() and n > 0 and not Campo.feito(sim,Campo.FEIRA)
	var enviar := Estilo.botao(corpo,fonte,Vector2(0,148),Vector2(122,22),"Expor na feira" if feira else "Enviar %d/3" % n,func() -> void: _relato(feira),false)
	enviar.name = "enviar_campo"
	enviar.disabled = not feira and (n < 3 or Campo.feito(sim,Campo.RELATO))
	Estilo.botao(corpo,fonte,Vector2(128,148),Vector2(124,22),"Visitas e cartas",func() -> void: _ir("visitas"),false).name = "abrir_visitas"
	Estilo.botao(corpo,fonte,Vector2(258,148),Vector2(154,22),"Enviar 1 flor" if confirmar_flor == false else "Confirmar 1 flor",_flor_ria,false).name = "flor_ria"
	Estilo.botao(corpo,fonte,Vector2(0,175),Vector2(122,22),"Escrever a Ria",_escrever_ria,false).name = "escrever_ria"
	var proxima: Dictionary = sim.proxima_feira()
	Estilo.botao(corpo,fonte,Vector2(128,175),Vector2(106,22),"Presentes",_abrir_presentes.bind("ria"),false).name = "presentes_ria"
	Estilo.rotulo(corpo,fonte,Vector2(242,180),"Feira em %d dia(s)" % proxima.dias)

var confirmar_flor := false

func _resposta(texto: String, salvar: bool) -> void:
	confirmar_flor = false
	_ir("ria")
	status.text = texto
	if salvar:
		salvar_pedido.emit()

func _flor_ria() -> void:
	if not confirmar_flor:
		confirmar_flor = true
		_ir("ria")
		return
	var r: Dictionary = sim.presentear("ria","flor")
	_resposta(r.texto+" +%d" % r.pontos if r.ok else "Verifique flores e limites de presentes.",r.ok)

func _visitas() -> void:
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Uma manhã com Ria",Color(1,0.86,0.45))
	Estilo.rotulo(corpo,fonte,Vector2(0,22),"A cada sete dias, convide Ria para cuidar de até seis mudas secas.")
	Estilo.rotulo(corpo,fonte,Vector2(0,36),"Se a chuva ou a irrigação resolverem tudo, combine outra manhã.")
	var motivo := Casa.motivo(sim)
	var combinado: bool = sim.prog.stats.has(Casa.CONVITE)
	Estilo.rotulo(corpo,fonte,Vector2(0,61),motivo if motivo != "" else "Posso passar amanhã cedinho. Deixo o regador na varanda?",Color(0.73,0.94,0.84))
	var b := Estilo.botao(corpo,fonte,Vector2(0,83),Vector2(155,24),"Cancelar visita" if combinado else "Convidar para amanhã",_combinar,false)
	b.name = "combinar_visita"
	b.disabled = not combinado and motivo != ""
	if sim.prog.stats.has(Casa.PRIMEIRA):
		Estilo.rotulo(corpo,fonte,Vector2(0,123),"Folha prensada · Primeira visita no dia %d" % sim.prog.stats[Casa.PRIMEIRA])
	Estilo.botao(corpo,fonte,Vector2(0,174),Vector2(155,22),"Voltar a Ria",func() -> void: _ir("ria"),false)
	Estilo.botao(corpo,fonte,Vector2(240,174),Vector2(172,22),"Correspondência",_abrir_correio,false)

func _combinar() -> void:
	if Casa.combinar(sim):
		_ir("visitas")
		salvar_pedido.emit()

func _escrever_ria() -> void:
	var r: Dictionary = sim.conversar_com("ria")
	confirmar_flor = false
	_limpa()
	status.text = ""
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Resposta de Ria · "+NOMES_TIER[r.tier],Color(1,0.86,0.45))
	var l := Estilo.rotulo(corpo,fonte,Vector2(12,42),"")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(380,88)
	l.text = r.texto
	Estilo.rotulo(corpo,fonte,Vector2(12,134),"Amizade +%d" % r.pontos if r.pontos>0 else "Vocês já se escreveram hoje.")
	Estilo.botao(corpo,fonte,Vector2(0,171),Vector2(152,23),"Voltar a Ria",func() -> void: _ir("ria"),false).name = "voltar_ria"
	salvar_pedido.emit()

func _relato(feira: bool) -> void:
	if feira:
		if not Campo.perto(sim,"praca"):
			_guiar("praca")
			return
		var ok := Campo.feira(sim)
		_resposta("Teo trouxe folhas da margem. Ria juntou suas notas. +30" if ok else "Feira indisponível.",ok)
	else:
		var texto := Campo.enviar(sim)
		_resposta(texto,not texto.is_empty())

func _visitar(id: String) -> void:
	if Campo.condicao(sim,id) == "Observar":
		if Campo.observar(sim,id):
			_resposta("Observação anotada. +15 de amizade com Ria.",true)
	else:
		_guiar(id)

func _familia() -> void:
	const C = preload("res://scripts/sim/caderno.gd")
	const Ouro := Color(1,0.86,0.45)
	var st: Dictionary = sim.prog.stats
	var n := C.total(st)
	var dica := "Reserve 3 madeiras na cozinha da praça, das 8h às 18h, fora da feira."
	var destino := "cozinha"
	if st.has(C.FIM):
		dica = "Caderno partilhado! Abra Técnicas no fogão para produzir em lotes."
		destino = "casa"
	elif n == 3:
		dica = "Volte à cozinha da praça e escolha entre adubo e ração."
	elif st.has(C.CAPA):
		dica = "Leve os ingredientes aos vizinhos. Escolha Receita de família na conversa."
	elif st.has(C.INICIO):
		dica = "Use o torno à esquerda na oficina do Bento durante o expediente."
		destino = "oficina"
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Caderno de família   ·   %d/3" % n,Ouro)
	Estilo.rotulo(corpo,fonte,Vector2(0,16),dica)
	var y := 42
	for id in C.PAGINAS:
		var item: String = C.PAGINAS[id][0]
		var pronta := st.has("caderno_"+id)
		var local: String = {"lucia":"mercearia","bento":"oficina","teo":"teo"}[id]
		var nota := _local_amigo(id)
		var tarefa := "Aprendi" if pronta else "%s   %d/1" % [Defs.ITENS[item].nome,sim.inv.get(item,0)]
		Estilo.rotulo(corpo,fonte,Vector2(0,y),Moradores.DADOS[id].nome+"   ·   "+nota,Ouro)
		Estilo.rotulo(corpo,fonte,Vector2(0,y+14),C.PAGINAS[id][2]+"    ·    "+tarefa)
		Estilo.botao(corpo,fonte,Vector2(266,y),Vector2(140,24),sim.guia.NOMES[local],_guiar.bind(local),false).name = "visita_"+id
		y += 41
	Estilo.botao(corpo,fonte,Vector2(0,174),Vector2(172,22),"Rota · "+sim.guia.NOMES[destino],_guiar.bind(destino),false).name = "rumo_caderno"
	Estilo.botao(corpo,fonte,Vector2(298,174),Vector2(108,22),"Amigos",func() -> void: _ir("amigos"),false)

func _opcoes() -> void:
	var y: float = 0.0
	for pr in [["musica", "Música"], ["ambiente", "Ambiente"], ["efeitos", "Efeitos"]]:
		var bus: String = pr[0]
		Estilo.rotulo(corpo, fonte, Vector2(0, y + 3), String(pr[1]))
		var sl: HSlider = HSlider.new()
		sl.position = Vector2(70, y + 2)
		sl.size = Vector2(150, 14)
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(cfg.get("vol_" + bus, 0.8))
		sl.name = "vol_" + bus
		sl.value_changed.connect(func(v: float) -> void:
			cfg["vol_" + bus] = v
			volume_mudou.emit(bus, v))
		corpo.add_child(sl)
		y += 22.0
	Estilo.botao(corpo, fonte, Vector2(0, y + 4), Vector2(110, 18), "Salvar agora", func() -> void:
		status.text = "Salvamento solicitado."
		salvar_pedido.emit(), false).name = "salvar"
	Estilo.botao(corpo, fonte, Vector2(120, y + 4), Vector2(110, 18), "Menu principal", func() -> void:
		titulo_pedido.emit(), false).name = "titulo"

func fechar_menu() -> void:
	if not _guardar_caminhos():
		return
	_parar_cancao()
	fechado.emit()
	queue_free()

func _pesqueiros() -> void:
	Estilo.botao(corpo, fonte, Vector2(320,0), Vector2(88,18), "Voltar", func() -> void: _ir("planejar"), false).name = "voltar_pesca"
	var cota: int = sim.prog.limite_pesca() - sim.pescas_hoje
	var aviso := "%d lançamentos restantes entre as três margens" % cota if sim.pesca_liberada() else "Fale com Teo para receber a vara."
	Estilo.rotulo(corpo,fonte,Vector2(0,4),aviso,Color(1,0.86,0.45))
	if sim.estacao() == 3:
		Estilo.rotulo(corpo,fonte,Vector2(0,18),sim.Voltas.progresso(sim),Color(0.73,0.94,0.84))
	var y := 34
	for local in ["lagoa","mata","enseada"]:
		var p: Dictionary = sim.previsao_pesca(local)
		var onde: String = {"lagoa":"Fazenda e vila","mata":"Nordeste da mata","enseada":"Costa sul"}[local]
		if sim.estacao() == 3:
			onde = {"lagoa":"Nascente da vila","mata":"Correnteza a nordeste","enseada":"Costa sul"}[local]
			if sim.Voltas.mesma(int(sim.prog.stats.get("frio_"+local,0)),sim.day):
				onde += " · feito"
		if p.comum != "":
			var ic := Estilo.slot(corpo,fonte,Vector2(0,y),Vector2(34,34),"margem_"+local,func() -> void: pass)
			ic.mostrar(ItensUi.dados_slot(p.comum,0,false,34))
			ic.disabled = true
		Estilo.rotulo(corpo,fonte,Vector2(40,y),"%s · %s" % [p.nome,onde],Color(0.65,0.85,1))
		var detalhe := "Sem capturas previstas"
		if p.comum != "":
			detalhe = "%s mais provável · %s · média de %d moedas" % [Defs.ITENS[p.comum].nome,Duelo.PISTAS.get(p.comum,""),p.valor]
		Estilo.rotulo(corpo,fonte,Vector2(40,y+13),detalhe)
		Estilo.rotulo(corpo,fonte,Vector2(40,y+26),"População hoje: %d | Amanhã sem pescar: %d" % [p.hoje,p.amanha])
		y += 47
	const Vale = preload("res://scripts/sim/vale_sul.gd")
	var n := Vale.total(sim.prog.stats,sim.day)
	var dica := "Proteja a enseada. Comece no varal do Rancho da Foz."
	if sim.prog.stats.has(Vale.INICIO):
		dica = "Margens firmes: %d/3 · A enseada repõe mais %d%% do déficit por noite." % [n,roundi(100*Vale.RECUPERACAO*n)]
	Estilo.rotulo(corpo,fonte,Vector2(0,182),dica)

func _rotas() -> void:
	Estilo.botao(corpo,fonte,Vector2(0,163),Vector2(110,18),"Trilhas da ilha",_ir.bind("trilhas_ilha"),false,true).name="trilhas_ilha"
	_botao_circuitos(Vector2(288,-4))
	const Guia = preload("res://scripts/sim/guia_mundo.gd")
	var aqui: String = sim.lay.regiao(sim.celula()).get("nome","") if sim.loc == "fazenda" else sim.loc.capitalize()
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Você está em " + aqui,Color(1,0.86,0.45))
	Estilo.rotulo(corpo,fonte,Vector2(0,16),"Escolha um destino. A direção e a distância aparecem sob o relógio.")
	var ids: Array = Guia.NOMES.keys()
	const CAP: int = 28
	var paginas: int = maxi(1, ceili(float(ids.size()) / float(CAP)))
	rotas_pagina = clampi(rotas_pagina, 0, paginas - 1)
	var inicio: int = rotas_pagina * CAP
	for i in range(inicio, mini(inicio + CAP, ids.size())):
		var id: String = String(ids[i])
		var local: int = i - inicio
		var pos := Vector2((local % 4) * 104, 29 + int(local / 4) * 19)
		var acao := _ir.bind("redes") if id=="casa_redes" else _guiar.bind(id)
		var b := Estilo.botao(corpo, fonte, pos, Vector2(100,18), String(Guia.NOMES[id]), acao, false, id=="casa_redes")
		b.name = "rota_" + id
		b.disabled = not (Guia.PARADAS.has(id) or sim.lay.mundo.get("destinos",{}).has(id))
	if paginas > 1:
		var anterior: Button = Estilo.botao(corpo, fonte, Vector2(118,163), Vector2(80,18), "Anterior", _mudar_pagina_rotas.bind(-1), false, true)
		anterior.name = "rotas_anterior"
		anterior.disabled = rotas_pagina == 0
		Estilo.rotulo(corpo, fonte, Vector2(207,167), "%d/%d" % [rotas_pagina + 1, paginas])
		var proxima: Button = Estilo.botao(corpo, fonte, Vector2(255,163), Vector2(80,18), "Próxima", _mudar_pagina_rotas.bind(1), false, true)
		proxima.name = "rotas_proxima"
		proxima.disabled = rotas_pagina + 1 >= paginas
	Estilo.botao(corpo,fonte,Vector2(174,-4),Vector2(108,19),"Feira das Marés",_ir.bind("mares"),false,true).name="abrir_mares"
	var obra:={"inicio":"Obra do cais","base":"Cobrir secador","livre":"Secador","secando":"Secando","pronto":"Recolher no cais"}
	var queijo:={"oficina":"Queijaria","livre":"Prensa livre","curando":"Queijo em cura","pronto":"Queijo pronto","cesta":"Entregar queijo"}
	Estilo.botao(corpo,fonte,Vector2(0,183),Vector2(100,20),obra[sim.Secador.estado(sim)],_ir.bind("secador"),false,true).name="abrir_secador"
	Estilo.botao(corpo,fonte,Vector2(104,183),Vector2(100,20),queijo[sim.Queijaria.estado(sim)],_ir.bind("queijaria"),false,true).name="abrir_queijaria"
	Estilo.botao(corpo,fonte,Vector2(208,183),Vector2(100,20),"Parar orientação",func() -> void: _guiar(""),false).name = "parar_rota"
	Estilo.botao(corpo,fonte,Vector2(312,183),Vector2(100,20),"Voltar",func() -> void: _ir(_origem_rotas),false,true).name = "voltar_rotas"

func _mudar_pagina_rotas(delta: int) -> void:
	rotas_pagina = maxi(0, rotas_pagina + delta)
	_ir("rotas")

func _guiar(id: String) -> void:
	sim.guia.definir(sim,id)
	fechar_menu()

## Relê as condições de hoje. A carta e o anexo continuam sendo históricos.
func _campo_ria(id: String) -> void:
	var resumo := ""
	var destino := ""
	var acao := ""
	match id:
		"ria_margens":
			destino = "pesqueiros"
			acao = "Comparar margens"
			var maior := -1
			for local in ["lagoa","mata","enseada"]:
				var p: Dictionary = sim.previsao_pesca(local)
				var ganho := int(p.amanha)-int(p.hoje)
				if ganho > maior:
					maior = ganho
					resumo = "%s · mais %d peixes amanhã se descansar hoje" % [p.nome,ganho]
			if maior <= 0:
				resumo = "Nenhum aumento previsto nas três margens amanhã."
		"ria_folha":
			destino = "planejar"
			acao = "Alternar culturas"
			var janela: Dictionary = sim.previsao_plantio("mandioca")
			resumo = "Mandioca · seis noites com rega diária" if janela.estado == "seguro" else "Aguarde uma janela de seis noites para plantar."
		"ria_horta":
			destino = "planejar"
			acao = "Planejar plantio"
			var previsao: Dictionary = sim.previsao_plantio("tomate")
			resumo = "Tomate · %d noites com rega diária" % previsao.noites if previsao.estado == "seguro" else "Guarde as sementes de tomate até o verão."
		"ria_ninho":
			destino = "aves"
			acao = "Conferir aves"
			var n: int = sim.racao_pendente_aves()
			resumo = "Faltam %d porções no cocho · %d na mochila" % [n,sim.inv.get("racao",0)] if n > 0 else "Nenhuma ave espera ração hoje."
		_:
			return
	Estilo.rotulo(corpo,fonte,Vector2(0,139),resumo,Color(0.73,0.94,0.84)).name = "ria_hoje"
	Estilo.botao(corpo,fonte,Vector2(255,183),Vector2(155,20),acao,func() -> void: _ir(destino),false).name = "ria_abrir"

## As indicações são consultas sobre a partida real. Nada vence ao sair da tela.
const Lacos = preload("res://scripts/sim/encontros.gd")

const Lar = preload("res://scripts/sim/lar.gd")

func _botao_lar(acao: String, texto: String, x: int, y: int, confirmar := false) -> void:
	var alvo := _pergunta_lar if confirmar else _acao_lar
	Estilo.botao(corpo,fonte,Vector2(x,y),Vector2(130,24),texto,alvo.bind(acao),false).name = "lar_"+acao

func _pergunta_lar(acao: String) -> void:
	_limpa()
	var texto: String = {
		"morar":"Teo quer morar com você. Ele continua pescando na vila.\nCompartilhar a casa a partir de amanhã?",
		"sair":"Teo voltará ao cais. Vocês continuarão casados.\nManter casas separadas?",
		"adotar":"Teo sorri. “Quero abrir a nossa casa para Mialy. E você?”\nA adoção será definitiva em sete dias, mesmo se depois\nvocês se separarem. Até lá, é possível cancelar o pedido.",
		"cancelar":"Retirar o pedido de adoção? Vocês podem tentar mais tarde."
	}[acao]
	Estilo.rotulo(corpo,fonte,Vector2(4,20),texto)
	_botao_lar(acao,"Confirmar",4,110)
	Estilo.botao(corpo,fonte,Vector2(152,110),Vector2(130,24),"Agora não",_ir.bind("lar"),false).name="adiar"

func _acao_lar(acao: String) -> void:
	var resultado := Lar.propor(sim,acao)
	_ir("lar")
	if resultado!="":
		salvar_pedido.emit()
		if not status.text.begins_with("Falha"):
			status.text = resultado
	else:
		status.text = "Falta uma muda seca." if acao=="plantar" else "Confira a mesa, a energia e a mochila."

## A mesa serve para planejar, sem comprar de longe. Inclusive quando a
## família usa a mesa, o acesso à mesma consulta permanece no painel Lar.
func _reformas() -> void:
	var ouro := Color(1,0.86,0.45)
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Minha casa   ·   %d moedas" % sim.gold,ouro)
	for i in 2:
		var id: String = sim.REFORMAS[i]
		var area := id.substr(4)
		var nivel: int = sim.prog.nivel_mel(area)
		var lista: Array = Defs.MELHORIAS[area].niveis
		var y := 21+i*70
		var efeito := "Desmaio às 2h   %d%%" % lista[nivel].sono if i==0 else "Pratos   +%d%%" % lista[nivel].prato
		if i==1 and lista[nivel].extra: efeito+="   ·   fabricação +1"
		Estilo.rotulo(corpo,fonte,Vector2(0,y),"%s   ·   %s" % [lista[nivel].nome,efeito],Color("c6efa4"))
		var proxima := "Todas as etapas concluídas"
		var dica := ""
		if i==0 and nivel==3:
			dica="À direita do fogão, guarde colheitas em lote."
		if sim.entregas.has(id):
			proxima="Já paga   ·   %s chega amanhã" % lista[nivel+1].nome
		elif nivel+1<lista.size():
			var p:Dictionary=sim.previa_reforma(id)
			proxima="%s   ·   %d moedas   ·   entrega amanhã" % [p.nome,p.preco]
			if p.preco>sim.gold:dica="Faltam %d moedas   " % (p.preco-sim.gold)
			if p.nivel>p.atual:dica+=("Agricultura" if i==0 else "Culinária")+" %d/%d" % [p.atual,p.nivel]
			if dica.is_empty():dica=p.ganho
		Estilo.rotulo(corpo,fonte,Vector2(0,y+16),proxima).name="etapa_"+area
		Estilo.rotulo(corpo,fonte,Vector2(0,y+32),dica,ouro)
	Estilo.botao(corpo,fonte,Vector2(0,166),Vector2(182,26),"Rota à oficina de Bento",_guiar.bind("oficina"),false,true).name="ir_bento"
	Estilo.botao(corpo,fonte,Vector2(202,166),Vector2(128,26),"Família",_ir.bind("lar"),false,true).name="voltar_lar"

func _lar() -> void:
	var st: Dictionary = sim.prog.stats
	var ouro := Color(1,0.86,0.45)
	var mesa := Lar.mesa(sim)
	var aqui: bool = not sim.vizinhos.residente("casa").is_empty()
	var n := Lar.fase(sim)
	var titulo := "Casa da família"
	if Lar.juntos(sim):
		titulo += "   ·   Teo em casa" if aqui else "   ·   Teo na vila"
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,titulo,ouro)
	var dica := "Use a mão livre na mesa à esquerda, perto da cama."
	if st.has(Lar.VOTOS):
		if not st.has(Lar.MUDANCA):
			dica = "Vocês podem morar juntos ou manter casas separadas."
			_botao_lar("morar","Convidar Teo",278,4,true)
		elif not Lar.juntos(sim):
			dica = "Teo vai se mudar amanhã."
		elif mesa:
			dica = Lar.fala(sim) if aqui else "Teo saiu. A mesa fica livre até ele voltar."
		if st.has(Lar.MUDANCA) and not st.has(Lar.PEDIDO):
			_botao_lar("sair","Casas separadas",278,4,true)
		if mesa and aqui and Lar.juntos(sim) and st.get(Lar.MESA,0)!=sim.day:
			_botao_lar("ceia","Repartir laranja",4,51)
			Estilo.rotulo(corpo,fonte,Vector2(145,58),"1 laranja · recupera até 20 de energia")
	Estilo.rotulo(corpo,fonte,Vector2(0,32),dica)
	if n>=0:
		var idade: int = sim.day-st[Lar.FILHA]
		var etapa: String = "Mialy   ·   "+Lar.FASES[n]
		if n<2:
			etapa += "   ·   Próxima fase em %d dia(s)" % (14*(n+1)-idade)
		Estilo.rotulo(corpo,fonte,Vector2(0,88),etapa,ouro)
		if st.get(Lar.TEMPO,0)==sim.day:
			Estilo.rotulo(corpo,fonte,Vector2(0,112),"Mialy está descansando. Volte amanhã.")
		elif mesa:
			_botao_lar(Lar.CUIDADOS[n],["Cantar","Barco de folhas","Regar a horta"][n],4,112)
			Estilo.rotulo(corpo,fonte,Vector2(145,119),["Ela já reconhece sua voz.","“O barco vai até a ilha?”","“Tem uma muda com sede?”"][n])
		else:
			Estilo.rotulo(corpo,fonte,Vector2(0,112),"Encontre Mialy à mesa em casa.")
	if Lar.pode_trocar(sim):
		_botao_lar("trocar","Trocar com Soa",4,140)
		Estilo.rotulo(corpo,fonte,Vector2(145,147),"1 nabo por 2 sementes · cuidado de hoje")
	elif n<0 and st.has(Lar.PEDIDO):
		Estilo.rotulo(corpo,fonte,Vector2(0,95),"Mialy chega em %d dia(s)." % (7+st[Lar.PEDIDO]-sim.day),ouro)
		_botao_lar("cancelar","Retirar pedido",4,116,true)
	elif n<0 and st.has(Lar.MUDANCA):
		var dias: int = 7+st[Lar.MUDANCA]-sim.day
		if dias<=0 and mesa and aqui:
			_botao_lar("adotar","Falar de adoção",4,112,true)
		else:
			var pista := "Conversem sobre adoção à mesa, com Teo em casa."
			if dias>0:
				pista = "Adoção opcional após mais %d dia(s) de convivência." % dias
			Estilo.rotulo(corpo,fonte,Vector2(0,95),pista,ouro)
	Estilo.botao(corpo,fonte,Vector2(4,168),Vector2(120,22),"Vila",_ir.bind("encontros"),false,true)
	Estilo.botao(corpo,fonte,Vector2(138,168),Vector2(158,22),"Reformas da casa",_ir.bind("reformas"),false,true).name="ver_reformas"

func _refugios() -> void:
	_botao_circuitos(Vector2(286,169))
	var ouro := Color(1,0.86,0.45)
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Ria e Tovo   ·   1 adubo e 2 madeiras por área.",ouro)
	var y := 29
	for id in Campo.REFUGIOS:
		var feito: bool = sim.prog.stats.has(Campo.REFUGIO+id)
		var perto := Campo.perto(sim,id)
		var titulo: String = GuiaCampo.NOMES[id]+"   ·   "+Campo.PONTOS[id][0]
		Estilo.rotulo(corpo,fonte,Vector2(0,y),titulo,ouro)
		Estilo.rotulo(corpo,fonte,Vector2(0,y+16),Campo.pista(sim,id))
		var acao := _guiar.bind(id) if not perto else _plantar_refugio.bind(id)
		var btn := Estilo.botao(corpo,fonte,Vector2(294,y),Vector2(116,24),"Seguir trilha" if not perto else ("Restaurado" if feito else "Plantar"),acao,false)
		btn.name = "trilha_"+id
		btn.disabled = perto and (feito or not sim.prog.stats.has(Campo.ROTACAO))
		y += 48
	Estilo.rotulo(corpo,fonte,Vector2(0,131),"As duas áreas cuidadas reduzem a espera das laranjas de 4 para 3 dias.")
	Estilo.botao(corpo,fonte,Vector2(0,169),Vector2(120,23),"Relatório de Ria",_ir.bind("ria"),false)
	Estilo.botao(corpo,fonte,Vector2(145,169),Vector2(120,23),"Vila",_ir.bind("encontros"),false)

func _plantar_refugio(id: String) -> void:
	var ok := Campo.plantar(sim,id)
	_ir("refugios")
	if ok:
		salvar_pedido.emit()
	else:
		status.text = "Confira os materiais e a distância da trilha."

func _encontros() -> void:
	Estilo.botao(corpo,fonte,Vector2(287,171),Vector2(124,22),"Trilhas de Ria",_ir.bind("refugios"),false).name="refugios"
	var st: Dictionary = sim.prog.stats
	var ouro := Color(1,0.86,0.45)
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Vila   ·   Use a mão livre na metade direita de cada ponto.",ouro)
	Estilo.rotulo(corpo,fonte,Vector2(0,24),"Banco na praça   ·   "+Lacos.TITULOS[Lacos.etapa(st)],ouro)
	Estilo.rotulo(corpo,fonte,Vector2(0,38),Lacos.horario(sim))
	Estilo.rotulo(corpo,fonte,Vector2(0,51),Lacos.proximo(sim))
	Estilo.botao(corpo,fonte,Vector2(305,27),Vector2(106,24),"Ir ao banco",_guiar.bind("banco_teo"),false)
	Estilo.rotulo(corpo,fonte,Vector2(0,77),"Soa   ·   Caixote a leste do acampamento",ouro)
	var dias := maxi(0,7+int(st.get(Lacos.TROCA,-7))-int(sim.day))
	var oferta: String = "Uma flor por sementes de "+Defs.CROPS[Lacos.semente(sim)].nome+"."
	Estilo.rotulo(corpo,fonte,Vector2(0,91),oferta if dias==0 else "Nova troca em %d dia(s)." % dias)
	if st.has(Lacos.ABRIGO):
		var pista := Lacos.escuta(sim)
		Estilo.rotulo(corpo,fonte,Vector2(0,105),pista if pista!="" else "Já dá para ouvir o fody no abrigo.")
	Estilo.botao(corpo,fonte,Vector2(305,78),Vector2(106,24),"Ao caixote",_guiar.bind("sementes_soa"),false)
	if Lacos.etapa(st)==4 or st.has(Lar.FILHA):
		Estilo.botao(corpo,fonte,Vector2(148,171),Vector2(128,22),"Casa e família",_ir.bind("lar"),false).name = "familia"
	if Lacos.etapa(st)==4:
		Estilo.rotulo(corpo,fonte,Vector2(0,129),"Teo pode escovar um zebu ao amanhecer, exceto na feira.")
		Estilo.botao(corpo,fonte,Vector2(305,121),Vector2(106,24),"Dispensar" if st.has(Lacos.AJUDA) else "Combinar",_ajuda_teo,false).name = "ajuda_teo"
	Estilo.botao(corpo,fonte,Vector2(0,171),Vector2(109,22),"Hoje",_ir.bind("hoje"),false)

func _ajuda_teo() -> void:
	if Lacos.combinar(sim):
		_ir("encontros")
		salvar_pedido.emit()

func _hoje() -> void:
	if not sim.carreira.is_empty():
		Estilo.botao(corpo,fonte,Vector2(206,-3),Vector2(100,19),"Vila",_ir.bind("encontros"),false).name = "vila_mm31"
	var ouro := Color(1,0.86,0.45)
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,"Hoje na ilha · "+sim.data_texto(),ouro)
	Estilo.botao(corpo,fonte,Vector2(312,-3),Vector2(100,19),"Diário",func() -> void: _ir("diario"),false)
	var r: Dictionary = sim.resumo_lavoura()
	var horta := "%d para colher · %d para regar" % [r.maduras,r.regar]
	if r.plantadas==0:
		var opcoes := PackedStringArray()
		for id in Defs.CROPS:
			var prev: Dictionary = sim.previsao_plantio(id)
			if prev.estado=="seguro" and prev.sementes>0:
				opcoes.append(Defs.CROPS[id].nome)
		horta = "Plante com segurança · "+", ".join(opcoes.slice(0,2)) if not opcoes.is_empty() else "Confira as estações antes de comprar sementes."
	var n: int = sim.racao_pendente_aves()
	var aves := "Faltam %d rações · %d na mochila" % [n,sim.inv.get("racao",0)] if n>0 else "Bando alimentado · %d ovos para recolher" % sim.ovos_prontos
	if sim.galinhas==0 and sim.pintos.is_empty():
		aves = "Lúcia recebe encomendas de galinhas na vila."
	var pf: Dictionary = sim.proxima_feira()
	var praca := "%s · faltam %d dias" % [pf.feira.nome,pf.dias]
	if pf.dias==0:
		praca = "%s · das %dh às %dh" % [pf.feira.nome,pf.feira.evento.abre/60,pf.feira.evento.fecha/60]
	var roteiro := "Observações de campo · %d/3" % Campo.total(sim)
	for id in Campo.PONTOS:
		if Campo.condicao(sim,id) in ["Observar","Seguir trilha"]:
			roteiro = "%s agora · %s" % [Campo.PONTOS[id][0],GuiaCampo.NOMES[id]]
			break
	var linhas := [
		["nabo","Horta",horta,"Planejar","planejar"],
		["ovo","Galinheiro",aves,"Animais","aves"],
		["flor","Com Ria",roteiro,"Ver trilhas","ria"],
		["milho","Vila",praca,"Ir à praça","praca"]]
	for i in linhas.size():
		var a: Array = linhas[i]
		var y := 23+i*44
		var ic := Estilo.slot(corpo,fonte,Vector2(0,y),Vector2(34,34),"hoje_"+a[0],func() -> void: pass)
		ic.mostrar(ItensUi.dados_slot(a[0],0,false,34))
		ic.disabled = true
		Estilo.rotulo(corpo,fonte,Vector2(41,y+1),a[1],ouro)
		Estilo.rotulo(corpo,fonte,Vector2(41,y+15),a[2])
		var destino: String = a[4]
		Estilo.botao(corpo,fonte,Vector2(318,y+4),Vector2(94,25),a[3],func() -> void:
			if destino=="praca":
				_guiar(destino)
			else:
				_ir(destino)
		,false).name = "hoje_"+destino

const Circuitos = preload("res://scripts/sim/circuitos.gd")

func _botao_circuitos(pos: Vector2) -> void:
	if not sim.carreira.is_empty():
		Estilo.botao(corpo,fonte,pos,Vector2(122,19),"Vola e Tovo",_ir.bind("vola"),false).name="circuitos"

func _circuito(r: int) -> void:
	var cor := Color("#ffcf86") if r==0 else Color("#9be2dc")
	var titulo := "Vola   ·   Ronda dos cochos" if r==0 else "Tovo   ·   Abrigos da ilha"
	Estilo.rotulo(corpo,fonte,Vector2.ZERO,titulo+"   %d/5" % Circuitos.total(sim,r),cor)
	Estilo.botao(corpo,fonte,Vector2(294,-3),Vector2(116,20),"Ver Tovo" if r==0 else "Ver Vola",_ir.bind("tovo" if r==0 else "vola"),false).name="trocar_circuito"
	var dica := "Meça comigo. Vamos alimentar aves e zebus de uma vez na varanda." if r==0 else "Pise leve. Procure as aves sem chuva ou neve. Siga a voz da rã ao cair da tarde."
	if Circuitos.total(sim,r)>0:
		dica="Cada entrega abre uma horta. Leve adubo e reveze a rega."
		if r==0 and sim.prog.stats.has("circuito_cozinha"):
			dica="Terça seca sem feira · caldo na cozinha às 20h20. Leve nabo, milho ou tomate."
	Estilo.rotulo(corpo,fonte,Vector2(0,19),dica)
	var y := 35
	for id in Circuitos.ROTAS[r]:
		var p: Array = Circuitos.POSTOS[id]
		var acao := Circuitos.motivo(sim,id)
		var ficha:=preload("res://scripts/sim/hortas_vila.gd").ficha(sim,id)
		var hora := "" if p[2]==26 else "  %02d–%02dh" % [p[1],p[2]]
		Estilo.rotulo(corpo,fonte,Vector2(0,y+4),GuiaCampo.NOMES[id],cor)
		Estilo.rotulo(corpo,fonte,Vector2(87,y+4),p[0]+hora if ficha.is_empty() else ficha.parceiro+" · "+ficha.nome+" · "+ficha.etapa)
		var b := Estilo.botao(corpo,fonte,Vector2(305,y),Vector2(105,20),acao if ficha.is_empty() else "Ver horta",_posto.bind(id),false)
		b.name="posto_"+id
		b.disabled=acao not in ["Guiar","Fazer","Observar","Entregar","Feito"]
		y += 24
	Estilo.botao(corpo,fonte,Vector2(0,169),Vector2(87,22),"Rotas",_ir.bind("rotas"),false)
	var ganho := "Ronda na varanda após a entrega" if r==0 else "Descanso diário nos quatro habitats após a entrega"
	if Circuitos.total(sim,r)<5:
		Estilo.rotulo(corpo,fonte,Vector2(98,174),ganho,cor)
	elif r==0:
		var custo := Circuitos.racoes(sim)
		var texto := "Ronda · %d rações" % custo if custo else "Cochos servidos"
		var alimentar := Estilo.botao(corpo,fonte,Vector2(96,169),Vector2(132,22),texto,_ronda.bind(custo),false)
		alimentar.name="ronda"
		alimentar.disabled=custo==0
		var usada: bool = sim.prog.stats.get(Circuitos.DEBULHA,0)==sim.day
		var debulha := Estilo.botao(corpo,fonte,Vector2(234,169),Vector2(176,22),"Debulha feita hoje" if usada else "1 milho → 3 sementes",_debulha,false)
		debulha.disabled=usada
		debulha.name="debulha"
	else:
		var feito: bool = sim.prog.stats.get(Circuitos.PAUSA,0)==sim.day
		Estilo.botao(corpo,fonte,Vector2(96,169),Vector2(313,22),"Já descansou hoje" if feito else "Descansar no habitat · até +15 energia",_pausa,false).disabled=feito

func _posto(id: String) -> void:
	var acao := Circuitos.motivo(sim,id)
	if acao=="Feito":
		sim.guia.definir(sim,id,true)
		fechar_menu()
		return
	if acao=="Guiar":
		sim.guia.definir(sim,id)
		sim.guia.caderno=aba
		fechar_menu()
		return
	if Circuitos.executar(sim,id):
		if sim.guia.destino==id:
			sim.guia.definir(sim,"")
		_ir(aba)
		status.text=Circuitos.POSTOS[id][4]
		salvar_pedido.emit()

func _debulha() -> void:
	var ok := Circuitos.debulhar(sim)
	_ir("vola")
	status.text="Vola separou três sementes de milho." if ok else "Traga uma espiga à cozinha da praça entre 8h e 18h."
	if ok:
		salvar_pedido.emit()

func _ronda(custo: int) -> void:
	var ok := Circuitos.ronda(sim,custo)
	_ir("vola")
	status.text="Os cochos estão servidos." if ok else "Vá até a varanda com ração suficiente para todos."
	if ok:
		salvar_pedido.emit()

func _pausa() -> void:
	var texto := Circuitos.descansar(sim)
	_ir("tovo")
	status.text=texto if texto!="" else "Visite um dos quatro habitats com energia abaixo do máximo."
	if texto!="":
		salvar_pedido.emit()

## Diário de viagem. A anotação e a reprodução ocupam botões diferentes.
var _local_cancao := ""
var _tocando_cancao := ""

func _abrir_cancoes() -> void:
	_local_cancao = ""
	_ir("cancoes")

func _parar_cancao() -> void:
	if _tocando_cancao != "":
		_tocando_cancao = ""
		ouvir_cancao.emit("")

func _escolher_cancao(id: String) -> void:
	_parar_cancao()
	_local_cancao = id
	_ir("cancoes")

func _tocar_cancao(id: String) -> void:
	var faixa := "canto_"+id
	if aba != "cancoes" or _local_cancao != id or not Cancoes.liberada(sim,faixa):
		return
	if _tocando_cancao == faixa:
		_parar_cancao()
	else:
		_tocando_cancao = faixa
		ouvir_cancao.emit(faixa)
	_ir("cancoes")

func _anotar_cancao(id: String) -> void:
	if aba != "cancoes" or _local_cancao != id or not Cancoes.registrar(sim,id):
		return
	if sim.guia.destino==id and sim.guia.caderno in ["","cancoes"]:
		sim.guia.definir(sim,"")
	_ir("cancoes")
	salvar_pedido.emit()

func _guiar_cancao(id: String) -> void:
	if aba != "cancoes" or _local_cancao != id or Cancoes.estado(sim,id)!="Guiar":
		return
	sim.guia.definir(sim,id)
	sim.guia.caderno = "cancoes"
	fechar_menu()

func _cancoes() -> void:
	const Guia = preload("res://scripts/sim/guia_mundo.gd")
	var ouro := Color("ffdf90")
	var verde := Color("baf0c5")
	var n := Cancoes.total(sim)
	Estilo.rotulo(corpo,fonte,Vector2(0,3),"Canções da ilha · %d/%d" % [n,Cancoes.LOCAIS.size()],ouro)
	Estilo.botao(corpo,fonte,Vector2(316,0),Vector2(98,20),"Descobertas",_ir.bind("colecoes"),false).name = "cancoes_voltar"
	if _local_cancao == "":
		_local_cancao = "pomar"
		for local in Cancoes.LOCAIS:
			if Cancoes.perto(sim,local):
				_local_cancao = local
				break
	var i := 0
	for local in Cancoes.LOCAIS:
		var feita := Cancoes.dia_registro(sim,local)>0
		var nome: String = "Praça" if local=="praca" else Guia.NOMES[local]
		var b := Estilo.botao(corpo,fonte,Vector2(0,25+30*i),Vector2(138,26),("%02d  " % (i+1))+nome+("  *" if feita else ""),_escolher_cancao.bind(local))
		b.name = "cancao_"+local
		b.disabled = local==_local_cancao
		if b.disabled:
			b.add_theme_color_override("font_disabled_color",ouro)
		i += 1
	var id := _local_cancao
	var f: Dictionary = Cancoes.LOCAIS[id]
	var dia := Cancoes.dia_registro(sim,id)
	var acao := Cancoes.estado(sim,id)
	var destino: String = "Praça · junto ao quadro" if id=="praca" else Guia.NOMES[id]
	Estilo.rotulo(corpo,fonte,Vector2(152,30),f.titulo if dia else destino,ouro)
	var detalhe := "Anotada no dia %d · %s" % [dia,destino] if dia else Cancoes.condicoes(id)
	Estilo.rotulo(corpo,fonte,Vector2(152,51),detalhe,verde)
	var texto := Estilo.rotulo(corpo,fonte,Vector2(152,75),"")
	texto.name = "cancao_texto"
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.size = Vector2(255,57)
	texto.text = f.nota if dia else f.pista
	if dia:
		var tocando := _tocando_cancao == "canto_"+id
		Estilo.rotulo(corpo,fonte,Vector2(152,144),"*  Canção anotada" if n<6 else "O caderno está completo!",verde)
		Estilo.botao(corpo,fonte,Vector2(280,172),Vector2(130,27),"Parar" if tocando else "Ouvir",_tocar_cancao.bind(id),false).name = "cancao_ouvir"
	else:
		var dica := "Abra o menu ao chegar." if acao=="Guiar" else ("Anote a canção neste lugar." if acao=="Anotar" else "Volte em outra hora ou outro dia.")
		Estilo.rotulo(corpo,fonte,Vector2(152,144),dica,verde)
		var resposta := _guiar_cancao.bind(id) if acao=="Guiar" else _anotar_cancao.bind(id)
		var botao := Estilo.botao(corpo,fonte,Vector2(152,172),Vector2(122,27),acao,resposta,false)
		botao.name = "cancao_acao"
		botao.disabled = acao not in ["Guiar","Anotar"]
