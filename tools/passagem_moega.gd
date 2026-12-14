extends "rota_cabo.gd"
## Duas passagens em tempo de jogo. Salvar a posição inicial em slot isolado.
## Mesmo script contra ambos os projetos, inclusive antes da oclusão localizada.
func rodar():
	assert(saida!="")
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["masculino","feminino"])
	s.loc="moinho"
	s.pos=F._centro(Vector2i(8,4))
	s.minute=720
	arquivo="user://passagem_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	root.size=Vector2i(1152,540)
	await create_timer(1.5).timeout
	for i in 8: await RenderingServer.frame_post_draw
	assert(s.loc=="moinho" and s.celula()==Vector2i(8,4))
	m.world.camera.reset_smoothing()
	var i_frame:=0
	for dir in [Vector2.RIGHT,Vector2.LEFT]:
		analogico(dir)
		var vistos:=[]
		for i in 42:
			await quadros(1)
			var x:int=s.celula().x
			assert(s._pe_livre(s.pos) and s.celula().y==4 and s.loc=="moinho")
			if not x in vistos: vistos.append(x)
			m.world.camera.force_update_scroll()
			await RenderingServer.frame_post_draw
			assert(m.hud.visible and m.touch.visible)
			var tela:=root.get_texture().get_image()
			assert(tela.get_size()==root.size)
			assert(tela.save_png(saida.path_join("%03d.png"%i_frame))==OK)
			print("QUADRO ",i_frame," ",s.avatar," ",s.pos," ",s.hora_texto()," ",s.clima," ",m.world.camera.get_screen_center_position())
			i_frame+=1
			if (dir.x>0 and s.pos.x>=214) or (dir.x<0 and s.pos.x<=137): break
		soltar()
		assert(vistos==([8,9,10,11,12,13] if dir.x>0 else [13,12,11,10,9,8]),str(vistos))
	assert(s.celula()==Vector2i(8,4))
	conferir_save()
	print("MOEGA_FILME_OK ",s.avatar," ",i_frame)
	await encerrar()
	quit()
