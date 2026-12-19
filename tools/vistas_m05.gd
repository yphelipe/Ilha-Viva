extends "rota_pesqueiro.gd"
## Enquadramentos de comparação. A prova caminhando é percurso_m05.gd.
func vista(nome:String,local:String,x:int,y:int,hora:int):
	s.loc=local
	s.pos=F._centro(Vector2i(x,y))
	s.facing="cima"
	s.minute=hora
	s.clima="sol"
	m.world.redesenhar()
	await quadros(30)
	# Os passos acelerados não representam o tempo real do tween.
	await create_timer(0.32).timeout
	assert(m.world._veu==null or m.world._veu.modulate.a<0.001)
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	await quadros(3)
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.get_size()==root.size and m.hud.visible and m.touch.visible)
	assert(s._pe_livre(s.pos) and s.hora_texto()==("%02d:%02d"%[hora/60,hora%60]))
	print("VISTA ",nome," ",s.minute," ",s.pos," ",s._pe_livre(s.pos))
	assert(im.save_png(saida.path_join(nome+".png"))==OK)

func rodar():
	s=F.nova_carreira("classico")
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://vistas05.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	if s.loc=="casa": await sair()
	root.size=Vector2i(576,270)
	for h in [610,1050,1260]:
		s.vagas_galinheiro=4
		await vista("terreiro%d"%h,"fazenda",18,8,h)
		s.vagas_galinheiro=8
		await vista("ampliado%d"%h,"fazenda",18,8,h)
		s.vagas_galinheiro=6
		await vista("abrigo%d"%h,"fazenda",18,8,h)
		s.vagas_galinheiro=4
		if h==1050: continue
		await vista("varanda%d"%h,"fazenda",7,9,h)
		await vista("lar%d"%h,"casa",8,8,h)
		await vista("aviario%d"%h,"aviario",7,7,h)
		s.vagas_galinheiro=8
		await vista("poleiro%d"%h,"aviario",7,7,h)
		await vista("padaria%d"%h,"padaria",9,6,h)
		await vista("moinho%d"%h,"moinho",10,7,h)
		await vista("pracinha%d"%h,"fazenda",58,28,h)
		await vista("ribeirao%d"%h,"fazenda",75,8,h)
		await vista("teo%d"%h,"fazenda",60,12,h)
		await vista("bento%d"%h,"fazenda",69,19,h)
	print("VISTAS_M05_OK")
	await encerrar()
	quit()
