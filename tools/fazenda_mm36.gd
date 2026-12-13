extends SceneTree
## A mesma simulação e a mesma câmera na base e na candidata. Fora do APK.
## A marcação de safras ocorre apenas no ensaio, sem criar ou editar save.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const D = preload("res://scripts/sim/defs.gd")
var pasta := OS.get_environment("QUINTAL_OUT")
var s := Farm.new()
var w := World.new()

func _init() -> void:
	call_deferred("rodar")

func plantar(x: int,y: int,largura: int,altura: int,cu: String,idade: int=-1) -> void:
	assert(s.planta_em_epoca(cu))
	for j in altura:
		for i in largura:
			var c:=Vector2i(x+i,y+j)
			assert(s.lay.terreno(c)=="f" and not s.soil.has(c))
			s.soil[c]={"lavrado":true,"molhado":(i+j)%4!=0,"cultura":cu,"idade":int(D.CROPS[cu].dias) if idade<0 else idade}

func cena(nome: String,dia: int) -> void:
	s.day=dia
	s.minute=675
	s.clima="sol"
	s.clima_forcado="sol"
	s.soil.clear()
	if nome=="outono":
		plantar(6,12,4,3,"abobora")
		plantar(11,12,2,3,"tomate")
		plantar(14,12,2,3,"batata_doce")
		plantar(6,16,3,2,"nabo",2)
		plantar(11,16,5,2,"mandioca")
	elif nome=="primavera":
		plantar(6,12,3,3,"milho")
		plantar(10,12,2,3,"mandioca")
		plantar(13,12,3,3,"batata_doce")
		plantar(6,16,3,2,"nabo")
		plantar(11,16,5,2,"nabo",2)
	w.atualizar(0.0)
	w.redesenhar()
	await process_frame
	await process_frame
	w.atualizar(0.2)
	w.camera.force_update_scroll()
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==Vector2i(1152,648))
		assert(im.save_png(pasta.path_join(nome+".png"))==OK)
	print("QUINTAL ",nome," plantas=",s.soil.size()," pos=",s.pos)

func rodar() -> void:
	root.content_scale_size=Vector2i(576,324)
	root.size=Vector2i(1152,648)
	s.pos=Farm._centro(Vector2i(10,15))
	s.facing="baixo"
	root.add_child(w)
	w.iniciar(s)
	w.foco_camera=Vector2(288,162)
	if not pasta.is_empty():
		assert(DirAccess.make_dir_recursive_absolute(pasta)==OK)
	await cena("inicio",1)
	await cena("primavera",11)
	await cena("outono",68)
	w.queue_free()
	await process_frame
	print("QUINTAL_MM36_OK")
	quit()
