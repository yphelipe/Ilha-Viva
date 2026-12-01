extends RefCounted
## Real viewport captures and scripted video from the running native engine.
## Not mockups: every image is the game scene rendered by Godot.
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Climate=preload("res://scripts/sim/climate.gd")

static func save_view(world: Node2D,filename: String) -> bool:
	await world.get_tree().process_frame
	await world.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image=world.get_viewport().get_texture().get_image()
	if image==null or image.is_empty():
		return false
	return image.save_png(filename)==OK

static func _place(world: Node2D,pos: Vector2) -> void:
	world.hero.position=pos
	world._update_room()
	world.get_viewport().get_camera_2d().force_update_scroll()
	world.get_viewport().get_camera_2d().reset_smoothing()

static func _set_time(world: Node2D,minute: float) -> void:
	world.sim.state.minute=minute
	world._update_light()
	world._update_hud()

## Jump the world forward with the off-screen (LOD) model, then rebuild nodes.
static func _jump_days(world: Node2D,days: int) -> void:
	world.sim.observed=false
	world.sim.advance(days*1440.0)
	world.sim.observed=true
	world._rebuild_fauna()
	world._refresh_world_visuals(true)

static func _pause(world: Node2D,paused: bool) -> void:
	for a in world.fauna:
		a.paused=paused

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var shots: Array=[]
	var spawn: Vector2=world.hero.position
	_pause(world,true)
	_set_time(world,8.0*60.0)
	_place(world,spawn)
	shots.append(["01_manha_primavera.png"])
	if not await save_view(world,folder+"/01_manha_primavera.png"):
		return false
	# Garden: plant the three beds, then let the soil model grow them.
	for cell in world.garden_cells():
		world.sim.act("plant",cell)
	_jump_days(world,24)
	_pause(world,true)
	_set_time(world,10.0*60.0)
	var g: Array=world.data.garden[str(world.garden_cells()[0])]
	_place(world,Vector2(g[0]+70,g[1]+20))
	world._update_hud()
	world.beds.queue_redraw()
	if not await save_view(world,folder+"/02_horta_24_dias.png"):
		return false
	_place(world,spawn)
	_set_time(world,19.0*60.0+10.0)
	if not await save_view(world,folder+"/03_entardecer.png"):
		return false
	_set_time(world,23.0*60.0)
	if not await save_view(world,folder+"/04_noite.png"):
		return false
	for b in world.data.buildings:
		var center=Vector2.ZERO
		for p in b.corners:
			center+=Vector2(p[0],p[1])
		_set_time(world,13.0*60.0)
		_place(world,center/b.corners.size())
		if not await save_view(world,folder+"/interior_"+b.id+".png"):
			return false
	# Fox hunting at night, real behaviour running.
	var fox=null
	for a in world.fauna:
		if a.kind=="fox":
			fox=a
	if fox!=null:
		var fe=world.fauna_individual(fox.eco_id)
		fe.away=false
		fox.visible=true
		var prey=null
		for a in world.fauna:
			if a.kind=="rabbit":
				prey=a
				break
		if prey!=null:
			fox.position=prey.position+Vector2(70,8)
		_set_time(world,21.5*60.0)
		_place(world,fox.position+Vector2(-30,30))
		_pause(world,false)
		for i in range(3):
			await world.get_tree().create_timer(0.45).timeout
			_place(world,fox.position+Vector2(-30,30))
			if not await save_view(world,folder+"/raposa_%02d.png" % i):
				return false
		_pause(world,true)
	# Seasons: summer, autumn and a snowy winter day from the same world.
	_jump_days(world,90)
	_pause(world,true)
	_set_time(world,12.0*60.0)
	_place(world,spawn+Vector2(-180,120))
	if not await save_view(world,folder+"/05_verao.png"):
		return false
	_jump_days(world,95)
	_pause(world,true)
	_set_time(world,15.0*60.0)
	_place(world,spawn+Vector2(-180,120))
	if not await save_view(world,folder+"/06_outono.png"):
		return false
	var d: int=world.sim.day()
	var target: int=d
	for k in range(1,200):
		var cl=Climate.weather(d+k,4801)
		if Climate.season_index(cl.month)==3 and cl.tempC<=0.0 and cl.rainMm>2.0:
			target=d+k
			break
	_jump_days(world,target-d)
	_pause(world,true)
	_set_time(world,11.0*60.0)
	_place(world,spawn+Vector2(-180,120))
	world.rain.emitting=true
	for i in range(40):
		await world.get_tree().process_frame
	if not await save_view(world,folder+"/07_inverno_neve.png"):
		return false
	world.hero.position=spawn
	return true

## ~24 s scripted demo for Movie Maker (--write-movie): walk, garden, dusk,
## night hunt. Input is injected through the real action map.
static func video(world: Node2D) -> void:
	var tree=world.get_tree()
	world.speed_index=0
	_set_time(world,7.0*60.0)
	for cell in world.garden_cells():
		world.sim.act("plant",cell)
	world.sim.observed=false
	world.sim.advance(14*1440.0)
	world.sim.observed=true
	world._rebuild_fauna()
	world._refresh_world_visuals(true)
	_set_time(world,7.5*60.0)
	_place(world,Vector2(760,420))
	# 1) Walk east along the road, then south into the fenced garden.
	Input.action_press("ui_right")
	for i in range(150):
		await tree.physics_frame
		world.sim.advance(1.0/30.0*20.0)
	Input.action_release("ui_right")
	Input.action_press("ui_down")
	for i in range(70):
		await tree.physics_frame
	Input.action_release("ui_down")
	for i in range(40):
		await tree.physics_frame
	world._on_action()
	for i in range(60):
		await tree.physics_frame
	# 2) Time-lapse to dusk and night around the farmyard.
	_place(world,Vector2(820,470))
	for i in range(180):
		await tree.physics_frame
		world.sim.advance(4.5)
	# 3) Night: fox enters and hunts rabbits with real behaviour.
	var fox=null
	var prey=null
	for a in world.fauna:
		if a.kind=="fox":
			fox=a
		elif a.kind=="rabbit" and prey==null:
			prey=a
	if fox!=null and prey!=null:
		var fe=world.fauna_individual(fox.eco_id)
		fe.away=false
		# Fasting days: reserve carbon leaves as respiration (ledger stays closed).
		world.sim.state.fauna.ledger.respiredC+=maxf(0.0,fe.reserve.C-0.05)
		fe.reserve.C=minf(fe.reserve.C,0.05)
		fox.visible=true
		fox.position=prey.position+Vector2(110,10)
		_set_time(world,21.0*60.0)
		for i in range(300):
			await tree.physics_frame
			world.sim.advance(1.0/30.0*2.0)
			_place(world,fox.position.lerp(prey.position if is_instance_valid(prey) else fox.position,0.5)+Vector2(0,20))
