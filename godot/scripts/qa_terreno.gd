extends RefCounted
## M18: capturas de terreno com a mesma câmera (zoom 3, 11h) em pontos fixos: ponte/riacho, emendas entre regiões e solos. -- --campaign --terreno --capture-dir=<dir>
const Capture=preload("res://scripts/field_capture.gd")
static func pontos(world: Node2D) -> Array:
	var sz: Vector2=Vector2(float(world.data.size[0]),float(world.data.size[1]))
	var w1: float=sz.x*0.5
	var h1: float=sz.y*0.5
	return [["ponte",Vector2(540,360)],["riacho_norte",Vector2(520,270)],["emenda_x_alto",Vector2(w1,320)],["emenda_x_meio",Vector2(w1,h1-40.0)],["emenda_y_oeste",Vector2(700,h1)],["emenda_y_leste",Vector2(w1+260.0,h1)],["emenda_cruz",Vector2(w1,h1)]]
static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.hero.set_physics_process(false)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	cam.zoom=Vector2(3.0,3.0)
	for pt in pontos(world):
		Capture._place(world,pt[1])
		for i in range(5):
			await world.get_tree().process_frame
		if not await Capture.save_view(world,"%s/%s.png" % [folder,pt[0]]):
			return false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true
