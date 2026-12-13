extends SceneTree
## Avaliação externa, sem registrar imagens no catálogo exportado.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
var pasta:=OS.get_environment("MM43_OUT")
var s:=F.new()
var w:=W.new()
var etapa:="base"

func _init():
	call_deferred("rodar")

func foto(nome:String):
	for fator in [1,2]:
		root.size=Vector2i(576,324)*fator
		await process_frame
		w.atualizar(0.0)
		w.redesenhar()
		w.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==root.size)
		assert(im.save_png(pasta.path_join("%s_%s_%dx.png"%[etapa,nome,fator]))==OK)

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(Vector2i(18,10))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	root.add_child(w)
	w.iniciar(s)
	w.foco_camera=Vector2(288,162)
	for i in 35:
		s.tick_mundo(0.05)
	w.atualizar(0.25)
	await foto("patio")
	print("MM43_VISTA_OK")
	quit()
