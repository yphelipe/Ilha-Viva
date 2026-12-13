extends SceneTree
## Mesmo dia e foco para a foto antiga, a nova e os pilotos externos.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
var pasta:=OS.get_environment("VISTA49")
var s:=F.new()
var w:=W.new()

func _init():
	call_deferred("rodar")

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(Vector2i(19,10))
	s.facing="cima"
	s.ovos_prontos=2
	s.alimentadas=s.galinhas
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	await foto("terreiro",Vector2(19*16,162))
	s.entregas.ampliacao=1
	await foto("obra",Vector2(19*16,162))
	s.entregas.erase("ampliacao")
	s.vagas_galinheiro=6
	await foto("ampliado",Vector2(19*16,162))
	s.entregas.ampliacao=1
	await foto("obra_abrigo",Vector2(19*16,162))
	s.entregas.erase("ampliacao")
	s.vagas_galinheiro=8
	s.alimentadas=1
	await foto("abrigo",Vector2(19*16,162))
	s.pos=F._centro(Vector2i(26,6))
	await foto("pomar",Vector2(27*16,162))
	s.pos=F._centro(Vector2i(53,20))
	await foto("feira",Vector2(51*16,18*16))
	w.queue_free()
	await process_frame
	print("VISTAS_FAZENDA_MM49_OK")
	quit()

func foto(nome:String, foco:Vector2):
	w.foco_camera=foco
	w.atualizar(0.25)
	w.redesenhar()
	for escala in [1,2]:
		root.size=Vector2i(576,324)*escala
		await process_frame
		w.atualizar(0.2)
		w.camera.force_update_scroll()
		w.clima_view._process(0)
		await process_frame
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==root.size)
		assert(im.save_png(pasta.path_join("%s_%dx.png"%[nome,escala]))==OK)
	print("VISTA ",nome)
