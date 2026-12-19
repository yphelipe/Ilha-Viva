extends "carreira_m10.gd"
## Fixa a câmera e a iluminação dos pares, sem redimensionar a cena.
## O caso econômico é exercitado separadamente em percurso_ala_m12.
func rodar():
	await process_frame
	seed(1201)
	await criar()
	m.world.fade_s=0
	s.clima="sol"
	s.clima_forcado="sol"
	s.loc="casa"
	s.pos=Farm._centro(Vector2i(7,7))
	s.facing="baixo"
	s.prog.melhorias.casa=3
	s.prog.melhorias.cozinha=2
	for hora in [630,1260]:
		s.minute=hora
		m._process(0.0)
		m.world.camera.offset.x=40
		m.world.camera.force_update_scroll()
		await process_frame
		await registrar("casa_%d"%hora)
		print("M12_VISTA ",avatar," ",hora," ",m.world.camera.get_screen_center_position()," ",root.size)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
