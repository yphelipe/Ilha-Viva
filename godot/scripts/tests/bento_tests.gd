extends SceneTree
## MM14-D: Bento (oficina) anda de verdade com a caminhada PixelLab propria: rotina residente sem teletransporte, so celulas livres, nunca na celula do jogador.
## godot --headless --path godot -s res://scripts/tests/bento_tests.gd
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

func rodar() -> void:
	await process_frame
	var s = FarmSim.new()
	check(s.lay.sala_dados("oficina").has("residente") and String(s.lay.sala_dados("oficina").residente.id) == "bento", "oficina tem Bento como residente com rotina")
	check(not s.vizinhos.presente("bento"), "Bento fixo na sala: nunca presente na fazenda")
	# jogador dentro da oficina, longe da faixa de trabalho
	s.loc = "oficina"
	s.pos = FarmSim._centro(Vector2i(11, 8))
	s.minute = 360.0
	var dir_vistas: Dictionary = {}
	var anda_total: float = 0.0
	var anterior: Vector2 = Vector2.ZERO
	var maior_passo: float = 0.0
	var celulas: Dictionary = {}
	var frames_andando: int = 0
	var dt: float = 0.1
	var primeiro: bool = true
	for i in range(int((1100.0 - 360.0) / (dt * 6.0))):   # 1 s real = 6 min de jogo: cobre a rotina inteira
		s.minute = 360.0 + float(i) * dt * 6.0
		s.vizinhos.tick_residencias(dt, s.minute, "oficina", s._celulas_do_pe())
		var r: Dictionary = s.vizinhos.residente("oficina")
		if r.is_empty():
			check(false, "residente existe no minuto %d" % int(s.minute))
			break
		if not primeiro:
			var passo: float = (Vector2(r.pos) - anterior).length()
			maior_passo = maxf(maior_passo, passo)
			anda_total += passo
		primeiro = false
		anterior = Vector2(r.pos)
		celulas[r.cell] = true
		dir_vistas[String(r.facing)] = true
		if bool(r.andando):
			frames_andando += 1
		if s.lay.sala_bloqueada(r.cell, "oficina") and not s.lay.sala_saida(r.cell, "oficina"):
			check(false, "Bento em celula bloqueada %s" % str(r.cell))
		if r.cell in s._celulas_do_pe():
			check(false, "Bento na celula do jogador")
	check(anda_total > 60.0, "Bento percorre a oficina ao longo do dia (%.0f px)" % anda_total)
	check(maior_passo <= float(Moradores.VEL) * dt + 0.01, "sem teletransporte: maior passo %.2f px/tick" % maior_passo)
	check(frames_andando > 40, "estado 'andando' ativo durante o trajeto (%d ticks)" % frames_andando)
	check(celulas.size() >= 4, "usa pelo menos 4 lugares de trabalho (%d)" % celulas.size())
	check(dir_vistas.has("dir") and dir_vistas.has("esq"), "caminha para os dois lados (espelho do oeste real)")
	# conversa pelo balcao continua valida: ponto de conversa dentro do horario
	s.minute = 600.0
	s.loc = "oficina"
	s.pos = FarmSim._centro(Vector2i(8, 7))
	s.facing = "cima"
	var cx: Dictionary = s.contexto()
	check(String(cx.get("tipo", "")) == "conversar" and String(cx.get("morador", "")) == "bento", "conversa com Bento pela bancada segue valida")
	# arte propria e registrada
	check(ResourceLoader.exists("res://art/characters/bento/anim_walk/west_00.png") and ResourceLoader.exists("res://art/characters/bento/anim_walk/north_07.png") and ResourceLoader.exists("res://art/characters/bento/anim_walk/south_03.png"), "caminhada de Bento oeste/norte/sul presente")
	check(not ResourceLoader.exists("res://art/characters/bento/anim_walk/east_00.png"), "leste gerado virado para a esquerda: descartado (direita = oeste espelhado)")
	print("BENTO_TESTS checks=%d falhas=%d" % [checks, falhas])
	print("BENTO_OK" if falhas == 0 else "BENTO_FALHA")
	quit(1 if falhas > 0 else 0)
