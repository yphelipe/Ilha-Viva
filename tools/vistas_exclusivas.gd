extends "vistas_luz_broa.gd"

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://originais.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	for amb in OS.get_environment("AMBIENTES").split(",",false):
		var planta:Dictionary=s.lay.salas[amb]
		assert(planta.has("alas") or amb in ["oficina","mercearia"])
		s.loc=amb
		var cel:Vector2i=POSICOES.get(amb,Vector2i(planta.spawn[0],planta.spawn[1]))
		s.pos=F._centro(cel)
		s.facing="baixo"
		s.clima="sol"
		s.clima_forcado="sol"
		s.minute=720
		m._process(0)
		while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
			await RenderingServer.frame_post_draw
		var sala:Node=m.world._salas_nodes[amb]
		assert(sala.is_visible_in_tree() and s._pe_livre(s.pos))
		for etapa in ["nova"]:
			var arte:=preload("res://scripts/world/oficios_art.gd").new()
			var textura:=arte.montar(amb,planta)
			assert(sala.get_child(1).texture.get_image().get_data()==textura.get_data())
			print("ATIVOS ",amb," ",JSON.stringify(arte.fontes_novas.keys()))
			for hora in [720,1260]:
				s.minute=hora
				for k in [1,2]:
					root.size=Vector2i(576,270)*k
					await process_frame
					m._process(0)
					m.world.camera.reset_smoothing()
					m.world.camera.force_update_scroll()
					await RenderingServer.frame_post_draw
					assert(m.hud.visible and m.touch.visible and sala.is_visible_in_tree())
					assert(s.minute==hora and s.celula()==cel and s.loc==amb)
					var nome:="%s_%s_%s_%dx.png"%[amb,etapa,"dia" if hora==720 else "noite",k]
					assert(root.get_texture().get_image().save_png(saida.path_join(nome))==OK)
					print("COMPARAR ",nome," ",s.pos," ",s.minute," ",m.world.camera.get_screen_center_position())
		print("VISTA_OK ",amb," ",s.avatar)
	await encerrar()
	quit()
