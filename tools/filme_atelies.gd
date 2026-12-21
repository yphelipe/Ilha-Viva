extends "vistas_oito_ilha.gd"
## Seis tomadas a 20 Hz. Posições iniciais controladas, câmera e andamento do jogo.
func rodar():
	seed(1301)
	root.size=RESOLUCAO
	var pasta:=diretorio.path_join("quadros")
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(pasta)==OK)
	assert(DirAccess.get_files_at(pasta).is_empty())
	slot="user://voos92.json"
	await criar()
	for v in [["libelula",66,9,"cima",MANHA],["nectarinia",99,11,"cima",MANHA],
			["mariposa",55,20,"dir",NOITE],["andorinha",120,62,"esq",MANHA]]:
		assert(await posar(v))
		filme=pasta
		var b:Sprite2D=m.world.margens.visitantes[v[0]]
		var quadros:Dictionary={}
		for i in 84:
			await passar(1)
			assert(b.is_visible_in_tree())
			quadros[b.frame]=true
		assert(quadros.size()==4)
		print("VOO ",v[0]," ",frames)
		filme=""
	diario=FileAccess.open(diretorio.path_join("trechos.csv"),FileAccess.WRITE)
	await gravar_trecho([["atelies",73,48,"dir",MANHA],[Vector2i(85,42),Vector2i(101,42)]])
	await gravar_trecho([["retorno",101,42,"esq",NOITE],[Vector2i(85,42)]])
	diario.close()
	assert(falhas==0 and trechos==2)
	await preload("encerrar_m08.gd").liberar(m)
	print("VOOS_92_OK ",frames)
	quit()
