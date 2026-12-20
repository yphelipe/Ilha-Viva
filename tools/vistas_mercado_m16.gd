extends "carreira_m10.gd"
## Quadros controlados para legibilidade. Estoque e calendário são casos de limite.
func rodar():
	root.size=Vector2i(585,270)
	await criar()
	await ferramenta("mao")
	s.pos=Farm._centro(Vector2i(31,10))
	s.facing="baixo"
	s.prog.stats.vara_entregue=1
	s.minute=610
	m.world.redesenhar()
	m.world.camera.reset_smoothing()
	await passar(5)
	for caso in ["cota","repouso","retorno"]:
		s.lagoa_estoque={"carpa":0.8 if caso=="retorno" else 0.0,"bagre":0.0,"truta":0.0}
		s.pescas_hoje=s.prog.limite_pesca() if caso=="cota" else 0
		assert(s.contexto().tipo=="pescar" and not s.contexto().ok)
		var energia_antes=s.energy
		tocar(m.touch.rect_a.get_center())
		await passar(6)
		assert(s.energy==energia_antes and m.pesca==null)
		await registrar(caso)
		await passar(25)
	# A transição de cena direta não inclui a caminhada entre os locais.
	for i in 68:await process_frame
	s.loc="mercearia"
	s.pos=Farm._centro(Vector2i(7,8))
	s.facing="cima"
	m.world.mostrar_local(s.loc)
	for dia in [1,52,82]:
		s.day=dia
		s.minute=610
		await passar(3)
		tocar(m.touch.rect_a.get_center())
		await process_frame
		assert(m.find_child("item_semente_nabo",true,false))
		await registrar("sementes"+str(dia))
		if s.has_method("janela_semente"):
			var consulta:Dictionary=s.para_dict().duplicate(true)
			var saco:Button=m.find_child("tile_semente_nabo",true,false)
			tocar(saco.get_global_rect().get_center())
			await process_frame
			await process_frame
			await registrar("saco"+str(dia))
			await escolher("voltar_semente")
			assert(s.para_dict()==consulta)
		await escolher("fechar")
	print("VISTAS_M16_OK ",avatar)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
