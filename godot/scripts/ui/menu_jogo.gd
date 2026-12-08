extends CanvasLayer
## Menu do jogo (pausa): Mochila (comer), Pericias, Amigos e Opcoes (volume, salvar). Todas as acoes passam pela FarmSim; esta tela so mostra e despacha.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
signal fechado
signal volume_mudou(bus: String, valor: float)
signal salvar_pedido
signal titulo_pedido
var sim: Object
var fonte: Font
var cfg: Dictionary = {}
var aba: String = "mochila"
var mochila_pagina: int = 0
const MOCHILA_POR_PAG: int = 5
var corpo: Control
var status: Label
const ABAS := [["mochila", "Mochila"], ["diario", "Diário"], ["pericias", "Perícias"], ["amigos", "Amigos"], ["opcoes", "Opções"]]
const LARG: float = 350.0
const ALT: float = 236.0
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
		var b: Button = Estilo.botao(np, fonte, Vector2(x, 8), Vector2(54, 16), a[1], func() -> void: _ir(id), false)
		b.name = "aba_" + id
		x += 57.0
	Estilo.botao(np, fonte, Vector2(LARG - 52, 8), Vector2(40, 16), "Fechar", fechar_menu, false).name = "fechar"
	corpo = Control.new()
	corpo.position = Vector2(12, 30)
	corpo.size = Vector2(LARG - 24, ALT - 56)
	np.add_child(corpo)
	status = Estilo.rotulo(np, fonte, Vector2(14, ALT - 20), "")
	_ir("mochila")

func _limpa() -> void:
	for c in corpo.get_children():
		corpo.remove_child(c)          # sai da arvore na hora: nomes dos novos botoes nao colidem com os antigos
		c.queue_free()

func _ir(id: String) -> void:
	aba = id
	_limpa()
	status.text = ""
	match id:
		"mochila": _mochila()
		"diario": _diario()
		"pericias": _pericias()
		"amigos": _amigos()
		"opcoes": _opcoes()

func _mochila() -> void:
	var y: float = 0.0
	Estilo.rotulo(corpo, fonte, Vector2(0, y), "%s - %s" % [sim.nome, sim.fazenda], Color(1, 0.86, 0.45))
	y += 12.0
	Estilo.rotulo(corpo, fonte, Vector2(0, y), "%d moedas   energia %d/%d" % [sim.gold, sim.energy, sim.energia_max()])
	y += 14.0
	var itens: Array = []
	for k in sim.inv.keys():
		if int(sim.inv[k]) > 0 and Defs.ITENS.has(k):
			itens.append(k)
	var paginas: int = maxi(1, ceili(float(itens.size()) / MOCHILA_POR_PAG))
	mochila_pagina = clampi(mochila_pagina, 0, paginas - 1)
	for i in range(mochila_pagina * MOCHILA_POR_PAG, mini(itens.size(), (mochila_pagina + 1) * MOCHILA_POR_PAG)):
		var k: String = String(itens[i])
		var it: Dictionary = Defs.ITENS[k]
		var venda: String = "  venda %d" % int(it.venda) if int(it.get("venda", 0)) > 0 else ""
		Estilo.rotulo(corpo, fonte, Vector2(0, y + 4), "%s x%d%s" % [it.nome, int(sim.inv[k]), venda])
		var e: int = sim.energia_do_item(k)
		if e > 0:
			var item: String = k
			var b: Button = Estilo.botao(corpo, fonte, Vector2(corpo.size.x - 78, y), Vector2(78, 16), "Comer +%d" % e, func() -> void: _comer(item), false)
			b.disabled = sim.energy >= sim.energia_max()
			b.name = "comer_" + k
		y += 18.0
	if itens.is_empty():
		Estilo.rotulo(corpo, fonte, Vector2(0, y + 4), "A mochila está vazia.")
	if paginas > 1:
		var prev: Button = Estilo.botao(corpo, fonte, Vector2(0, 132), Vector2(70, 18), "Anterior", func() -> void: _mudar_mochila(-1), false)
		prev.name = "mochila_anterior"
		prev.disabled = mochila_pagina == 0
		Estilo.rotulo(corpo, fonte, Vector2(123, 136), "%d / %d" % [mochila_pagina + 1, paginas])
		var next: Button = Estilo.botao(corpo, fonte, Vector2(corpo.size.x - 70, 132), Vector2(70, 18), "Próxima", func() -> void: _mudar_mochila(1), false)
		next.name = "mochila_seguinte"
		next.disabled = mochila_pagina + 1 >= paginas

func _mudar_mochila(delta: int) -> void:
	mochila_pagina += delta
	_ir("mochila")

func _comer(item: String) -> void:
	var r: Dictionary = sim.comer(item)
	_ir("mochila")
	status.text = ("Energia +%d" % int(r.ganho)) if r.ok else {"energia_cheia": "Energia já está cheia.", "sem_item": "Você não tem mais isso.", "nao_comestivel": "Não dá para comer."}.get(String(r.motivo), "Não deu.")

## Diario: missoes ativas com progresso, total cumprido e o estado das melhorias de ferramenta.
func _diario() -> void:
	var y: float = 0.0
	var ativas: Array = sim.prog.ativas(sim)
	var feitas: int = sim.prog.missoes_ok.size()
	Estilo.rotulo(corpo, fonte, Vector2(0, y), "Objetivos   %d / %d cumpridos" % [feitas, Progresso.MISSOES.size()], Color(1, 0.86, 0.45))
	y += 14.0
	if ativas.is_empty():
		Estilo.rotulo(corpo, fonte, Vector2(0, y), "Sem objetivos no momento. Continue cuidando da fazenda.")
		y += 14.0
	for a in ativas:
		Estilo.rotulo(corpo, fonte, Vector2(0, y), "%s   %d/%d" % [a.titulo, int(a.atual), int(a.meta)])
		y += 11.0
		var barra: ColorRect = ColorRect.new()
		barra.position = Vector2(0, y)
		barra.size = Vector2(corpo.size.x, 4)
		barra.color = Color(0.17, 0.10, 0.06)
		corpo.add_child(barra)
		var cheia: ColorRect = ColorRect.new()
		cheia.position = Vector2(1, y + 1)
		cheia.size = Vector2((corpo.size.x - 2) * float(a.atual) / float(maxi(1, a.meta)), 2)
		cheia.color = Color(0.85, 0.7, 0.25)
		corpo.add_child(cheia)
		y += 6.0
		_dica(Vector2(0, y), String(a.texto))
		y += 24.0
	var mel: Array = []
	for id in Defs.MELHORIAS.keys():
		mel.append(String(Defs.MELHORIAS[id].niveis[sim.prog.nivel_mel(id)].nome))
	_dica(Vector2(0, ALT - 56 - 24), "Equipamento: " + ", ".join(mel))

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

func _dica(p: Vector2, t: String) -> void:
	var l: Label = Estilo.rotulo(corpo, fonte, p, t, Color(0.8, 0.74, 0.6))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(corpo.size.x, 0)
	l.size = Vector2(corpo.size.x, 24)

func _amigos() -> void:
	var y: float = 0.0
	for id in Moradores.DADOS.keys():
		var d: Dictionary = Moradores.DADOS[id]
		var pts: int = int(sim.vizinhos.amizades[id].pontos)
		Estilo.rotulo(corpo, fonte, Vector2(0, y), "%s - %s (%d)" % [d.nome, NOMES_TIER[sim.vizinhos.tier(id)], pts])
		_dica(Vector2(0, y + 11), String(d.descricao))
		var gosta: Array = []
		for g in d.gosta:
			gosta.append(String(Defs.ITENS[g].nome))
		_dica(Vector2(0, y + 24), "Aniversário: %s %d. Gosta de: %s" % [["Primavera", "Verão", "Outono", "Inverno"][int(d.aniversario[0])], int(d.aniversario[1]), ", ".join(gosta)])
		y += 52.0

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
	fechado.emit()
	queue_free()
