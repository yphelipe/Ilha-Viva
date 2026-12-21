extends "vistas_oito_ilha.gd"
## Estados controlados para comparação de imagem, sem alterar as partidas do usuário.
func rodar():
	seed(1301)
	root.size=RESOLUCAO
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	slot="user://vistas_lar.json"
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	s.prog.melhorias.casa=3
	for fase in [["base",4,0],["obra1",4,1],["abrigo",6,0],["obra2",6,1],["alpendre",8,0]]:
		s.vagas_galinheiro=fase[1]
		s.entregas.clear()
		if fase[2]:s.entregas.ampliacao=1
		for h in [MANHA,NOITE]:
			await capturar([fase[0]+str(h),13,9,"cima",h])
	s.entregas.clear()
	s.day=dia_vista
	for linha in [["celeiro",6],["estufa",16]]:
		var lt=s.lay.gatilho(Vector2i(linha[1],32)).lote
		s.obras[linha[0]]={"estado":"pronta","lote":lt,"pedido":1,"pronta":5}
	assert(s.de_dict(s.para_dict().duplicate(true))=="")
	for h in [MANHA,NOITE]:
		await capturar(["anexos"+str(h),12,34,"cima",h])
	for id in ["celeiro","estufa","aviario"]:
		var p=s.lay.portal_sala(id)
		if p.is_empty():
			print("SEM_PORTAL ",id)
			continue
		s.loc=id
		s.pos=Farm._centro(p.entrada)
		m.world.redesenhar()
		for h in [MANHA,NOITE]:
			s.minute=h
			for i in 12:m.world.atualizar(PASSO)
			m._process(0.0)
			for i in 9:await process_frame
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await process_frame
			await registrar_vista("sala_"+id+str(h))
	diario.close()
	assert(falhas==0)
	await preload("encerrar_m08.gd").liberar(m)
	print("LAR_VISTAS_OK ",vistas)
	quit()
