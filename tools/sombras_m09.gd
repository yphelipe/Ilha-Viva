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
	# Encaixar os diâmetros reais em linhas sem interseção. A grade fixa
	# de quatro colunas cortava a última fileira ao acrescentar a Serra.
	var canto := Vector2(2,2)
	var altura := 0.0
	for v:Vector3 in medidas:
		var raio := Vector2(ceilf(v.x),ceilf(v.y))
		if canto.x + 2 * raio.x > root.get_visible_rect().end.x:
			canto = Vector2(2,canto.y + altura + 2)
			altura = 0.0
		var sb := Mundo.Sombra.new(v.x,v.y,v.z)
		sb.position = canto + raio
		canto.x += 2 * raio.x + 2
		altura = maxf(altura, 2 * raio.y)
		assert(root.get_visible_rect().encloses(Rect2(sb.position-Vector2(v.x,v.y), Vector2(v.x,v.y)*2)))
		root.add_child(sb)
		sombras.append(sb)
	assert(sombras.size()==medidas.size())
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
