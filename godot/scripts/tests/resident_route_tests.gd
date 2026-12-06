extends SceneTree
## PF41 model/presentation contract. Physical scene sweeps are a separate gate.
const Mor=preload("res://scripts/sim/moradores.gd")
const Scenarios=preload("res://scripts/tests/scenarios.gd")

class SimStub extends RefCounted:
	var state: Dictionary={}
class WorldStub extends Node2D:
	var sim=SimStub.new()
	var hero=null
	var rate: float=1.0
	var paused: bool=false
	var talking_id: String=""
	var rooms: Dictionary={}
	func world_minutes(seconds: float) -> float: return 0.0 if paused else seconds*rate
	func resident_is_talking(id: String) -> bool: return id==talking_id
	func sala_do_morador(id: String) -> Dictionary:
		for room in rooms.values():
			if str(room.get("residente",""))==id: return room
		return {}
class Resident extends "res://scripts/npc.gd":
	var negative: bool=false
	var shown: String=""
	func _frame(act: String,_index: int) -> void: shown=act
	func _move_presentation(minutes: float,r: Dictionary) -> void:
		if negative:
			visual_pos=visual_pos.lerp(_alvo_visual(r),minf(1.0,minutes*6.0))
		else:
			super._move_presentation(minutes,r)

var checks: int=0
var failures: Array=[]
var samples: Dictionary={}
var negative: bool=false

func _init() -> void: run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		push_error("PF41_RESIDENT_ROUTE: "+label)
func point(p: Vector2) -> Array: return [p.x,p.y]
func fixture(rate: float=1.0,id: String="clara") -> WorldStub:
	var w=WorldStub.new()
	w.rate=rate
	root.add_child(w)
	var n=Resident.new()
	n.vale=w
	n.rid=id
	n.data=Mor.defs().moradores[id]
	n.negative=negative
	var frames: Array=[]
	for i in range(8): frames.append({"cyc":24.0,"id":str(i)})
	n.body={"atlas":{"walk":{"down":frames,"up":frames,"left":frames,"right":frames},"idle":{"down":frames,"up":frames,"left":frames,"right":frames},"work":{"right":frames}}}
	n.name_label=Label.new()
	n.add_child(n.name_label)
	w.add_child(n)
	n.set_process(false)
	var r: Dictionary=Mor.ensure(w.sim.state).res[id]
	r.on_map=true
	r.act="ir_trabalhar"
	r.path=[Vector2(48,48)]
	r.pos=Vector2(48,48)
	n.record_motion(PackedVector2Array([Vector2.ZERO,Vector2(48,0),Vector2(48,48)]),4.0)
	return w

func motion_case() -> void:
	var w=fixture()
	var n: Resident=w.get_child(0)
	var max_speed: float=0.0
	var max_off_path: float=0.0
	var walked: float=0.0
	var corner_seen: bool=false
	for i in range(240):
		var before: Vector2=n.visual_pos
		n._process(1.0/60.0)
		var step: float=before.distance_to(n.visual_pos)
		walked+=step
		max_speed=maxf(max_speed,step*60.0)
		max_off_path=maxf(max_off_path,minf(n.visual_pos.distance_to(Geometry2D.get_closest_point_to_segment(n.visual_pos,Vector2.ZERO,Vector2(48,0))),n.visual_pos.distance_to(Geometry2D.get_closest_point_to_segment(n.visual_pos,Vector2(48,0),Vector2(48,48)))))
		corner_seen=corner_seen or n.visual_pos.distance_to(Vector2(48,0))<0.5
	check(max_speed<=26.001,"velocidade de apresentação não ultrapassa 26 px/min")
	check(max_off_path<0.001,"apresentação percorre os segmentos, sem cortar a esquina")
	check(corner_seen,"curva do modelo é visitada no percurso visual")
	check(n.visual_pos.is_equal_approx(Vector2(48,48)),"moradora alcança o destino sem teleporte")
	check(walked>95.7 and walked<=96.01,"distância percorrida preserva ambos os trechos da rota")
	check(n.motion_queue.is_empty(),"chegada consome a fila inteira")
	samples.motion={"max_speed_px_min":max_speed,"max_off_path_px":max_off_path,"walked_px":walked,"end":point(n.visual_pos)}
	w.free()

func temporal_case() -> void:
	var baseline: Dictionary={}
	for rate in [1.0,10.0,60.0]:
		var w=fixture(rate)
		var n: Resident=w.get_child(0)
		for i in range(roundi(120.0/rate)): n._process(1.0/60.0)
		var sample: Dictionary={"position":point(n.visual_pos),"phase":n.phase,"remaining_points":n.motion_queue.size(),"frame":n.shown}
		if rate==1.0: baseline=sample
		else:
			check(sample==baseline,"mesma rota, posição e passada em %dx"%int(rate))
		samples["rate_"+str(int(rate))]=sample
		w.free()
	var w=fixture()
	var n: Resident=w.get_child(0)
	w.paused=true
	var queue: Array=n.motion_queue.duplicate()
	n._process(5.0)
	check(n.visual_pos==Vector2.ZERO and n.motion_queue==queue and is_zero_approx(n.phase),"pausa mantém corpo, rota e passada")
	w.paused=false
	n._process(1.0)
	check(n.visual_pos.distance_to(Vector2(26,0))<0.01,"retomada consome apenas tempo novo")
	w.talking_id="clara"
	var talked_position: Vector2=n.visual_pos
	queue=n.motion_queue.duplicate()
	n._process(2.0)
	check(n.visual_pos==talked_position and n.motion_queue==queue,"conversa pausa corpo e percurso sem gravar controle no save")
	w.talking_id=""
	n._process(1.0)
	check(n.visual_pos.distance_to(Vector2(48,4))<0.01,"fim da conversa retoma a mesma curva sem recuperar minutos pausados")
	w.free()

func arrival_and_load_case() -> void:
	var w=fixture()
	var n: Resident=w.get_child(0)
	var r: Dictionary=Mor.ensure(w.sim.state).res.clara
	r.on_map=false
	r.act="em_casa"
	n._process(1.0/60.0)
	check(n.visible,"volta para casa permanece visível enquanto caminha")
	for i in range(300): n._process(1.0/60.0)
	check(not n.visible,"moradora recolhe somente após chegar ao destino")
	r.on_map=true
	r.pos=Vector2(12,24)
	n.motion_queue=[Vector2(400,500)]
	n.motion_recorded=true
	n.pending_minutes=0.005
	n.phase=0.7
	n.snap(true)
	check(n.visual_pos==r.pos and n.motion_queue.is_empty(),"carga reconcilia posição e descarta rota da sessão anterior")
	check(is_zero_approx(n.pending_minutes) and is_zero_approx(n.phase),"carga não reutiliza tempo ou passada anteriores")
	w.free()

func indoor_rest_case() -> void:
	var rooms: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/interior_layout.json")).rooms
	for id in Mor.ids():
		var w=fixture(1.0,str(id))
		w.rooms=rooms
		w.sim.state={}
		var r: Dictionary=Mor.ensure(w.sim.state).res[id]
		var n: Resident=w.get_child(0)
		var room: Dictionary=w.sala_do_morador(id)
		var bed: Vector2=Vector2(float(room.estacoes.casa[0]),float(room.estacoes.casa[1]))
		var work: Vector2=Vector2(float(room.estacoes.trabalho[0]),float(room.estacoes.trabalho[1]))
		var wake: Vector2=Vector2(float(room.wake[0]),float(room.wake[1]))
		var door: Vector2=r.pos
		n.snap(true)
		var stable: bool=true
		for tick in range(3):
			n.record_motion(PackedVector2Array([r.pos]),2.0)
			for frame in range(120):
				n._process(1.0/60.0)
				stable=stable and not n.visible and n.motion_queue.is_empty() and n.visual_pos==bed
		check(stable,id+": repouso em sala real não reabre fila nem reaparece a cada tick")
		r.on_map=true
		r.act="trabalhar"
		n.record_motion(PackedVector2Array([r.pos]),2.0)
		n._process(4.0)
		check(n.visible and n.visual_pos.is_equal_approx(work),id+": acorda e alcança a estação de trabalho")
		r.on_map=false
		r.act="em_casa"
		n.record_motion(PackedVector2Array([r.pos]),2.0)
		n._process(4.0)
		check(not n.visible and n.visual_pos==bed and n.motion_queue.is_empty(),id+": chegada em casa encerra a caminhada e mantém a cama")
		r.on_map=true
		r.act="ir_trabalhar"
		r.pos=door+Vector2(0,40)
		r.path=[door+Vector2(0,80)]
		n.record_motion(PackedVector2Array([door,r.pos]),2.0)
		check(n.motion_queue.size()>=3 and n.motion_queue[0]==wake and n.motion_queue[1]==door,id+": saída da cama passa pelo corredor canônico e pela porta")
		n._process(5.0)
		check(n.visible and n.visual_pos.is_equal_approx(r.pos),id+": saída da manhã continua para a rua")
		w.free()

func model_callback_case() -> void:
	var state: Dictionary=Scenarios.make({"profile":"campaign"}).state
	state.farm.world.day=101
	state.minute=480.0
	var control: Dictionary=state.duplicate(true)
	var recorded: Array=[]
	var world: Dictionary={"day":101,"hour":8.0,"rain":0.0,"temp":18.0,"fatos":[]}
	Mor.step(control,2.0,world)
	world.resident_motion=func(id: String,points: PackedVector2Array,minutes: float) -> void:
		recorded.append({"id":id,"points":points,"minutes":minutes})
	Mor.step(state,2.0,world)
	check(var_to_bytes(state)==var_to_bytes(control),"observador de movimento não altera modelo nem save")
	check(recorded.size()==Mor.ids().size(),"cada morador emite seu percurso real do tick")
	var walked: float=0.0
	for item in recorded:
		check(is_equal_approx(item.minutes,2.0) and item.points.size()>0,"registro tem duração e origem explícitas: "+item.id)
		check(item.points[-1]==state.moradores.res[item.id].pos,"registro termina na posição autoritativa: "+item.id)
		for i in range(1,item.points.size()): walked+=item.points[i-1].distance_to(item.points[i])
	check(walked>0.0,"rotina autônoma produz deslocamento, sem trajetória imposta")
	var before: Dictionary=state.moradores.res.clara.duplicate(true)
	var other_energy: float=state.moradores.res.tobias.needs.energia
	world.paused_residents=["clara"]
	recorded.clear()
	Mor.step(state,2.0,world)
	check(var_to_bytes(state.moradores.res.clara)==var_to_bytes(before),"modelo pausa somente o interlocutor")
	check(not is_equal_approx(float(state.moradores.res.tobias.needs.energia),other_energy),"rotina dos demais moradores continua durante a conversa")
	check(recorded.size()==Mor.ids().size()-1,"pausa não emite novos trechos para o interlocutor")
	world.paused_residents=[]
	Mor.step(state,2.0,world)
	check(absf(float(state.moradores.res.clara.needs.energia)-(float(before.needs.energia)-0.0016))<0.00001,"retomada do modelo consome somente dois minutos novos")
	var neighbor: Dictionary=state.moradores.res.helena
	neighbor.on_map=true
	neighbor.controlled=true
	neighbor.pos=state.moradores.res.clara.pos+Vector2(1,0)
	state.moradores.pairs={}
	before=state.moradores.res.clara.duplicate(true)
	world.paused_residents=["clara"]
	Mor.step(state,2.0,world)
	check(var_to_bytes(state.moradores.res.clara)==var_to_bytes(before),"interlocutor não inicia conversa independente com vizinho durante diálogo do jogador")

func migration_case() -> void:
	var state: Dictionary={}
	var st: Dictionary=Mor.ensure(state)
	st.v=4
	var r: Dictionary=st.res.clara
	r.on_map=true
	r.pos=Vector2(1964.884,576.277)
	r.path=[Vector2(1992,567)]
	r.dest="casa_porta"
	r.needs.energia=0.61
	r.rel_player.value=19
	r.mem=[{"fato":"teste_preservado"}]
	r.servico={"tipo":"consulta","alvo":"galinheiro","ate":145980.0,"feito":false,"pago":25,"minutos":17.5}
	var paid_service: Dictionary=r.servico.duplicate(true)
	var keep: Dictionary={"needs":r.needs.duplicate(true),"rel_player":r.rel_player.duplicate(true),"mem":r.mem.duplicate(true)}
	var helena: Dictionary=st.res.helena
	helena.on_map=true
	helena.pos=Mor.node_pos("venda")+Vector2(0,1)
	var valid_pos: Vector2=helena.pos
	check(Mor._inside_village_building(r.pos),"reprodução do save v4 dentro da parede do consultório")
	Mor.ensure(state)
	check(st.v==5 and not Mor._inside_village_building(r.pos),"migração v5 recupera posição legada em nó externo seguro")
	check(r.path.is_empty() and r.dest=="","rotas antigas são recalculadas sobre o grafo corrigido")
	check(r.needs==keep.needs and r.rel_player==keep.rel_player and r.mem==keep.mem,"migração preserva necessidades, memória e relações")
	check(helena.pos==valid_pos,"posição externa válida é preservada exatamente")
	check(r.servico==paid_service,"migração v4 para v5 preserva serviço pago e progresso exatamente")
	samples.migration={"old":[1964.884,576.277],"new":point(r.pos),"version":st.v}
	for offset in [Vector2.ZERO,Vector2(-1,-1)]:
		var legacy: Dictionary={}
		var data: Dictionary=Mor.ensure(legacy)
		data.v=4
		var at_well: Dictionary=data.res.helena
		at_well.on_map=true
		at_well.pos=Mor.node_pos("v_poco")+Vector2(0,-12)+offset
		at_well.path=[] if offset==Vector2.ZERO else [Mor.node_pos("v_poco")+Vector2(0,-12)]
		Mor.ensure(legacy)
		check(at_well.pos==Mor.node_pos("v_poco"),"migração retira save legado da base do poço, parado ou chegando: "+str(offset))
	var legacy: Dictionary={}
	var data: Dictionary=Mor.ensure(legacy)
	data.v=4
	var at_bench: Dictionary=data.res.tobias
	at_bench.on_map=true
	at_bench.pos=Vector2(837.5,406.9)
	at_bench.path=[Mor.node_pos("r3")]
	var inside: Dictionary=data.res.clara
	inside.on_map=true
	inside.pos=Vector2(1916.19,524.9)
	inside.path=[]
	inside.servico=paid_service.duplicate(true)
	Mor.ensure(legacy)
	check(at_bench.pos==Mor.node_pos("r3_banco_sul"),"migração recupera save sobre o banco cruzado pela diagonal antiga")
	check(inside.pos==Vector2(1916.19,524.9) and inside.servico==paid_service,"migração preserva posição de serviço legítimo interno e pagamento")

func run() -> void:
	negative="--negative-lerp" in OS.get_cmdline_user_args()
	motion_case()
	temporal_case()
	arrival_and_load_case()
	indoor_rest_case()
	model_callback_case()
	migration_case()
	var out: Dictionary={"checks":checks,"failures":failures,"negative":negative,"samples":samples,"engine":Engine.get_version_info().string,"rendered":false}
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report="):
			var f=FileAccess.open(arg.trim_prefix("--report="),FileAccess.WRITE)
			if f!=null: f.store_string(JSON.stringify(out,"\t")+"\n"); f.close()
	print("PF41_RESIDENT_ROUTE_RESULT ",JSON.stringify(out))
	if failures.is_empty(): print("PF41_RESIDENT_ROUTE_OK checks=",checks)
	quit(0 if failures.is_empty() else 1)
