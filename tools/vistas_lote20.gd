extends SceneTree
## Lote 20 (15/12/2026): mesmos focos, mesmo zoom e protagonista no quadro; roda no estado antigo (worktree de HEAD) e no novo.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
var pasta:=OS.get_environment("VISTA20")
var s:=F.new()
var w:=W.new()

func _init():
	call_deferred("rodar")

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.facing="baixo"
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	# (nome, celula do protagonista, foco em px)
	var vistas:=[
		["praca_mercearia",Vector2i(47,20),Vector2(47*16,17*16)],
		["casa_teo",Vector2i(60,14),Vector2(60*16,11*16)],
		["oficina",Vector2i(66,21),Vector2(66*16,18*16)],
		["poco_banco",Vector2i(58,21),Vector2(57*16,19*16)],
		["pinheiros",Vector2i(5,3),Vector2(5*16,3*16)],
		["composteira",Vector2i(16,9),Vector2(15*16,8*16)],
	]
	for v in vistas:
		s.pos=F._centro(v[1])
		await foto(v[0],v[2])
	w.queue_free()
	await process_frame
	print("VISTAS_LOTE20_OK")
	quit()

func foto(nome:String, foco:Vector2):
	w.foco_camera=foco
	w.atualizar(0.25)
	w.redesenhar()
	root.size=Vector2i(576,324)*2
	await process_frame
	w.atualizar(0.2)
	w.camera.force_update_scroll()
	w.clima_view._process(0)
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.save_png(pasta.path_join("%s.png"%nome))==OK)
	print("VISTA ",nome)
