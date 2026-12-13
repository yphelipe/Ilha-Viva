extends "vistas_fazenda_mm49.gd"
const PONTOS={"caminho":Vector2i(103,60),"margem":Vector2i(118,57),"mirante":Vector2i(112,55),"bosque":Vector2i(110,65),"retorno":Vector2i(99,60)}
func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=7
	s.minute=600
	s.clima="sol"
	s.avatar=OS.get_environment("ROTA_AVATAR")
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.pos=F._centro(PONTOS.caminho)
	root.add_child(w)
	w.iniciar(s)
	if OS.has_environment("VELUDO"):
		var sp:Sprite2D=w.objetos_nodes.pc_pervinca_2.get_child(-1)
		var img:=Image.load_from_file(OS.get_environment("VELUDO"))
		sp.position+=Vector2(floorf((sp.texture.get_width()-img.get_width())*0.5),sp.texture.get_height()-img.get_height())
		sp.texture=ImageTexture.create_from_image(img)
		W._alinhar_sombra_cenario(sp)
	if OS.has_environment("VIGIA60"):
		var mesa:=Sprite2D.new()
		mesa.texture=ImageTexture.create_from_image(Image.load_from_file(OS.get_environment("VIGIA60")))
		mesa.position=Vector2(112*16+8,52*16)
		mesa.offset.y=-17
		w.mundo.add_child(mesa)
	w.clima_view.set_process(false)
	for chave in PONTOS:
		s.pos=F._centro(PONTOS[chave])
		s.facing="baixo"
		assert(s._pe_livre(s.pos),chave)
		await foto(chave,s.pos)
	w.queue_free()
	await process_frame
	print("COSTA60_OK")
	quit()
