extends RefCounted
## PF39: replay the same real first-day save under 1x/10x/60x.
## The purchased hen chooses its own route and meals against actual colliders.
## Hero/camera are staged; other fauna is paused to isolate this comparison.
const FirstDay=preload("res://scripts/qa_first_day.gd")
const Capture=preload("res://scripts/field_capture.gd")
const Care=preload("res://scripts/sim/poultry_care.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const WorldTests=preload("res://scripts/tests/world_tests.gd")
const STEP: float=1.0/60.0
const DURATION: float=16.0
const EXPECTED_CLOCK: String="06:16"
const STALE_SPEED_FLAG: String="--qa-world-time-stale-speed-label"

static func _point(p: Vector2) -> Array:
	return [p.x,p.y]

static func _check(stats: Dictionary,ok: bool,label: String) -> bool:
	stats.checks+=1
	if not ok:
		stats.failures.append(label)
		push_error("PF39_WORLD_TIME_SCENE: "+label)
	return ok

static func _select_rate(world: Node2D,rate: float,stats: Dictionary) -> Dictionary:
	var selection: Dictionary={"method":"speed_button.pressed","presses":0,"maximum_presses":world.SPEEDS.size()}
	if stats.negative:
		# QA-only reproduction of PF39.V1: the rate changes but the button stays stale.
		world.speed_index=world.SPEEDS.find(rate)
		selection.method="qa_negative_direct_speed_index"
	else:
		for _attempt in range(world.SPEEDS.size()):
			if world.time_scale()==rate:
				break
			world.speed_button.pressed.emit()
			selection.presses+=1
	selection.active_rate=world.time_scale()
	_check(stats,world.time_scale()==rate,"%.0f×: taxa solicitada selecionada" % rate)
	return selection

static func _clock_from_hud(text: String) -> String:
	var pattern: RegEx=RegEx.create_from_string("\\b[0-9]{2}:[0-9]{2}\\b")
	var matched: RegExMatch=pattern.search(text)
	return matched.get_string() if matched!=null else ""

static func _shot(world: Node2D,folder: String,rate: int,stats: Dictionary) -> void:
	Capture._pause(world,true)
	Capture._place(world,Care.feeding_point(world.sim.camp())+Vector2(0,32))
	world._update_light()
	world._update_hud()
	world._refresh_world_visuals(false)
	if not stats.rendered:
		return
	var filename: String="pf39_tempo_%dx.png" % rate
	if _check(stats,await Capture.save_view(world,folder+"/"+filename),"captura real "+filename):
		stats.images.append(filename)

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var negative: bool=STALE_SPEED_FLAG in OS.get_cmdline_user_args()
	var stats: Dictionary={"checks":0,"failures":[],"images":[],"rendered":not "--qa-no-images" in OS.get_cmdline_user_args(),"negative":negative,"negative_control_flag":STALE_SPEED_FLAG if negative else "","hero_camera_staged":true,"other_fauna_paused":true,"hen_position_forced":false,"hen_target_forced":false,"resources_granted":false,"save_checkpoint_clones":true,"physics_step_seconds":STEP,"game_minutes_per_case":DURATION,"expected_hud_clock":EXPECTED_CLOCK,"cases":[]}
	if not _check(stats,await FirstDay.run(world,folder+"/setup",false),"preparo pelo primeiro dia real, compras, reforma e sono"):
		return false
	world.menu.toggle(false)
	while world.menu.visible:
		await world.get_tree().process_frame
	world.set_process(false)
	world.hero.set_physics_process(false)
	Capture._pause(world,true)
	var checkpoint: Dictionary=world.sim.state.duplicate(true)
	var id: int=-1
	for a in checkpoint.fauna.animals:
		if Care.is_owned(a) and str(a.kind)=="hen":
			id=int(a.id)
	if not _check(stats,id>=0 and world.sim.owned_hens()==1,"mesma galinha comprada nas três recargas"):
		return false
	stats.animal_id=id
	stats.checkpoint_minute=checkpoint.minute
	for rate in [1.0,10.0,60.0]:
		world.sim.setup(checkpoint.duplicate(true))
		world.sim.observed=true
		world._rebuild_fauna()
		Capture._pause(world,true)
		world.camps.refresh()
		world._sync_fauna()
		Capture._pause(world,true)
		var selection: Dictionary=_select_rate(world,rate,stats)
		world._update_hud()
		var start_clock: String=_clock_from_hud(world.status.text)
		Capture._place(world,Vector2(1460,480))
		world.hero.set_physics_process(false)
		await world.get_tree().physics_frame
		await world.get_tree().process_frame
		var hen=world.nodes_by_eco[id]
		var c: Dictionary=world.sim.camp()
		var before: Dictionary={"C":c.trough.C,"N":c.trough.N,"ledger_C":world.sim.state.fauna.ledger.purchasedC,"ledger_N":world.sim.state.fauna.ledger.purchasedN}
		var origin: Vector2=hen.position
		var walked_before: float=hen.distance_total
		var maximum_frame_step: float=0.0
		var last_position: Vector2=origin
		var total_frames: int=int(round(DURATION/(STEP*rate)))
		var start_us: int=Time.get_ticks_usec()
		hen.paused=false
		for frame in range(total_frames):
			await world.get_tree().physics_frame
			await world.get_tree().process_frame
			world.sim.advance(STEP*rate)
			if (frame+1)%int(round(60.0/rate))==0:
				world._sync_fauna()
			maximum_frame_step=maxf(maximum_frame_step,last_position.distance_to(hen.position))
			last_position=hen.position
		hen.paused=true
		world._update_hud()
		var a: Dictionary=world.fauna_individual(id)
		var result: Dictionary={"rate":rate,"frames":total_frames,"minute":world.sim.state.minute,"start":_point(origin),"end":_point(hen.position),"walked_px":hen.distance_total-walked_before,"max_frame_step_px":maximum_frame_step,"state":hen.state,"consumed_C":float(before.C)-float(c.trough.C),"consumed_N":float(before.N)-float(c.trough.N),"fedToday":a.fedToday,"reserve_C":a.reserve.C,"reserve_N":a.reserve.N,"runtime_ms":(Time.get_ticks_usec()-start_us)/1000.0,"elapsed_body_minutes":hen.elapsed_minutes,"pending_body_minutes":hen.pending_minutes,"max_substeps":hen.max_substeps,"missing_frames":hen.missing_frames,"money":c.money,"inventory_feed":Campaign.qty(c,"racao"),"speed_selection":selection,"speed_label":world.speed_button.text,"start_hud_clock":start_clock,"hud_clock":_clock_from_hud(world.status.text),"hud_text":world.status.text}
		stats.cases.append(result)
		_check(stats,str(result.speed_label)=="%d×" % int(rate),"%.0f×: rótulo do botão corresponde à taxa simulada" % rate)
		_check(stats,str(result.hud_clock)==EXPECTED_CLOCK,"%.0f×: relógio exibido no HUD termina em %s" % [rate,EXPECTED_CLOCK])
		_check(stats,Care.can_feed(world.sim.state.farm,a) and hen.state=="eat" and float(result.consumed_C)>0.0003,"%.0f×: ave percorre o caminho e come no cocho real" % rate)
		_check(stats,float(result.walked_px)>10.0 and not hen.scripted,"%.0f×: trajetória autônoma, sem destino imposto" % rate)
		_check(stats,absf(float(world.sim.state.minute)-float(checkpoint.minute)-DURATION)<1e-7 and absf(float(hen.elapsed_minutes)-DURATION)<1e-7,"%.0f×: corpo e relógio gastam os mesmos 16 minutos" % rate)
		_check(stats,absf(float(result.consumed_C)-(float(world.sim.state.fauna.ledger.purchasedC)-float(before.ledger_C)))<1e-8 and absf(float(result.consumed_N)-(float(world.sim.state.fauna.ledger.purchasedN)-float(before.ledger_N)))<1e-8,"%.0f×: consumo de C/N corresponde ao débito físico do cocho" % rate)
		_check(stats,int(c.money)==int(checkpoint.farm.campaign.money) and is_equal_approx(Campaign.qty(c,"racao"),9.0),"%.0f×: mesma compra, saldo e inventário preservados" % rate)
		_check(stats,world.sim.validate()=="" and int(hen.missing_frames)==0,"%.0f×: estado válido e sprites carregados" % rate)
		print("PF39_WORLD_TIME_CASE ",JSON.stringify(result))
		await _shot(world,folder,int(rate),stats)
	var base: Dictionary=stats.cases[0]
	for result in stats.cases:
		_check(stats,Vector2(result.end[0],result.end[1]).distance_to(Vector2(base.end[0],base.end[1]))<0.15 and absf(float(result.walked_px)-float(base.walked_px))<0.15,"%.0f×: deslocamento e chegada equivalentes à janela 1×" % result.rate)
		_check(stats,absf(float(result.consumed_C)-float(base.consumed_C))<1e-7 and absf(float(result.consumed_N)-float(base.consumed_N))<1e-8,"%.0f×: ingestão equivalente, sem multiplicar a aceleração duas vezes" % result.rate)
		_check(stats,absf(float(result.reserve_C)-float(base.reserve_C))<1e-7 and absf(float(result.reserve_N)-float(base.reserve_N))<1e-8,"%.0f×: reservas fisiológicas equivalentes" % result.rate)
	var saved: Dictionary=world.sim.state.duplicate(true)
	var decoded: Dictionary=Save.decode(Save.encode(saved))
	_check(stats,decoded.has("state") and WorldTests.deep_diff(saved,decoded.get("state",{}),"")=="","save após 60× preserva integralmente o estado simulado")
	stats.limit="Comparação dirigida da mesma campanha em Linux, com outras espécies pausadas; não comprova paridade total de predadores/LOD, aprovação artística ou aparelho físico."
	var file=FileAccess.open(folder+"/pf39_world_time_scene.json",FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(JSON.stringify(stats,"\t")+"\n")
	file.close()
	if stats.failures.is_empty():
		print("PF39_WORLD_TIME_SCENE_OK ",JSON.stringify({"checks":stats.checks,"failures":0,"images":stats.images.size(),"rendered":stats.rendered,"cases":stats.cases.size()}))
	return stats.failures.is_empty()
