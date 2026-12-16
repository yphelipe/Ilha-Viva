extends SceneTree
## F-L20-1 | Acesso a ruina (gatilhos de obra em 46,8 e 47,8) com a pedra vruped fora do telhado da mercearia.
## Ida e volta fisicas (mover com colisao) entre o spawn e a celula de acao, mais pedra livre do telhado.
## godot --headless --path godot -s res://scripts/tests/ruina_acesso_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
var falhas: int = 0
var checks: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _caminho(s: Object, ini: Vector2i, fim: Vector2i) -> Array:
	var pai: Dictionary = {ini: ini}
	var fila: Array = [ini]
	while not fila.is_empty():
		var c: Vector2i = fila.pop_front()
		if c == fim:
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x >= 0 and n.y >= 0 and n.x < s.lay.w and n.y < s.lay.h and not pai.has(n) and not s.bloqueada(n):
				pai[n] = c
				fila.append(n)
	if not pai.has(fim):
		return []
	var rota: Array = [fim]
	while rota[0] != ini:
		rota.push_front(pai[rota[0]])
	return rota

func _andar(s: Object, rota: Array) -> bool:
	# anda de verdade, com colisao, de centro de celula em centro de celula
	for i in range(1, rota.size()):
		var alvo: Vector2 = FarmSim._centro(rota[i])
		var guarda: int = 0
		while s.pos.distance_to(alvo) > 1.5 and guarda < 400:
			s.mover((alvo - s.pos).normalized(), minf(0.1, s.pos.distance_to(alvo) / 70.0), 70.0)
			guarda += 1
		if s.pos.distance_to(alvo) > 1.5:
			return false
	return true

func _init() -> void:
	var s = FarmSim.new()
	var L = s.lay
	# a pedra saiu de cima do telhado (mercearia ocupa x44.., y11..16; o cume do telhado novo chega a y10)
	var pedra: Dictionary = {}
	for o in L.objects:
		if o.id == "vruped":
			pedra = o
	check(not pedra.is_empty() and Vector2i(int(pedra.x), int(pedra.y)) == Vector2i(42, 10), "pedra vruped em 42,10 (fora do telhado da mercearia)")
	check(not s.bloqueada(Vector2i(47, 10)), "celula 47,10 (cume do telhado) livre de pedra")
	# gatilhos de obra da ruina e celulas de acao
	var inicio: Vector2i = Vector2i(L.spawn.x, L.spawn.y)
	var acoes: Array = [[Vector2i(46, 8), Vector2i(46, 9)], [Vector2i(47, 8), Vector2i(47, 9)]]
	for par in acoes:
		var gat: Vector2i = par[0]
		var ficar_em: Vector2i = par[1]
		s.pos = FarmSim._centro(inicio)
		var ida: Array = _caminho(s, inicio, ficar_em)
		check(not ida.is_empty(), "ida: ha caminho do spawn a %s" % str(ficar_em))
		check(_andar(s, ida), "ida fisica (com colisao) ate %s" % str(ficar_em))
		check(s.celula() == ficar_em, "chegou em %s (esta %s)" % [str(ficar_em), str(s.celula())])
		s.facing = "cima"
		check(String(L.gatilho(s.alvo()).get("tipo", "")) == "obra", "de %s olhando para cima o alvo e o gatilho de obra %s" % [str(ficar_em), str(gat)])
		var volta: Array = _caminho(s, ficar_em, inicio)
		check(not volta.is_empty() and _andar(s, volta), "volta fisica ao spawn a partir de %s" % str(ficar_em))
		check(s.celula() == inicio, "voltou ao spawn")
	# a pedra deslocada tambem nao tranca o entorno da ruina
	check(not _caminho(s, inicio, Vector2i(48, 9)).is_empty() and not _caminho(s, inicio, Vector2i(46, 10)).is_empty(), "entorno da ruina (48,9 e 46,10) alcancavel")
	print("RUINA_ACESSO checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("RUINA_ACESSO_OK")
	quit(1 if falhas > 0 else 0)
