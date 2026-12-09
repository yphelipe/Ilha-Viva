extends SceneTree
## MM14-C | fauna ambiente (zebus): arte PixelLab real (36 quadros), regua de animal, circulacao dentro da campina sem atravessar obstaculos,
## sem teletransporte, locomocao amarrada a distancia (pes sem deslizar), reacao ao jogador (olha, afasta sem ser perseguido), repouso a noite, determinismo.
## godot --headless --path godot -s res://scripts/tests/rebanho_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Rebanho = preload("res://scripts/sim/rebanho.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	var s = FarmSim.new()
	var r = s.rebanho
	check(r != null and r.animais.size() == 2 and r.cells.size() >= 20, "rebanho com 2 zebus numa campina de %d celulas" % (r.cells.size() if r != null else 0))
	for d in ["south", "east", "north", "west"]:
		check(load("res://art/animals/zebu_f1/Idle_rotations_%s.png" % d) != null, "zebu: repouso %s" % d)
		for i in range(8):
			check(load("res://art/animals/zebu_f1/anim_walk/%s_%02d.png" % [d, i]) != null, "zebu: caminhada %s quadro %d" % [d, i])
	for a in r.animais:
		check(r.pe_livre(a.pos), "%s nasce em pe livre" % a.id)
	# ---------- 2 horas de jogo, jogador longe: nunca fora da campina, nunca teleporta, a velocidade respeita o limite
	var fora: int = 0
	var salto: int = 0
	var andou: Dictionary = {}
	var longe := Vector2(-9999.0, -9999.0)
	var ant: Dictionary = {}
	for a in r.animais:
		ant[a.id] = Vector2(a.pos)
		andou[a.id] = 0.0
	var estados: Dictionary = {}
	for i in range(7200 * 2):                 # 2 h a 0,5 s
		r.tick(0.5, 600.0 + float(i) * 0.0083, longe)
		for a in r.animais:
			if not r.pe_livre(a.pos):
				fora += 1
			var passo: float = Vector2(a.pos).distance_to(ant[a.id])
			if passo > Rebanho.VEL_AFASTAR * 0.5 + 0.01:
				salto += 1
			andou[a.id] += passo
			ant[a.id] = Vector2(a.pos)
			estados[String(a.estado)] = true
	check(fora == 0, "zebus nunca saem da campina nem pisam em obstaculo (%d violacoes)" % fora)
	check(salto == 0, "sem teletransporte: nenhum passo acima da velocidade maxima (%d)" % salto)
	check(andou.zebu0 > 150.0 and andou.zebu1 > 150.0, "ambos andam de verdade em 2 h (%.0f / %.0f px)" % [andou.zebu0, andou.zebu1])
	check(estados.has("pastar") and estados.has("andar"), "alternam pastar e andar")
	# ---------- reacao ao jogador: olha a distancia media, afasta quando perto, nunca persegue, e volta a pastar quando ele sai
	var s2 = FarmSim.new()
	var r2 = s2.rebanho
	var z = r2.animais[0]
	z.estado = "pastar"
	z.t = 99.0
	var jog: Vector2 = Vector2(z.pos) + Vector2(40.0, 0.0)
	r2.tick(0.1, 600.0, jog)
	check(String(z.estado) == "olhar" and String(z.facing) == "east", "jogador a 40 px: o zebu para e olha para ele")
	var d0: float = Vector2(z.pos).distance_to(jog)
	jog = Vector2(z.pos) + Vector2(14.0, 0.0)
	var d_antes: float = Vector2(z.pos).distance_to(jog)
	for i in range(20):
		r2.tick(0.1, 600.0, jog)
	check(String(z.estado) in ["afastar", "olhar", "pastar"] and Vector2(z.pos).distance_to(jog) >= d_antes, "jogador a 14 px: o zebu se afasta (ou fica parado se encurralado), nunca avanca")
	r2.tick(0.1, 600.0, Vector2(-9999.0, -9999.0))
	check(String(z.estado) == "pastar", "jogador saiu: volta a pastar")
	# ---------- noite: parados
	var s3 = FarmSim.new()
	var p0: Dictionary = {}
	for a in s3.rebanho.animais:
		a.estado = "andar"
		p0[a.id] = Vector2(a.pos)
	for i in range(200):
		s3.rebanho.tick(0.5, 1300.0, Vector2(-9999.0, -9999.0))
	var parado: bool = true
	for a in s3.rebanho.animais:
		parado = parado and Vector2(a.pos) == p0[a.id] and String(a.estado) == "pastar"
	check(parado, "a noite os zebus dormem parados")
	# ---------- determinismo
	var a1 = FarmSim.new().rebanho
	var a2 = FarmSim.new().rebanho
	for i in range(1000):
		a1.tick(0.5, 700.0, Vector2(-9999.0, -9999.0))
		a2.tick(0.5, 700.0, Vector2(-9999.0, -9999.0))
	check(Vector2(a1.animais[0].pos) == Vector2(a2.animais[0].pos) and Vector2(a1.animais[1].pos) == Vector2(a2.animais[1].pos), "determinismo: mesma entrada, mesma trajetoria")
	# ---------- quadro de caminhada amarrado a distancia
	var q = FarmSim.new().rebanho
	var an = q.animais[0]
	an.estado = "andar"
	an.dist = 0.0
	check(q.quadro(an) == 0, "quadro 0 no inicio")
	an.dist = Rebanho.CICLO_PX * 0.5
	check(q.quadro(an) == 4, "meio ciclo = quadro 4 (pes acompanham a distancia)")
	an.estado = "pastar"
	check(q.quadro(an) == -1, "parado usa o quadro de repouso")
	print("REBANHO_TESTS checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("REBANHO_OK")
	quit(1 if falhas > 0 else 0)
