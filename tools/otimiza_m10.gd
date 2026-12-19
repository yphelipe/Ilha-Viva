extends SceneTree
## Rodar em OpenGL. Compara o quintal anterior de 544 × 224 ao recorte
## por faixas, na mesma rodada de desenho e com a textura PixelLab do jogo.
const F = preload("res://scripts/sim/farm_sim.gd")
const W = preload("res://scripts/world/world_view.gd")
const Q = preload("res://scripts/world/quintal_mm36.gd")

func _init() -> void:
	call_deferred("rodar")

func prova(im: Image, mat: Material, recorte: bool, zoom: int) -> SubViewport:
	var tela := SubViewport.new()
	tela.world_2d = World2D.new()
	tela.size = im.get_size() * zoom
	tela.transparent_bg = true
	tela.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(tela)
	tela.canvas_transform = Transform2D(0.0, Vector2.ONE * zoom, 0.0, -Vector2(Q.ORIGEM * zoom))
	var terreno := Node2D.new()
	terreno.material = mat
	tela.add_child(terreno)
	var sp: Sprite2D
	if recorte:
		sp = Q.Piso.new(im)
	else:
		sp = Sprite2D.new()
		sp.centered = false
		sp.texture = ImageTexture.create_from_image(im)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.use_parent_material = true
	sp.position = Q.ORIGEM
	terreno.add_child(sp)
	return tela

func condicoes(w: W, s: F) -> void:
	w._atualiza_condicionais()
	for e in w._cond_nodes:
		assert(e[1].visible == s.lay.ativo(e[0]), "visibilidade de " + e[0])

func obras(w: W, s: F) -> void:
	condicoes(w, s)
	for lote in s.lay.lotes:
		s.obras.celeiro = {"estado":"andamento", "lote":lote, "pedido":1, "pronta":5}
		condicoes(w, s)
		s.obras.celeiro.estado = "pronta"
		condicoes(w, s)
		# Estado estável ao caminhar. Os outros gatilhos continuam ativos.
		s.entregas.ampliacao = 1
		condicoes(w, s)
		s.entregas.erase("ampliacao")
		condicoes(w, s)
		s.loc = "casa"
		w.mostrar_local(s.loc)
		s.loc = "fazenda"
		w.mostrar_local(s.loc)
		condicoes(w, s)
	s.obras.clear()
	condicoes(w, s)

func rodar() -> void:
	assert(DisplayServer.get_name() != "headless")
	var s := F.new()
	var w := W.new()
	root.add_child(w)
	w.iniciar(s)
	var quad := w.terreno.get_node("Quintal") as Q.Piso
	assert(quad != null and not quad.faixas.is_empty())
	var piso := quad.texture.get_image()
	var area := 0
	var total := piso.get_width() * piso.get_height()
	var controle := Image.create(piso.get_width(), piso.get_height(), false, piso.get_format())
	for r: Rect2 in quad.faixas:
		area += int(r.get_area())
		controle.blit_rect(piso, Rect2i(r), Vector2i(r.position))
	assert(area > 0 and area < total / 2)
	assert(controle.get_data() == piso.get_data())
	var mat: ShaderMaterial = w.terreno.material
	w.hide()
	var n := quad.faixas.size()
	var pares := 0
	for zoom in [1, 2]:
		var a := prova(piso, mat, false, zoom)
		var b := prova(piso, mat, true, zoom)
		for estacao in 4:
			mat.set_shader_parameter("estacao", estacao)
			await process_frame
			await RenderingServer.frame_post_draw
			var original := a.get_texture().get_image()
			var atual := b.get_texture().get_image()
			assert(original.get_used_rect().has_area())
			assert(original.get_data() == atual.get_data(), "Quintal diferente em %dx na estação %d" % [zoom, estacao])
			pares += 1
		a.queue_free()
		b.queue_free()
		await process_frame
	w.fade_s = 0.0
	obras(w, s)
	w.queue_free()
	await process_frame
	print("OTIMIZA_M10_OK comparacoes=", pares, " faixas=", n, " area=", area, " total=", total)
	quit()
