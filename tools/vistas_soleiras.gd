extends "vistas_luz_broa.gd"
## Série óptica. Os movimentos e serviços são ensaiados nas rotas completas.
func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://vistas_portas.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	for amb in ["padaria","moinho","oficina","teo","remendos","mercearia","secagem","trancado"]:
		var planta:Dictionary=s.lay.salas[amb]
		for pose in ["posto","entrada","fora"]:
			var c:Array=planta.spawn if pose!="fora" else planta.fora
			var cel:=Vector2i(c[0],c[1])
			if pose=="posto": cel=POSICOES.get(amb,cel)
			s.loc=amb if pose!="fora" else ("teo" if amb=="remendos" else "fazenda")
			s.pos=F._centro(cel)
			s.facing="cima" if pose=="fora" or amb=="padaria" else "baixo"
			s.clima="sol"
			s.clima_forcado="sol"
			for minuto in [720,1260]:
				s.minute=minuto
				m._process(0)
				while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
					await RenderingServer.frame_post_draw
				assert(s._pe_livre(s.pos),str([amb,pose,cel,s.loc]))
				for k in [1,2]:
					root.size=Vector2i(576,270)*k
					await process_frame
					m._process(0)
					m.world.camera.reset_smoothing()
					m.world.camera.force_update_scroll()
					await RenderingServer.frame_post_draw
					assert(s.celula()==cel and s.minute==minuto and m.touch.visible and m.hud.visible)
					var n:="%s_%s_%s_%dx.png"%[amb,pose,"dia" if minuto==720 else "noite",k]
					assert(root.get_texture().get_image().save_png(saida.path_join(n))==OK)
					print("LIMIAR ",n," ",s.loc," ",s.pos," ",s.minute," ",m.world.camera.get_screen_center_position())
	print("PORTAS_OK ",s.avatar)
	await encerrar()
	quit()
