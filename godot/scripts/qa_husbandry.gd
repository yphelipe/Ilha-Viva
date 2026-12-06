extends RefCounted
## PF38: real campaign resources, autonomous poultry, real scene colliders.
## Only the hero/camera are staged. Birds choose their own states and targets.
## Observed movement uses fixed 60 Hz physics; sleep/LOD consumes elapsed time.
const FirstDay=preload("res://scripts/qa_first_day.gd")
const Capture=preload("res://scripts/field_capture.gd")
const Care=preload("res://scripts/sim/poultry_care.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const WorldTests=preload("res://scripts/tests/world_tests.gd")
const AnimalRoute=preload("res://scripts/animal_route.gd")
const STEP: float=1.0/60.0

static func _point(p: Vector2) -> Array:
	return [p.x,p.y]

static func _check(stats: Dictionary,ok: bool,label: String) -> bool:
	stats.checks+=1
	if not ok:
		stats.failures+=1
		push_error("PF38_HUSBANDRY_SCENE: "+label)
		print("PF38_HUSBANDRY_SCENE_FAIL ",label)
		var failure=FileAccess.open(str(stats.output_folder)+"/pf38_husbandry_failed.json",FileAccess.WRITE)
		if failure!=null:
			failure.store_string(JSON.stringify(stats,"\t")+"\n")
	return ok

static func _trace_lod(world: Node2D,stats: Dictionary) -> void:
	world.sim.poultry_route_provider=func(a: Dictionary,from: Vector2,goal: Vector2) -> PackedVector2Array:
		var route: PackedVector2Array=world._poultry_lod_route(a,from,goal)
		var body=world.nodes_by_eco.get(int(a.id))
		var clear: bool=true
		var points: Array=[]
		for p in route:
			points.append(_point(p))
		for i in range(1,route.size()):
			var pose: Transform2D=body.global_transform
			pose.origin=route[i-1]
			# Independent full-body sweep at the actual radius, with no margin.
			if body.test_move(pose,route[i]-route[i-1],null,0.0,true):
				clear=false
		stats.lod_routes.append({"animal":int(a.id),"from":_point(from),"goal":_point(goal),"points":points,"physical_clear":clear,"door_open":bool(world.sim.camp().doors.galinheiro),"planner":AnimalRoute.last_stats.duplicate()})
		return route

static func _action(world: Node2D,kind: String) -> bool:
	Capture._pause(world,true)
	world.set_process(true)
	var ok: bool=await FirstDay._act(world,kind)
	world.set_process(false)
	await world.get_tree().physics_frame
	await world.get_tree().process_frame
	return ok

static func _door(world: Node2D,open: bool) -> bool:
	Capture._pause(world,true)
	Capture._place(world,world.camps.door_mid+Vector2(0,22))
	if bool(world.sim.camp().doors.galinheiro)!=open:
		if not await _action(world,"door"):
			return false
	Capture._place(world,Vector2(1460,480))
	await world.get_tree().physics_frame
	return bool(world.sim.camp().doors.galinheiro)==open

static func _shot(world: Node2D,folder: String,name: String,hero_pos: Vector2,stats: Dictionary) -> bool:
	Capture._pause(world,true)
	Capture._place(world,hero_pos)
	world._update_light()
	world._update_hud()
	world._refresh_world_visuals(false)
	await world.get_tree().process_frame
	if not stats.rendered:
		return true
	var ok: bool=await Capture.save_view(world,folder+"/"+name+".png")
	if ok:
		stats.images+=1
	return _check(stats,ok,"captura "+name)

static func _observed(world: Node2D,hen: CharacterBody2D,minutes: float,name: String,stats: Dictionary,stop: Callable=Callable()) -> Dictionary:
	Capture._place(world,Vector2(1460,480))
	world.hero.set_physics_process(false)
	world.sim.observed=true
	await world.get_tree().physics_frame
	Capture._pause(world,false)
	var before: Vector2=hen.position
	var last: Vector2=before
	var result: Dictionary={"name":name,"start":_point(before),"end":[],"minutes":0.0,"walked_px":0.0,"max_frame_step_px":0.0,"max_plan_us":0,"entry_points":[],"samples":[],"plans_before":hen.care_plans,"plans_after":0}
	var last_plans: int=hen.care_plans
	var was_inside: bool=Care.inside_coop(world.sim.camp(),last)
	for frame in range(int(ceil(minutes/STEP))):
		await world.get_tree().physics_frame
		world.sim.advance(STEP)
		if frame%60==0:
			world._sync_fauna()
		var moved: float=last.distance_to(hen.position)
		result.walked_px+=moved
		result.max_frame_step_px=maxf(float(result.max_frame_step_px),moved)
		if hen.care_plans!=last_plans:
			result.max_plan_us=maxi(int(result.max_plan_us),int(AnimalRoute.last_stats.get("elapsed_us",0)))
			last_plans=hen.care_plans
		result.minutes=(frame+1)*STEP
		var inside: bool=Care.inside_coop(world.sim.camp(),hen.position)
		if inside and not was_inside:
			result.entry_points.append(_point(hen.position))
		was_inside=inside
		last=hen.position
		if frame%60==0:
			result.samples.append({"minutes":result.minutes,"position":_point(last),"state":hen.state,"trough_C":world.sim.camp().trough.C})
		if stop.is_valid() and bool(stop.call()):
			break
	Capture._pause(world,true)
	result.end=_point(hen.position)
	result.end_state=hen.state
	result.end_target=_point(hen.target)
	result.end_following_care=hen.following_care
	result.end_route_index=hen.care_route_index
	result.end_route=str(hen.care_route)
	result.plans_after=hen.care_plans
	stats.observed_phases.append(result)
	print("PF38_HUSBANDRY_PHASE ",JSON.stringify({"name":name,"minutes":result.minutes,"walked_px":result.walked_px,"end":result.end,"max_frame_step_px":result.max_frame_step_px,"plans":int(result.plans_after)-int(result.plans_before)}))
	return result

static func _brief_threat(world: Node2D,hen: CharacterBody2D,stats: Dictionary) -> bool:
	Capture._pause(world,true)
	Capture._place(world,hen.position+Vector2(-18,18))
	world.hero.running=true
	await world.get_tree().physics_frame
	Capture._pause(world,false)
	var fled: bool=false
	var start: Vector2=hen.position
	for frame in range(120):
		await world.get_tree().physics_frame
		world.sim.advance(STEP)
		fled=fled or hen.state=="flee"
	world.hero.running=false
	Capture._pause(world,true)
	stats.threat={"hero_staged":true,"animal_forced":false,"fled":fled,"start":_point(start),"end":_point(hen.position)}
	return fled

static func _lod(world: Node2D,minutes: float) -> void:
	Capture._pause(world,true)
	world.sim.observed=false
	world.sim.advance(minutes)
	world.sim.observed=true
	world._sync_fauna()
	Capture._pause(world,true)

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var stats: Dictionary={"checks":0,"failures":0,"images":0,"rendered":not "--qa-no-images" in OS.get_cmdline_user_args(),"hero_positions_scripted":true,"animal_positions_forced":false,"animal_targets_forced":false,"resources_granted":false,"clock_staged":false,"physics_step_seconds":STEP,"lod_routes":[],"observed_phases":[]}
	stats.output_folder=folder
	_trace_lod(world,stats)
	if not _check(stats,await FirstDay.run(world,folder+"/setup",false),"primeiro dia usa orçamento, compras, obra e sono reais"):
		return false
	world.menu.toggle(false)
	while world.menu.visible:
		await world.get_tree().process_frame
	world.hero.set_physics_process(false)
	world.set_process(false)
	var hen: CharacterBody2D=null
	for node in world.fauna:
		var a=world.fauna_individual(int(node.eco_id))
		if a!=null and Care.is_owned(a) and str(a.kind)=="hen":
			hen=node
	if not _check(stats,hen!=null and world.sim.owned_hens()==1,"uma galinha comprada, sem spawn de teste"):
		return false
	var id: int=int(hen.eco_id)
	var c: Dictionary=world.sim.camp()
	var feeder: Vector2=Care.feeding_point(c)
	var shelter: Vector2=Care.shelter_point(c)
	stats.animal_id=id
	stats.delivery=_point(world.camps.delivery_pos)
	stats.first_morning_position=_point(hen.position)
	stats.feeder=_point(feeder)
	stats.shelter=_point(shelter)
	if not _check(stats,not stats.lod_routes.is_empty() and Vector2(stats.lod_routes[0].from[0],stats.lod_routes[0].from[1]).distance_to(world.camps.delivery_pos)<12.0,"trajeto noturno começou junto da entrega real"):
		return false
	var exceptions: Array=hen.get_collision_exceptions()
	if not _check(stats,hen.collision_mask==5 and exceptions.size()==1 and str(exceptions[0].name)=="lacre_animal_galinheiro","acesso restrito ao galinheiro; máscara e outras casas preservadas"):
		return false
	var wildlife_sealed: bool=true
	for node in world.fauna:
		var ind=world.fauna_individual(int(node.eco_id))
		if ind!=null and not Care.is_owned(ind):
			wildlife_sealed=wildlife_sealed and node.get_collision_exceptions().is_empty() and node.collision_mask==5
	if not _check(stats,wildlife_sealed,"fauna silvestre mantém os lacres"):
		return false
	Capture._place(world,shelter)
	var indoor_action: bool=FirstDay._label_for(world,"trough")!=""
	Capture._place(world,feeder+Vector2(0,10))
	if not _check(stats,not indoor_action and FirstDay._label_for(world,"trough")=="Pôr ração (1 kg)","ação de ração pertence ao cocho externo"):
		return false
	if not await _shot(world,folder,"pf38_01_manha_cocho",feeder+Vector2(0,32),stats):
		return false
	var feed_c: float=float(c.trough.C)
	var feed_n: float=float(c.trough.N)
	var ledger_c: float=float(world.sim.state.fauna.ledger.purchasedC)
	var ledger_n: float=float(world.sim.state.fauna.ledger.purchasedN)
	var arrival: Dictionary=await _observed(world,hen,150.0,"cocho_observado",stats,func() -> bool: return float(world.sim.camp().trough.C)<feed_c-0.0003)
	var a: Dictionary=world.fauna_individual(id)
	if not _check(stats,Care.can_feed(world.sim.state.farm,a) and hen.state=="eat" and float(c.trough.C)<feed_c-0.0003,"galinha caminhou e consumiu junto do cocho"):
		return false
	if not _check(stats,float(arrival.walked_px)>10.0 and float(arrival.max_frame_step_px)<2.0 and not hen.scripted,"percurso observado sem salto ou alvo imposto"):
		return false
	if not _check(stats,absf(feed_c-float(c.trough.C)-(float(world.sim.state.fauna.ledger.purchasedC)-ledger_c))<1e-8 and absf(feed_n-float(c.trough.N)-(float(world.sim.state.fauna.ledger.purchasedN)-ledger_n))<1e-8,"consumo transfere C/N do cocho ao ledger animal"):
		return false
	if not _check(stats,Campaign.qty(c,"racao")==9.0,"nenhuma ração extra concedida durante o trajeto"):
		return false
	if not await _shot(world,folder,"pf38_02_alimentacao",feeder+Vector2(0,32),stats):
		return false
	if not _check(stats,await _brief_threat(world,hen,stats),"ameaça próxima interrompe o manejo e provoca fuga real"):
		return false
	# Flight is much faster than foraging; allow the real 7.21 px/min return
	# from the measured flight endpoint, without changing any species speed.
	var resumed: Dictionary=await _observed(world,hen,30.0,"retomada_apos_ameaca",stats,func() -> bool: return Care.can_feed(world.sim.state.farm,world.fauna_individual(id)) and hen.state=="eat")
	if not _check(stats,hen.state=="eat" and float(resumed.max_frame_step_px)<2.0,"ave retoma o cocho após a ameaça sem salto de posição"):
		return false
	# Advance the actual world to 19:29. Food, metabolism and positions all advance.
	_lod(world,19.5*60.0-1.0-float(world.sim.state.minute))
	if not _check(stats,await _door(world,false),"porta fechada pela ação real antes do recolhimento"):
		return false
	var closed_feed: float=float(world.sim.camp().trough.C)
	var closed: Dictionary=await _observed(world,hen,20.0,"porta_fechada",stats)
	a=world.fauna_individual(id)
	if not _check(stats,not Care.inside_coop(world.sim.camp(),hen.position) and not Care.protected(world.sim.state.farm,a),"porta fechada não admite nem protege ave do lado de fora"):
		return false
	# The first minute was daylight and may legitimately include a final bite.
	if not _check(stats,closed.samples.size()>2 and absf(float(closed.samples[-1].trough_C)-float(closed.samples[2].trough_C))<1e-10,"ave à espera da porta não come à distância"):
		return false
	stats.closed_door={"position":_point(hen.position),"trough_before":closed_feed,"trough_after":world.sim.camp().trough.C}
	if not await _shot(world,folder,"pf38_03_porta_fechada",world.camps.door_mid+Vector2(0,36),stats):
		return false
	if not _check(stats,await _door(world,true),"porta aberta pela ação real"):
		return false
	var entry: Dictionary=await _observed(world,hen,15.0,"entrada_abrigo",stats,func() -> bool: return Care.sheltered(world.sim.state.farm,world.fauna_individual(id)) and hen.state=="sleep")
	a=world.fauna_individual(id)
	if not _check(stats,Care.sheltered(world.sim.state.farm,a) and hen.position.distance_to(shelter)<=4.0 and hen.state=="sleep" and entry.entry_points.size()==1,"ave entrou caminhando e repousou no ponto de abrigo"):
		return false
	var door: Dictionary=Care.doorway(world.sim.camp())
	var crossing: Vector2=Vector2(entry.entry_points[0][0],entry.entry_points[0][1])
	if not _check(stats,crossing.distance_to(Geometry2D.get_closest_point_to_segment(crossing,door.a,door.b))<3.0 and float(entry.max_frame_step_px)<2.0,"entrada cruzou o vão canônico, sem atravessar paredes"):
		return false
	if not await _shot(world,folder,"pf38_04_abrigo_noite",shelter+Vector2(5,-2),stats):
		return false
	world._update_hud()
	stats.hud={"money":str(world.money_label.get_global_rect()),"stock":str(world.stock_label.get_global_rect()),"money_text":world.money_label.text,"stock_text":world.stock_label.text}
	if not _check(stats,not world.money_label.get_global_rect().intersects(world.stock_label.get_global_rect()),"HUD do abrigo mantém saldo/alertas separados do estoque"):
		return false
	var saved_position: Vector2=hen.position
	var saved: Dictionary=world.sim.state.duplicate(true)
	var save_path: String="user://pf38-husbandry-%d.save" % OS.get_process_id()
	if not _check(stats,Save.write(save_path,saved)=="","save real com ave dentro do abrigo"):
		return false
	var loaded: Dictionary=Save.read(save_path)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
	if not _check(stats,loaded.has("state") and WorldTests.deep_diff(saved,loaded.get("state",{}),"")=="","serialização preserva integralmente o estado"):
		return false
	world.sim.setup(loaded.state)
	world._rebuild_fauna()
	Capture._pause(world,true)
	hen=world.nodes_by_eco[id]
	world.camps.refresh()
	world._sync_fauna()
	a=world.fauna_individual(id)
	if not _check(stats,hen.position.distance_to(saved_position)<0.01 and Care.sheltered(world.sim.state.farm,a) and world.sim.poultry_route_provider.is_valid(),"retomada não expulsa a ave e preserva o adaptador físico"):
		return false
	if not await _shot(world,folder,"pf38_05_save_abrigo",shelter+Vector2(5,-2),stats):
		return false
	if not _check(stats,await _door(world,false),"fechamento com a ave já abrigada"):
		return false
	var before_sleep_c: float=float(world.sim.camp().trough.C)
	Capture._place(world,world.camps.bed_pos)
	if not _check(stats,await _action(world,"sleep"),"sono real até a manhã seguinte"):
		return false
	world._sync_fauna()
	Capture._pause(world,true)
	hen=world.nodes_by_eco[id]
	if not _check(stats,is_equal_approx(float(world.sim.state.minute),360.0) and Care.protected(world.sim.state.farm,world.fauna_individual(id)),"sono conserva ave dentro do galinheiro fechado"):
		return false
	_lod(world,30.0)
	if not _check(stats,Care.inside_coop(world.sim.camp(),hen.position) and is_equal_approx(before_sleep_c,float(world.sim.camp().trough.C)),"LOD de manhã não atravessa porta nem alcança ração externa"):
		return false
	if not _check(stats,await _door(world,true),"abertura matinal libera o acesso ao cocho"):
		return false
	_lod(world,60.0)
	a=world.fauna_individual(id)
	if not _check(stats,Care.can_feed(world.sim.state.farm,a) and hen.position.distance_to(Vector2(a.x,a.y))<0.01 and float(world.sim.camp().trough.C)<before_sleep_c,"LOD percorre saída real, sincroniza a cena e consome ração"):
		return false
	var routes_clear: bool=true
	for route in stats.lod_routes:
		routes_clear=routes_clear and bool(route.physical_clear)
	if not _check(stats,routes_clear,"cada segmento LOD usado passou pela sonda física independente"):
		return false
	var balance: Dictionary=world.sim.report()
	if not _check(stats,world.sim.validate()=="" and absf(float(balance.landResidualC))<1e-6 and absf(float(balance.landResidualN))<1e-6 and absf(float(balance.faunaResidualC))<1e-6 and absf(float(balance.faunaResidualN))<1e-6,"estado e balanços C/N íntegros após comer, dormir e recarregar"):
		return false
	c=world.sim.camp()
	if not _check(stats,int(c.money)==Campaign.START_MONEY+int(c.fin.income)+int(c.fin.get("rewards",0))-int(c.fin.expenses) and Campaign.qty(c,"racao")==9.0,"recursos finais explicados pelo mesmo orçamento e compras"):
		return false
	if not await _shot(world,folder,"pf38_06_cocho_apos_sono",feeder+Vector2(0,32),stats):
		return false
	stats.day=world.sim.day()
	stats.minute=world.sim.state.minute
	stats.money=c.money
	stats.feed_inventory=Campaign.qty(c,"racao")
	stats.feed_trough_kg=float(c.trough.C)/Campaign.FEED_C_PER_KG
	stats.balance=balance
	stats.limit="Herói e câmera dirigidos; aves autônomas. Física observada a 60 Hz e tempo decorrido por sono/LOD. Não equivale a playtest humano integral, aprovação artística ou teste no Android físico."
	var report=FileAccess.open(folder+"/pf38_husbandry_scene.json",FileAccess.WRITE)
	if report==null:
		return false
	report.store_string(JSON.stringify(stats,"\t")+"\n")
	report.close()
	print("PF38_HUSBANDRY_SCENE_OK ",JSON.stringify({"checks":stats.checks,"failures":stats.failures,"images":stats.images,"rendered":stats.rendered,"day":stats.day,"money":stats.money,"feed_trough_kg":stats.feed_trough_kg,"lod_routes":stats.lod_routes.size(),"observed_phases":stats.observed_phases.size()}))
	return true
