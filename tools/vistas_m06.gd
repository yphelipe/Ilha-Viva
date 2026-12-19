extends "rota_pesqueiro.gd"
## Enquadramentos fixos em save isolado para comparar as margens. O percurso é testado separadamente.
func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://margens06.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	if s.loc=="casa": await sair()
	root.size=Vector2i(576,270)
	var vistas={"trilha":Vector2i(26,15),"lagoa":Vector2i(31,10),"foz":Vector2i(14,56),"banco":Vector2i(6,61)}
	for hora in [610,840,1260]:
		for local in vistas:
			if hora==840 and local in ["trilha","lagoa"]: continue
			s.pos=F._centro(vistas[local])
			s.facing="baixo" if local=="lagoa" else ("dir" if local=="trilha" else "cima")
			s.minute=hora
			s.clima="sol"
			await quadros(18)
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await quadros(3)
			await RenderingServer.frame_post_draw
			assert(s._pe_livre(s.pos) and s.Mares.alta(s)==(hora==840))
			assert(m.hud.visible and m.touch.visible and m.world.camera.zoom==Vector2.ONE)
			var foto:=root.get_texture().get_image()
			var nome:="%s_%d_1x.png"%[local,hora]
			assert(foto.get_size()==root.size and foto.save_png(saida.path_join(nome))==OK)
			print("VISTA ",nome," ",s.hora_texto()," ",s.celula()," alta=",s.Mares.alta(s))
	print("VISTAS_M06_OK")
	await encerrar()
	quit()
