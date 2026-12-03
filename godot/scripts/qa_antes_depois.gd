extends RefCounted
## M18: mesmos pontos, mesma câmera e mesma condição para comparar antes/depois da oclusão. -- --campaign --antesdepois --capture-dir=<dir>
const Capture=preload("res://scripts/field_capture.gd")
const PONTOS=[["casa_lateral_esq",Vector2(703,352)],["casa_lateral_dir",Vector2(905,320)],["celeiro_frente_dir",Vector2(1120,350)],["deposito_quintal_leste",Vector2(1372,422)],["galinheiro_lateral",Vector2(1190,310)]]
static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.hero.set_physics_process(false)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	cam.zoom=Vector2(3.0,3.0)
	for pt in PONTOS:
		Capture._place(world,pt[1])
		if world.has_method("_update_oclusao"):
			world._update_oclusao(1.0)
			world._update_oclusao(1.0)
		for i in range(4):
			await world.get_tree().process_frame
		if not await Capture.save_view(world,"%s/%s.png" % [folder,pt[0]]):
			return false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true
