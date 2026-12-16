extends "captura_vila21.gd"
## M04 | Capturas de circulação: o avatar PARA no obstáculo (caminhada simulada na sim, sem teleporte além do ponto de partida)
## e a cena é fotografada na célula em que parou, no mesmo zoom/hora/clima antes e depois.
## CAP_M04="nome:x:y:dx:dy;..." (partida e direção)  CAP_OUT  CAP_TAG  ROTA_AVATAR  CAP_ZOOM
func parar_no_obstaculo(c0: Vector2i, dir: Vector2) -> Vector2i:
	s.loc = "fazenda"
	s.pos = F._centro(c0)
	for i in 400:
		var antes: Vector2 = s.pos
		s.mover(dir, 0.05)
		if s.loc != "fazenda":
			break
		if s.pos.distance_to(antes) < 0.01:
			break
	return s.celula()

func rodar():
	seed(21)
	s = F.nova_carreira_configurada(F.Perfis.criar("vida_livre", "classico", true))
	s.avatar = OS.get_environment("ROTA_AVATAR")
	arquivo = "user://capm04.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	if s.loc == "casa":
		await sair()
	DirAccess.make_dir_recursive_absolute(OS.get_environment("CAP_OUT"))
	for v in OS.get_environment("CAP_M04").split(";", false):
		var p := v.split(":")
		var fim := parar_no_obstaculo(Vector2i(int(p[1]), int(p[2])), Vector2(float(p[3]), float(p[4])))
		print("PAROU ", p[0], " ", s.avatar, " em ", fim, " partindo de (", p[1], ",", p[2], ")")
		await vista(p[0], "fazenda", fim, 720.0)
	print("CAP_OK")
	await encerrar()
	quit()
