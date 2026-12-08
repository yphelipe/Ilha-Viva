extends SceneTree
## Testes da simulação (positivos e negativos). godot --headless --path godot -s res://scripts/tests/sim_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
var falhas: Array = []

func check(c: bool, m: String) -> void:
	if not c:
		falhas.append(m)
		push_error("FALHA: " + m)

func _por(s: Object, cell: Vector2i, facing: String) -> void:
	# posiciona o jogador na célula "cell" olhando para "facing" (alvo = cell + dir)
	s.pos = FarmSim._centro(cell)
	s.facing = facing

func _init() -> void:
	var s = FarmSim.new()
	var plot := Vector2i(8, 13)
	# ---------- estado inicial
	check(s.day == 1 and s.energy == 100 and s.water == Defs.CAN_CAPACITY and s.inv.semente_nabo == 12, "estado inicial")
	check(s.loc == "fazenda" and not s.bloqueada(s.celula()), "jogador nasce em célula livre")
	# ---------- negativos antes de qualquer preparo
	_por(s, Vector2i(8, 12), "baixo")                       # alvo (8,13) = canteiro
	s.tool_idx = 1                                          # regador em solo não lavrado
	check(not s.usar().ok and s.soil.is_empty(), "regar solo nao lavrado: falha sem mudar estado")
	s.tool_idx = 2
	var r: Dictionary = s.usar()
	check(not r.ok and s.inv.semente_nabo == 12, "plantar sem lavrar: falha, semente preservada")
	s.tool_idx = 3
	check(not s.usar().ok, "colher onde nao ha cultura: falha")
	# enxada fora do canteiro (grama / caminho / água)
	s.tool_idx = 0
	_por(s, Vector2i(8, 9), "baixo")                        # alvo (8,10) = caminho
	check(not s.usar().ok and s.soil.is_empty(), "lavrar caminho: falha")
	_por(s, Vector2i(2, 12), "baixo")                       # grama
	check(not s.usar().ok and s.soil.is_empty(), "lavrar grama: falha")
	# ---------- fluxo completo
	_por(s, Vector2i(8, 12), "baixo")
	check(s.contexto().tipo == "lavrar", "contexto: lavrar")
	check(s.usar().ok and s.soil[plot].lavrado and s.energy == 96, "lavrar consome 4 de energia e lavra")
	check(not s.usar().ok, "lavrar duas vezes a mesma célula: falha")
	s.tool_idx = 2
	check(s.usar().ok and s.soil[plot].cultura == "nabo" and s.inv.semente_nabo == 11, "plantar: cultura criada e semente consumida")
	check(not s.usar().ok, "plantar onde ja ha cultura: falha")
	s.tool_idx = 1
	check(s.usar().ok and s.soil[plot].molhado and s.water == Defs.CAN_CAPACITY - 1, "regar consome 1 de agua")
	check(not s.usar().ok, "regar duas vezes: falha")
	s.tool_idx = 3
	check(not s.usar().ok and s.contexto().rotulo == "Crescendo", "colher cedo: falha ('Crescendo')")
	var ouro0: int = s.gold
	# 3 dias sem regar não cresce; só regado cresce
	for d in range(3):
		s.dormir(false)
	check(s.soil[plot].idade == 1, "so o dia regado conta (idade 1 apos 3 noites, 1 regada)")
	for d in range(4):
		s.tool_idx = 1
		_por(s, Vector2i(8, 12), "baixo")
		s.loc = "fazenda"
		check(s.usar().ok, "regar de novo no dia %d" % s.day)
		s.dormir(false)
	check(s.soil[plot].idade == 5, "idade 5 (1 + 4 regados)")
	s.loc = "fazenda"
	_por(s, Vector2i(8, 12), "baixo")
	s.tool_idx = 3
	check(s.usar().ok and s.inv.nabo == 1 and s.soil[plot].cultura == "", "colher madura: nabo no inventario, canteiro livre")
	# remessa e venda
	_por(s, Vector2i(12, 10), "baixo")                      # gatilho da caixa em (12,10)?? alvo = (12,11)
	s.pos = FarmSim._centro(Vector2i(12, 11)); s.facing = "cima"   # alvo = (12,10)
	check(s.contexto().tipo == "remessa" and s.contexto().ok, "contexto: remessa com item")
	check(s.usar().ok and s.inv.nabo == 0 and s.remessa.nabo == 1, "despachar move nabo para a remessa")
	check(not s.usar().ok, "despachar sem item: falha")
	s.dormir(false)
	check(s.gold >= ouro0 + Defs.CROPS.nabo.venda and s.remessa.is_empty(), "dormir vende a remessa")
	# ---------- energia e água esgotadas
	s.loc = "fazenda"; s.energy = 3; s.tool_idx = 0
	_por(s, Vector2i(9, 12), "baixo")
	var antes: Dictionary = s.para_dict()
	check(not s.usar().ok and s.para_dict() == antes, "sem energia suficiente: falha e estado intacto")
	s.energy = 100; s.water = 0; s.tool_idx = 1
	s.soil[Vector2i(9, 13)] = {"lavrado": true, "molhado": false, "cultura": "", "idade": 0}
	check(not s.usar().ok and s.usar().motivo == "regador_vazio", "regador vazio: falha com motivo")
	# encher na lagoa: alvo = água
	_por(s, Vector2i(27, 14), "dir")
	check(s.lay.terreno(s.alvo()) == "w", "lagoa a leste")
	check(s.contexto().tipo == "encher" and s.usar().ok and s.water == Defs.CAN_CAPACITY, "encher regador na lagoa")
	check(not s.usar().ok, "encher com regador cheio: falha")
	# ---------- ovos
	s.ovos_prontos = 2
	s.pos = FarmSim._centro(Vector2i(18, 8)); s.facing = "cima"
	check(s.lay.gatilho(s.alvo()).get("tipo", "") == "galinheiro", "gatilho do galinheiro conhecido")
	s.pos = FarmSim._centro(Vector2i(18, 8)); s.facing = "cima"          # alvo (18,7) = porta do galinheiro (17+1, base 7)
	check(s.contexto().tipo == "ovos" and s.usar().ok and s.inv.ovo == 2 and s.ovos_prontos == 0, "pegar ovos")
	check(not s.usar().ok, "pegar ovos sem ovos: falha")
	# ---------- movimento e colisão
	var m = FarmSim.new()
	var p0: Vector2 = m.pos
	check(m.mover(Vector2(0, 1), 0.1) and m.pos.y > p0.y, "mover livre")
	# para a casa: de frente para a parede (7,6) por baixo é a porta; ao lado (5,8)->(5,7) é parede
	m.pos = FarmSim._centro(Vector2i(5, 8))
	for i in range(40):
		m.mover(Vector2(0, -1), 0.05)
	check(m.celula().y >= 8, "parede da casa bloqueia (y>=8, está em %s)" % str(m.celula()))
	# lagoa bloqueia
	m.pos = FarmSim._centro(Vector2i(25, 14)); m.loc = "fazenda"
	for i in range(60):
		m.mover(Vector2(1, 0), 0.05)
	check(m.lay.terreno(m.celula()) != "w", "lagoa bloqueia")
	# limites do mapa
	m.pos = FarmSim._centro(Vector2i(2, 12))
	for i in range(200):
		m.mover(Vector2(-1, 0), 0.05)
	check(m.pos.x >= 0.0, "limite oeste respeitado")
	# diagonal desliza no eixo livre
	m.pos = FarmSim._centro(Vector2i(5, 8))
	for i in range(30):
		m.mover(Vector2(0, -1), 0.05)
	var y0: float = m.pos.y
	var x0: float = m.pos.x
	m.mover(Vector2(1, -1), 0.05)
	check(m.pos.x > x0 and absf(m.pos.y - y0) < 0.01, "diagonal contra parede desliza no eixo livre")
	# ---------- porta: entrar/sair
	var h = FarmSim.new()
	h.pos = FarmSim._centro(Vector2i(7, 9))
	for i in range(30):
		h.mover(Vector2(0, -1), 0.05)
		if h.loc == "casa":
			break
	check(h.loc == "casa" and "entrou_casa" in h.log, "andar para a porta entra na casa")
	for i in range(80):
		h.mover(Vector2(0, 1), 0.05)
		if h.loc == "fazenda":
			break
	check(h.loc == "fazenda" and "saiu_casa" in h.log, "andar para a saida volta para a fazenda")
	# ---------- dormir na cama
	var b = FarmSim.new()
	b.loc = "casa"
	b.pos = FarmSim._centro(Vector2i(3, 6)); b.facing = "cima"       # alvo = (3,5) = cama
	check(b.contexto().tipo == "dormir", "contexto: dormir na cama")
	var dia0: int = b.day
	check(b.usar().ok and b.day == dia0 + 1 and b.energy == 100 and b.minute == float(Defs.DAY_START_MIN), "dormir avanca o dia e restaura energia")
	b.loc = "fazenda"; b.minute = 25.0 * 60.0
	b.avancar_minutos(120.0)
	check(b.day == dia0 + 2 and b.energy == 50 and b.dormiu_tarde and b.loc == "casa", "desmaiar as 02:00: energia 50% e acorda em casa")
	# ---------- salvar / carregar
	var sv = FarmSim.new()
	_por(sv, Vector2i(8, 12), "baixo")
	sv.usar(); sv.tool_idx = 2; sv.usar(); sv.tool_idx = 1; sv.usar()
	sv.avancar_minutos(95.0)
	var path := "user://teste_save.json"
	check(sv.salvar(path), "salvar")
	var ld = FarmSim.new()
	check(ld.carregar(path) == "", "carregar")
	check(JSON.stringify(ld.para_dict()) == JSON.stringify(sv.para_dict()), "ida e volta preserva TODO o estado")
	# ---------- saves invalidos: nunca alteram o estado e nunca travam
	var base: Dictionary = sv.para_dict()
	var casos := {"nao objeto": 5, "versao": base.duplicate(), "dia": base.duplicate(), "energia": base.duplicate(), "loc": base.duplicate(), "solo": base.duplicate(), "cultura": base.duplicate(), "campo": base.duplicate(), "pos": base.duplicate()}
	casos["versao"].versao = 99
	casos["dia"].dia = 0
	casos["energia"].energia = 1000
	casos["loc"].loc = "lua"
	casos["solo"].solo = [[1, 2, 3]]
	casos["cultura"].solo = [[8, 13, 1, 1, "abobora", 0]]
	casos["campo"].erase("ouro")
	casos["pos"].pos = [1.0]
	for k in casos.keys():
		var t = FarmSim.new()
		var ref: String = JSON.stringify(t.para_dict())
		check(t.de_dict(casos[k]) != "" and JSON.stringify(t.para_dict()) == ref, "save invalido '%s' rejeitado sem alterar o estado" % k)
	var f = FileAccess.open("user://corrompido.json", FileAccess.WRITE)
	f.store_string("{isso nao e json")
	f.close()
	var t2 = FarmSim.new()
	check(t2.carregar("user://corrompido.json") != "" and t2.day == 1, "arquivo corrompido: erro tratado")
	check(t2.carregar("user://nao_existe.json") == "sem save", "sem arquivo: 'sem save'")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://corrompido.json"))
	# ---------- determinismo
	var a1 = FarmSim.new(); var a2 = FarmSim.new()
	for i in range(30):
		a1.mover(Vector2(1, 0.3), 0.04); a2.mover(Vector2(1, 0.3), 0.04)
	check(a1.pos == a2.pos, "determinismo do movimento")
	print("SIM_TESTES ", JSON.stringify({"falhas": falhas.size()}))
	if falhas.is_empty():
		print("SIM_TESTES_OK")
	quit(0 if falhas.is_empty() else 1)
