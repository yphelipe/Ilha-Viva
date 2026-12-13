extends SceneTree
## Executar contra e8ac077 e a integração, sem depender de APIs novas.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")

func _init():
	call_deferred("rodar")

func rodar():
	var pasta:=OS.get_environment("MARCO45")
	var s:=F.new()
	var w:=W.new()
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(Vector2i(37,51))
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	for cena in ["foz","chuva","pomar","cocho","servido","colhido"]:
		s.clima="chuva" if cena=="chuva" else "sol"
		if cena=="pomar":
			s.pos=F._centro(Vector2i(18,10))
			s.alimentadas=0
		if cena=="cocho":
			s.pos=F._centro(Vector2i(19,8))
			s.facing="cima"
			s.tool_idx=F.Defs.TOOLS.find("mao")
		if cena=="servido":
			assert(s.contexto().tipo=="alimentar" and s.usar().ok)
		if cena=="colhido":
			s.pos=F._centro(Vector2i(27,4))
			assert(s.contexto().tipo=="colher_fruta" and s.usar().ok)
			s.pos=F._centro(Vector2i(18,10))
			s.facing="baixo"
		w.foco_camera=Vector2(488,734) if cena in ["foz","chuva"] else Vector2(288,162)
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
	print("MARCO_MM45_OK")
	quit()
