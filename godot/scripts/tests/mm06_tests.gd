extends SceneTree
## MM06: Roca do leste (expansao da propriedade por melhoria): reserva no mapa, compra, entrega na manha seguinte, canteiros lavraveis, save/carga, desfazer ao carregar nivel menor, missoes.
## godot --headless --path godot -s res://scripts/tests/mm06_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
var falhas: int = 0
var checks: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _novo() -> Object:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	return s

func _por(s: Object, c: Vector2i, f: String) -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(c)
	s.facing = f

func _init() -> void:
	var s = _novo()
	s.prog.missoes_ok = Progresso.TUTORIAL.duplicate()          # cadeia ate 'vender' cumprida: as missoes da roca ficam disponiveis
	var L = s.lay
	check(L.expansoes.size() == 2 and L.canteiros_extra(0) == 0 and L.canteiros_extra(1) == 10 and L.canteiros_extra(2) == 20, "mapa reserva 2 degraus de 10 canteiros")
	var r1: Array = L.expansoes[0].rect
	var r2: Array = L.expansoes[1].rect
	var celulas1: Array = []
	var celulas2: Array = []
	for y in range(int(r1[1]), int(r1[3]) + 1):
		for x in range(int(r1[0]), int(r1[2]) + 1):
			celulas1.append(Vector2i(x, y))
	for y in range(int(r2[1]), int(r2[3]) + 1):
		for x in range(int(r2[0]), int(r2[2]) + 1):
			celulas2.append(Vector2i(x, y))
	var limpo: bool = true
	for c in celulas1 + celulas2:
		limpo = limpo and L.terreno(c) == "g" and L.objeto_em(c) == "" and not L.bloqueada(c)
	check(limpo, "reserva: gramado livre, sem objeto nem arvore dentro")
	# fora do terreiro das galinhas (as aves nao invadem a roca futura)
	var Bando = preload("res://scripts/sim/chicken_flock.gd")
	var b = Bando.new(L)
	var invade: bool = false
	for c in b.cells:
		invade = invade or c in celulas1 or c in celulas2
	check(not invade and b.cells.size() >= Defs.VAGAS_GALINHEIRO_MAX, "terreiro das galinhas nao invade a roca do leste e comporta as aves")
	# antes da compra: nao lavra
	s.tool_idx = 0
	_por(s, Vector2i(23, 14), "baixo")
	check(not s.usar().ok and s.soil.is_empty(), "antes da melhoria: grama, nao lavra")
	# compra: exige agricultura 2 e moedas; entrega so na manha seguinte
	s.gold = 5000
	check(s.comprar("mel_roca").motivo == "nivel_insuficiente" and s.gold == 5000, "sem agricultura 2: recusa sem cobrar")
	s.xp.agricultura = Defs.XP_NIVEL[2]
	var rc: Dictionary = s.comprar("mel_roca")
	check(rc.ok and s.gold == 5000 - 800 and int(s.entregas.get("mel_roca", 0)) == 1, "compra: cobra 800 e agenda a entrega")
	check(not ("mel_roca" in _ids(s.catalogo())), "pedido pendente some do catalogo ate chegar")
	check(L.terreno(celulas1[0]) == "g" and s.prog.nivel_mel("roca") == 0, "o mapa so muda na manha seguinte")
	s.dormir(false)
	check(s.prog.nivel_mel("roca") == 1 and L.terreno(celulas1[0]) == "f" and L.terreno(celulas2[0]) == "g", "manha seguinte: degrau 1 vira canteiro, degrau 2 segue gramado")
	var todos_f: bool = true
	for c in celulas1:
		todos_f = todos_f and L.terreno(c) == "f"
	check(todos_f, "as 10 celulas do degrau 1 viram canteiro")
	s.tool_idx = 0
	s.energy = 100
	_por(s, Vector2i(23, 14), "baixo")                 # alvo (23,15) = degrau 1
	check(s.contexto().tipo == "lavrar" and s.usar().ok and s.soil[Vector2i(23, 15)].lavrado, "novo canteiro: lavra e planta")
	s.tool_idx = 2
	check(s.usar().ok and s.soil[Vector2i(23, 15)].cultura == "nabo", "planta no canteiro novo")
	_por(s, Vector2i(23, 12), "baixo")                 # alvo (23,13) = degrau 2 (ainda gramado)
	s.tool_idx = 0
	check(not s.usar().ok, "degrau 2 ainda nao lavra")
	# save/carga preservam; carregar save de nivel menor desfaz a expansao no mesmo mapa
	var d: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var s2 = _novo()
	check(s2.de_dict(d) == "" and s2.prog.nivel_mel("roca") == 1 and s2.lay.terreno(celulas1[0]) == "f" and s2.soil[Vector2i(23, 15)].cultura == "nabo", "save v5 restaura nivel, mapa e cultura do canteiro novo")
	var d0: Dictionary = JSON.parse_string(JSON.stringify(_novo().para_dict()))
	check(s2.de_dict(d0) == "" and s2.lay.terreno(celulas1[0]) == "g", "carregar save de nivel 0 no mesmo mapa desfaz a expansao")
	var ruim: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	ruim.progresso.melhorias.roca = 3
	check(_novo().de_dict(ruim) != "", "nivel de roca fora da faixa: save recusado")
	# degrau 2 e missoes
	s.gold = 9000
	s.xp.agricultura = Defs.XP_NIVEL[5]
	check(s.comprar("mel_roca").ok, "degrau 2 com agricultura 5")
	s.dormir(false)
	check(s.prog.nivel_mel("roca") == 2 and s.lay.canteiros_extra(2) == 20 and s.lay.terreno(celulas2[0]) == "f", "manha seguinte: 20 canteiros extras")
	check(not ("mel_roca" in _ids(s.catalogo())), "degrau maximo: nada mais a comprar")
	var ids: Array = []
	for m in Progresso.MISSOES:
		ids.append(String(m.id))
	check("roca" in ids and "roca2" in ids and Progresso.missao("roca2").requer == ["roca"], "missoes da roca existem e encadeiam")
	check("roca" in s.prog.missoes_ok and "roca2" in s.prog.missoes_ok, "missoes cumpridas pela compra")
	print("MM06_TESTES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("MM06_TESTES_OK")
	quit(0 if falhas == 0 else 1)

func _ids(arr: Array) -> Array:
	var o: Array = []
	for a in arr:
		o.append(String(a.id))
	return o
