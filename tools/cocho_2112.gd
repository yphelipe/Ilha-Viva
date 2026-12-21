extends "vistas_oito_ilha.gd"
## Verificar a cuba ativa em tela. O resgate visual da MM44 usa outro edifício.
func cuba() -> Image:
	m.world.atualizar(0.0)
	await process_frame
	await RenderingServer.frame_post_draw
	var canto:=Vector2i(m.world.get_global_transform_with_canvas()*Vector2(303,115))
	return root.get_texture().get_image().get_region(Rect2i(canto,Vector2i(32,12)))

func rodar():
	root.size=RESOLUCAO
	slot="user://cocho_2112.json"
	await criar()
	s.galinhas=2
	s.minute=610
	s.tick_mundo(0.05)
	assert(s.bando.birds.size()==s.galinhas)
	var provas:=0
	for etapa in [[4,0],[4,1],[6,0],[6,1],[8,0]]:
		s.vagas_galinheiro=etapa[0]
		s.entregas.clear()
		if etapa[1]:s.entregas.ampliacao=1
		for x in [19,20]:
			s.alimentadas=0
			assert(await posar(["cocho",x,8,"cima",610]))
			var vazio:=await cuba()
			assert(not m.world._servico.racao_servida.visible)
			s.alimentadas=2
			var cheio:=await cuba()
			assert(m.world._servico.racao_servida.is_visible_in_tree())
			var n:=0
			for u in 32:
				for v in 12:
					if vazio.get_pixel(u,v)!=cheio.get_pixel(u,v):n+=1
			print("COCHO_2112 ",etapa," lado=",x," pixels=",n)
			assert(n>=40)
			provas+=1
	await preload("encerrar_m08.gd").liberar(m)
	print("COCHO_2112_OK ",avatar," casos=",provas)
	quit()
