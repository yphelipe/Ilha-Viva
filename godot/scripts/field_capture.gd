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
	for t in [["status","c05_menu_status"],["shop","c06_menu_loja"],["works","c07_menu_obras"],["village","c07c_menu_aldeia"],["inv","c07d_menu_inventario"],["map","c07e_menu_mapa"]]:
		_place(world,spawn)
		world.menu.toggle(true)
		world.menu._tab(t[0])
		await tree.process_frame
		if not await save_view(world,folder+"/"+t[1]+".png"):
			return false
		world.menu.toggle(false)
	# progression screen and an animated action (plant) with the active body
	_place(world,spawn)
	world.menu.toggle(true)
	world.menu._tab("diary")
	await tree.process_frame
	await tree.process_frame
	if not await save_view(world,folder+"/c07b_menu_diario.png"):
		return false
	world.menu.toggle(false)
	var plot_key=str(world.garden_cells()[0])
	var gp: Array=world.data.garden[plot_key]
	world.hero.position=Vector2(gp[0],gp[1]+6)
	world.hero.dir="down"
	world.camps.perform({"kind":"plant","crop":"lettuce","index":int(plot_key),"label":"Plantar alface"})
	for i in range(14):
		await tree.physics_frame
	var cam0: Camera2D=world.get_viewport().get_camera_2d()
	var zz: Vector2=cam0.zoom
	_place(world,world.hero.position+Vector2(0,-10))
	cam0.zoom=Vector2(3.4,3.4)
	cam0.force_update_scroll()
	cam0.reset_smoothing()
	if not await save_view(world,folder+"/c07c_acao_plantar.png"):
		return false
	cam0.zoom=zz
	for i in range(60):
		await tree.physics_frame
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
	world.menu.draft=Appearance.from_preset("M2")
	world.menu.toggle(true)
	world.menu._tab("look")
	await tree.process_frame
	await tree.process_frame
	if not await save_view(world,folder+"/c11_menu_aparencia.png"):
		return false
	# M18: editor de aparencia com cada corpo novo, de chapeu (prova de que preview, recolor e camada de chapeu funcionam nos 6 corpos)
	for pid in ["M1","M3","F1","F3"]:
		var dr: Dictionary=Appearance.from_preset(pid)
		dr["hat_id"]="palha"
		world.menu.draft=dr
		world.menu._tab("look")
		await tree.process_frame
		await tree.process_frame
		if not await save_view(world,folder+"/c11_menu_aparencia_%s.png" % pid):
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

## Static candidate bases (male/female, 4 directions) in the real scene, beside the old hero, animals and the house door.
## Run: godot --path godot -- --bases --capture-dir=<dir>. Stand-ins are static on purpose (animation only after approval).
static func _stand(world: Node2D,file: String,ax: float,ay: float,pos: Vector2) -> void:
	var sp=Sprite2D.new()
	sp.texture=load("res://data/"+file)
	sp.centered=false
	sp.offset=Vector2(-ax,-ay)
	sp.position=pos.round()
	var sh=Sprite2D.new()
	sh.texture=world.hero.shadow.texture
	sh.centered=true
	sh.scale=Vector2(0.9,0.7)
	sh.position=Vector2(0,0)
	sh.z_index=-1
	var holder=Node2D.new()
	holder.position=pos.round()
	sp.position=Vector2.ZERO
	holder.add_child(sh)
	holder.add_child(sp)
	world.actors.add_child(holder)

static func _stand_tex(world: Node2D,tex: Texture2D,ax: float,ay: float,pos: Vector2) -> void:
	var sp=Sprite2D.new()
	sp.texture=tex
	sp.centered=false
	sp.offset=Vector2(-ax,-ay)
	var sh=Sprite2D.new()
	sh.texture=world.hero.shadow.texture
	sh.centered=true
	sh.scale=Vector2(0.9,0.7)
	sh.z_index=-1
	var holder=Node2D.new()
	holder.position=pos.round()
	holder.add_child(sh)
	holder.add_child(sp)
	world.actors.add_child(holder)

static func run_bases(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var hb=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_bases.json"))
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	var dirs=["south","east","north","west"]
	# --- ponto 1: fila (herói antigo | masculina S/E/N/O | feminina S/E/N/O) e animais embaixo, no mesmo chão
	var base: Vector2=Vector2(680,462)
	world.hero.position=base
	var x: float=base.x+34.0
	for key in ["masc","fem"]:
		for i in range(4):
			var f: Dictionary=hb.bases[key].frames[dirs[i]]
			_stand(world,f.file,float(f.ax),float(f.ay),Vector2(x,base.y))
			x+=27.0
		x+=10.0
	var ax: float=base.x+8.0
	for kind in ["cow","fox","hen","rooster","rabbit","squirrel"]:
		for a in world.fauna:
			if is_instance_valid(a) and a.kind==kind:
				a.paused=true
				a.visible=true
				a.position=Vector2(ax,base.y+34.0)
				a.face="e"
				break
		ax+=(54.0 if kind=="cow" else 34.0)
	_place(world,Vector2(base.x+138,base.y+14))
	for i in range(6):
		await tree.process_frame
	if not await save_view(world,folder+"/bases_fila_jogo.png"):
		return false
	cam.zoom=Vector2(2.7,2.7)
	cam.force_update_scroll()
	cam.reset_smoothing()
	for i in range(6):
		await tree.process_frame
	if not await save_view(world,folder+"/bases_fila_zoom.png"):
		return false
	cam.zoom=z0
	for n in world.actors.get_children():
		if n is Node2D and n.get_child_count()==2 and n.get_child(0) is Sprite2D and n.get_child(1) is Sprite2D:
			n.queue_free()
	# --- ponto 2: as duas bases (frente) e o herói antigo ao lado da porta da casa (altura da porta ~41 px)
	var door: Vector2=Vector2(747,360)
	var fm: Dictionary=hb.bases.masc.frames.south
	var ff: Dictionary=hb.bases.fem.frames.south
	_stand(world,fm.file,float(fm.ax),float(fm.ay),door+Vector2(-30,16))
	_stand(world,ff.file,float(ff.ax),float(ff.ay),door+Vector2(30,16))
	world.hero.position=door+Vector2(0,20)
	_place(world,door+Vector2(0,-6))
	for i in range(6):
		await tree.process_frame
	if not await save_view(world,folder+"/bases_porta_jogo.png"):
		return false
	cam.zoom=Vector2(3.4,3.4)
	cam.force_update_scroll()
	cam.reset_smoothing()
	for i in range(6):
		await tree.process_frame
	if not await save_view(world,folder+"/bases_porta_zoom.png"):
		return false
	cam.zoom=z0
	# --- ponto 3: os seis presets (corpo-base por apresentação, recolorido por máscara de material), frente e perfil
	const Appearance=preload("res://scripts/sim/appearance.gd")
	for n in world.actors.get_children():
		if n is Node2D and n.get_child_count()==2 and n.get_child(0) is Sprite2D and n.get_child(1) is Sprite2D:
			n.queue_free()
	await tree.process_frame
	var pb: Vector2=Vector2(680,462)
	for a in world.fauna:
		if is_instance_valid(a):
			a.visible=false
	world.hero.position=pb+Vector2(-40,60)
	world.hero.visible=false
	var px: float=pb.x
	for row in range(2):
		px=pb.x
		for pid in Appearance.preset_ids():
			var prof: Dictionary=Appearance.from_preset(pid)
			var key: String="fem" if prof.presentation_id=="fem" else "masc"
			var bs: Dictionary=hb.bases[key]
			var d: String="south" if row==0 else "east"
			var f: Dictionary=bs.frames[d]
			var t=load("res://data/"+f.file)
			var m=load("res://data/"+bs.mascaras[d])
			var img: Image=Appearance.recolor_image(t.get_image(),m.get_image(),bs.materiais,Appearance.recolor_table(prof))
			_stand_tex(world,ImageTexture.create_from_image(img),float(f.ax),float(f.ay),Vector2(px,pb.y+row*34.0))
			px+=30.0
	_place(world,Vector2(pb.x+75,pb.y+4))
	cam.zoom=Vector2(3.0,3.0)
	cam.force_update_scroll()
	cam.reset_smoothing()
	for i in range(8):
		await tree.process_frame
	if not await save_view(world,folder+"/bases_presets_zoom.png"):
		return false
	cam.zoom=z0
	world.hero.visible=true
	return true

## The two animated protagonists in the real scene (profile -> body), game zoom and 3.4x. Run: -- --protagonistas --capture-dir=<dir>
static func run_protagonistas(world: Node2D,folder: String) -> bool:
	const Appearance=preload("res://scripts/sim/appearance.gd")
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	for combo in [["M2","fazendeiro"],["F2","fazendeiro"],["M2","trabalhador_rural"],["F2","rural_alternativo"],["M2","original"],["F2","original"],["M2","fazendeiro","cabelo_raspado"],["M2","trabalhador_rural","cabelo_degrade","nenhum","cabelo_4"],["M1","original","cabelo_degrade","feltro","cabelo_2"],["M3","fazendeiro","cabelo_degrade","palha","cabelo_5"]]:
		var prof: Dictionary=Appearance.from_preset(combo[0],combo[1])
		if combo.size()>2:
			prof.hair_id=combo[2]
		if combo.size()>3:
			prof.hat_id=combo[3]
		if combo.size()>4:
			prof.hair_palette_id=combo[4]
		world.sim.state.appearance=prof
		world.apply_appearance()
		for dname in ["down","right","up"]:
			world.hero.position=Vector2(748,392)
			world.hero.dir=dname
			world.hero.call("visual_step",0.0,false,0.2)
			_place(world,world.hero.position+Vector2(0,-4))
			cam.zoom=Vector2(3.4,3.4)
			cam.force_update_scroll()
			cam.reset_smoothing()
			for i in range(6):
				await tree.process_frame
			if not await save_view(world,folder+"/protagonista_%s_%s%s_%s.png" % [combo[0],combo[1],("_"+"_".join(combo.slice(2))) if combo.size()>2 else "",dname]):
				return false
	cam.zoom=z0
	world.sim.state.appearance=Appearance.from_preset("M2","fazendeiro")
	world.apply_appearance()
	return true

## Residents at their workplaces after a simulated morning, plus a contextual conversation. Run: -- --campaign --moradores --capture-dir=<dir>
static func run_moradores(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	var M=world.Moradores
	var st: Dictionary=M.ensure(world.sim.state)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(world.sim.state.farm.campaign)
	pst.stats.planted=1
	pst.stats.harvested=1
	pst.stats.nights=1
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	var w: Dictionary=world.resident_world()
	w.erase("player")
	for i in range(0,70):
		w.hour=fposmod(5.0+float(i)*5.0/60.0,24.0)
		M.step(world.sim.state,5.0,w)
	_set_time(world,10.5*60.0)
	for id in world.npcs:
		world.npcs[id].call("snap")
	world.hero.set_physics_process(false)
	for id in ["helena","tobias","clara"]:
		var r: Dictionary=st.res[id]
		world.hero.position=r.pos+Vector2(-34,22)
		world.hero.dir="right"
		world.hero.call("visual_step",0.0,false,0.2)
		_place(world,world.hero.position+Vector2(26,-14))
		cam.zoom=Vector2(3.0,3.0)
		cam.force_update_scroll()
		cam.reset_smoothing()
		for i in range(6):
			await tree.process_frame
		if not await save_view(world,folder+"/morador_%s_%s.png" % [id,str(r.act)]):
			return false
	# conversation with Helena (she saw the garden: the line must come from what she knows)
	st.res.helena.know["horta_plantada"]={"dia":1,"fonte":"obs"}
	world.hero.position=st.res.helena.pos+Vector2(-30,10)
	_place(world,world.hero.position+Vector2(20,-14))
	world.talk_to("helena")
	for i in range(8):
		await tree.process_frame
	if not await save_view(world,folder+"/conversa_helena.png"):
		return false
	world.cutscene.skip=true
	await world.cutscene.finished
	# decision inspector (F9)
	world.toggle_inspector()
	for i in range(4):
		await tree.process_frame
	if not await save_view(world,folder+"/inspetor_decisoes.png"):
		return false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true

## Title screen over the real valley (animated pan), then the settings panel. Run: -- --campaign --titulo --capture-dir=<dir>
static func run_titulo(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,7.0*60.0)
	if world.audio==null:
		world._setup_audio()
	world.title_pending=true
	world._open_title()
	await tree.create_timer(2.2).timeout
	if not await save_view(world,folder+"/titulo_1.png"):
		return false
	await tree.create_timer(6.0).timeout
	if not await save_view(world,folder+"/titulo_2_panoramica.png"):
		return false
	var ts: Node=world.title_node
	ts.panel_cfg.visible=true
	ts.box.visible=false
	await tree.create_timer(0.4).timeout
	if not await save_view(world,folder+"/titulo_3_configuracoes.png"):
		return false
	return true

## Tool clips (hoe, axe, sickle, watering can) for both bodies in the real scene with the personalised look (outfit, hat, hairstyle).
## Run: -- --ferramentas --capture-dir=<dir>. Frames 1,3,5,7,8 of each clip, east and south.
static func run_ferramentas(world: Node2D,folder: String) -> bool:
	const Appearance=preload("res://scripts/sim/appearance.gd")
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	world.hero.set_physics_process(false)
	for combo in [["M2","fazendeiro","cabelo_raspado","palha"],["F2","fazendeiro","cabelo_base","palha"],["M1","trabalhador_rural","cabelo_degrade","feltro"]]:
		var prof: Dictionary=Appearance.from_preset(combo[0],combo[1])
		prof.hair_id=combo[2]
		prof.hat_id=combo[3]
		world.sim.state.appearance=prof
		world.apply_appearance()
		for tool in ["enxada","machado","foice","regador","pescar","ordenhar","carregar","beber","comer"]:
			for dname in ["right","down","up"]:
				world.hero.position=Vector2(748,392)
				world.hero.dir=dname
				world.hero.call("visual_step",0.0,false,0.2)
				_place(world,world.hero.position+Vector2(0,-6))
				cam.zoom=Vector2(3.6,3.6)
				cam.force_update_scroll()
				cam.reset_smoothing()
				if not world.hero.call("play_action",tool,1.0):
					push_error("clipe ausente: "+tool)
					return false
				for idx in [1,3,5,7,8]:
					world.hero.action_t=(float(idx)+0.5)/9.0
					world.hero.call("_action_step",0.0)
					for i in range(2):
						await tree.process_frame
					if not await save_view(world,folder+"/%s_%s_%s_%s_f%d.png" % [combo[0],combo[2].replace("cabelo_",""),tool,dname,idx]):
						return false
				world.hero.acting=false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	world.sim.state.appearance=Appearance.from_preset("M2","fazendeiro")
	world.apply_appearance()
	return true

## Visual states of the buildings (abandoned -> reformed -> improved) in the real scene. Run: -- --campaign --estados --capture-dir=<dir>
static func run_estados(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	var c: Dictionary=world.camps.camp()
	var steps=[
		["1_abandonado",{"galinheiro":"ruina","deposito":"parcial","cerca_horta":"quebrada"}],
		["2_galinheiro_e_deposito_reformados",{"galinheiro":"reparado","deposito":"reparado","cerca_horta":"quebrada"}],
		["3_tudo_reformado_casa_melhorada",{"galinheiro":"reparado","deposito":"reparado","cerca_horta":"reparada"}]]
	for s in steps:
		for id in s[1]:
			c.structures[id].state=s[1][id]
		world.camps.refresh()
		for spot in [["galinheiro_deposito",Vector2(1315,365),2.3],["casa",Vector2(798,330),2.0],["horta",Vector2(900,470),1.6]]:
			world.hero.position=spot[1]+Vector2(0,52)
			world.hero.velocity=Vector2.ZERO
			_place(world,world.hero.position)
			cam.zoom=Vector2(spot[2],spot[2])
			cam.force_update_scroll()
			cam.reset_smoothing()
			for i in range(8):
				await tree.process_frame
			if not await save_view(world,folder+"/estado_%s_%s.png" % [s[0],spot[0]]):
				return false
	cam.zoom=z0
	return true

## Interior of the house on the real scale: door, table, bed, stove and an overview. Run: -- --interior --capture-dir=<dir>
static func run_interior(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,13.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	var lay: Dictionary=world.interior.casa
	var fl: Array=lay.floor
	var A=Vector2(fl[0][0],fl[0][1])
	var e1=(Vector2(fl[1][0],fl[1][1])-A)/4.6
	var e2=(Vector2(fl[3][0],fl[3][1])-A)/6.2
	var spots=[["porta_fora",2.5,-0.9,1.35],["porta_dentro",2.5,0.9,2.2],["mesa",1.2,3.1,2.2],["cama",1.3,4.5,2.2],["fogao",3.7,3.0,2.2],["visao_geral",2.3,3.1,1.6]]
	for sp in spots:
		world.hero.position=A+e1*float(sp[1])+e2*float(sp[2])
		world.hero.velocity=Vector2.ZERO
		_place(world,world.hero.position+Vector2(0,-6))
		cam.zoom=Vector2(sp[3],sp[3])
		cam.force_update_scroll()
		cam.reset_smoothing()
		for i in range(8):
			await tree.process_frame
		if not await save_view(world,folder+"/casa_%s.png" % sp[0]):
			return false
	# M11: barn, coop and shed interiors (centre of the floor, near and far)
	for rid in ["celeiro","galinheiro","deposito"]:
		if not world.interior.has(rid):
			continue
		var fl2: Array=world.interior[rid].floor
		var ctr: Vector2=(Vector2(fl2[0][0],fl2[0][1])+Vector2(fl2[1][0],fl2[1][1])+Vector2(fl2[2][0],fl2[2][1])+Vector2(fl2[3][0],fl2[3][1]))/4.0
		for zz in [1.8,3.0]:
			world.hero.position=ctr+Vector2(0,8)
			world.hero.velocity=Vector2.ZERO
			_place(world,world.hero.position)
			cam.zoom=Vector2(zz,zz)
			cam.force_update_scroll()
			cam.reset_smoothing()
			for i in range(8):
				await tree.process_frame
			if not await save_view(world,folder+"/%s_z%d.png" % [rid,int(zz*10)]):
				return false
	# M18 P0b: interiores do povoado com o morador na estação (10:00, em serviço): de fora, na porta, dentro e visão geral
	var Mor=preload("res://scripts/sim/moradores.gd")
	for rid in world.interior:
		var lay2: Dictionary=world.interior[rid]
		if not bool(lay2.get("povoado",false)):
			continue
		var resid: String=str(lay2.get("residente",""))
		if resid!="" and world.npcs.has(resid):
			var rr: Dictionary=Mor.ensure(world.sim.state).res[resid]
			rr.on_map=true
			rr.pos=Mor.node_pos(str(Mor.defs().moradores[resid].trabalho))
			rr.act="trabalhar"
			rr.path=[]
			var nn: Node2D=world.npcs[resid]
			nn.visual_pos=nn._alvo_visual(rr)
			nn.position=nn.visual_pos.round()
		var da: Vector2=Vector2(lay2.door.a[0],lay2.door.a[1])
		var db: Vector2=Vector2(lay2.door.b[0],lay2.door.b[1])
		var mid: Vector2=(da+db)*0.5
		var fl3: Array=lay2.floor
		var ctr3: Vector2=(Vector2(fl3[0][0],fl3[0][1])+Vector2(fl3[2][0],fl3[2][1]))*0.5
		var vspots=[["fora",mid+Vector2(0,34),1.5],["porta",mid+Vector2(0,-6),2.6],["dentro",mid+Vector2(0,-20),3.4],["visao",ctr3+Vector2(0,4),2.8]]
		for vs in vspots:
			world.hero.position=vs[1]
			world.hero.velocity=Vector2.ZERO
			_place(world,world.hero.position)
			cam.zoom=Vector2(vs[2],vs[2])
			cam.force_update_scroll()
			cam.reset_smoothing()
			for i in range(8):
				await tree.process_frame
			if not await save_view(world,folder+"/povoado_%s_%s.png" % [rid,vs[0]]):
				return false
	cam.zoom=z0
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


## M10 water for the hero: wading near the bank and swimming mid-channel (waterline clip + ripples, no new art).
## Run: -- --campaign --agua --capture-dir=<dir>
static func run_agua(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	var best_deep=world.deep_clear_point()
	var best_shallow=null
	var pts: PackedVector2Array=world.water_polys[0]
	for q in pts:
		for off in [Vector2(6,0),Vector2(-6,0),Vector2(0,6),Vector2(0,-6)]:
			var d: float=world.AguaHero.depth(q+off,world.water_polys)
			if best_shallow==null and d>0.15 and d<0.45 and absf(q.y-415.0)<60.0:
				best_shallow=q+off
	if best_deep==null or best_shallow==null:
		push_error("sem ponto fundo/raso no córrego")
		return false
	world.hero.set_physics_process(false)
	var spots=[["vau",best_shallow,"right"],["nado",best_deep,"right"],["nado_esq",best_deep,"left"]]
	for sp in spots:
		world.hero.position=sp[1]
		world.hero.dir=sp[2]
		for z in [1.35,3.0]:
			cam.zoom=Vector2(z,z)
			_place(world,world.hero.position)
			cam.force_update_scroll()
			cam.reset_smoothing()
			for i in range(8):
				world.hero.call("visual_step",0.0,false,0.1)
				await tree.process_frame
			if not await save_view(world,folder+"/agua_%s_z%d.png" % [sp[0],int(z*10)]):
				return false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true


## M12 living soil comparison at one fixed view: dry, humid, rainy (puddles), trampled and eroded-after-storm.
## Run: -- --campaign --solo --capture-dir=<dir>
static func run_solo(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	var farm: Dictionary=world.sim.state.farm
	var Solo=world.SoloVivo
	Solo.ensure(farm)
	world.hero.set_physics_process(false)
	world.hero.position=Vector2(760,430)
	var Land=load("res://scripts/sim/land.gd")
	var states=[["1_seco",44.0,0.0,0.0],["2_umido",85.0,0.0,0.0],["3_chuvoso",100.0,-1.0,0.0],["4_pisoteado_umido",96.0,-1.0,1.0]]
	for st in states:
		for c in farm.world.cells:
			c.soil.water=float(st[1])
			c.surface=0.0
		if float(st[2])<0.0:
			# real storm through the simulation's own soil step: puddles collect where water routes and infiltration is low
			for k in range(2):
				var nw=Land.world_advance(farm.world,{"rainMm":38.0,"tempC":14.0,"light":0.3,"month":4,"daylightHours":13.0},true)
				if not nw.is_empty():
					farm.world=nw
			Solo.after_step(farm)
		var wear: PackedByteArray=PackedByteArray()
		wear.resize(Solo.GW*Solo.GH)
		if float(st[3])>0.0:
			# a trampled lane between the gate, the beds and the well, plus a worn yard (what many trips and the herd leave behind)
			for i in range(Solo.GW*Solo.GH):
				var p: Vector2=Vector2((float(i%Solo.GW)+0.5)*Solo.PX,(float(i/Solo.GW)+0.5)*Solo.PX)
				var lane: float=absf((p.y-430.0)-0.15*(p.x-700.0))
				if lane<14.0 and p.x>560.0 and p.x<980.0:
					wear[i]=int(clampf(255.0-lane*10.0,0.0,255.0))
				if p.distance_to(Vector2(905,330))<70.0:
					wear[i]=maxi(wear[i],int(clampf(230.0-p.distance_to(Vector2(905,330))*1.5,0.0,255.0)))
		farm.solo.wear=wear
		world.solo_timer=0.0
		if world.solo_mat!=null:
			world.solo_mat.set_shader_parameter("rain_now",1.0 if float(st[2])<0.0 else 0.0)
		for zz in [1.35,2.4]:
			cam.zoom=Vector2(zz,zz)
			_place(world,world.hero.position)
			cam.force_update_scroll()
			cam.reset_smoothing()
			for i in range(10):
				await tree.process_frame
			if float(st[2])<0.0 and world.solo_mat!=null:
				world.solo_mat.set_shader_parameter("rain_now",1.0)
			if not await save_view(world,folder+"/solo_%s_z%d.png" % [st[0],int(zz*100)]):
				return false
	# M17: o mesmo clima molha o povoado (média regional da simulação): seco x tempestade, na porta do primeiro lote
	var ids: Array=world.village_doors.keys()
	ids.sort()
	if not ids.is_empty():
		var door: Vector2=world.village_doors[ids[0]]
		world.hero.position=door+Vector2(0,48)
		for st2 in [["1_seco",44.0,0.0],["2_tempestade",100.0,-1.0]]:
			for c in farm.world.cells:
				c.soil.water=float(st2[1])
				c.surface=0.0
			if float(st2[2])<0.0:
				for k in range(2):
					var nw2=Land.world_advance(farm.world,{"rainMm":38.0,"tempC":14.0,"light":0.3,"month":4,"daylightHours":13.0},true)
					if not nw2.is_empty():
						farm.world=nw2
				Solo.after_step(farm)
			world.solo_timer=0.0
			cam.zoom=Vector2(2.2,2.2)
			_place(world,world.hero.position)
			cam.force_update_scroll()
			cam.reset_smoothing()
			for i in range(10):
				await tree.process_frame
			if world.solo_reg_mat!=null:
				world.solo_reg_mat.set_shader_parameter("rain_now",1.0 if float(st2[2])<0.0 else 0.0)
			await tree.process_frame
			if not await save_view(world,folder+"/solo_povoado_%s.png" % st2[0]):
				return false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true


## M12 atmospheric layer showcase (forced ON for the shot; the real causes are covered by ambiente_tests): chimney smoke, butterflies near flowers, fireflies at the creek.
## Run: -- --campaign --ambiente --capture-dir=<dir>
static func run_ambiente(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	var amb=world.ambiente
	amb.set_process(false)
	world.hero.set_physics_process(false)
	# 1) smoke from the chimney at dusk
	_set_time(world,18.5*60.0)
	amb.smoke_on=true
	world.hero.position=Vector2(800,330)
	cam.zoom=Vector2(1.8,1.8)
	_place(world,Vector2(820,230))
	cam.force_update_scroll()
	cam.reset_smoothing()
	for i in range(260):
		amb.tick(0.04)
	amb.queue_redraw()
	await tree.process_frame
	if not await save_view(world,folder+"/ambiente_fumaca.png"):
		return false
	amb.smoke_on=false
	amb.puffs.clear()
	# 2) butterflies at flowers, mid-morning
	_set_time(world,10.5*60.0)
	var fl=null
	for it in world.decor.items:
		if it.kind=="flower" and it.node!=null and it.node.position.x>600 and it.node.position.x<900:
			fl=it.node.position
			break
	if fl!=null:
		world.hero.position=fl+Vector2(30,30)
		_place(world,fl)
		amb._fit(amb.bugs,6,false)
		for b in amb.bugs:
			b.a=world.hero.position+Vector2(-50.0+float(b.c)*35.0+float(amb.bugs.find(b))*9.0,-40.0+float(amb.bugs.find(b))*7.0)
			b.p=b.a
		cam.zoom=Vector2(2.6,2.6)
		cam.force_update_scroll()
		cam.reset_smoothing()
		for i in range(10):
			amb.queue_redraw()
			await tree.process_frame
		if not await save_view(world,folder+"/ambiente_borboletas.png"):
			return false
	amb.bugs.clear()
	# 3) fireflies at dusk near the creek
	_set_time(world,20.8*60.0)
	var q: Vector2=world.water_polys[0][int(world.water_polys[0].size()/3)]
	world.hero.position=q+Vector2(26,10)
	_place(world,q)
	amb._fit(amb.flies,10,true)
	for f in amb.flies:
		f.a=world.hero.position+Vector2(-70.0+float(amb.flies.find(f))*16.0,-50.0+float((amb.flies.find(f)*37)%80))
		f.p=f.a
	cam.zoom=Vector2(2.2,2.2)
	cam.force_update_scroll()
	cam.reset_smoothing()
	for i in range(10):
		amb.queue_redraw()
		await tree.process_frame
	if not await save_view(world,folder+"/ambiente_vagalumes.png"):
		return false
	amb.flies.clear()
	amb.set_process(true)
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true

## M14 four-season comparison: the SAME region (farm yard + creek) in each season, midday and dusk, plus a close shot.
## Run: -- --campaign --estacoes --capture-dir=<dir>
static func run_estacoes(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	world.hero.set_physics_process(false)
	var names=["primavera","verao","outono","inverno"]
	for target in [0,1,2,3]:
		var guard: int=0
		while int(world.sim.calendar().season)!=target and guard<60:
			_jump_days(world,10)
			guard+=1
		# stay in the middle of the season (flowers/leaves at their peak)
		_jump_days(world,20)
		_pause(world,true)
		world.hero.position=Vector2(760,430)
		for shot in [["meio_dia",11.0*60.0,1.1],["entardecer",18.2*60.0,1.1],["perto",11.0*60.0,2.4]]:
			_set_time(world,float(shot[1]))
			cam.zoom=Vector2(float(shot[2]),float(shot[2]))
			_place(world,world.hero.position)
			for i in range(10):
				await tree.process_frame
			if not await save_view(world,folder+"/%d_%s_%s.png" % [target,names[target],shot[0]]):
				return false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true

## M14 UI demo: HUD with the new touch controls (right- and left-handed, large buttons), inventory, valley map, shop, diary with open opportunities, village, settings.
## Run: -- --campaign --ui --capture-dir=<dir>
static func run_ui(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var Prefs=load("res://scripts/prefs.gd")
	var Op=load("res://scripts/sim/oportunidades.gd")
	var Cam=load("res://scripts/sim/campaign.gd")
	var c: Dictionary=world.sim.state.farm.campaign
	Cam._add_lot(c,"cenoura",8.0,0.4,0.04,"market")
	Cam._add_lot(c,"ovo",14.0,0.7,0.07,"market")
	c.counters.boughtC+=1.1
	c.counters.boughtN+=0.11
	Op.daily(world.sim.state,int(world.sim.state.farm.world.day))
	for shot in [["hud_destro",1.0,false],["hud_canhoto_grande",1.5,true]]:
		Prefs.set_pref("escala",float(shot[1]))
		Prefs.set_pref("canhoto",bool(shot[2]))
		world.touch.set("action_label","Colher")
		world.touch.queue_redraw()
		if not await save_view(world,folder+"/ui_%s.png" % shot[0]):
			return false
	Prefs.set_pref("escala",1.0)
	Prefs.set_pref("canhoto",false)
	for t in ["inv","map","shop","diary","village","status"]:
		world.menu.toggle(true)
		world.menu._tab(t)
		if not await save_view(world,folder+"/ui_aba_%s.png" % t):
			return false
		if t=="map":
			# M16: aba "Povoado" do mapa (região 2)
			for ch in world.menu.body.get_children():
				if ch.get_script()!=null and ch.has_method("_has_village") and ch._has_village():
					ch.region=1
					ch.queue_redraw()
			for i in range(3):
				await world.get_tree().process_frame
			if not await save_view(world,folder+"/ui_aba_mapa_povoado.png"):
				return false
	world.menu.toggle(false)
	return true

## M15 map icons: each real building rendered by the game itself (PixelLab art) is cropped from the viewport; tools/mapa_icones.py reduces it to the map miniature.
## Run: -- --campaign --mapicons --capture-dir=<dir>
static func run_mapicons(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	cam.zoom=Vector2(1.6,1.6)
	world.hero.set_physics_process(false)
	RenderingServer.set_default_clear_color(Color(1,0,1))
	world.ground.visible=false
	world.shade.visible=false
	for b in world.data.buildings:
		var minp: Vector2=Vector2(1e9,1e9)
		var maxp: Vector2=Vector2(-1e9,-1e9)
		for c in b.corners:
			minp=Vector2(minf(minp.x,float(c[0])),minf(minp.y,float(c[1])))
			maxp=Vector2(maxf(maxp.x,float(c[0])),maxf(maxp.y,float(c[1])))
		var ctr: Vector2=(minp+maxp)*0.5
		world.hero.position=ctr+Vector2(0,60)
		world._update_room()
		cam.force_update_scroll()
		cam.reset_smoothing()
		for i in range(8):
			await world.get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img: Image=world.get_viewport().get_texture().get_image()
		var xf: Transform2D=world.get_viewport().get_canvas_transform()
		var a: Vector2=xf*(minp+Vector2(-6,-78))
		var d: Vector2=xf*(maxp+Vector2(6,6))
		var r: Rect2i=Rect2i(Vector2i(int(maxf(a.x,0.0)),int(maxf(a.y,0.0))),Vector2i(int(d.x-a.x),int(d.y-a.y)))
		r=r.intersection(Rect2i(Vector2i.ZERO,img.get_size()))
		img.get_region(r).save_png(folder+"/%s.png" % str(b.id))
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true

## M15 river freezing demo through the REAL chain (climate -> water temperature -> ice by degree-days -> gas exchange): a forced cold spell (env temp offset), then thaw.
## Run: -- --campaign --gelo --capture-dir=<dir>
static func run_gelo(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	world.hero.set_physics_process(false)
	var Gelo=load("res://scripts/sim/gelo.gd")
	# vá para o inverno (estação 3) antes do frio forçado
	var guard: int=0
	while int(world.sim.calendar().season)!=3 and guard<60:
		_jump_days(world,10)
		guard+=1
	var log: Array=[]
	var plan=[["0_antes",0,0.0],["1_dia6",6,-16.0],["2_dia12",6,-16.0],["3_dia20",8,-16.0],["4_degelo_dia4",4,9.0],["5_degelo_dia10",6,9.0]]
	for st in plan:
		world.sim.state["env"]={"rain":1.0,"temp":float(st[2])}
		if int(st[1])>0:
			_jump_days(world,int(st[1]))
		_pause(world,true)
		_set_time(world,11.0*60.0)
		world.hero.position=Vector2(470,430)
		cam.zoom=Vector2(2.2,2.2)
		_place(world,world.hero.position)
		for i in range(12):
			await tree.process_frame
		var g: Dictionary=Gelo.ensure(world.sim.state)
		log.append({"etapa":st[0],"remanso_cm":snapped(float(g.reaches[0].cm),0.1),"remanso_cobertura":snapped(float(g.reaches[0].cover),0.01),"corredeira_cobertura":snapped(float(g.reaches[2].cover),0.01),
			"gas_remanso":snapped(float(Gelo.gas_mults(world.sim.state)[0]),0.01),"ar":snapped(float(world.sim.state.farm.world.last.climate.tempC),0.1)})
		if not await save_view(world,folder+"/gelo_%s.png" % st[0]):
			return false
	world.sim.state["env"]={"rain":1.0,"temp":0.0}
	FileAccess.open(folder+"/gelo_log.json",FileAccess.WRITE).store_string(JSON.stringify(log,"  "))
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true

## M15 planta geral e áreas: vista ampla da propriedade inteira (zoom que cobre o mapa) para auditar layout, circulação e distribuição.
## Run: -- --campaign --planta --capture-dir=<dir>
static func run_planta(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	_pause(world,true)
	_set_time(world,11.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	world.hero.set_physics_process(false)
	var vs: Vector2=world.get_viewport().get_visible_rect().size
	var zfit: float=minf(vs.x/1536.0,vs.y/784.0)
	var wsz: Vector2=Vector2(float(world.data.size[0]),float(world.data.size[1]))
	var zterr: float=minf(vs.x/wsz.x,vs.y/wsz.y)
	var spots: Dictionary={"territorio":Vector2(wsz.x*0.5,wsz.y*0.5),"geral":Vector2(768,392),"quintal":Vector2(870,420),"galinheiro_novo":Vector2(1170,350),"ponte":Vector2(524,388),"povoado":Vector2(2250,520),"povoado_centro":Vector2(2204,500),"horta":Vector2(955,560),
		"lagoa":Vector2(2560,620),"campos_vau":Vector2(640,960),"campos_sede":Vector2(900,1040),"pedregal":Vector2(260,1380),"mata_cabana":Vector2(2330,1000),"mirante":Vector2(2500,1220),"ribeirao":Vector2(1700,1085)}
	for shot in [["territorio",zterr],["geral",zfit],["quintal",zfit*2.0],["galinheiro_novo",zfit*2.0],["ponte",zfit*3.0],["povoado",zfit*1.2],["povoado_centro",zfit*2.4],["horta",zfit*2.0],["lagoa",zfit*2.2],["campos_vau",zfit*2.2],["campos_sede",zfit*2.2],["pedregal",zfit*2.2],["mata_cabana",zfit*2.2],["mirante",zfit*2.2],["ribeirao",zfit*2.2]]:
		cam.zoom=Vector2(float(shot[1]),float(shot[1]))
		world.hero.position=spots[shot[0]]
		cam.limit_left=-10000
		cam.limit_top=-10000
		cam.limit_right=10000
		cam.limit_bottom=10000
		_place(world,world.hero.position)
		for i in range(10):
			await world.get_tree().process_frame
		if not await save_view(world,folder+"/planta_%s.png" % shot[0]):
			return false
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true

## M15 fauna regional: visitantes com a arte PixelLab no pasto leste (andando, forrageando, descansando) para evidência visual de escala e animação.
## Run: -- --campaign --fauna --capture-dir=<dir>
static func run_fauna(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var tree=world.get_tree()
	_pause(world,true)
	_set_time(world,7.0*60.0)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	world.hero.set_physics_process(false)
	var Vis=load("res://scripts/visitante.gd")
	var species: Array=[]
	for sp in ["deer","raccoon","turkey","wood_duck","opossum","frog","turtle","hummingbird","trout"]:
		if Vis.has_art(sp):
			species.append(sp)
	var nodes: Array=[]
	var x0: float=1235.0
	for i in range(species.size()):
		var n=Vis.new()
		world.actors.add_child(n)
		var spot: Vector2=Vector2(x0+float(i)*36.0,288.0+float((i%2))*24.0)
		n.skittish=false
		if n.setup(world,species[i],spot-Vector2(70,0),spot,spot+Vector2(220,0),40.0,i):
			nodes.append(n)
	world.hero.position=Vector2(x0+float(species.size())*18.0,338.0)
	cam.zoom=Vector2(3.0,3.0)
	_place(world,world.hero.position)
	var shot: int=0
	for step in range(3):
		for i in range(90):
			await tree.process_frame
		if not await save_view(world,folder+"/fauna_%d.png" % step):
			return false
	for n in nodes:
		if is_instance_valid(n):
			n.queue_free()
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true
