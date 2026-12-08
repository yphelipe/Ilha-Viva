extends RefCounted
## Issue #4 (M18): mesmo local, mesma câmera, mesma hora/estação/estado, no ZOOM DE JOGO (nunca prancha ampliada). -- --campaign --cena --capture-dir=<dir>
## Pontos fixos da propriedade reformada; o estado das estruturas segue o argumento (--cena-reformada) para comparar abandonado x reformado sem mudar nada além da arte/composição.
const Capture=preload("res://scripts/field_capture.gd")
## [nome, posição do herói, deslocamento da câmera]: o deslocamento enquadra o prédio no centro sem mover o herói do chão livre
const PONTOS=[["a_propriedade_geral",Vector2(1010,392),Vector2(0,-60)],["b_casa_horta",Vector2(850,430),Vector2(0,-60)],["c_celeiro_galinheiro",Vector2(1230,350),Vector2(0,-45)],["d_deposito_leste",Vector2(1403,425),Vector2(0,-55)],["e_caminho_povoado",Vector2(930,470),Vector2(0,-20)]]
static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.hero.set_physics_process(false)
	if "--cena-reformada" in OS.get_cmdline_user_args():
		var c: Dictionary=world.camps.camp()
		c.structures.galinheiro.state="reparado"
		c.structures.deposito.state="reparado"
		c.structures.celeiro.state="reformado"
		c.structures.cerca_horta.state="reparada"
		world.camps.refresh()
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	print("M18_CENA zoom=",cam.zoom," viewport=",world.get_viewport().get_visible_rect().size)
	for pt in PONTOS:
		world.hero.velocity=Vector2.ZERO
		Capture._place(world,pt[1])
		cam.offset=pt[2]
		cam.force_update_scroll()
		cam.reset_smoothing()
		if world.has_method("_update_oclusao"):
			world._update_oclusao(1.0)
		for i in range(6):
			await world.get_tree().process_frame
		if not await Capture.save_view(world,"%s/%s.png" % [folder,pt[0]]):
			return false
	cam.offset=Vector2.ZERO
	world.hero.set_physics_process(true)
	return true
