extends SceneTree
## MM12-1 | salas interiores do povoado: mercearia (porta, horario, colisao medida sobre a arte, balcao/catalogo, save, saida). godot --headless --path godot -s res://scripts/tests/mm12_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _passo_ate(s: Object, alvo: Vector2i, dir: Vector2, max_passos: int = 400) -> void:
	var i: int = 0
	var loc0: String = s.loc
	while s.celula() != alvo and i < max_passos and s.loc == loc0:    # para ao trocar de local (a porta/saida teleporta de verdade)
		s.mover(dir, 0.05)
		i += 1

func _init() -> void:
	var s = FarmSim.new()
	var L = s.lay
	var m: Dictionary = L.salas.get("mercearia", {})
	check(not m.is_empty(), "sala da mercearia existe no layout")
	check(int(m.w) == 26 and int(m.h) == 14 and m.rows.size() == 14, "sala 26x14 celulas")
	check(Defs.SALAS_EXTRAS.has("mercearia") and L.eh_sala("mercearia") and L.eh_sala("casa") and not L.eh_sala("fazenda"), "ids de sala coerentes (Defs.SALAS_EXTRAS = layout.salas)")
	var tx: Texture2D = load("res://art/" + String(m.arte) + ".png")
	check(tx != null and tx.get_size()==Vector2(256,192) and preload("res://scripts/world/fornada_view.gd").new().sala("mercearia",m).get_size()==Vector2i(416,224),"fonte nativa e grade da mercearia")
	# MM12-1: arte propria e anexos (sprite/colisao): mercearia 8x6 celulas, casa do Teo 6x5, Teo mora na casa propria
	check(load("res://art/sprites/mercearia_f1.png") != null and load("res://art/sprites/casa_teo_f1.png") != null, "arte propria da mercearia e da casa do Teo presente")
	# porta: gatilhos da fazenda levam a sala; a celula de retorno e livre
	var portas: Array = []
	for o in L.objects:
		if String(o.id) == "mercearia":
			for g in o.gatilhos:
				if String(g.tipo) == "sala:mercearia":
					portas.append(Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy)))
	check(portas.size() == 2, "mercearia tem 2 celulas de porta (porta desenhada em dx 5..6)")
	var fora := Vector2i(int(m.fora[0]), int(m.fora[1]))
	check(not s.bloqueada(fora) and L.gatilho(fora).is_empty(), "celula de retorno (fora) livre e sem gatilho (nao reentra sozinho)")
	# horario: fechada de manha cedo, abre as 8h; aviso uma unica vez por aproximacao
	s.loc = "fazenda"
	s.minute = 400.0
	s.pos = FarmSim._centro(fora)
	s.facing = "cima"
	var log_antes: int = s.log.size()
	_passo_ate(s, portas[0], Vector2(0, -1))
	check(s.loc == "fazenda", "mercearia fechada as 6h40: a porta nao abre")
	var avisos: int = 0
	for e in s.log.slice(log_antes):
		if String(e).begins_with("aviso:"):
			avisos += 1
	check(avisos == 1, "aviso de loja fechada emitido uma vez (nao a cada passo): %d" % avisos)
	check(not L.sala_aberta("mercearia", 400.0) and L.sala_aberta("mercearia", 480.0) and L.sala_aberta("mercearia", 1199.0) and not L.sala_aberta("mercearia", 1200.0), "horario 8h-20h")
	# aberta: entra, aparece no spawn da sala (celula livre), de frente para o balcao
	var a = FarmSim.new()
	a.loc = "fazenda"
	a.minute = 600.0
	a.pos = FarmSim._centro(fora)
	_passo_ate(a, portas[0], Vector2(0, -1))
	check(a.loc == "mercearia", "mercearia aberta as 10h: a porta leva a sala")
	var sp := Vector2i(int(m.spawn[0]), int(m.spawn[1]))
	check(a.celula() == sp and not a.bloqueada(sp), "entra no spawn da sala, em celula livre")
	check(a.log.has("entrou_mercearia"), "evento entrou_mercearia (som de porta)")
	# colisao: balcao fecha a area de tras de ponta a ponta; o cliente alcanca todo o salao da frente e a saida
	var livres: Dictionary = {}
	var fila: Array = [sp]
	livres[sp] = true
	while not fila.is_empty():
		var c: Vector2i = fila.pop_front()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var v: Vector2i = c + d
			if not livres.has(v) and not L.sala_bloqueada(v, "mercearia"):
				livres[v] = true
				fila.append(v)
	var atras: bool = false
	for c in livres.keys():
		if c.y in [6, 7] and c.x >= 2 and c.x <= 13:
			atras = true
	check(not atras, "balcao (linhas 6-7, colunas 2-13) bloqueado: cliente nao o atravessa")
	check(livres.has(Vector2i(4, 5)), "corredor da atendente alcancavel pela lateral (contrato da planta)")
	check(livres.has(Vector2i(8, 11)) and livres.has(Vector2i(8, 8)) and livres.has(Vector2i(2, 8)) and livres.has(Vector2i(12, 8)), "salao da frente, tapete e cantos alcancaveis")
	check(livres.size() >= 48, "salao com area util (>= 48 celulas): %d" % livres.size())
	# balcao: interagir de frente abre o catalogo; fora do balcao nada
	a.pos = FarmSim._centro(Vector2i(6, 8))
	a.facing = "cima"
	var ctx: Dictionary = a.contexto()
	check(String(ctx.tipo) == "catalogo" and bool(ctx.ok), "de frente ao balcao: Catalogo")
	a.pos = FarmSim._centro(Vector2i(8, 10))
	check(String(a.contexto().tipo) == "nada", "longe do balcao: nada")
	# atendente: Lucia fica atras do balcao (so existe na sala, dentro do horario); conversar diante dela, catalogo no resto do balcao
	check(a.vizinhos.fixo_na_sala("lucia", "mercearia") and not a.vizinhos.fixo_na_sala("teo", "mercearia"), "Lucia pertence a mercearia; Teo nao")
	a.minute = 600.0
	a.pos = FarmSim._centro(Vector2i(4, 8))
	a.facing = "cima"
	var cl: Dictionary = a.contexto()
	check(String(cl.tipo) == "conversar" and String(cl.morador) == "lucia", "diante da atendente: Conversar com Lucia")
	var cv: Dictionary = a.vizinhos.conversar("lucia", 1, 0, "sol")
	check(String(cv.nome) == "Lúcia" and String(cv.texto) != "" and int(cv.pontos) == 20, "conversa com a Lucia rende amizade e fala")
	a.minute = 1300.0
	check(String(a.contexto().tipo) != "conversar", "fora do horario ela nao atende")
	a.minute = 600.0
	check(load("res://art/sprites/lojista_balcao.png") != null, "arte da atendente presente")
	# o catalogo funciona de fato (compra paga hoje, entrega amanha)
	a.gold = 500
	var cat: Array = a.catalogo()
	check(cat.size() > 0, "catalogo tem itens")
	var rc: Dictionary = a.comprar(String(cat[0].id))
	check(bool(rc.get("ok", false)), "compra no balcao funciona")
	# saida: pisar na soleira devolve a fazenda diante da porta (celula `fora`), de frente para baixo
	a.pos = FarmSim._centro(Vector2i(8, 10))
	_passo_ate(a, Vector2i(8, 11), Vector2(0, 1))
	check(a.loc == "fazenda" and a.celula() == fora and a.facing == "baixo", "sair pela soleira volta a fazenda na celula diante da porta")
	check(a.log.has("saiu_mercearia"), "evento saiu_mercearia")
	# save v9 inalterado: guardar dentro da loja e recarregar preserva a sala; loc invalido e recusado
	check(Defs.SAVE_VERSION == 9, "versao do save continua 9 (loc 'mercearia' cabe no schema atual)")
	var b = FarmSim.new()
	b.loc = "mercearia"
	b.pos = FarmSim._centro(Vector2i(8, 9))
	var d: Dictionary = b.para_dict()
	check(FarmSim.validar(d) == "", "save dentro da mercearia valida")
	var b2 = FarmSim.new()
	check(b2.de_dict(d) == "" and b2.loc == "mercearia" and b2.celula() == Vector2i(8, 9), "save/carga preserva a sala e a posicao")
	d.loc = "sala_que_nao_existe"
	check(FarmSim.validar(d) != "", "loc desconhecido e rejeitado")
	# virar o dia dentro da loja leva para a cama (casa), nunca deixa a protagonista presa fora do mundo
	var e = FarmSim.new()
	e.loc = "mercearia"
	e.pos = FarmSim._centro(Vector2i(8, 9))
	e.dormir(true)
	check(e.loc == "casa", "meia-noite dentro da mercearia: acorda em casa")
	print("MM12 checks=%d falhas=%d" % [checks, falhas])
	print("MM12_OK" if falhas == 0 else "MM12_FALHOU")
	quit(0 if falhas == 0 else 1)
