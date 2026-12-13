extends SceneTree
## Estados controlados, fora do APK. Percurso completo em rota_mm48.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
func _init():
	call_deferred("rodar")

func rodar():
	var pasta:=OS.get_environment("VISTA48")
	var s:=F.new()
	var w:=W.new()
	root.content_scale_size=Vector2i(576,324)
	s.day=15
	s.minute=710
	s.clima="sol"
	s.pos=F._centro(Vector2i(88,63))
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	w.foco_camera=Vector2(88*16,990)
	var cenas:=["terreno","obra","aberta","secando","pronta","ampliada","atras"]
	for cena in cenas:
		s.minute=1290 if cena=="ampliada" else 640
		s.clima="chuva" if cena=="secando" else "sol"
		s.pos=F._centro(Vector2i(88,59) if cena=="atras" else Vector2i(88,63))
		s.facing="cima"
		var st:Dictionary=s.prog.stats
		if cena!="terreno":
			st.redes_obra=15 if cena=="obra" else 12
		if cena in ["ampliada","atras"]:
			st.redes_melhoria=14
			st.redes_sobras=1
		if cena in ["secando","pronta"]:
			st.redes_inicio=15 if cena=="secando" else 14
			st.redes_peixe=1
		else:
			st.erase("redes_inicio")
			st.erase("redes_peixe")
		w.atualizar(0.25)
		w.redesenhar()
		var b:Node2D=w.objetos_nodes.casa_redes
		assert(b.visible and b.position==Vector2(1408,1008))
		assert((b.modulate.a<0.5)==(cena=="atras"))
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
	print("VISTAS_REDES_MM48_OK")
	quit()
