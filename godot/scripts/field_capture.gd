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

## Campaign captures: the real flow (wood, timed repair, delivery, hen in the coop, garden) photographed step by step.
## Run: godot --path godot -- --campaign --capture-dir=<dir>
static func run_campaign(world: Node2D,folder: String) -> bool:
	const Campaign=preload("res://scripts/sim/campaign.gd")
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	var c: Dictionary=world.camps.camp()
	_pause(world,true)
	_set_time(world,9.0*60.0)
	var spawn: Vector2=world.hero.position
	_place(world,spawn)
	if not await save_view(world,folder+"/c01_propriedade_abandonada.png"):
		return false
	_place(world,Vector2(915,500))
	if not await save_view(world,folder+"/c02_cerca_quebrada_horta.png"):
		return false
	_place(world,world.camps.coop_center+Vector2(0,36))
	if not await save_view(world,folder+"/c03_galinheiro_em_ruina.png"):
		return false
	var dep=world.camps._struct_pos("deposito")
	_place(world,dep+Vector2(0,40))
	if not await save_view(world,folder+"/c04_deposito_parcial.png"):
		return false
	for t in [["status","c05_menu_status"],["shop","c06_menu_loja"],["works","c07_menu_obras"]]:
		_place(world,spawn)
		world.menu.toggle(true)
		world.menu._tab(t[0])
		await tree.process_frame
		if not await save_view(world,folder+"/"+t[1]+".png"):
			return false
		world.menu.toggle(false)
	# real flow: gather wood, repair the coop through the timed work mode
	var guard=0
	while Campaign.qty(c,"madeira")<6.0 and guard<60:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(world.sim.state.farm.world.cells.size()):
			var v=world.sim.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not world.sim.collect_wood(best).ok:
			break
	_place(world,world.camps.coop_center+Vector2(0,40))
	for a in world.camps.actions_here():
		if a.kind=="repair" and a.id=="galinheiro":
			world.camps.perform(a)
	var frames=0
	while c.work!=null and frames<900:
		frames+=1
		world.camps.process_work(1.0/30.0)
		await tree.physics_frame
	if not await save_view(world,folder+"/c08_galinheiro_reformado.png"):
		return false
	c.money=500
	world.sim.buy("galinha",1.0,"cap-h")
	world.sim.observed=true
	world.sim.advance(2.0*1440.0)
	world._sync_fauna()
	_pause(world,true)
	var cx: Vector2=world.camps.coop_center
	_set_time(world,13.0*60.0)
	_place(world,cx)
	if not await save_view(world,folder+"/c09_interior_galinheiro_com_galinha.png"):
		return false
	var bed: Vector2=world.camps.bed_pos
	if bed!=Vector2.INF:
		_place(world,bed+Vector2(-24,16))
		if not await save_view(world,folder+"/c10_interior_casa_cama.png"):
			return false
	# appearance editor + the six presets on the real hero (zoomed)
	const Appearance=preload("res://scripts/sim/appearance.gd")
	_place(world,spawn)
	world.menu.draft=Appearance.from_preset("M3")
	world.menu.toggle(true)
	world.menu._tab("look")
	await tree.process_frame
	await tree.process_frame
	if not await save_view(world,folder+"/c11_menu_aparencia.png"):
		return false
	world.menu.draft={}
	world.menu.toggle(false)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	for pid in Appearance.preset_ids():
		world.sim.state.appearance=Appearance.from_preset(pid)
		world.apply_appearance()
		_place(world,spawn)
		cam.zoom=Vector2(4.0,4.0)
		cam.force_update_scroll()
		cam.reset_smoothing()
		for i in range(4):
			await tree.process_frame
		if not await save_view(world,folder+"/preset_%s.png" % pid):
			return false
	cam.zoom=z0
	world.sim.state.appearance=Appearance.from_preset("M2")
	world.apply_appearance()
	world.hero.position=spawn
	return true

## Scale comparison in the real scene: hero + animals in one row at the same point, candidates vs old art
## (toggle_art), at game zoom and at 3x. Run: godot --path godot -- --escala --capture-dir=<dir>
static func run_escala(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var base: Vector2=Vector2(790,440)
	var order: Array=["cow","fox","hen","rooster","rabbit","squirrel"]
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	for pass_i in range(2):
		var tag: String="pixellab" if pass_i==0 else "antiga"
		world.hero.position=base
		var x: float=base.x+26.0
		for kind in order:
			for a in world.fauna:
				if is_instance_valid(a) and a.kind==kind:
					a.paused=true
					a.visible=true
					a.position=Vector2(x,base.y+2.0)
					a.face="e"
					break
			x+=34.0 if kind=="cow" else 24.0
		_place(world,base+Vector2(70,-6))
		for i in range(6):
			await tree.process_frame
		if not await save_view(world,folder+"/esc_%s_jogo.png" % tag):
			return false
		var z0: Vector2=cam.zoom
		cam.zoom=Vector2(3.4,3.4)
		cam.force_update_scroll()
		cam.reset_smoothing()
		for i in range(6):
			await tree.process_frame
		if not await save_view(world,folder+"/esc_%s_zoom.png" % tag):
			return false
		cam.zoom=z0
		if pass_i==0:
			world.toggle_art()
			_pause(world,true)
	world.toggle_art()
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
	# 1) Walk east along the road, through the garden gate, to the first bed.
	for step in [["ui_right",108],["ui_down",96],["ui_left",24]]:
		Input.action_press(step[0])
		for i in range(step[1]):
			await tree.physics_frame
			world.sim.advance(1.0/30.0*20.0)
		Input.action_release(step[0])
	for i in range(20):
		await tree.physics_frame
	world._on_action()
	for i in range(70):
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
		for i in range(450):
			await tree.physics_frame
			world.sim.advance(1.0/30.0*2.0)
			_place(world,fox.position+Vector2(0,70))
