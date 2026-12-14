extends "vistas_luz_broa.gd"
var ambiente:="padaria"

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://prova_sala.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	s.loc=ambiente
	s.pos=F._centro(POSICOES[ambiente])
	s.facing="cima"
	s.minute=720
	s.clima="sol"
	s.clima_forcado="sol"
	m._process(0)
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
		await RenderingServer.frame_post_draw
	var sala:Node=m.world._salas_nodes[ambiente]
	var arte:=preload("res://scripts/world/oficios_art.gd").new()
	var alvo:=arte.montar(ambiente,s.lay.sala_dados(ambiente))
	var fases:=arte.fases()
	assert(arte.fontes_novas.size()==16 and fases.size()==3)
	assert(sala.get_child(1).texture.get_image().get_data()==alvo.get_data())
	for k in 3:
		assert(fases[k].get_image().get_data()==m.world.fornada.fases[k].get_image().get_data())
	print("PADARIA_RUNTIME ",arte.fontes_novas.keys())
	for pose in ["dia","noite","entrada","balcao"]:
		s.pos=F._centro({"entrada":Vector2i(16,13),"balcao":Vector2i(11,12)}.get(pose,POSICOES[ambiente]))
		s.minute=1260 if pose=="noite" else 720
		for k in [1,2]:
			root.size=Vector2i(576,270)*k
			await process_frame
			m._process(0)
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await RenderingServer.frame_post_draw
			assert(m.hud.visible and m.touch.visible and sala.is_visible_in_tree() and s._pe_livre(s.pos))
			assert(m.world.fornada.boca.texture==m.world.fornada.fases[0])
			var img:=root.get_texture().get_image()
			assert(img.save_png(saida.path_join("%s_%s_%dx.png"%[ambiente,pose,k]))==OK)
			print("SALA ",s.avatar," ",pose," ",s.pos," ",s.minute," ",k," ",s.contexto().get("rotulo",""))
	print("SALA_EXCLUSIVA_OK ",ambiente," ",s.avatar)
	await encerrar()
	quit()
