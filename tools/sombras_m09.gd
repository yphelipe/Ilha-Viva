extends SceneTree
## Provar os dois modos com todos os pares de raios do cenário e do cultivo.
const Mundo := preload("res://scripts/world/world_view.gd")
func _init():
	call_deferred("provar")

func provar() -> void:
	var sombras := []
	var medidas := {}
	for d in Mundo.SOMBRAS.values():
		medidas[Vector3(d.rx,d.ry,d.a)] = true
	for raio in range(4,9):
		medidas[Vector3(raio,2.5,0.12 if raio < 6 else 0.19)] = true
	var fotos := []
	var chamadas := []
	RenderingServer.set_default_clear_color(Color(0.86,0.77,0.62))
	for i in medidas.size():
		var v:Vector3 = medidas.keys()[i]
		var sb := Mundo.Sombra.new(v.x,v.y,v.z)
		sb.position = Vector2(71+145*(i%4),8+14*(i/4))
		assert(root.get_visible_rect().encloses(Rect2(sb.position-Vector2(v.x,v.y), Vector2(v.x,v.y)*2)))
		root.add_child(sb)
		sombras.append(sb)
	for unida in [false,true]:
		for sb in sombras:
			sb.unida=unida
			sb.queue_redraw()
		for i in 5:
			await process_frame
			await RenderingServer.frame_post_draw
		fotos.append(root.get_texture().get_image())
		chamadas.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	assert(chamadas[1] < chamadas[0])
	var erro := 0.0
	for y in fotos[0].get_height():
		for x in fotos[0].get_width():
			var a:Color=fotos[0].get_pixel(x,y)
			var b:Color=fotos[1].get_pixel(x,y)
			erro=maxf(erro,maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b))))
	print("SOMBRAS_M09 formas=",medidas.size()," chamadas=",chamadas," erro=",erro*255)
	assert(erro*255<2.01)
	print("SOMBRAS_M09_OK")
	quit()
