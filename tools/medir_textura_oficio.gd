extends SceneTree
## Compara no dispositivo de renderização sem reescalar.
func _initialize():
	call_deferred("rodar")

func rodar():
	var oficio=preload("padaria_exclusiva.gd").new()
	for nome in ["forno","vitrine","parede","ladrilho","broa","brasa","batente"]:
		var im:Image=oficio.carregar(nome)
		var tex:=ImageTexture.create_from_image(im)
		var n:=Sprite2D.new()
		n.texture=tex
		root.add_child(n)
		await RenderingServer.frame_post_draw
		assert(im.get_data()==tex.get_image().get_data())
		assert(n.scale==Vector2.ONE and n.get_rect().size==Vector2(im.get_size()))
		assert(root.canvas_item_default_texture_filter==Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
		print("RGBA_OK ",nome," ",im.get_size())
		n.queue_free()
	quit()
