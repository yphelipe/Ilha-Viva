extends "rota_cabo.gd"
## Posições de comparação fixas. A caminhada real é verificada em rota_broa.
const POSICOES={
	"padaria":Vector2i(9,6),"moinho":Vector2i(10,4),
	"teo":Vector2i(4,7),"remendos":Vector2i(7,7),
	"trancado":Vector2i(7,8),"secagem":Vector2i(10,7)}

func rodar():
	seed(80)
	assert(saida!="")
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["masculino","feminino"])
	arquivo="user://luz_broa.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	for id in POSICOES:
		for hora in [720,1260]:
			s.loc=id
			s.pos=F._centro(POSICOES[id])
			s.facing="cima" if id=="padaria" else "baixo"
			s.minute=hora
			s.clima="sol"
			s.clima_forcado="sol"
			m._process(0.0)
			# A troca do exterior para a primeira sala inicia o véu, depois do título.
			while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0.0:
				await RenderingServer.frame_post_draw
			for k in [1,2]:
				root.size=Vector2i(576,270)*k
				await process_frame
				m._process(0.0)
				m.world.camera.reset_smoothing()
				m.world.camera.force_update_scroll()
				await RenderingServer.frame_post_draw
				assert(s._pe_livre(s.pos) and s.celula()==POSICOES[id],id)
				assert(s.minute==hora and s.clima=="sol" and s.loc==id)
				assert(m.hud.visible and m.touch.visible and m.world._salas_nodes[id].is_visible_in_tree())
				var quadro:=root.get_texture().get_image()
				assert(quadro.get_size()==root.size)
				var nome:="%s_%s_%dx"%[id,"dia" if hora==720 else "noite",k]
				assert(quadro.save_png(saida.path_join(nome+".png"))==OK)
				print("LUZ ",nome," ",s.pos," ",s.hora_texto()," ",m.world.camera.get_screen_center_position())
	print("LUZ_OK ",s.avatar)
	await encerrar()
	quit()
