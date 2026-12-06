extends RefCounted
## PF40: campaign scene, real menu signals, saved routine and real NPC sprites.
## Hero/camera are staged. The clock is driven in two-minute steps and other
## fauna is paused. No resident position, route or activity is imposed.
const Mor=preload("res://scripts/sim/moradores.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const Capture=preload("res://scripts/field_capture.gd")

static func _point(p: Vector2) -> Array:
	return [p.x,p.y]

static func _check(stats: Dictionary,ok: bool,label: String) -> bool:
	stats.checks+=1
	if not ok:
		stats.failures.append(label)
		push_error("PF40_RESIDENT_LOAD_SCENE: "+label)
	return ok

static func _freeze(world: Node2D) -> void:
	world.set_process(false)
	world.hero.set_physics_process(false)
	Capture._pause(world,true)
	for n in world.npcs.values(): n.set_process(false)

static func _press(world: Node2D,label: String) -> bool:
	world.menu.tab="status"
	world.menu.toggle(true)
	var found: bool=false
	for button in world.menu.body.find_children("*","Button",true,false):
		if button.text==label:
			button.pressed.emit()
			found=true
			break
	world.menu.toggle(false)
	return found

static func _advance(world: Node2D,minutes: float) -> void:
	var left: float=minutes
	while left>0.0:
		var step: float=minf(2.0,left)
		world.sim.advance(step)
		world._step_residents(0.0)
		for n in world.npcs.values(): n._process(step)
		left-=step

static func _runtime(world: Node2D) -> Dictionary:
	var out: Dictionary={"clock":world.npc_acc,"residents":{}}
	for id in world.npcs:
		var n=world.npcs[id]
		var sample: Dictionary={}
		for key in ["visual_pos","position","visible","phase","work_t","stop_timer","pending_minutes","dir","cur_frame_id"]:
			sample[key]=n.get(key)
		out.residents[id]=sample
	return out

static func _retain_old_runtime(world: Node2D,old: Dictionary) -> void:
	# Negative control restores only the runtime after the real button callback.
	world.npc_acc=float(old.clock)
	for id in old.residents:
		var n=world.npcs[id]
		for key in old.residents[id]: n.set(key,old.residents[id][key])
		if n.frames.has(n.cur_frame_id): n.sprite.texture=n.frames[n.cur_frame_id]

static func _shot(world: Node2D,folder: String,name: String,id: String,stats: Dictionary) -> void:
	var n=world.npcs[id]
	Capture._place(world,n.position+Vector2(0,30))
	world._update_oclusao(1.0)
	world._update_light()
	world._update_hud()
	if not stats.rendered: return
	var filename: String=name+".png"
	if _check(stats,await Capture.save_view(world,folder+"/"+filename),"captura real "+filename):
		stats.images.append(filename)

static func _load_case(world: Node2D,folder: String,name: String,id: String,stats: Dictionary) -> void:
	var decoded: Dictionary=Save.read(world.SAVE_PATH)
	if not _check(stats,decoded.has("state"),name+": checkpoint validado pelo SaveStore"): return
	var expected: Dictionary=decoded.state.duplicate(true)
	var old: Dictionary=_runtime(world)
	_check(stats,_press(world,"Carregar jogo"),name+": sinal do botão Carregar jogo executado")
	_freeze(world)
	if stats.negative: _retain_old_runtime(world,old)
	var loaded: Dictionary=_runtime(world)
	var abs_minute: float=float(expected.farm.world.day)*1440.0+float(expected.minute)
	_check(stats,var_to_bytes(world.sim.state)==var_to_bytes(expected),name+": modelo inteiro do arquivo preservado")
	_check(stats,is_equal_approx(world.npc_acc,abs_minute),name+": relógio residente alinhado ao save")
	for rid in world.npcs:
		var r: Dictionary=expected.moradores.res[rid]
		var n=world.npcs[rid]
		var target: Vector2=n._alvo_visual(r)
		_check(stats,n.visual_pos.is_equal_approx(target) and n.position==target.round() and n.visible==bool(r.on_map),name+": "+rid+" na posição e visibilidade carregadas")
		_check(stats,is_zero_approx(n.phase) and is_zero_approx(n.work_t) and is_zero_approx(n.pending_minutes),name+": "+rid+" sem integradores antigos")
		var act: String="walk" if not r.path.is_empty() else ("work" if (str(r.act)=="trabalhar" or r.has("servico")) and n.body.atlas.has("work") and not n.body.atlas.work.is_empty() else "idle")
		var sequence: Array=n.body.atlas.get(act,{}).get(n.dir,[])
		var first_frame: String="" if sequence.is_empty() else str(sequence[0].id)
		_check(stats,first_frame!="" and n.cur_frame_id==first_frame and n.sprite.texture!=null,name+": "+rid+" com quadro real da atividade carregada")
	world._step_residents(0.0)
	_check(stats,var_to_bytes(world.sim.state.moradores)==var_to_bytes(expected.moradores),name+": nenhuma rotina reexecutada no mesmo instante")
	await _shot(world,folder,name,id,stats)
	world.sim.advance(2.0)
	var context: Dictionary=world.resident_world()
	context.day=int(expected.farm.world.day)
	context.hour=float(expected.minute)/60.0
	Mor.step(expected,2.0,context)
	Mor.pop_events(expected)
	world._step_residents(0.0)
	_check(stats,var_to_bytes(world.sim.state.moradores)==var_to_bytes(expected.moradores),name+": retomada avança somente dois minutos novos")
	for n in world.npcs.values(): n._process(2.0)
	var r_after: Dictionary=world.sim.state.moradores.res[id]
	stats.cases.append({"name":name,"resident":id,"loaded_abs_minute":abs_minute,"before_load":old,"after_load":loaded,"model_position_after_resume":_point(r_after.pos),"model_activity_after_resume":r_after.act,"route_points_after_resume":r_after.path.size()})

static func _finish(folder: String,stats: Dictionary) -> bool:
	stats.limit="Cena dirigida no Godot, com fauna pausada e câmera posicionada. Não comprova colisão completa das rotas, campanha prolongada, aprovação artística nem aparelho físico."
	var file=FileAccess.open(folder+"/pf40_resident_load_scene.json",FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(stats,"\t")+"\n")
	file.close()
	if stats.failures.is_empty():
		print("PF40_RESIDENT_LOAD_SCENE_OK ",JSON.stringify({"checks":stats.checks,"failures":0,"images":stats.images.size(),"rendered":stats.rendered,"cases":stats.cases.size()}))
	return stats.failures.is_empty()

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var stats: Dictionary={"checks":0,"failures":[],"images":[],"cases":[],"rendered":not "--qa-no-images" in OS.get_cmdline_user_args(),"negative":"--negative-retain-runtime" in OS.get_cmdline_user_args(),"real_menu_signals":true,"hero_camera_staged":true,"other_fauna_paused":true,"resident_positions_forced":false,"resident_routes_forced":false,"resident_activities_forced":false,"clock_step_minutes":2.0}
	await world.get_tree().process_frame
	world._setup_residents()
	_freeze(world)
	world.new_game()
	_freeze(world)
	world.speed_index=0
	if not _check(stats,world.npcs.size()==Mor.ids().size() and world.menu!=null,"cena de campanha possui moradores e menu reais"):
		return _finish(folder,stats)
	var initial_day: int=world.sim.day()
	_advance(world,542.0-float(world.sim.state.minute))
	var helena: Dictionary=world.sim.state.moradores.res.helena
	if not _check(stats,str(helena.act)=="trabalhar" and helena.path.is_empty() and helena.on_map,"Helena chega ao trabalho pela rotina normal"):
		return _finish(folder,stats)
	_check(stats,_press(world,"Salvar jogo"),"trabalho: sinal do botão Salvar jogo executado")
	_advance(world,20.0)
	await _load_case(world,folder,"pf40_01_carga_trabalho","helena",stats)
	var route_id: String=""
	for step in range(720):
		_advance(world,2.0)
		for id in Mor.ids():
			var r: Dictionary=world.sim.state.moradores.res[id]
			if r.on_map and not r.path.is_empty():
				route_id=id
				break
		if route_id!="": break
	if not _check(stats,route_id!="","uma rota autônoma surge durante a rotina da aldeia"):
		return _finish(folder,stats)
	stats.route_checkpoint={"day":world.sim.day(),"minute":world.sim.state.minute,"resident":route_id,"activity":world.sim.state.moradores.res[route_id].act,"position":_point(world.sim.state.moradores.res[route_id].pos),"points":world.sim.state.moradores.res[route_id].path.size()}
	_check(stats,_press(world,"Salvar jogo"),"rota: sinal do botão Salvar jogo executado")
	_advance(world,12.0)
	await _load_case(world,folder,"pf40_02_carga_rota_anterior",route_id,stats)
	world.new_game()
	_freeze(world)
	_check(stats,world.sim.day()==initial_day and is_equal_approx(float(world.sim.state.minute),world.WorldSim.START_MINUTE),"novo jogo reinicia relógio da campanha")
	_check(stats,is_equal_approx(world.npc_acc,float(initial_day)*1440.0+float(world.sim.state.minute)),"novo jogo também reinicia relógio dos moradores")
	for id in world.npcs:
		_check(stats,not world.npcs[id].visible and is_zero_approx(world.npcs[id].pending_minutes),"novo jogo: "+id+" não herda presença da sessão anterior")
	await _load_case(world,folder,"pf40_03_carga_rota_futura",route_id,stats)
	_check(stats,world.sim.validate()=="","campanha continua válida depois das cargas e do novo jogo")
	return _finish(folder,stats)
