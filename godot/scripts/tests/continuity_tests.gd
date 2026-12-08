extends SceneTree
## Regressões do movimento e do save. Nenhuma arte, rede ou chamada PixelLab.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Layout = preload("res://scripts/sim/layout.gd")
var falhas: int = 0
var checks: int = 0

func check(ok: bool, descricao: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + descricao)

func fixture(muralha: bool) -> RefCounted:
	var l = Layout.new()
	l.w = 7
	l.h = 7
	l.spawn = Vector2i(1, 2)
	for i in range(l.h):
		l.rows.append("ggwgggg" if muralha else "ggggggg")
	return FarmSim.new(l)

func _init() -> void:
	var m = fixture(true)
	# A chegada do passo antigo (40 px) fica do outro lado da coluna de água.
	m.mover(Vector2.RIGHT, 0.25, 160.0)
	check(m.pos.x < 32.0 and m._pe_livre(m.pos), "passo longo não atravessa água")
	for i in range(20):
		m.mover(Vector2.RIGHT, 0.05)
	var p: Vector2 = m.pos
	check(not m.mover(Vector2.RIGHT, 0.05) and m.pos == p, "colisão total não informa caminhada")
	check(not m.mover(Vector2.RIGHT, 0.0), "dt zero não informa caminhada")
	check(not m.mover(Vector2.ZERO, 0.05), "entrada zero não informa caminhada")
	var a = fixture(false)
	var b = fixture(false)
	a.mover(Vector2.RIGHT, 0.1)
	b.mover(Vector2(0.5, 0), 0.1)
	check(is_equal_approx(a.pos.x - 24.0, 7.0), "velocidade integral preservada")
	check(is_equal_approx(b.pos.x - 24.0, 3.5), "joystick parcial mantém intensidade")
	var c = fixture(false)
	c.mover(Vector2(1, 1), 0.1)
	check(is_equal_approx(c.pos.distance_to(FarmSim._centro(Vector2i(1, 2))), 7.0), "diagonal sem ganho de velocidade")
	# Caminho real desde o ponto inicial: sem escrever pos/loc.
	var h = FarmSim.new()
	for i in range(300):
		h.mover(Vector2.UP, 0.02)
		if h.loc == "casa":
			break
	check(h.loc == "casa" and h.log.count("entrou_casa") == 1, "caminhada real do spawn à porta")
	for i in range(200):
		h.mover(Vector2.DOWN, 0.02)
		if h.loc == "fazenda":
			break
	check(h.loc == "fazenda" and h.log.count("saiu_casa") == 1 and h._pe_livre(h.pos), "saída real sem entrar novamente")
	# Save antigo deve sobreviver a uma publicação sem arquivo temporário.
	var s = FarmSim.new()
	var path: String = "user://qa_continuity_save.json"
	var tmp: String = path + ".tmp"
	for file in [path, tmp]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	check(s.salvar(path), "primeira gravação")
	var original: String = FileAccess.get_file_as_string(path)
	check(not original.is_empty(), "save inicial não vazio")
	check(not FarmSim._publicar_save(tmp, path), "publicação sem temporário rejeitada")
	check(FileAccess.get_file_as_string(path) == original, "save antigo preservado em falha")
	s.gold += 17
	check(s.salvar(path), "substituição de save existente")
	var r = FarmSim.new()
	check(r.carregar(path) == "" and r.gold == s.gold, "save substituído corretamente")
	check(not FileAccess.file_exists(tmp), "temporário consumido após sucesso")
	for file in [path, tmp]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	print("CONTINUIDADE checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("CONTINUIDADE_OK")
	quit(0 if falhas == 0 else 1)
