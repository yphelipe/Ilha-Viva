extends "rota_tramas.gd"
## Poses de comparação óptica. A caminhada completa é coberta pela rota da quadra.
func vista(id:String,local:String,pe:Vector2,hora:float,clima:String):
	s.loc=local
	s.pos=pe
	s.minute=hora
	s.facing="baixo"
	s.clima=clima
	s.clima_forcado=clima
	m._process(0)
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
		await RenderingServer.frame_post_draw
	for tamanho in [Vector2i(1170,540),Vector2i(585,270)]:
		root.size=tamanho
		await process_frame
		m._process(0)
		m.world.camera.reset_smoothing()
		m.world.camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		assert(s.pos==pe and s.loc==local and s.minute==hora and s.clima==clima)
		assert(s._pe_livre(pe) and m.touch.visible and m.hud.visible)
		var arquivo_png:="%s_%dx.png"%[id,tamanho.y/270]
		print("RUA ",arquivo_png," ",pe," ",hora," ",clima," ",m.world.camera.get_screen_center_position())
		var tela:=root.get_texture().get_image()
		assert(tela.get_size()==tamanho and tela.save_png(saida.path_join(arquivo_png))==OK)

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://balanca.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	for o in [["venda",50,18],["padaria",58,27],["moinho",75,7],["oficina",69,18],["casa",60,11],["quarto",4,7]]:
		for turno in ["sol","chuva","noite"]:
			await vista(o[0]+"_"+turno,"teo" if o[0]=="quarto" else "fazenda",F._centro(Vector2i(o[1],o[2])),1260 if turno=="noite" else 720,"chuva" if turno=="chuva" else "sol")
	print("FACHADAS_OK ",s.avatar)
	await encerrar()
	quit()
