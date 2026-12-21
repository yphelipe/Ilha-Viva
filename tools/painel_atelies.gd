extends "carreira_m10.gd"
## Estados controlados do painel. A entrega real dos animais tem prova separada no AVD.
func rodar():
	seed(92)
	root.size=Vector2i(585,270)
	await criar()
	await ferramenta("mao")
	s.day=61
	s.clima="sol"
	s.galinhas=2
	s.alimentadas=1
	s.obras.celeiro={"estado":"pronta","lote":"sul_a","pedido":1,"pronta":2}
	s.gado=[Farm.Gado.novo(0,s.day,true),Farm.Gado.novo(1,s.day-1,true)]
	s._sincroniza_gado()
	s.pos=Farm._centro(Vector2i(18,8))
	s.facing="cima"
	m.world.redesenhar()
	m.world.camera.reset_smoothing()
	for hora in [610,1250]:
		s.minute=hora
		await passar(8)
		await registrar("controle"+str(hora))
		var saldo:int=s.gold
		for aba in ["amigos","aves","gado","mochila"]:
			if aba=="amigos":
				for id in ["bento","teo","lucia"]:
					s.vizinhos.amizades[id].falou_hoje=hora>1000
			m._abrir_menu(aba)
			await process_frame
			await create_timer(0.35).timeout
			var tela=m.get_child(-1)
			assert(tela.aba==aba)
			await registrar(aba+str(hora))
			tela.fechar_menu()
			await passar(6)
			assert(s.gold==saldo)
	print("PAINEL_ATELIES_OK ",avatar)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
