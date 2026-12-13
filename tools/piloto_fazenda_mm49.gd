extends "vistas_fazenda_mm49.gd"
## Uma peça externa sobre a vista indicada. A pasta de originais fica fora de res://.
func rodar():
	var arq:=OS.get_environment("PILOTO49")
	var parte:=OS.get_environment("AREA49")
	var alvo:=Vector2i(int(OS.get_environment("X49")),int(OS.get_environment("Y49")))
	var foco:Vector2={"terreiro":Vector2(304,162),"pomar":Vector2(432,162),"feira":Vector2(816,288)}[parte]
	var pe:Vector2i={"terreiro":Vector2i(19,10),"pomar":Vector2i(26,6),"feira":Vector2i(53,20)}[parte]
	var im:=Image.load_from_file(arq)
	assert(im!=null and not im.is_empty())
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(pe)
	s.facing="cima"
	s.ovos_prontos=2
	s.alimentadas=s.galinhas
	if arq.ends_with("bomba_gotejo_mm49.png"):
		s.prog.melhorias.irrigacao=1
		s.irrigacao.agua=2
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	w.atualizar(0.25)
	var sp:=Sprite2D.new()
	sp.texture=ImageTexture.create_from_image(im)
	sp.centered=false
	sp.position=Vector2(alvo)
	sp.offset=Vector2(-floori(im.get_width()*0.5),-im.get_height())
	# Uma peça presa a um imóvel herda o plano do pé, mesmo no telhado.
	var plano:=OS.get_environment("PLANO49")
	if plano.is_valid_int():
		sp.offset.y+=sp.position.y-int(plano)
		sp.position.y=int(plano)
	w.mundo.add_child(sp)
	var retirar:=OS.get_environment("RETIRAR49")
	if w.objetos_nodes.has(retirar):
		w.objetos_nodes[retirar].hide()
	await foto(arq.get_file().get_basename(),foco)
	print("PILOTO_MM49_OK ",arq.get_file()," ",im.get_size()," ",alvo)
	w.queue_free()
	await process_frame
	quit()
