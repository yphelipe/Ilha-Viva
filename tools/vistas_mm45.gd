extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
var pasta:=OS.get_environment("VISTA45")
var s:=F.new()
var w:=W.new()

func _init():
	call_deferred("rodar")

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=11
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(Vector2i(8,9))
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	await foto("entrada",Vector2(288,162))
	for x in range(6,16):
		for y in [12,14]:
			s.soil[Vector2i(x,y)]={"lavrado":true,"molhado":x>=11,"cultura":"nabo" if y==14 else "","idade":(1 if x<11 else 4) if y==14 else 0}
	s.pos=F._centro(Vector2i(9,16))
	s.facing="cima"
	await foto("horta",Vector2(288,200))
	s.pos=F._centro(Vector2i(26,15))
	s.facing="dir"
	s.tool_idx=1
	s.water=1
	for caso in ["lagoa","chuva","noite","gelo"]:
		s.day=91 if caso=="gelo" else 68
		s.minute=1260 if caso=="noite" else 675
		s.clima={"chuva":"chuva","gelo":"neve"}.get(caso,"sol")
		assert(s.alvo()==Vector2i(27,15))
		assert(s.contexto().tipo==("gelo" if caso=="gelo" else "encher"))
		await foto(caso,Vector2(392,202))
	s.minute=1260
	s.day=68
	s.clima="sol"
	s.facing="esq"
	s.pos=F._centro(Vector2i(20,10))
	await foto("volta",Vector2(288,162))
	w.queue_free()
	await process_frame
	print("VISTAS_MM45_OK")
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
