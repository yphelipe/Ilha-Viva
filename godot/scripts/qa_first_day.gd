extends RefCounted
## PF-37: cena real, orçamento inicial e ações de campo, até a segunda manhã.
## O roteiro posiciona o herói entre tarefas e acelera apenas a espera da obra.
## Não concede moedas, estoque, animais, reformas ou idade de cultivo.
## --qa-no-images permite diagnóstico headless e nunca conta como captura visual.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const Capture=preload("res://scripts/field_capture.gd")
const WorldTests=preload("res://scripts/tests/world_tests.gd")
const WOOD_CELLS=[27,28,35,43,44,45]

static func _check(stats: Dictionary,ok: bool,label: String) -> bool:
	stats.checks+=1
	if not ok:
		stats.failures+=1
		push_error("PF37_FIRST_DAY_SCENE: "+label)
		print("PF37_FIRST_DAY_SCENE_FAIL ",JSON.stringify(stats))
	return ok

static func _label_for(world: Node2D,kind: String) -> String:
	for action in world.camps.actions_here():
		if str(action.kind)==kind:
			return str(action.label)
	return ""

static func _shot(world: Node2D,folder: String,name: String,stats: Dictionary) -> bool:
	world._update_hud()
	await world.get_tree().process_frame
	if not stats.rendered:
		return true
	var ok: bool=await Capture.save_view(world,folder+"/"+name+".png")
	if ok:
		stats.images+=1
	return _check(stats,ok,"captura "+name)

static func _plot(world: Node2D,cell: int) -> void:
	var pos: Array=world.data.garden[str(cell)]
	Capture._place(world,Vector2(pos[0],float(pos[1])+16.0))

## Select only an action that the running scene actually offers at this position.
static func _act(world: Node2D,kind: String,extra: Dictionary={}) -> bool:
	for action in world.camps.actions_here():
		var match_action: bool=str(action.kind)==kind
		for key in extra:
			match_action=match_action and action.get(key)==extra[key]
		if match_action:
			world.camps.perform(action)
			while not world.camps.pending.is_empty():
				await world.get_tree().process_frame
			world._step_residents(0.0)
			return true
	push_error("PF37_FIRST_DAY_SCENE: ação indisponível: "+kind+" "+JSON.stringify(extra))
	return false

static func run(world: Node2D,folder: String,take_images: bool=true) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var stats: Dictionary={"checks":0,"failures":0,"images":0,"rendered":take_images and not "--qa-no-images" in OS.get_cmdline_user_args(),"positions_scripted":true,"resources_granted":false}
	await world.get_tree().process_frame
	world._setup_residents()
	world._step_residents(0.0)
	Capture._pause(world,true)
	var c: Dictionary=world.sim.camp()
	var day0: int=world.sim.day()
	if not _check(stats,int(c.money)==500 and world.sim.owned_hens()==0 and c.structures.galinheiro.state=="ruina","campanha inicial sem vantagens concedidas"):
		return false
	if not await _shot(world,folder,"pf37_01_primeira_manha",stats):
		return false
	_plot(world,36)
	if not await _act(world,"plant",{"crop":"lettuce","index":36}):
		return false
	# The river bank is chosen from the physical polygon, rather than bypassing proximity.
	var bank: Vector2=Vector2.INF
	var distance: float=INF
	for poly in world.data.river_polys:
		for i in range(poly.size()):
			var a: Vector2=world._v(poly[i])
			var b: Vector2=world._v(poly[(i+1)%poly.size()])
			var p: Vector2=Geometry2D.get_closest_point_to_segment(Vector2(600,434),a,b)
			if p.distance_to(Vector2(600,434))<distance:
				distance=p.distance_to(Vector2(600,434))
				bank=p
	Capture._place(world,bank)
	if not await _act(world,"stream"):
		return false
	_plot(world,36)
	if not await _act(world,"water",{"index":36}):
		return false
	if not _check(stats,Campaign.qty(c,"muda_alface")==0.0 and is_equal_approx(float(world.sim.state.farm.garden.manualWaterL),40.0),"plantio e rega consumiram a bandeja e transferiram água real"):
		return false
	if not await _shot(world,folder,"pf37_02_plantio_rega",stats):
		return false
	for order in [["racao",10.0],["muda_alface",1.0]]:
		if not _check(stats,world.sim.buy(order[0],order[1]).ok,"compra com o orçamento inicial: "+str(order[0])):
			return false
	for attempt in range(12):
		if Campaign.qty(c,"madeira")>=6.0:
			break
		var chosen: int=-1
		var available: float=0.0
		for cell in WOOD_CELLS:
			var stock: float=float(world.sim.state.farm.world.cells[cell].soil.get("woodC",0.0))*100.0
			if stock>available:
				available=stock
				chosen=cell
		if not _check(stats,chosen>=0,"fonte de madeira disponível no terreno"):
			return false
		Capture._place(world,Vector2((chosen%8+0.5)*Fauna.CELL_W,(floori(float(chosen)/8.0)+0.5)*Fauna.CELL_H))
		if not await _act(world,"wood",{"index":chosen}):
			return false
	Capture._place(world,world.camps.door_mid+Vector2(0,18))
	if not await _act(world,"repair",{"id":"galinheiro"}):
		return false
	if not _check(stats,c.work!=null,"reforma iniciou com madeira coletada"):
		return false
	world.camps.process_work(float(c.work.remaining)/40.0+0.001)
	world._step_residents(0.0)
	if not _check(stats,c.work==null and c.structures.galinheiro.state=="reparado","obra concluiu pelo controlador real"):
		return false
	_plot(world,37)
	if not await _act(world,"plant",{"crop":"bean","index":37}):
		return false
	if not _check(stats,world.sim.buy("galinha",1.0).ok and int(c.fin.expenses)==82 and int(c.money)==463,"galinha comprada após reforma, 82 gastos e saldo 463"):
		return false
	Capture._place(world,world.camps.door_mid+Vector2(0,24))
	if not await _shot(world,folder,"pf37_03_reforma_pronta",stats):
		return false
	world.menu.toggle(true)
	world.menu._tab("shop")
	await world.get_tree().process_frame
	await world.get_tree().process_frame
	world.menu.scroll.scroll_vertical=int(world.menu.scroll.get_v_scroll_bar().max_value)
	if not _check(stats,not world.world_hud.visible and world.hero.frozen,"loja oculta controles do mundo e imobiliza o herói"):
		return false
	if not await _shot(world,folder,"pf37_04_pedidos_reais",stats):
		return false
	world.menu.toggle(false)
	while world.menu.visible:
		await world.get_tree().process_frame
	Capture._place(world,world.camps.bed_pos)
	if not await _act(world,"sleep"):
		return false
	world._step_residents(0.0)
	world._sync_fauna()
	Capture._pause(world,true)
	if not _check(stats,world.sim.day()==day0+1 and world.sim.owned_hens()==1 and c.delivered.size()==2,"uma noite entrega uma galinha e duas cargas"):
		return false
	if not _check(stats,int(world.sim.state.moradores.day)==world.sim.day() and not world.sim.state.moradores.has("moradores"),"moradores sincronizados na segunda manhã"):
		return false
	Capture._place(world,world.camps.delivery_pos+Vector2(0,24))
	if not await _act(world,"collect_delivered"):
		return false
	if not _check(stats,Campaign.qty(c,"racao")==10.0 and c.delivered.is_empty(),"retirada física recebeu as compras uma vez"):
		return false
	if not await _shot(world,folder,"pf37_05_primeira_entrega",stats):
		return false
	# Traverse the real doorway with the player's collision body before filling the trough.
	var inward: Vector2=(world.camps.coop_center-world.camps.door_mid).normalized()
	Capture._place(world,world.camps.door_mid-inward*16.0)
	await world.get_tree().physics_frame
	var labels_ok: bool=true
	stats.door_actions={}
	if not bool(c.doors.galinheiro):
		stats.door_actions.closed=_label_for(world,"door")
		labels_ok=_check(stats,stats.door_actions.closed=="Abrir porta","porta fechada oferece Abrir porta; atual: "+str(stats.door_actions.closed))
		if not _check(stats,world.hero.move_and_collide(inward*30.0,true)!=null,"porta fechada bloqueia a entrada física"):
			return false
		if not await _act(world,"door"):
			return false
		await world.get_tree().physics_frame
		await world.get_tree().process_frame
	stats.door_actions.open=_label_for(world,"door")
	labels_ok=_check(stats,stats.door_actions.open=="Fechar porta","porta aberta oferece Fechar porta; atual: "+str(stats.door_actions.open)) and labels_ok
	if not labels_ok:
		return false
	var collision=world.hero.move_and_collide(inward*30.0)
	world._update_room()
	stats.coop_entry={"door_mid":str(world.camps.door_mid),"canonical":world.interior.galinheiro.door,"end":str(world.hero.position),"room":world.active_room,"collision":str(collision.get_collider().get_path()) if collision!=null else ""}
	print("PF37_COOP_ENTRY ",JSON.stringify(stats.coop_entry))
	if not _check(stats,collision==null and world.active_room=="galinheiro","porta aberta permite a entrada física no galinheiro"):
		return false
	# PF38: the existing trough is outside; use the action at its real position.
	var inside_position: Vector2=world.hero.position
	Capture._place(world,preload("res://scripts/sim/poultry_care.gd").feeding_point(c)+Vector2(0,10))
	if not await _act(world,"trough"):
		return false
	if not _check(stats,Campaign.qty(c,"racao")==9.0 and is_equal_approx(float(c.trough.C)/Campaign.FEED_C_PER_KG,1.0),"manejo transfere um kg de ração comprada para o cocho"):
		return false
	Capture._place(world,inside_position)
	if not await _shot(world,folder,"pf37_06_manejo_cocho",stats):
		return false
	var path: String="user://pf37-scene-%d.save" % OS.get_process_id()
	var saved: Dictionary=world.sim.state.duplicate(true)
	if not _check(stats,Save.write(path,saved)=="","gravação real após manejo"):
		return false
	var loaded: Dictionary=Save.read(path)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	if not _check(stats,loaded.has("state") and WorldTests.deep_diff(saved,loaded.get("state",{}),"")=="","save preserva o estado após manejo"):
		return false
	world.sim.setup(loaded.state)
	world._rebuild_fauna()
	Capture._pause(world,true)
	world.camps.refresh()
	world._refresh_world_visuals(true)
	if not _check(stats,world.sim.validate()=="" and world.sim.owned_hens()==1 and Campaign.qty(world.sim.camp(),"racao")==9.0,"cena recarrega o estado válido com galinha e ração"):
		return false
	world.menu.toggle(true)
	world.menu._tab("inv")
	if not await _shot(world,folder,"pf37_07_save_recarregado",stats):
		return false
	stats.day=world.sim.day()
	stats.minute=world.sim.state.minute
	stats.money=world.sim.camp().money
	stats.hens=world.sim.owned_hens()
	stats.feed_inventory=Campaign.qty(world.sim.camp(),"racao")
	stats.feed_trough=float(world.sim.camp().trough.C)/Campaign.FEED_C_PER_KG
	stats.limit="Captura dirigida não valida trajeto espontâneo da galinha até o cocho nem Android físico."
	var report=FileAccess.open(folder+"/pf37_first_day_scene.json",FileAccess.WRITE)
	if report==null:
		return false
	report.store_string(JSON.stringify(stats,"\t")+"\n")
	report.close()
	print("PF37_FIRST_DAY_SCENE_OK ",JSON.stringify(stats))
	return true
