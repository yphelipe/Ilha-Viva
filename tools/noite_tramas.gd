extends "costa_mm45.gd"
## Enquadramentos de controle, independentes da prova de carreira.
func rodar():
	s.day=3
	s.minute=1320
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
	var cenas={"pomar":Vector2i(16,40),"vila":Vector2i(47,20),"costa":Vector2i(72,61),"patio":Vector2i(72,15)}
	for nome in cenas:
		s.pos=F._centro(cenas[nome])
		s.facing="cima"
		assert(s._pe_livre(s.pos))
		m.world.foco_camera=s.pos
		for escala in [1,2]:
			root.size=Vector2i(576,270)*escala
			await process_frame
			m._process(0.0)
			m.world.atualizar(0.25)
			m.world.camera.force_update_scroll()
			m.world.clima_view._process(0)
			m._process(0.0)
			await foto(nome+"_"+str(escala)+"x")
			assert(root.get_texture().get_image().get_size()==root.size)
			print(nome,root.size,s.celula(),s.hora_texto(),m.world.camera.get_screen_center_position())
	print("TRAMAS_NOITE_OK")
	m.queue_free()
	await process_frame
	quit()
