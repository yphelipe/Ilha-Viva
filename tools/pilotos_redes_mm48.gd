extends SceneTree
## Comparação externa à exportação. Escala nativa de todos os sprites.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
const Art=preload("res://scripts/art.gd")
func _init():
	call_deferred("rodar")

func rodar():
	var s:=F.new()
	var w:=W.new()
	var pasta:=OS.get_environment("VISTA48")
	var entrada:=OS.get_environment("PILOTO48")
	var nome:=entrada.get_file().get_basename()
	var im:=Image.load_from_file(entrada)
	assert(not im.is_empty())
	root.content_scale_size=Vector2i(576,324)
	s.day=15
	s.minute=640
	s.clima="sol"
	s.pos=F._centro(Vector2i(88,63))
	if im.get_width()<48:
		s.pos=F._centro(Vector2i(90,63))
	s.facing="cima"
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	w.foco_camera=Vector2(88*16,990)
	w.atualizar(0.25)
	w.redesenhar()
	if w.objetos_nodes.has("casa_redes"):
		w.objetos_nodes.casa_redes.hide()
	var casa:=Sprite2D.new()
	casa.texture=Art.tex("sprites/casa_d")
	casa.z_index=1
	casa.centered=false
	casa.position=Vector2(75*16,63*16-casa.texture.get_height())
	w.mundo.add_child(casa)
	var visto:=Sprite2D.new()
	visto.texture=ImageTexture.create_from_image(im)
	visto.centered=false
	visto.position=Vector2(88*16-floori(im.get_width()*0.5),63*16-im.get_height())
	w.mundo.add_child(visto)
	for zoom in [1,2]:
		root.size=Vector2i(576,324)*zoom
		await process_frame
		w.atualizar(0.15)
		if w.objetos_nodes.has("casa_redes"):
			w.objetos_nodes.casa_redes.hide()
		w.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		var foto:=root.get_texture().get_image()
		assert(foto.get_size()==root.size)
		assert(foto.save_png(pasta.path_join("%s_%dx.png"%[nome,zoom]))==OK)
	w.queue_free()
	await process_frame
	print("PILOTO_MM48_OK ",nome)
	quit()
