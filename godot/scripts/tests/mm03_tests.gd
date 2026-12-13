extends SceneTree
## MM03: perícias, comer/cozinhar, coleta, pesca, pecuária (chocar/pintos/humor), moradores (rotina real, diálogo, presentes) e save v3.
## Positivos, negativos e integrados. Sem render: roda em --headless.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func _novo():
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	return s

func _por(s: Object, cell: Vector2i, facing: String) -> void:
	s.pos = FarmSim._centro(cell)
	s.facing = facing

func _tool(s: Object, nome: String) -> void:
	while s.tool_name() != nome:
		s.next_tool()

## Procura uma célula caminhável de frente para a lagoa; devolve [celula_do_jogador, direcao].
func _margem(s: Object) -> Array:
	var dirs: Dictionary = {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if s.lay.bloqueada(c) or s.lay.terreno(c) == "w":
				continue
			for k in dirs.keys():
				if s.lay.terreno(c + dirs[k]) == "w":
					return [c, k]
	return []

func _dormir_n(s: Object, n: int) -> void:
	for i in range(n):
		s.dormir(false)

func rodar() -> void:
	_pericias()
	_comer_cozinhar()
	_coleta()
	_pesca()
	_pecuaria()
	_moradores_rotina()
	_rotinas_viaveis()
	_moradores_social()
	_save_v3()
	print("MM03_CHECKS=%d" % checks)
	if falhas > 0:
		print("MM03_FALHAS=%d" % falhas)
		quit(1)
	else:
		print("MM03_TESTES_OK")
		quit(0)

# ---------------------------------------------------------------- perícias
func _pericias() -> void:
	var s = _novo()
	check(s.nivel("agricultura") == 0, "pericia comeca no nivel 0")
	check(not s.ganha_xp("agricultura", 14) and s.nivel("agricultura") == 0, "14 xp: ainda nivel 0")
	check(s.ganha_xp("agricultura", 1) and s.nivel("agricultura") == 1, "15 xp sobe ao nivel 1 e avisa")
	check(s.log.has("nivel_agricultura"), "subir de nivel registra evento")
	s.ganha_xp("agricultura", 100000)
	check(s.nivel("agricultura") == Defs.XP_NIVEL.size() - 1, "nivel maximo e limitado pela tabela")
	# efeito: nivel 3 reduz 1 de energia da enxada (4 -> 3); nunca abaixo de 1; regador base 2 nunca vira 0
	var t = _novo()
	_tool(t, "enxada")
	check(t.custo_energia("lavrar") == 4, "enxada custa 4 no nivel 0")
	t.xp.agricultura = 80
	check(t.nivel("agricultura") == 3 and t.custo_energia("lavrar") == 3, "nivel 3 reduz custo da enxada para 3")
	t.xp.agricultura = 1000
	check(t.custo_energia("lavrar") >= 1, "custo da enxada nunca chega a zero")
	_tool(t, "regador")
	check(t.custo_energia("regar") >= 1, "custo do regador nunca chega a zero")
	check(t.custo_energia("colher") == 0, "colher nao custa energia")
	# integrado: lavrar e plantar rendem xp
	var u = _novo()
	var plot := Vector2i(8, 13)
	_por(u, plot + Vector2i(0, -1), "baixo")
	_tool(u, "enxada")
	var antes: int = int(u.xp.agricultura)
	check(u.usar().ok, "lavrar funciona")
	_tool(u, "sementes")
	check(u.usar().ok and int(u.xp.agricultura) == antes + 1, "plantar rende 1 xp de agricultura")

# ---------------------------------------------------------------- comer e cozinhar
func _comer_cozinhar() -> void:
	var s = _novo()
	s.energy = 20
	s.inv.nabo = 1
	var r: Dictionary = s.comer("nabo")
	check(r.ok and r.ganho == Defs.ITENS.nabo.comer and s.energy == 20 + Defs.ITENS.nabo.comer and s.inv.nabo == 0, "comer nabo recupera energia e consome 1")
	check(not s.comer("nabo").ok and s.comer("nabo").motivo == "sem_item", "comer sem item falha")
	s.inv.ovo = 3
	check(s.comer("semente_nabo").motivo == "nao_comestivel", "semente nao e comestivel")
	s.energy = Defs.ENERGY_MAX
	s.inv.nabo = 2
	var snap: String = JSON.stringify(s.para_dict())
	check(s.comer("nabo").motivo == "energia_cheia" and JSON.stringify(s.para_dict()) == snap, "energia cheia: recusa sem mudar estado")
	s.energy = Defs.ENERGY_MAX - 3
	check(s.comer("nabo").ganho == 3, "ganho limitado ao espaco restante da barra")
	# cozinha
	var c = _novo()
	c.inv.ovo = 2
	check(c.cozinhar("omelete").motivo == "longe_do_fogao", "nao cozinha fora da casa")
	c.loc = "casa"
	check(c.cozinhar("receita_fantasma").motivo == "receita_desconhecida", "receita desconhecida")
	c.inv.ovo = 1
	check(not c.pode_cozinhar("omelete") and c.cozinhar("omelete").motivo == "faltam_ingredientes" and c.inv.ovo == 1, "faltam ingredientes: nada e consumido")
	c.inv.ovo = 2
	check(c.cozinhar("omelete").ok and c.inv.ovo == 0 and c.inv.omelete == 1 and int(c.xp.culinaria) == 5, "omelete: consome 2 ovos, gera prato e xp")
	c.inv.nabo = 2; c.inv.ovo = 1
	check(c.cozinhar("ensopado").ok and c.inv.nabo == 0 and c.inv.ovo == 0, "ensopado consome nabo x2 + ovo")
	# prato rende mais com culinaria; item cru nao muda
	var base: int = c.energia_do_item("omelete")
	c.xp.culinaria = 220
	check(c.energia_do_item("omelete") > base and c.energia_do_item("nabo") == Defs.ITENS.nabo.comer, "culinaria melhora so pratos")
	# contexto: fogao na casa
	c.pos = FarmSim._centro(Vector2i(12, 6)); c.facing = "cima"
	check(c.contexto().tipo == "cozinhar" and c.contexto().ok, "contexto no fogao e cozinhar")
	# integrado: remessa vende prato e peixe pelo preco de ITENS
	var v = _novo()
	v.inv.omelete = 1; v.inv.truta = 2; v.inv.nabo = 1; v.inv.flor = 1
	var ouro: int = v.gold
	v.remessa = {}
	for k in v.inv.keys():
		if int(Defs.ITENS.get(k, {}).get("venda", 0)) > 0 and int(v.inv[k]) > 0:
			v.remessa[k] = int(v.inv[k]); v.inv[k] = 0
	v.dormir(false)
	var esperado: int = Defs.ITENS.omelete.venda + 2 * Defs.ITENS.truta.venda + Defs.ITENS.nabo.venda + Defs.ITENS.flor.venda
	check(v.gold - ouro >= esperado, "remessa paga pelos precos de ITENS (%d)" % esperado)

# ---------------------------------------------------------------- coleta de flores
func _coleta() -> void:
	var s = _novo()
	var achada: String = ""
	var cel := Vector2i.ZERO
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var f: String = s.lay.flor_em(Vector2i(x, y))
			if f != "" and achada == "":
				achada = f; cel = Vector2i(x, y)
	check(achada != "", "o layout tem flores colhiveis")
	if achada == "":
		return
	# fica em frente a flor vinda de uma celula vizinha caminhavel
	var viz: Vector2i = Vector2i.ZERO; var dir: String = ""
	for d in {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}.keys():
		var dv: Vector2i = {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}[d]
		var cand: Vector2i = cel - dv
		if not s.lay.bloqueada(cand) and dir == "":
			viz = cand; dir = d
	_tool(s, "mao")
	_por(s, viz, dir)
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "colher_flor" and ctx.ok, "mao diante de flor oferece colher")
	check(s.usar().ok and s.inv.flor == 1 and int(s.xp.coleta) == 2, "colher da 1 flor e xp de coleta")
	check(s.contexto().tipo != "colher_flor", "flor colhida some do contexto")
	_dormir_n(s, Defs.FLOR_REBROTA_DIAS - 1)
	check(not s.flor_disponivel(achada), "ainda nao rebrotou antes de %d dias" % Defs.FLOR_REBROTA_DIAS)
	_dormir_n(s, 1)
	check(s.flor_disponivel(achada), "rebrota apos %d dias" % Defs.FLOR_REBROTA_DIAS)
	# inverno: nao ha flores
	var w = _novo()
	w.day = Defs.DIAS_ESTACAO * 3 + 2
	check(w.estacao() == 3 and not w.flor_disponivel(achada), "no inverno nao ha flores")
	_tool(w, "mao"); _por(w, viz, dir)
	check(w.contexto().tipo != "colher_flor", "inverno: contexto nao oferece colher")
	# nivel alto de coleta rende mais flores
	var z = _novo()
	z.xp.coleta = 220
	_tool(z, "mao"); _por(z, viz, dir)
	z.usar()
	check(int(z.inv.flor) >= 2, "coleta nivel 5 colhe mais de uma flor")

# ---------------------------------------------------------------- pesca
func _pesca() -> void:
	var s = _novo()
	var m: Array = _margem(s)
	check(not m.is_empty(), "ha margem de lagoa alcancavel")
	if m.is_empty():
		return
	_tool(s, "mao")
	_por(s, m[0], m[1])
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "pescar" and ctx.ok, "mao diante da agua oferece pescar")
	var e0: int = s.energy
	check(s.usar().ok and e0 - s.energy == Defs.PESCA_CUSTO and s.pescas == 1, "pescar custa energia e conta lancamento")
	# determinismo: mesma semente, mesmo peixe
	check(s.peixe_sorteado(12345) == s.peixe_sorteado(12345), "sorteio e determinista pela semente")
	# distribuicao por estacao: inverno nunca da bagre; todas as especies existem em alguma estacao
	var visto: Dictionary = {}
	for est in range(4):
		var t = _novo()
		t.day = Defs.DIAS_ESTACAO * est + 2
		for sem in range(0, 4000, 7):
			var p: String = t.peixe_sorteado(sem)
			visto[p] = true
			if est == 3:
				check(p != "bagre", "inverno sem bagre (semente %d)" % sem) if p == "bagre" else null
	check(visto.has("carpa") and visto.has("truta") and visto.has("bagre"), "as tres especies saem em alguma estacao")
	# resolver
	var r: Dictionary = s.pescar_resolver(true)
	check(r.ok and int(s.inv.get(r.peixe, 0)) == 1 and int(s.xp.pesca) >= 4, "acertar a janela traz um peixe e xp")
	var antes: Dictionary = {"inv": s.inv.duplicate()}
	var f: Dictionary = s.pescar_resolver(false)
	check(not f.ok and f.motivo == "escapou" and s.inv == antes.inv, "errar a janela: peixe escapa e nada entra no inventario")
	# negativos
	var b = _novo()
	b.energy = 1
	var mb: Array = _margem(b)
	_tool(b, "mao"); _por(b, mb[0], mb[1])
	check(not b.contexto().ok, "sem energia: pescar indisponivel")
	var snap: String = JSON.stringify(b.para_dict())
	check(not b.usar().ok and JSON.stringify(b.para_dict()) == snap, "pescar sem energia nao altera o estado")
	# nivel melhora a janela
	var n = _novo()
	var j0: float = n.pesca_janela()
	n.xp.pesca = 220
	check(n.pesca_janela() > j0, "nivel de pesca aumenta a janela de reacao")
	check(n.pesca_espera() >= 1.5 and n.pesca_espera() <= 4.0, "espera da mordida dentro da faixa")

# ---------------------------------------------------------------- pecuária
func _pecuaria() -> void:
	var s = _novo()
	s.inv.ovo = 2
	_por(s, Vector2i(18, 8), "cima")
	s.alimentadas = s.galinhas
	s.ovos_prontos = 0
	check(s.contexto().tipo == "chocar" and s.contexto().ok, "coop: com ovos e vaga, oferece chocar")
	check(s.usar().ok and s.chocando.size() == 1 and s.inv.ovo == 1, "chocar usa 1 ovo")
	check(not s.contexto().ok, "so um ninho por vez")
	var g0: int = s.galinhas
	_dormir_n(s, Defs.DIAS_CHOCAR - 1)
	check(s.pintos.is_empty() and s.chocando.size() == 1, "ovo ainda chocando antes do prazo")
	_dormir_n(s, 1)
	check(s.pintos.size() == 1 and s.chocando.is_empty() and s.log.has("pinto_nasceu"), "ovo choca em %d dias" % Defs.DIAS_CHOCAR)
	_dormir_n(s, Defs.DIAS_PINTO)
	check(s.pintos.is_empty() and s.galinhas == g0 + 1 and s.log.has("pinto_cresceu"), "pinto vira galinha em %d dias" % Defs.DIAS_PINTO)
	# sem vaga: nao oferece chocar
	var c = _novo()
	c.galinhas = c.vagas_galinheiro
	c.inv.ovo = 1
	c.alimentadas = c.galinhas
	_por(c, Vector2i(18, 8), "cima")
	check(c.contexto().tipo != "chocar", "galinheiro lotado: nao choca")
	# compra respeita ovo no ninho + pintos
	var k = _novo()
	k.galinhas = 2; k.pintos = [1]; k.chocando = [2]; k.gold = 1000
	var gs: String = JSON.stringify(k.para_dict())
	check(not k.comprar("galinha").ok and JSON.stringify(k.para_dict()) == gs, "compra recusada: ninho e pintos ocupam as vagas")
	# humor: bem tratadas sobem, esquecidas descem
	var h = _novo()
	h.felicidade = 5
	h.alimentadas = h.galinhas
	h.dormir(false)
	check(h.felicidade == 6, "todas alimentadas: humor +1")
	h.dormir(false)
	check(h.felicidade == 4, "esquecidas: humor -2")
	for i in range(10):
		h.dormir(false)
	check(h.felicidade == 0, "humor nunca passa de 0")
	h.felicidade = Defs.FELICIDADE_MAX
	h.alimentadas = h.galinhas
	h.dormir(false)
	check(h.felicidade == Defs.FELICIDADE_MAX, "humor nunca passa do maximo")
	# humor alto + 4 galinhas alimentadas rendem 1 ovo extra
	var e = _novo()
	e.galinhas = 4; e.felicidade = 8; e.alimentadas = 4; e.ovos_prontos = 0
	e.dormir(false)
	check(e.ovos_prontos == 5, "humor >= 8 com bando de 4: ovo extra (%d)" % e.ovos_prontos)
	var f = _novo()
	f.galinhas = 4; f.felicidade = 3; f.alimentadas = 4; f.ovos_prontos = 0
	f.dormir(false)
	check(f.ovos_prontos == 4, "humor baixo: sem ovo extra")

# ---------------------------------------------------------------- moradores: rotina andando de verdade
func _moradores_rotina() -> void:
	var s = _novo()
	s.day = 2
	s.vizinhos.novo_dia(2)
	var teo = s.vizinhos
	s.minute = 350.0
	_por(s, Vector2i(2, 2), "baixo")
	for i in range(10):
		s.tick_mundo(0.1)
	check(not teo.presente("teo"), "antes das 07:00 o Teo nao esta no mapa")
	s.minute = 421.0
	s.tick_mundo(0.016)
	check(teo.presente("teo"), "as 07:00 o Teo aparece pela borda")
	var ent := Vector2i(Moradores.DADOS.teo.entrada[0], Moradores.DADOS.teo.entrada[1])
	check(teo.celula("teo").distance_to(Vector2(ent)) <= 1.5, "aparece na entrada leste, nao no meio da fazenda")
	var destino := Vector2i(65, 9)
	var anterior: Vector2 = teo.estado.teo.pos
	var maior_salto: float = 0.0
	var andou: bool = false
	var t: float = 0.0
	while t < 120.0 and teo.celula("teo") != destino:
		s.tick_mundo(0.1)
		var p: Vector2 = teo.estado.teo.pos
		maior_salto = maxf(maior_salto, p.distance_to(anterior))
		anterior = p
		andou = andou or teo.andando("teo")
		check(not s.lay.bloqueada(teo.celula("teo")), "Teo nunca pisa em celula bloqueada") if s.lay.bloqueada(teo.celula("teo")) else null
		t += 0.1
	check(teo.celula("teo") == destino, "Teo chega ao primeiro ponto da rotina (%s)" % str(teo.celula("teo")))
	check(andou and maior_salto <= Moradores.VEL * 0.1 + 0.01, "chegou andando, sem teleporte (maior passo %.2f px)" % maior_salto)
	# bloqueio fisico: jogador nao atravessa o Teo e o contexto oferece conversar
	var cel: Vector2i = teo.celula("teo")
	check(s.bloqueada(cel), "celula do Teo bloqueia o jogador")
	_por(s, cel + Vector2i(0, 1), "cima")
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "conversar" and ctx.morador == "teo", "de frente para o Teo: conversar")
	# fim de tarde: sai pelo caminho e some
	s.minute = 1081.0
	var sumiu: bool = false
	t = 0.0
	while t < 300.0:
		s.tick_mundo(0.1)
		t += 0.1
		if not teo.presente("teo"):
			sumiu = true
			break
	check(sumiu, "as 18:00 o Teo volta a pe para casa e sai do mapa")
	# convivencia: o morador nunca entra numa celula que o pe do jogador toca (nao pode prender o jogador no colisor)
	var j = _novo()
	j.day = 2; j.vizinhos.novo_dia(2)
	j.minute = 845.0                                          # tarde: ponto (30,17) na estrada da fazenda
	j.tick_mundo(0.016)
	var presos: int = 0
	j.pos = FarmSim._centro(Vector2i(30, 17))
	# o jogador fica parado no meio do caminho do Teo (corredor de 1 celula) e o relogio congela
	for i in range(1500):
		j.minute = 845.0
		j.tick_mundo(0.05)
		if j.bloqueada(j.celula()) or not j._pe_livre(j.pos):
			presos += 1
	check(presos == 0, "Teo nunca entra na celula do jogador parado no corredor (%d quadros presos)" % presos)
	check(j.vizinhos.presente("teo") and j.vizinhos.celula("teo") != j.celula(), "o Teo esperou fora da celula do jogador")
	j.pos = FarmSim._centro(Vector2i(31, 19))                # jogador sai da frente (estrada ao sul da cerca)
	for i in range(2400):
		j.minute = 845.0
		j.tick_mundo(0.05)
	check(j.vizinhos.celula("teo") == Vector2i(30, 17), "livre o caminho, o Teo segue e chega ao ponto")
	# contorno: numa estrada de 2 celulas, o jogador parado na frente nao impede o Teo de passar
	var k = _novo()
	k.day = 6; k.vizinhos.novo_dia(6)
	k.minute = 970.0                                          # fim de semana: ponto da tarde (20,19), lagoa da fazenda
	k.pos = FarmSim._centro(Vector2i(24, 20))
	var contornou: bool = false
	for i in range(4000):
		k.minute = 970.0
		k.tick_mundo(0.05)
		if k.vizinhos.celula("teo") == Vector2i(20, 19):
			contornou = true
			break
		if not k._pe_livre(k.pos):
			check(false, "jogador preso no colisor durante o contorno")
			break
	check(contornou, "com o jogador parado na estrada, o Teo contorna e chega a margem (%s)" % str(k.vizinhos.celula("teo")))
	check(k._pe_livre(k.pos), "o jogador nao foi preso durante o contorno")
	# chuva: rotina de abrigo, nao aparece
	var r = _novo()
	r.clima_forcado = "chuva"
	r.day = 3
	r.dormir(false)
	check(r.clima == "chuva", "dia de chuva")
	r.minute = 600.0
	for i in range(30):
		r.tick_mundo(0.1)
	check(not r.vizinhos.presente("teo"), "com chuva o Teo fica em casa")
	# fim de semana tem outra rotina
	check(r.vizinhos.tipo_de_dia(5, "sol") == "fim" and r.vizinhos.tipo_de_dia(1, "sol") == "util" and r.vizinhos.tipo_de_dia(1, "neve") == "abrigo", "tipos de dia: util/fim/abrigo")

## Dados da rotina: cada ponto e alcancavel e cada trecho cabe no intervalo seguinte ao ritmo do jogo (5 min de jogo por s real, 34 px/s).
func _rotinas_viaveis() -> void:
	var s = _novo()
	var v = s.vizinhos
	for id in Moradores.DADOS.keys():
		var d: Dictionary = Moradores.DADOS[id]
		var ent := Vector2i(int(d.entrada[0]), int(d.entrada[1]))
		check(not s.lay.bloqueada(ent), "%s: entrada livre" % id)
		for tipo in d.rotina.keys():
			var r: Array = d.rotina[tipo]
			var atual: Variant = null
			for i in range(r.size()):
				var cel: Variant = r[i].cell
				var fim: float = float(r[i + 1].de) if i + 1 < r.size() else 1440.0
				var dur: float = fim - float(r[i].de)
				var de: Vector2i = ent
				if atual != null:
					de = Vector2i(int(atual[0]), int(atual[1]))
				var para: Vector2i = ent
				if cel != null:
					para = Vector2i(int(cel[0]), int(cel[1]))
					check(not s.lay.bloqueada(para) and s.lay.terreno(para) != "w", "%s/%s: ponto %s e caminhavel" % [id, tipo, str(para)])
				var cam: Array = v._bfs(de, para) if de != para else []
				check(de == para or not cam.is_empty(), "%s/%s: %s alcanca %s" % [id, tipo, str(de), str(para)])
				var min_jogo: float = float(cam.size()) * float(Defs.TILE) / Moradores.VEL * Defs.MIN_PER_SECOND
				check(min_jogo <= dur * 0.8, "%s/%s: trecho %s->%s leva %.0f min de jogo e o intervalo tem %.0f" % [id, tipo, str(de), str(para), min_jogo, dur])
				atual = cel

# ---------------------------------------------------------------- moradores: conversa, amizade, presentes
func _moradores_social() -> void:
	var s = _novo()
	var v = s.vizinhos
	check(v.tier("teo") == "desconhecido", "comeca desconhecido")
	var a: Dictionary = s.conversar_com("teo")
	check(a.pontos == 20 and a.texto != "" and a.nome == "Teo", "primeira conversa do dia rende 20 pontos")
	var b: Dictionary = s.conversar_com("teo")
	check(b.pontos == 0 and int(v.amizades.teo.pontos) == 20, "segunda conversa no mesmo dia nao rende")
	s.dormir(false)
	check(s.conversar_com("teo").pontos == 20, "no dia seguinte rende de novo")
	# tiers
	check(Moradores.tier_de(99) == "desconhecido" and Moradores.tier_de(100) == "conhecido" and Moradores.tier_de(300) == "amigo" and Moradores.tier_de(600) == "proximo", "limiares de amizade")
	# falas mudam de acordo com o tier
	var falas: Dictionary = {}
	for t in ["desconhecido", "conhecido", "amigo", "proximo"]:
		for dia in range(1, 12):
			v.amizades.teo.pontos = {"desconhecido": 0, "conhecido": 100, "amigo": 300, "proximo": 600}[t]
			v.amizades.teo.falou_hoje = false
			var r: Dictionary = v.conversar("teo", dia, 0, "sol")
			falas[r.texto] = true
		check(v.tier("teo") == t, "tier %s mantido" % t)
	check(falas.size() >= 8, "dialogos variados entre tiers/dias (%d falas distintas)" % falas.size())
	# presentes
	var g = _novo()
	var vi = g.vizinhos
	g.inv.truta = 3; g.inv.nabo = 3; g.inv.flor = 3
	var r1: Dictionary = g.presentear("teo", "truta")
	check(r1.ok and r1.reacao == "adora" and r1.pontos == 80 and g.inv.truta == 2, "presente adorado: +80 e consome o item")
	var r2: Dictionary = g.presentear("teo", "flor")
	check(not r2.ok and r2.motivo == "ja_presenteou_hoje" and g.inv.flor == 3, "so 1 presente por dia; item preservado")
	g.dormir(false)
	var r3: Dictionary = g.presentear("teo", "nabo")
	check(r3.ok and r3.reacao == "nao_gosta" and r3.pontos == -20 and int(vi.amizades.teo.pontos) == 60, "presente detestado: -20")
	g.dormir(false)
	check(not g.presentear("teo", "flor").ok and g.presentear("teo", "flor").motivo == "limite_semanal", "maximo de 2 presentes por semana")
	check(g.presentear("teo", "ouro_fantasma").motivo == "sem_item", "presente sem item")
	g.inv.semente_nabo = 1; g.inv.racao = 1
	check(g.presentear("teo", "semente_nabo").motivo == "item_invalido" or g.presentear("teo", "semente_nabo").motivo == "ja_presenteou_hoje", "semente nao e presente")
	# pontos nunca saem da faixa
	vi.amizades.teo.pontos = 990
	vi.amizades.teo.presenteou_hoje = false; vi.amizades.teo.presentes_semana = 0
	g.inv.truta = 2
	g.presentear("teo", "truta")
	check(int(vi.amizades.teo.pontos) == Moradores.PONTOS_MAX, "pontos limitados ao maximo")
	vi.amizades.teo.pontos = 5
	vi.amizades.teo.presenteou_hoje = false; vi.amizades.teo.presentes_semana = 0
	g.inv.nabo = 2
	g.presentear("teo", "nabo")
	check(int(vi.amizades.teo.pontos) == 0, "pontos nunca ficam negativos")
	# aniversario (Verao 12) quadruplica presentes positivos
	var n = _novo()
	n.inv.truta = 1
	var niv: Dictionary = n.vizinhos.presentear("teo", "truta", 40, 1, 12)
	check(niv.ok and niv.aniversario and niv.pontos == 80 * 4, "aniversario: presente x4")
	var nn = _novo()
	nn.inv.nabo = 1
	var ruim: Dictionary = nn.vizinhos.presentear("teo", "nabo", 40, 1, 12)
	check(ruim.pontos == -20, "aniversario nao multiplica presente ruim")

# ---------------------------------------------------------------- save v3
func _save_v3() -> void:
	var s = _novo()
	s.xp.pesca = 40; s.xp.culinaria = 15; s.felicidade = 9
	s.chocando = [2]; s.pintos = [1]; s.pescas = 7
	s.flores_colhidas = {"f1": s.day}
	s.inv.truta = 2
	s.conversar_com("teo"); s.inv.nabo = 1
	var d: Dictionary = s.para_dict()
	check(int(d.versao) == Defs.SAVE_VERSION_PLANTAS, "versao atual do save (mapa com planta revisada)")
	var txt: String = JSON.stringify(d)
	var t = _novo()
	var j: Variant = JSON.parse_string(txt)
	check(FarmSim.validar(j) == "", "save v3 valido: " + FarmSim.validar(j))
	t.de_dict(j)
	check(JSON.stringify(t.para_dict()) == txt, "ida e volta idempotente")
	check(t.nivel("pesca") == s.nivel("pesca") and t.chocando == [2] and t.pintos == [1] and t.felicidade == 9, "campos de MM03 sobrevivem")
	check(int(t.vizinhos.amizades.teo.pontos) == 20, "amizade sobrevive ao save")
	check(t.conversar_com("teo").pontos == 0, "salvar e recarregar no mesmo dia nao permite repetir os +20 da conversa")
	# nomes
	check(FarmSim.nome_valido("  Ana   Maria ") == "Ana Maria" and FarmSim.nome_valido("João D'Ávila") == "João D'Ávila" and FarmSim.nome_valido("Sítio 7-B") == "Sítio 7-B", "nomes validos sao normalizados (acentos, apostrofo, hifen)")
	var ruins_nome: Array = ["", "   ", "A".repeat(15), "Ana<script>", "Ana\nMaria", "Ana😀", "x;y", "tab\tnome"]
	var aceitos: Array = []
	for n in ruins_nome:
		if FarmSim.nome_valido(n) != "":
			aceitos.append(n)
	check(aceitos.is_empty(), "nomes invalidos recusados: " + str(aceitos))
	check(FarmSim.nome_valido("A".repeat(14)) != "", "14 letras e o maximo permitido")
	var nm = _novo()
	nm.nome = "Lia"; nm.fazenda = "Vale Verde"
	var dn: Variant = JSON.parse_string(JSON.stringify(nm.para_dict()))
	var nm2 = _novo()
	nm2.de_dict(dn)
	check(nm2.nome == "Lia" and nm2.fazenda == "Vale Verde", "nomes sobrevivem ao save")
	var dn2: Dictionary = dn.duplicate(true); dn2.nome = "<b>"
	check(FarmSim.validar(dn2) != "", "save com nome invalido e recusado")
	var dn3: Dictionary = dn.duplicate(true); dn3.fazenda = 42
	check(FarmSim.validar(dn3) != "", "save com nome de tipo errado e recusado")
	var dn4: Dictionary = dn.duplicate(true); dn4.nome = " Lia "
	check(FarmSim.validar(dn4) != "", "save com nome nao normalizado e recusado")
	# migracao v2 -> v3 (sem campos novos)
	var v2: Dictionary = j.duplicate(true)
	for k in ["xp", "flores", "felicidade", "chocando", "pintos", "pescas", "amizades", "nome", "fazenda"]:
		v2.erase(k)
	v2.versao = 2
	v2.erase("revisoes_salas")
	var m = _novo()
	check(FarmSim.validar(v2) == "", "save v2 antigo continua valido")
	m.de_dict(v2)
	check(m.nome == "Fazendeira" and m.fazenda == "Minha Fazenda" and m.felicidade == 5 and m.pintos.is_empty() and int(m.xp.pesca) == 0 and int(m.vizinhos.amizades.teo.pontos) == 0, "v2 migra com padroes seguros")
	# invalidos: nada muda
	var invalidos: Array = []
	var a1: Dictionary = j.duplicate(true); a1.xp = {"pesca": -5}; invalidos.append(a1)
	var a2: Dictionary = j.duplicate(true); a2.xp = {"magia": 3}; invalidos.append(a2)
	var a3: Dictionary = j.duplicate(true); a3.felicidade = 99; invalidos.append(a3)
	var a4: Dictionary = j.duplicate(true); a4.pintos = [-1]; invalidos.append(a4)
	var a5: Dictionary = j.duplicate(true); a5.chocando = "oi"; invalidos.append(a5)
	var a6: Dictionary = j.duplicate(true); a6.amizades = {"fantasma": {"pontos": 1, "presentes_semana": 0, "conversas": 0}}; invalidos.append(a6)
	var a7: Dictionary = j.duplicate(true); a7.amizades.teo.pontos = 5000; invalidos.append(a7)
	var a8: Dictionary = j.duplicate(true); a8.versao = Defs.SAVE_VERSION_PLANTAS + 1; invalidos.append(a8)
	var a9: Dictionary = j.duplicate(true); a9.galinhas = 4; a9.pintos = [1, 1, 1]; a9.chocando = [1]; invalidos.append(a9)
	var a10: Dictionary = j.duplicate(true); a10.amizades.teo.pontos = 1.5; invalidos.append(a10)
	var i: int = 0
	for dd in invalidos:
		i += 1
		var q = _novo()
		var snap: String = JSON.stringify(q.para_dict())
		check(FarmSim.validar(dd) != "", "save invalido #%d e recusado" % i)
		check(JSON.stringify(q.para_dict()) == snap, "validar nao altera o estado (#%d)" % i)
