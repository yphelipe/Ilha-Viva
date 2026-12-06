extends RefCounted
## PF41: autonomous resident routines, actual static bodies and real NPC nodes.
## The camera/hero are staged, unrelated fauna is paused, time is driven in
## model ticks with 60 presentation substeps per minute. No NPC is repositioned.
const Mor=preload("res://scripts/sim/moradores.gd")
const Capture=preload("res://scripts/field_capture.gd")
const LoadQA=preload("res://scripts/qa_resident_load.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const STEP: float=1.0/60.0

static func _point(p: Vector2) -> Array: return [p.x,p.y]
static func _check(stats: Dictionary,ok: bool,label: String) -> bool:
	stats.checks+=1
	if not ok:
		stats.failures.append(label)
		push_error("PF41_RESIDENT_ROUTES_SCENE: "+label)
	return ok
static func _freeze(world: Node2D) -> void:
	world.set_process(false)
	world.hero.set_physics_process(false)
	Capture._pause(world,true)
	for n in world.npcs.values(): n.set_process(false)
static func _body(world: Node2D) -> CharacterBody2D:
	var body=CharacterBody2D.new()
	body.name="PF41ResidentFootProbe"
	body.collision_layer=0
	body.collision_mask=1
	var shape=CollisionShape2D.new()
	var circle=CircleShape2D.new()
	circle.radius=2.5
	shape.shape=circle
	body.add_child(shape)
	world.add_child(body)
	body.add_collision_exception_with(world.hero)
	for a in world.fauna:
		if a is PhysicsBody2D: body.add_collision_exception_with(a)
	return body
static func _clear(body: CharacterBody2D,a: Vector2,b: Vector2) -> bool:
	return not body.test_move(Transform2D(0.0,a),b-a,null,0.0,true)
static func _graph(world: Node2D,probe: CharacterBody2D,stats: Dictionary) -> void:
	var seen: Dictionary={}
	var destinations: Array=["v_clara","v_tobias","venda","horta","galinheiro","celeiro","casa_porta","deposito","cerca","v_poco"]
	for id in Mor.ids():
		var source: String=str(Mor.defs().moradores[id].casa)
		for target in destinations:
			var nodes: Array=Mor.route(source,target)
			_check(stats,not nodes.is_empty() and nodes[-1]==target,id+": grafo alcança "+target)
			for i in range(1,nodes.size()):
				var pair: Array=[str(nodes[i-1]),str(nodes[i])]
				pair.sort()
				var key: String="%s|%s"%pair
				if seen.has(key): continue
				seen[key]=true
				var a: Vector2=Mor.node_pos(nodes[i-1])
				var b: Vector2=Mor.node_pos(nodes[i])
				var clear: bool=_clear(probe,a,b)
				stats.graph_edges.append({"nodes":[nodes[i-1],nodes[i]],"from":_point(a),"to":_point(b),"clear":clear})
				_check(stats,clear,"corpo de 2,5 px passa pela aresta %s / %s"%[nodes[i-1],nodes[i]])
	for anchor in ["v_poco","r3_banco_sul"]:
		var p: Vector2=Mor.node_pos(anchor)
		_check(stats,_clear(probe,p,p),"nó de recuperação de save está livre de sólidos: "+anchor)

static func _shot(world: Node2D,folder: String,name: String,id: String,stats: Dictionary) -> void:
	if stats.shots.has(name): return
	stats.shots[name]=true
	var n=world.npcs[id]
	var room: String=world.room_at(n.position)
	var hero_pos: Vector2=n.position+Vector2(0,20)
	if room!="" and world.room_at(hero_pos)!=room: hero_pos=n.position+Vector2(8,0)
	Capture._place(world,hero_pos)
	world._update_oclusao(1.0)
	world._update_hud()
	world._update_light()
	stats.cases.append({"name":name,"resident":id,"day":world.sim.day(),"minute":world.sim.state.minute,"position":_point(n.visual_pos),"model_position":_point(world.sim.state.moradores.res[id].pos),"room":room,"queue_points":n.motion_queue.size(),"activity":world.sim.state.moradores.res[id].act,"destination":world.sim.state.moradores.res[id].dest,"remaining_model_waypoints":world.sim.state.moradores.res[id].path.size(),"visible":n.visible})
	if stats.rendered:
		var filename: String=name+".png"
		if _check(stats,await Capture.save_view(world,folder+"/"+filename),"captura real "+filename): stats.images.append(filename)

static func _advance(world: Node2D,minutes: float,probe: CharacterBody2D,stats: Dictionary,folder: String) -> void:
	var left: float=minutes
	while left>0.000001:
		var step: float=minf(2.0,left)
		world.sim.advance(step)
		world._step_residents(step)
		for frame in range(roundi(step/STEP)):
			for id in Mor.ids():
				var n=world.npcs[id]
				var before: Vector2=n.visual_pos
				var was_visible: bool=n.visible
				var old_room: String=world.room_at(n.position)
				n._process(STEP)
				var after: Vector2=n.visual_pos
				var distance: float=before.distance_to(after)
				if distance>0.001 and (was_visible or n.visible):
					stats.walked[id]+=distance
					stats.max_speed_px_min=maxf(float(stats.max_speed_px_min),distance/STEP)
					stats.sweeps+=1
					if not _clear(probe,before,after):
						stats.collision_count+=1
						if stats.collisions.size()<30:
							stats.collisions.append({"id":id,"from":_point(before),"to":_point(after),"day":world.sim.day(),"minute":world.sim.state.minute,"activity":world.sim.state.moradores.res[id].act})
					var next_room: String=world.room_at(n.position)
					if old_room!=next_room:
						stats.doors.append({"id":id,"from_room":old_room,"to_room":next_room,"position":_point(after),"day":world.sim.day(),"minute":world.sim.state.minute})
						if old_room!="" and next_room=="" and not stats.shots.has("pf41_02_saida_pela_porta"):
							await _shot(world,folder,"pf41_02_saida_pela_porta",id,stats)
					if id=="clara" and world.sim.day()>int(stats.initial_day) and next_room=="" and after.x>1940 and after.x<2015 and not stats.shots.has("pf41_03_clara_curva_livre"):
						await _shot(world,folder,"pf41_03_clara_curva_livre",id,stats)
		left-=step
		stats.simulated_minutes+=step

static func _conversation(world: Node2D,probe: CharacterBody2D,stats: Dictionary,folder: String) -> void:
	var id: String="helena"
	var n=world.npcs[id]
	Capture._place(world,n.position+Vector2(0,16))
	_check(stats,id in world.residents_near(world.hero.position,75.0),"morador no mesmo ambiente pode conversar")
	var room: Dictionary=world.sala_do_morador(id)
	var top: float=float(room.floor[2][1])
	var outside: Vector2=Vector2(n.position.x,top-5.0)
	_check(stats,not id in world.residents_near(outside,75.0),"conversa não atravessa parede para alcançar morador interno")
	var before_talks: int=int(world.sim.state.moradores.res[id].rel_player.talks)
	world.talk_to(id)
	_check(stats,world.resident_is_talking(id) and int(world.sim.state.moradores.res[id].rel_player.talks)==before_talks+1,"ação real abre diálogo e registra a conversa")
	if not world.resident_is_talking(id): return
	var dialog=world.cutscene
	var before: Dictionary=world.sim.state.moradores.res[id].duplicate(true)
	var position: Vector2=n.visual_pos
	var queue: Array=n.motion_queue.duplicate()
	var clock: float=float(world.sim.state.minute)
	await _advance(world,2.0,probe,stats,folder)
	_check(stats,n.visual_pos==position and n.motion_queue==queue,"interlocutor mantém corpo e fila durante a conversa")
	_check(stats,var_to_bytes(world.sim.state.moradores.res[id])==var_to_bytes(before),"rotina do interlocutor não acumula minutos congelados")
	_check(stats,is_equal_approx(float(world.sim.state.minute)-clock,2.0),"mundo continua dois minutos durante a conversa")
	if is_instance_valid(dialog) and dialog.running:
		var escape=InputEventKey.new()
		escape.keycode=KEY_ESCAPE
		escape.pressed=true
		dialog._input(escape)
		for i in range(8):
			await world.get_tree().process_frame
			if not is_instance_valid(dialog) or not dialog.running: break
	_check(stats,not world.resident_is_talking(id),"pular diálogo libera somente o interlocutor")
	_freeze(world)
	await _advance(world,2.0,probe,stats,folder)
	_check(stats,float(world.sim.state.moradores.res[id].needs.energia)<=float(before.needs.energia),"morador retoma rotina com tempo novo")
	# Also exercise the normal advance key, which must finish without skip.
	world.talk_to(id)
	var completed: Dictionary={"finished":false,"skipped":true}
	if _check(stats,world.resident_is_talking(id),"nova conversa pode começar depois do encerramento"):
		var next_dialog=world.cutscene
		next_dialog.finished.connect(func(_dialog_id: String,skipped: bool) -> void:
			completed.finished=true
			completed.skipped=skipped)
		var advance=InputEventKey.new()
		advance.keycode=KEY_E
		advance.pressed=true
		next_dialog._input(advance)
		for frame in range(120):
			await world.get_tree().process_frame
			if completed.finished: break
		_check(stats,completed.finished and not completed.skipped and not world.resident_is_talking(id),"avançar diálogo encerra normalmente e libera o interlocutor")
	_freeze(world)

static func _save_resume(world: Node2D,probe: CharacterBody2D,stats: Dictionary,folder: String) -> void:
	var r: Dictionary=world.sim.state.moradores.res.clara
	_check(stats,r.on_map and not r.path.is_empty(),"Clara possui rota autônoma ao salvar")
	_check(stats,LoadQA._press(world,"Salvar jogo"),"save pelo botão real")
	var decoded: Dictionary=Save.read(world.SAVE_PATH)
	if not _check(stats,decoded.has("state"),"SaveStore valida o checkpoint de rota"): return
	var expected: Dictionary=decoded.state.duplicate(true)
	await _advance(world,6.0,probe,stats,folder)
	_check(stats,LoadQA._press(world,"Carregar jogo"),"carga pelo botão real")
	_freeze(world)
	_check(stats,var_to_bytes(world.sim.state)==var_to_bytes(expected),"carga mantém o modelo salvo exatamente")
	for id in world.npcs:
		_check(stats,world.npcs[id].motion_queue.is_empty(),id+": nenhuma fila antiga permanece após carregar")
	await _shot(world,folder,"pf41_04_rota_carregada","clara",stats)
	await _advance(world,20.0,probe,stats,folder)
	_check(stats,world.npcs.clara.visual_pos.distance_to(expected.moradores.res.clara.pos)>10.0,"Clara continua a rota depois da carga")
	await _shot(world,folder,"pf41_05_rota_retomada","clara",stats)
	var current: Dictionary=world.sim.state.moradores.res.clara
	var target: String=str(current.dest)
	var remaining: float=0.0
	var previous: Vector2=current.pos
	for waypoint in current.path:
		remaining+=previous.distance_to(waypoint)
		previous=waypoint
	await _advance(world,ceilf(remaining/float(Mor.defs().velocidade_px_min))+4.0,probe,stats,folder)
	current=world.sim.state.moradores.res.clara
	_check(stats,str(current.dest)==target and current.path.is_empty() and world.npcs.clara.motion_queue.is_empty(),"Clara termina a rota carregada no destino autônomo")
	_check(stats,world.npcs.clara.visual_pos.distance_to(Mor.node_pos(target))<0.01,"corpo de Clara chega ao mesmo destino do modelo")
	await _shot(world,folder,"pf41_06_clara_no_destino","clara",stats)

static func _finish(folder: String,stats: Dictionary) -> bool:
	stats.erase("shots")
	stats.limit="Cena Linux dirigida por relógio, com herói/câmera posicionados e fauna pausada. Varreduras físicas usam círculo de 2,5 px e sólidos de cena. Não é playtest humano, validação artística ou S23."
	var file=FileAccess.open(folder+"/pf41_resident_routes_scene.json",FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(stats,"\t")+"\n")
	file.close()
	print("PF41_RESIDENT_ROUTES_SCENE_RESULT ",JSON.stringify({"checks":stats.checks,"failures":stats.failures.size(),"sweeps":stats.sweeps,"collisions":stats.collision_count,"images":stats.images.size(),"walked":stats.walked,"max_speed_px_min":stats.max_speed_px_min}))
	if stats.failures.is_empty(): print("PF41_RESIDENT_ROUTES_SCENE_OK")
	return stats.failures.is_empty()

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var stats: Dictionary={"checks":0,"failures":[],"images":[],"cases":[],"shots":{},"rendered":not "--qa-no-images" in OS.get_cmdline_user_args(),"resident_positions_forced":false,"resident_routes_forced":false,"hero_camera_staged":true,"other_fauna_paused":true,"clock_directed":true,"physics_foot_radius_px":2.5,"presentation_step_minutes":STEP,"graph_edges":[],"sweeps":0,"collision_count":0,"collisions":[],"walked":{"clara":0.0,"helena":0.0,"tobias":0.0},"max_speed_px_min":0.0,"doors":[],"simulated_minutes":0.0,"engine":Engine.get_version_info().string}
	await world.get_tree().process_frame
	world._setup_residents()
	world.new_game()
	_freeze(world)
	world.speed_index=0
	stats.initial_day=world.sim.day()
	var probe: CharacterBody2D=_body(world)
	await world.get_tree().physics_frame
	await world.get_tree().physics_frame
	_graph(world,probe,stats)
	await _advance(world,542.0-float(world.sim.state.minute),probe,stats,folder)
	_check(stats,world.room_at(world.npcs.helena.position)=="venda_helena" and world.npcs.helena.motion_queue.is_empty(),"Helena chega à estação de trabalho no interior")
	await _shot(world,folder,"pf41_01_trabalho_no_interior","helena",stats)
	await _conversation(world,probe,stats,folder)
	# The following morning's itinerary comes from Clara's real day-dependent
	# schedule. We do not replace a resident position, destination or route.
	var next_morning: float=1440.0+482.0-float(world.sim.state.minute)
	await _advance(world,next_morning,probe,stats,folder)
	await _save_resume(world,probe,stats,folder)
	_check(stats,stats.sweeps>100 and float(stats.walked.clara)>100.0,"rotina produz percurso físico substancial de Clara")
	_check(stats,stats.collision_count==0,"percurso visual inteiro não atravessa sólidos da cena")
	_check(stats,float(stats.max_speed_px_min)<=26.05,"velocidade visual fica limitada à caminhada física")
	_check(stats,not stats.doors.is_empty(),"rotina inclui travessias reais de porta")
	_check(stats,stats.shots.has("pf41_02_saida_pela_porta") and stats.shots.has("pf41_03_clara_curva_livre"),"capturas dirigidas alcançam saída pela porta e curva de Clara")
	_check(stats,world.sim.validate()=="","modelo segue válido após rotina, conversa e save/load")
	probe.queue_free()
	await world.get_tree().process_frame
	return _finish(folder,stats)
