extends "vistas_fazenda_mm49.gd"
## Ensaios de escala na cena real, mantendo arquivos de produção intactos.
func rodar():
	root.content_scale_size=Vector2i(576,270)
	s.minute=700
	s.pos=F._centro(Vector2i(101,42))
	s.facing="cima"
	root.add_child(w)
	w.iniciar(s)
	var base:Sprite2D=w.objetos_nodes.tinturaria.get_child(-1)
	var arquivo:=OS.get_environment("FACHADA")
	if arquivo!="":
		var im:=Image.load_from_file(arquivo)
		assert(im!=null)
		for node in base.get_children(): node.hide()
		base.texture=ImageTexture.create_from_image(im)
		base.position=Vector2(99*16+int((128-im.get_width())*0.5),-im.get_height())
	var artista:=OS.get_environment("KANTO")
	if artista!="":
		var k:=Sprite2D.new()
		k.texture=ImageTexture.create_from_image(Image.load_from_file(artista))
		k.position=s.pos+Vector2(36,-15)
		w.mundo.add_child(k)
	var giros:=OS.get_environment("GIROS")
	if giros!="":
		for i in 8:
			var dir:String=["south","south-east","east","north-east","north","north-west","west","south-west"][i]
			var im:=Image.load_from_file(giros.path_join("Idle_rotations_"+dir+".png"))
			var corpo:=Sprite2D.new()
			corpo.texture=ImageTexture.create_from_image(im)
			corpo.position=s.pos+Vector2((i-4)*21+10,35)
			w.mundo.add_child(corpo)
	w.foco_camera=s.pos-Vector2(0,30)
	w.redesenhar()
	for escala in [1,2]:
		root.size=root.content_scale_size*escala
		await process_frame
		w.atualizar(0.2)
		w.camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(pasta.path_join("piloto_%dx.png"%escala))==OK)
	w.queue_free()
	await process_frame
	quit()
