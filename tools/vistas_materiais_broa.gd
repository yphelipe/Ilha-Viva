extends "rota_cabo.gd"
## Comparação estacionária com hora e clima fixados. Não prova caminhada.
## Executar o mesmo arquivo com --path apontando para cada projeto importado.
func vista(nome:String,c:Vector2i,dia:int,minutos:int,tempo:String):
	s.day=dia
	s.clima=tempo
	s.clima_forcado=tempo
	s.minute=minutos
	s.pos=F._centro(c)
	s.facing="baixo"
	assert(s.loc=="fazenda" and s._pe_livre(s.pos),nome)
	m.world.redesenhar()
	for escala in [1,2]:
		root.size=Vector2i(576,270)*escala
		await process_frame
		for i in 12: m._process(0.05)
		s.minute=minutos
		m._process(0.0)
		m.world.camera.reset_smoothing()
		m.world.camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		assert(s.celula()==c and s.clima==tempo and s.day==dia and s.minute==minutos)
		assert(m.hud.visible and m.touch.visible)
		var tela:=root.get_texture().get_image()
		assert(tela.get_size()==root.size)
		assert(tela.save_png(saida.path_join("%s_%dx.png"%[nome,escala]))==OK)
		print("MATERIAL ",nome," ",escala," ",c," ",dia," ",s.hora_texto()," ",tempo," ",m.world.camera.get_screen_center_position())

func rodar():
	assert(saida!="")
	seed(368)
	s.day=68
	s.minute=675
	s.avatar="feminino"
	s.pos=F._centro(Vector2i(20,9))
	s.loc="fazenda"
	arquivo="user://cor_broa.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	await vista("terreiro",Vector2i(20,9),68,675,"sol")
	await vista("margem",Vector2i(75,8),88,980,"neve")
	await vista("anoitecer",Vector2i(58,28),33,1160,"sol")
	await vista("ponte",Vector2i(95,42),2,840,"chuva")
	await vista("feira",Vector2i(52,18),1,860,"sol")
	root.size=Vector2i(1170,540)
	await process_frame
	m._abrir_menu("mapa")
	await create_timer(0.4).timeout
	assert(m.pausado)
	await gravar("mapa")
	await encerrar()
	print("MATERIAIS_OK")
	quit()
