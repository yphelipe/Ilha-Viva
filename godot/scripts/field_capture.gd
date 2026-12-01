extends RefCounted
## Real viewport captures from the running native engine, not mockups.
static func save_view(world: Node2D,filename: String) -> bool:
	await world.get_tree().process_frame
	await world.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image=world.get_viewport().get_texture().get_image()
	if image==null or image.is_empty():
		return false
	return image.save_png(filename)==OK

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var player: Node2D=world.hero
	var original: Vector2=player.position
	for a in world.fauna:
		a.paused=true
	world.get_viewport().get_camera_2d().reset_smoothing()
	if not await save_view(world,folder+"/01_fazenda.png"):
		return false
	for b in world.data.buildings:
		var center=Vector2.ZERO
		for p in b.corners:
			center+=Vector2(p[0],p[1])
		player.position=center/b.corners.size()
		world._update_room()
		world.get_viewport().get_camera_2d().force_update_scroll()
		if not await save_view(world,folder+"/interior_"+b.id+".png"):
			return false
	for a in world.fauna:
		if a.kind=="fox":
			player.position=a.position+Vector2(45,30)
			world._update_room()
			world.get_viewport().get_camera_2d().force_update_scroll()
			for other in world.fauna:
				other.paused=false
			for i in range(3):
				await world.get_tree().create_timer(0.45).timeout
				if not await save_view(world,folder+"/raposa_%02d.png" % i):
					return false
			break
	player.position=original
	return true
