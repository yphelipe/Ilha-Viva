extends SceneTree
## Inspeção dos quadros reais no mesmo pivô usado pelo WorldView.
const W = preload("res://scripts/world/world_view.gd")
const A = W.Animacoes

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	root.content_scale_size = Vector2i(580,528)
	root.size = root.content_scale_size*2
	for lado in ["dir","baixo","cima","esq"]:
		var pagina := Node2D.new()
		root.add_child(pagina)
		var y := 0
		for rig in ["fazendeira_b","fazendeiro_b"]:
			for nome in W.CONTATO:
				var x := 0
				for i in A.quadros(rig,nome,lado).size():
					var tx := A.por_indice(rig,nome,lado,i)
					var sp := Sprite2D.new()
					sp.centered = false
					sp.texture = tx
					sp.offset = W.Apoio.deslocamento_acao(tx,rig,lado)
					sp.position = Vector2(78+x*59,37+y*44)
					if W.CONTATO[nome] == i:
						var marca := ColorRect.new()
						marca.position = sp.position - Vector2(29,36)
						marca.size = Vector2(58,43)
						marca.color = Color(0.18,0.38,0.31)
						pagina.add_child(marca)
					pagina.add_child(sp)
					x += 1
				var l := Label.new()
				l.add_theme_font_size_override("font_size",9)
				l.text = nome
				l.position = Vector2(4,y*44+12)
				pagina.add_child(l)
				y += 1
		await process_frame
		await RenderingServer.frame_post_draw
		var path: String = OS.get_environment("MM29_OUT")+"/contato_"+lado+".png"
		if root.get_texture().get_image().save_png(path) != OK:
			quit(1)
			return
		pagina.queue_free()
		await process_frame
	quit()
