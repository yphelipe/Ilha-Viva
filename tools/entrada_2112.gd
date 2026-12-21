extends "vistas_oito_ilha.gd"
## Estado de visita montado antes do filme. Depois, só joystick e toques.
func rodar():
	seed(1301)
	root.size=RESOLUCAO
	slot="user://acessos_2112.json"
	await criar()
	s.prog.melhorias.casa=3
	s.vagas_galinheiro=8
	assert(await posar(["inicio",7,9,"dir",610]))
	var galinheiro:Dictionary=s.lay.portal_sala("aviario")
	print("ACESSOS_PORTAL ",galinheiro)
	if video:
		filme=diretorio.path_join("quadros")
		assert(DirAccess.make_dir_recursive_absolute(filme)==OK)
	await passar(12)
	await ate(Vector2i(18,8))
	# Parte alta da folha. A soleira continua reservada à coleta de ovos.
	tocar(tela(Vector2i(18,6))-Vector2(0,6))  # centro da madeira (296,104)
	for i in 45:
		await passar(1)
		if s.loc=="aviario":break
	assert(s.loc=="aviario" and s.celula()==galinheiro.entrada and s._pe_livre(s.pos),str([s.loc,s.pos]))
	await passar(18)
	await andar(Vector2i(7,7),"aviario",Vector2i(7,7))
	await passar(8)
	await andar(galinheiro.saidas[0],"fazenda",galinheiro.retorno)
	await passar(12)
	await ate(Vector2i(21,8))
	await passar(15)
	await ate(Vector2i(7,9))
	await passar(15)
	filme=""
	await recarregar(false)
	assert(s.vagas_galinheiro==8 and s.loc=="fazenda" and s.celula()==Vector2i(7,9))
	print("ENTRADA_2112_OK ",avatar," recargas=",recargas," passos=",andando," toques=",toques," quadros=",frames)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
