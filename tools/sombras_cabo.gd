extends SceneTree
## Parear sem água animada, personagens ou luz variável.
const W=preload("res://scripts/world/world_view.gd")

func _init():
	call_deferred("rodar")

func rodar():
	root.size=Vector2i(576,270)
	RenderingServer.set_default_clear_color(Color(0.86,0.77,0.62))
	var sombras:=[]
	var i:=0
	for tipo in ["hibisco","duna","salina","pandano","frangipani","pervinca","flamboyant","acacia","ravenala","samambaia"]:
		var d:Dictionary=W.SOMBRAS[tipo]
		var sb=W.Sombra.new(d.rx,d.ry,d.a)
		sb.position=Vector2(50+i*48,100)
		root.add_child(sb)
		sombras.append(sb)
		i+=1
	var fotos:=[]
	var chamadas:=[]
	for unir in [false,true]:
		for sb in sombras:
			sb.unida=unir
			sb.queue_redraw()
		for quadro in 6:
			await process_frame
			await RenderingServer.frame_post_draw
		fotos.append(root.get_texture().get_image())
		chamadas.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var erro:=0.0
	for y in range(88,112):
		for x in 576:
			var a:Color=fotos[0].get_pixel(x,y)
			var b:Color=fotos[1].get_pixel(x,y)
			erro=maxf(erro,maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b))))
	print("SOMBRAS ",chamadas," erro=",erro*255)
	assert(erro*255<2.01 and chamadas[1]<chamadas[0])
	print("SOMBRAS_CABO_OK")
	quit()
