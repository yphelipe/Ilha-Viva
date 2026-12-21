extends "vistas_oito_ilha.gd"
## Par controlado em 585×270. O teste de rota usa as portas sem reposicionar.
func rodar():
	seed(1301)
	root.size=RESOLUCAO
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	slot="user://atelies.json"
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	s.obras.reforma_cabana={"estado":"pronta","pedido":8,"pronta":10,"lote":""}
	for h in [MANHA,NOITE]:
		for v in [["casa",7,9],["trancado",73,47],["secagem",85,41],["tinturaria",101,41],["beneficio",46,9],["pomar",11,16],["vila",55,20],["mata",99,11],["serra",108,4],["vale",22,39],["mangue",8,58],["litoral",120,62],["moinho",72,9]]:
			await capturar([v[0]+str(h),v[1],v[2],"cima",h])
	for id in ["trancado","secagem","tinturaria"]:
		var p=s.lay.portal_sala(id)
		assert(not p.is_empty())
		s.loc=id
		s.pos=Farm._centro(p.entrada)
		assert(s._pe_livre(s.pos))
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
	assert(falhas==0 and vistas==32)
	await preload("encerrar_m08.gd").liberar(m)
	print("ATELIES_OK ",vistas)
	quit()
