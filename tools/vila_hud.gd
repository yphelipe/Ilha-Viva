extends "costa_mm45.gd"
## Enquadramentos de controle, independentes da prova de carreira.
func rodar():
	s.day=3
	s.minute=600
	s.clima="sol"
	s.avatar="feminino"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	arquivo="user://controle_vila.json"
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	m.world.clima_view.set_process(false)
	var cenas={"loja":Vector2i(49,18),"jardim":Vector2i(59,14),"bento":Vector2i(72,18),"lenha":Vector2i(73,11),"praca":Vector2i(58,19)}
	for nome in cenas:
		s.pos=F._centro(cenas[nome])
		s.facing="cima"
		assert(s._pe_livre(s.pos))
		m.world.foco_camera=s.pos
		for escala in [1,2]:
			root.size=Vector2i(576,270)*escala
			await process_frame
			m._process(0.0)
			m.world.camera.force_update_scroll()
			m.world.clima_view._process(0)
			m._process(0.0)
			await foto(nome+"_"+str(escala)+"x")
			assert(root.get_texture().get_image().get_size()==root.size)
			print(nome,root.size,s.celula(),s.hora_texto(),m.world.camera.get_screen_center_position())
	print("VILA_HUD_OK")
	m.queue_free()
	await process_frame
	quit()
