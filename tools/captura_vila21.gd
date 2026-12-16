extends "rota_tramas.gd"
## Capturas da vila (1170x540, protagonista em cena) para comparar antes/depois no mesmo zoom.
## CAP_ZOOM=<fator, opcional: 0.5 = vista do lote inteiro>  CAP_OUT=<pasta> CAP_TAG=<antes|depois> ROTA_AVATAR=masculino  CAP_VISTAS="nome:x:y:hora;..."
func vista(id: String, local: String, cel: Vector2i, hora: float):
	s.loc = local
	s.pos = F._centro(cel)
	s.minute = hora
	s.facing = "baixo"
	s.clima = "sol"
	s.clima_forcado = "sol"
	m._process(0)
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a > 0:
		await RenderingServer.frame_post_draw
	root.size = Vector2i(1170, 540)
	await process_frame
	m._process(0)
	if OS.get_environment("CAP_ZOOM") != "":
		m.world.camera.zoom = Vector2.ONE * float(OS.get_environment("CAP_ZOOM"))
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var tela := root.get_texture().get_image()
	var arq := OS.get_environment("CAP_OUT").path_join("%s_%s.png" % [id, OS.get_environment("CAP_TAG")])
	assert(tela.save_png(arq) == OK)
	print("CAP ", arq)

func rodar():
	seed(21)
	s = F.nova_carreira_configurada(F.Perfis.criar("vida_livre", "classico", true))
	s.avatar = OS.get_environment("ROTA_AVATAR")
	arquivo = "user://cap21.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	if s.loc == "casa":
		await sair()
	DirAccess.make_dir_recursive_absolute(OS.get_environment("CAP_OUT"))
	for v in OS.get_environment("CAP_VISTAS").split(";", false):
		var p := v.split(":")
		await vista(p[0], p[4] if p.size() > 4 else "fazenda", Vector2i(int(p[1]), int(p[2])), float(p[3]))
	print("CAP_OK")
	await encerrar()
	quit()
