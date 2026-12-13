extends SceneTree
## A câmera é idêntica na MM46 e na MM47. O personagem fica no último
## apoio comum às duas revisões. A rota real é registrada em rota_mm47.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
func _init():
	call_deferred("rodar")

func rodar():
	var pasta:=OS.get_environment("VISTA47")
	var s:=F.new()
	var w:=W.new()
	root.content_scale_size=Vector2i(576,324)
	s.day=15
	s.minute=710
	s.clima="sol"
	s.pos=F._centro(Vector2i(52,62))
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	w.foco_camera=Vector2(1040,990)
	for cena in ["baixa","alta","depois","noite"]:
		s.minute=710 if cena=="baixa" else (1290 if cena=="noite" else 720)
		if cena=="depois":
			s.prog.stats["mares_ciclos"]=1
		w.atualizar(0.25)
		w.redesenhar()
		for zoom in [1,2]:
			root.size=Vector2i(576,324)*zoom
			await process_frame
			w.atualizar(0.15)
			w.camera.force_update_scroll()
			await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			assert(im.get_size()==root.size)
			assert(im.save_png(pasta.path_join("%s_%dx.png"%[cena,zoom]))==OK)
	w.queue_free()
	await process_frame
	print("VISTAS_MM47_OK")
	quit()
