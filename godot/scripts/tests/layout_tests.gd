extends SceneTree
## Integridade do mapa e da sala (positivos e negativos). godot --headless --path godot -s res://scripts/tests/layout_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
var falhas: int = 0

func check(c: bool, m: String) -> void:
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _alcance(s: Object, ini: Vector2i, w: int, h: int) -> Dictionary:
	var vis: Dictionary = {ini: true}
	var fila: Array = [ini]
	while not fila.is_empty():
		var c: Vector2i = fila.pop_front()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x >= 0 and n.y >= 0 and n.x < w and n.y < h and not vis.has(n) and not s.bloqueada(n):
				vis[n] = true
				fila.append(n)
	return vis

func _init() -> void:
	var s = FarmSim.new()
	var L = s.lay
	# ---------- fazenda
	var vis: Dictionary = _alcance(s, Vector2i(L.spawn.x, L.spawn.y), L.w, L.h)
	check(not s.bloqueada(Vector2i(L.spawn.x, L.spawn.y)), "spawn livre")
	for o in L.objects:
		for g in o.get("gatilhos", []):
			var gc: Vector2i = Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy))
			# a celula do gatilho precisa ser alcancavel por ALGUM lado (o jogador atua de uma vizinha livre e alcancavel)
			var ok: bool = false
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if vis.has(gc + d) or vis.has(gc):
					ok = true
			check(ok, "gatilho %s/%s alcancavel" % [o.id, g.tipo])
	# Auditoria espacial: remessa e equipamento de servico, nao obstaculo na trilha.
	var caixa: Dictionary = {}
	for o in L.objects:
		if String(o.id) == "caixa":
			caixa = o
	check(not caixa.is_empty(), "caixa de remessa existe")
	if not caixa.is_empty():
		var base := Vector2i(int(caixa.x), int(caixa.y))
		for b in caixa.bloqueia:
			var c: Vector2i = base + Vector2i(int(b[0]), int(b[1]))
			check(L.terreno(c) == "g" and L.bloqueada(c), "pegada da remessa na area de servico, nao em caminho ou cultivo")
		for g in caixa.gatilhos:
			var c: Vector2i = base + Vector2i(int(g.dx), int(g.dy))
			check(not L.bloqueada(c) and vis.has(c + Vector2i.DOWN), "acesso frontal da remessa sem obstrucao")
		check(base == Vector2i(4, 9), "remessa na frente esquerda da casa")
		check(not L.bloqueada(Vector2i(12,9)) and not L.bloqueada(Vector2i(13,9)), "antiga trilha desobstruida")
		var antes = FarmSim.new()
		antes.pos = FarmSim._centro(base)
		antes.inv.nabo = 3
		antes.remessa = {"ovo": 2}
		var salvo: Dictionary = antes.para_dict()
		var depois = FarmSim.new()
		check(depois.de_dict(salvo) == "" and depois._pe_livre(depois.pos), "save anterior na nova pegada recuperado")
		check(depois.inv == antes.inv and depois.remessa == antes.remessa and depois.gold == antes.gold, "mudanca espacial preserva recursos e remessa")
	var canteiro: int = 0
	var inalcancavel: int = 0
	for y in range(L.h):
		for x in range(L.w):
			if L.terreno(Vector2i(x, y)) == "f":
				canteiro += 1
				if L.bloqueada(Vector2i(x, y)) or not vis.has(Vector2i(x, y)):
					inalcancavel += 1
	check(canteiro >= 40 and inalcancavel == 0, "canteiro (%d celulas) inteiro e alcancavel (%d inalcancaveis)" % [canteiro, inalcancavel])
	var agua_ok: bool = false
	for y in range(L.h):
		for x in range(L.w):
			if L.terreno(Vector2i(x, y)) == "w" and (vis.has(Vector2i(x - 1, y)) or vis.has(Vector2i(x, y - 1)) or vis.has(Vector2i(x, y + 1)) or vis.has(Vector2i(x + 1, y))):
				agua_ok = true
	check(agua_ok, "margem da lagoa alcancavel (encher regador)")
	# o solo lavravel nunca encosta (Chebyshev <2) no caminho: o dual-grid nao deixa fresta de grama sobre o caminho
	var colado: int = 0
	for y in range(L.h):
		for x in range(L.w):
			if L.terreno(Vector2i(x, y)) == "f":
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if L.terreno(Vector2i(x + dx, y + dy)) == "p":
							colado += 1
	check(colado == 0, "canteiro nao encosta no caminho (%d contatos)" % colado)
	# negativos: objetos solidos bloqueiam, fora do mapa bloqueia, agua bloqueia
	check(L.bloqueada(Vector2i(-1, 5)) and L.bloqueada(Vector2i(5, L.h)), "fora do mapa bloqueia")
	check(L.bloqueada(Vector2i(4, 5)), "corpo da casa bloqueia")
	check(not L.bloqueada(Vector2i(7, 7)) and not L.bloqueada(Vector2i(8, 7)), "soleira da casa livre")
	# ---------- sala
	s.loc = "casa"
	var I = L.interior
	var visi: Dictionary = _alcance(s, Vector2i(I.spawn[0], I.spawn[1]), int(I.w), int(I.h))
	for q in I.saida:
		check(visi.has(Vector2i(q[0], q[1])), "saida %s alcancavel" % str(q))
	check(visi.has(Vector2i(I.cama_pe[0], I.cama_pe[1])), "ponto de dormir alcancavel")
	check(L.sala_cama(Vector2i(2, 5)) and s.bloqueada(Vector2i(2, 5)), "cama bloqueia e dorme")
	check(not L.sala_cama(Vector2i(3, 6)), "ponto de dormir (3,6) nao e a cama")
	for y in range(4):
		for x in range(int(I.w)):
			check(s.bloqueada(Vector2i(x, y)), "parede de fundo (%d,%d) bloqueia" % [x, y])
	check(s.bloqueada(Vector2i(0, 8)) and s.bloqueada(Vector2i(15, 8)), "paredes laterais bloqueiam")
	check(s.bloqueada(Vector2i(1, 8)) and s.bloqueada(Vector2i(13, 9)) and s.bloqueada(Vector2i(12, 4)), "mesa, caixa de pedra e fogao bloqueiam")
	# circulacao: todo piso livre e alcancavel (sem bolsoes) e a sala nao e nem vazia nem entulhada
	var livres: int = 0
	var isolados: int = 0
	for y in range(4, 11):
		for x in range(1, 15):
			if not s.bloqueada(Vector2i(x, y)):
				livres += 1
				if not visi.has(Vector2i(x, y)):
					isolados += 1
	var proporcao: float = float(livres) / float(7 * 14)
	check(isolados == 0, "piso livre sem bolsoes isolados (%d)" % isolados)
	check(proporcao >= 0.55 and proporcao <= 0.85, "proporcao de piso livre %.2f entre 0.55 e 0.85 (circulacao natural, sem entulho)" % proporcao)
	# corredor de 2 celulas entre a cama e a mesa/bancos (linha 6) e ao longo do fundo do piso
	check(not s.bloqueada(Vector2i(3, 6)) and not s.bloqueada(Vector2i(4, 6)) and not s.bloqueada(Vector2i(5, 6)), "corredor da linha 6 (cama -> fogao) livre")
	check(not s.bloqueada(Vector2i(8, 9)) and not s.bloqueada(Vector2i(8, 10)) and not s.bloqueada(Vector2i(7, 10)), "passagem da entrada ate o centro livre (2 celulas)")
	# andar pelo fundo do piso NAO sai da casa; so a soleira sob o capacho sai
	var t = FarmSim.new()
	t.loc = "casa"; t.pos = FarmSim._centro(Vector2i(3, 10)); t.facing = "dir"
	for i in range(200):
		t.mover(Vector2(1, 0), 0.02)
		if t.loc != "casa":
			break
	check(t.loc == "casa" and "saiu_casa" not in t.log, "andar ao longo da linha 10 nao sai de casa")
	t.pos = FarmSim._centro(Vector2i(8, 10))
	for i in range(60):
		t.mover(Vector2(0, 1), 0.02)
		if t.loc != "casa":
			break
	check(t.loc == "fazenda" and "saiu_casa" in t.log, "descer pelo capacho sai para a fazenda")
	# atravessar a cama andando e impossivel
	var u = FarmSim.new()
	u.loc = "casa"; u.pos = FarmSim._centro(Vector2i(3, 6))
	for i in range(100):
		u.mover(Vector2(0, -1), 0.02)
	check(u.celula().y >= 6, "andar para cima na cama nao atravessa (%s)" % str(u.celula()))
	print("LAYOUT_TESTES_OK" if falhas == 0 else "LAYOUT_TESTES_FALHA %d" % falhas)
	quit(1 if falhas > 0 else 0)
