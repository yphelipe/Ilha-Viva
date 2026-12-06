extends SceneTree
## PF40: real in-session load callback, real save envelope and resident model.
## Only unrelated world drawing and texture selection are isolated here.
## Run with an isolated XDG_DATA_HOME: this exercises the production save path.
const Mor=preload("res://scripts/sim/moradores.gd")
const Store=preload("res://scripts/sim/save_store.gd")
const Scenarios=preload("res://scripts/tests/scenarios.gd")

class LoadVale extends "res://scripts/vale.gd":
	var said: String=""
	var refreshes: int=0
	func _ready() -> void:
		set_process(false)
		set_physics_process(false)
	func _sync_regional_layout() -> void: pass
	func _rebuild_fauna() -> void: pass
	func _refresh_world_visuals(_force: bool=false) -> void: refreshes+=1
	func _say(text: String) -> void: said=text

class Resident extends "res://scripts/npc.gd":
	var shown: String=""
	var shown_index: int=0
	func _frame(act: String,index: int) -> void:
		shown=act
		shown_index=index

var checks: int=0
var failures: Array=[]
var samples: Array=[]
var negative: bool=false

func check(value: bool,label: String) -> void:
	checks+=1
	if not value:
		failures.append(label)
		push_error("FALHA: "+label)

func _init() -> void:
	run.call_deferred()

func make_vale() -> LoadVale:
	var v=LoadVale.new()
	root.add_child(v)
	v.sim=Scenarios.make({"profile":"campaign"})
	v.hero=CharacterBody2D.new()
	v.add_child(v.hero)
	v.interior=JSON.parse_string(FileAccess.get_file_as_string("res://data/interior_layout.json")).rooms
	v.booting=false
	v.title_open=false
	var n=Resident.new()
	n.vale=v
	n.rid="helena"
	n.data=Mor.defs().moradores.helena
	var frames: Array=[]
	for i in range(8): frames.append({"cyc":24.0,"id":str(i)})
	n.body={"atlas":{"idle":{"down":frames,"up":frames,"left":frames,"right":frames},"walk":{"down":frames,"up":frames,"left":frames,"right":frames},"work":{"down":frames}}}
	n.name_label=Label.new()
	n.add_child(n.name_label)
	v.add_child(n)
	n.set_process(false)
	v.npcs={"helena":n}
	return v

func target_state(v: LoadVale,kind: String,day: int,minute: float) -> Dictionary:
	var state: Dictionary=v.sim.state.duplicate(true)
	state.farm.world.day=day
	state.minute=minute
	var st: Dictionary=Mor.ensure(state)
	st.day=day
	var r: Dictionary=st.res.helena
	r.on_map=kind!="home"
	r.act="em_casa" if kind=="home" else "trabalhar"
	r.pos=Mor.node_pos("venda")
	r.rel_player.value=17.0
	r.needs.energia=0.65
	if kind=="route":
		r.pos=Mor.node_pos("estrada_povoado:15")
		Mor._go(r,"venda")
		Mor._move(r,0.5)
	return state

func runtime_snapshot(v: LoadVale) -> Dictionary:
	var n: Resident=v.npcs.helena
	return {"clock":v.npc_acc,"visual_pos":n.visual_pos,"position":n.position,"visible":n.visible,"phase":n.phase,"work_t":n.work_t,"stop_timer":n.stop_timer,"pending_minutes":n.pending_minutes,"dir":n.dir,"shown":n.shown,"shown_index":n.shown_index}

func retain_old_runtime(v: LoadVale,old: Dictionary) -> void:
	# Controlled negative: restore only the stale runtime after the real _load.
	# The saved model and the real callback remain unchanged.
	v.npc_acc=float(old.clock)
	var n: Resident=v.npcs.helena
	for k in ["visual_pos","position","visible","phase","work_t","stop_timer","pending_minutes","dir","shown","shown_index"]:
		n.set(k,old[k])

func dirty_runtime(v: LoadVale,clock: float,target: Vector2) -> void:
	var n: Resident=v.npcs.helena
	v.npc_acc=clock
	n.visual_pos=target+Vector2(48,24)
	n.position=n.visual_pos.round()
	n.visible=true
	n.phase=0.73
	n.work_t=0.66
	n.stop_timer=0.09
	n.pending_minutes=0.01
	n.dir="left"
	n.shown="walk"
	n.shown_index=6

func load_case(label: String,kind: String,day: int,minute: float,old_clock: float) -> void:
	var v=make_vale()
	var saved: Dictionary=target_state(v,kind,day,minute)
	check(Store.write(v.SAVE_PATH,saved)=="",label+": gravação válida")
	var decoded: Dictionary=Store.read(v.SAVE_PATH)
	check(decoded.has("state"),label+": leitura validada pelo SaveStore")
	var expected: Dictionary=decoded.state.duplicate(true)
	var r: Dictionary=expected.moradores.res.helena
	var n: Resident=v.npcs.helena
	var target: Vector2=n._alvo_visual(r)
	dirty_runtime(v,old_clock,target)
	var old: Dictionary=runtime_snapshot(v)
	v._load()
	if negative: retain_old_runtime(v,old)
	var loaded: Dictionary=runtime_snapshot(v)
	var abs_minute: float=float(day)*1440.0+minute
	check(v.said=="Partida carregada." and v.refreshes==1,label+": callback real conclui carga")
	check(var_to_bytes(v.sim.state)==var_to_bytes(expected),label+": modelo do arquivo preservado na carga")
	check(is_equal_approx(v.npc_acc,abs_minute),label+": relógio residente parte do instante carregado")
	check(n.visual_pos.is_equal_approx(target) and n.position==target.round(),label+": apresentação imediata na posição carregada")
	check(n.visible==bool(r.on_map),label+": visibilidade carregada sem quadro antigo")
	check(is_zero_approx(n.pending_minutes) and is_zero_approx(n.phase) and is_zero_approx(n.work_t),label+": integradores da sessão anterior descartados")
	var pose: String="walk" if not r.path.is_empty() else ("work" if kind=="work" else "idle")
	check(n.shown==pose and n.shown_index==0,label+": quadro inicial corresponde à atividade carregada")
	v._step_residents(0.0)
	check(var_to_bytes(v.sim.state.moradores)==var_to_bytes(expected.moradores),label+": carga não reaplica minutos já representados no save")
	var before_resume: Dictionary=v.sim.state.moradores.duplicate(true)
	v.sim.state.minute=minute+1.5
	v._step_residents(0.0)
	check(var_to_bytes(v.sim.state.moradores)==var_to_bytes(before_resume),label+": minuto e meio fica pendente até o próximo passo")
	v.sim.state.minute=minute+2.0
	var world: Dictionary=v.resident_world()
	world.day=day
	world.hour=minute/60.0
	Mor.step(expected,2.0,world)
	Mor.pop_events(expected)
	v._step_residents(0.0)
	check(var_to_bytes(v.sim.state.moradores)==var_to_bytes(expected.moradores),label+": retomada avança exatamente dois minutos novos")
	if kind=="route":
		check(not r.path.is_empty(),label+": save contém rota real em andamento")
		check(v.sim.state.moradores.res.helena.pos.distance_to(target)>0.01,label+": rota continua após carga")
	if kind=="work":
		check(target.distance_to(r.pos)>4.0,label+": estação interna difere da porta do modelo")
	samples.append({"case":label,"kind":kind,"loaded_abs_minute":abs_minute,"old_runtime":old,"after_load":loaded,"target":target,"resume_clock":v.npc_acc,"energy_after_resume":v.sim.state.moradores.res.helena.needs.energia})
	v.free()

func legacy_case() -> void:
	var v=make_vale()
	var saved: Dictionary=v.sim.state.duplicate(true)
	saved.erase("moradores")
	saved.minute=360.5
	check(Store.write(v.SAVE_PATH,saved)=="","legado: gravação sem bloco de moradores")
	dirty_runtime(v,-1.0,Vector2.ZERO)
	v._load()
	check(v.said=="Partida carregada.","legado: save antigo continua aceito")
	check(v.sim.state.has("moradores"),"legado: moradores inicializados a partir das definições atuais")
	check(is_equal_approx(v.npc_acc,float(v.sim.day())*1440.0+360.5),"legado: relógio não inventa histórico ausente")
	var before: PackedByteArray=var_to_bytes(Mor.ensure(v.sim.state))
	v._step_residents(0.0)
	check(var_to_bytes(v.sim.state.moradores)==before,"legado: nenhuma rotina anterior é reexecutada")
	v.free()

func failed_case() -> void:
	var v=make_vale()
	for suffix in ["",".bak",".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(v.SAVE_PATH+suffix))
	dirty_runtime(v,200.5,Vector2(20,30))
	var before: PackedByteArray=var_to_bytes(v.sim.state)
	var runtime: Dictionary=runtime_snapshot(v)
	v._load()
	check(v.said=="Nenhum save válido.","falha: callback informa arquivo ausente")
	check(var_to_bytes(v.sim.state)==before,"falha: modelo atual preservado")
	check(runtime_snapshot(v)==runtime and v.refreshes==0,"falha: relógio e apresentação atuais preservados")
	v.free()

func run() -> void:
	negative="--negative-retain-runtime" in OS.get_cmdline_user_args()
	load_case("dia posterior em rota","route",65,540.5,64.0*1440.0+480.0)
	load_case("dia anterior em rota","route",63,540.5,65.0*1440.0+600.0)
	load_case("mesmo instante trabalhando","work",64,600.5,64.0*1440.0+600.5)
	load_case("morador fora do mapa","home",64,1320.5,64.0*1440.0+1320.5)
	legacy_case()
	failed_case()
	print("PF40_RESIDENT_LOAD ",JSON.stringify({"checks":checks,"failures":failures,"negative":negative,"samples":samples}))
	if failures.is_empty(): print("PF40_RESIDENT_LOAD_OK")
	quit(0 if failures.is_empty() else 1)
