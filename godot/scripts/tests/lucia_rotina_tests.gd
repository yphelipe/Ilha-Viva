extends SceneTree
## H1: a Lucia e do balcao no horario da loja e, ao fechar, sai pela porta e passeia pela praca; chuva/neve ela fica dentro. Sem teletransporte.
## godot --headless --path godot -s res://scripts/tests/lucia_rotina_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)
	else:
		print("OK: " + msg)

## Roda o dia de 06:00 a 24:00 em passos de 1 s real = 6 min de jogo. Devolve {presente_min: [..], maior_passo, celulas}.
func _dia(s: Object, dia_semana: int, clima: String) -> Dictionary:
	var dt: float = 0.1
	var anterior: Vector2 = Vector2.ZERO
	var tinha: bool = false
	var maior: float = 0.0
	var presente_min: Array = []
	var celulas: Dictionary = {}
	var andou: bool = false
	var dentro_do_horario: bool = false
	for i in range(int((1440.0 - 360.0) / (dt * 6.0))):
		var m: float = 360.0 + float(i) * dt * 6.0
		s.minute = m
		s.vizinhos.tick(dt, m, clima, dia_semana, [])
		if bool(s.vizinhos.presente("lucia")):
			presente_min.append(m)
			if s.lay.sala_aberta("mercearia", m):
				dentro_do_horario = true
			var p: Vector2 = s.vizinhos.estado["lucia"].pos
			if tinha:
				maior = maxf(maior, (p - anterior).length())
			anterior = p
			tinha = true
			celulas[s.vizinhos.celula("lucia")] = true
			if s.vizinhos.andando("lucia"):
				andou = true
		else:
			tinha = false
	return {"presente_min": presente_min, "maior_passo": maior, "celulas": celulas, "andou": andou, "no_horario": dentro_do_horario}

func rodar() -> void:
	await process_frame
	var s = FarmSim.new()
	var d: Dictionary = Moradores.DADOS["lucia"]
	check(bool(d.fixo.get("sai_fora_do_horario", false)), "Lucia declara sair fora do horario da loja")
	check(String(d.fixo.sala) == "mercearia", "continua atendente da mercearia")
	# destinos validos e alcancaveis a partir da porta, nos dois tipos de dia
	var porta := Vector2i(int(d.entrada[0]), int(d.entrada[1]))
	check(not s.lay.bloqueada(porta), "porta exterior livre")
	for tipo in ["util", "fim"]:
		for etapa in d.rotina[tipo]:
			if etapa.cell == null:
				continue
			var alvo := Vector2i(int(etapa.cell[0]), int(etapa.cell[1]))
			check(not s.lay.bloqueada(alvo), "%s: destino %s livre" % [tipo, str(alvo)])
			check(not s.vizinhos._bfs(porta, alvo).is_empty(), "%s: rota da porta ao destino existe" % tipo)
			check(not s.vizinhos._bfs(alvo, porta).is_empty(), "%s: rota de volta existe" % tipo)
			check(float(etapa.de) >= float(s.lay.sala_dados("mercearia").fecha), "%s: so sai depois de fechar a loja (%d)" % [tipo, int(etapa.de)])
	# dia util seco
	var u: Dictionary = _dia(s, 1, "sol")
	check(not u.presente_min.is_empty(), "dia util: ela aparece na rua")
	if u.presente_min.is_empty():
		print("%d checks, %d falhas" % [checks, falhas])
		quit(1)
		return
	check(float(u.presente_min[0]) >= 1200.0, "dia util: so aparece depois do fechamento (%d)" % int(u.presente_min[0]))
	check(not bool(u.no_horario), "nunca esta na rua com a loja aberta (sem duplicata balcao/rua)")
	check(float(u.maior_passo) <= Moradores.VEL * 0.1 + 0.01, "sem teletransporte: maior passo %.2f px por tick (limite VEL*dt = %.2f)" % [float(u.maior_passo), Moradores.VEL * 0.1])
	check(bool(u.andou), "ela anda de fato (caminho nao vazio)")
	check(u.celulas.size() >= 6, "percorre varias celulas (%d)" % u.celulas.size())
	var fim_dia: float = float(u.presente_min[u.presente_min.size() - 1])
	check(fim_dia < 1320.0, "volta e some antes de 22h (%d)" % int(fim_dia))
	for c in u.celulas.keys():
		check(not s.lay.bloqueada(c), "celula %s percorrida e livre" % str(c))
	# fim de semana: fica mais tempo
	var f: Dictionary = _dia(s, 6, "sol")
	check(f.presente_min.size() > u.presente_min.size(), "fim de semana passeia por mais tempo (%d > %d ticks)" % [f.presente_min.size(), u.presente_min.size()])
	# chuva e neve: fica dentro
	for clima in ["chuva", "neve"]:
		var a: Dictionary = _dia(FarmSim.new(), 2, clima)
		check(a.presente_min.is_empty(), "%s: ela nao sai da loja" % clima)
	# o catalogo da mercearia continua dependendo so do horario da sala
	s.minute = 600.0
	check(s.lay.sala_aberta("mercearia", s.minute), "loja aberta 10:00")
	s.minute = 1230.0
	check(not s.lay.sala_aberta("mercearia", s.minute), "loja fechada 20:30")
	print("%d checks, %d falhas" % [checks, falhas])
	if falhas == 0:
		print("LUCIA_ROTINA_OK")
	quit(0 if falhas == 0 else 1)
