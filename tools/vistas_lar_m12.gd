extends "carreira_m10.gd"
## Composição controlada para avaliar implantação (não é prova de compra).
func rodar():
	root.size=Vector2i(585,270)
	await process_frame
	seed(1201)
	await criar()
	m.world.fade_s=0
	s.clima="sol"
	s.clima_forcado="sol"
	s.facing="baixo"
	for hora in [630,1260]:
		for lugar in ["casa","fazenda"]:
			s.loc=lugar
			s.pos=Farm._centro(Vector2i(7,7) if lugar=="casa" else Vector2i(7,9))
			assert(s._pe_livre(s.pos))
			s.minute=hora
			for i in 6:
				s.prog.melhorias.casa=[0,1,1,2,2,3][i]
				s.prog.melhorias.cozinha=[0,0,1,1,2,2][i]
				m._process(0.0)
				m.world.camera.force_update_scroll()
				await process_frame
				await registrar("%s_%d_%d"%[lugar,hora,i])
	print("M12_VISTAS_OK ",avatar)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
