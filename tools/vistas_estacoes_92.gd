extends "vistas_oito_ilha.gd"
## Par controlado em 585×270. O teste de rota usa as portas sem reposicionar.
func rodar():
	seed(1301)
	root.size=RESOLUCAO
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	slot="user://estacoes92.json"
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	for dia in [11,39,67,95]:
		dia_vista=dia
		for v in [["pomar",11,16],["vila",55,20],["mata",99,11],["serra",108,4],["vale",22,39],["mangue",8,58],["litoral",120,62],["moinho",72,9]]:
			await capturar([v[0]+"_"+str(dia),v[1],v[2],"cima",MANHA])
	diario.close()
	assert(falhas==0 and vistas==32)
	await preload("encerrar_m08.gd").liberar(m)
	print("ESTACOES_OK ",vistas)
	quit()
