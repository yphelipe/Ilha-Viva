extends SceneTree
## PF39: same elapsed game minutes must produce the same resident/visitor pose.
## Uses production presentation loops with isolated geometry and no generated art.
const Mor=preload("res://scripts/sim/moradores.gd")
const Scenarios=preload("res://scripts/tests/scenarios.gd")

class SimStub extends RefCounted:
	var state: Dictionary={}

class WorldStub extends Node2D:
	var sim=SimStub.new()
	var hero=null
	var rate: float=1.0
	var halted: bool=false
	func time_scale() -> float: return rate
	func world_minutes(delta: float) -> float: return 0.0 if halted else delta*rate
	func sala_do_morador(_id: String) -> Dictionary: return {}

class Resident extends "res://scripts/npc.gd":
	var shown: String=""
	var shown_index: int=0
	func _frame(act: String,index: int) -> void:
		shown=act
		shown_index=index

class Visitor extends "res://scripts/visitante.gd":
	var shown: String=""
	func _show(act: String,_direction: String) -> void: shown=act

class ClockVale extends "res://scripts/vale.gd":
	func _ready() -> void:
		set_process(false)
		set_physics_process(false)
	func resident_world() -> Dictionary:
		return {"day":int(sim.state.farm.world.day),"hour":float(sim.state.minute)/60.0,"month":3,"rain":0.0,"temp":18.0,"fatos":[],"clima":"seco"}
	func _say(_text: String) -> void: pass

var checks: int=0
var failures: Array=[]
var results: Dictionary={}

func check(value: bool,label: String) -> void:
	checks+=1
	if not value:
		failures.append(label)
		push_error("FALHA: "+label)

func _init() -> void:
	run.call_deferred()

func resident(world: WorldStub,working: bool=false) -> Resident:
	var n=Resident.new()
	n.vale=world
	n.rid="helena"
	n.data={"trabalho":"loja"}
	var frames: Array=[]
	for i in range(8): frames.append({"cyc":24.0,"id":str(i)})
	n.body={"atlas":{"walk":{"right":frames,"left":frames,"up":frames,"down":frames},"work":{"down":frames}}}
	n.name_label=Label.new()
	n.add_child(n.name_label)
	world.add_child(n)
	n.set_process(false)
	var r: Dictionary=Mor.ensure(world.sim.state).res[n.rid]
	r.on_map=true
	r.act="trabalhar" if working else "ir_trabalhar"
	r.pos=Vector2.ZERO if working else Vector2(48,0)
	return n

func visitor(world: WorldStub,foraging: bool=false) -> Visitor:
	var n=Visitor.new()
	n.vale=world
	n.sp="deer"
	n.atlas={"acts":{"walk":{},"graze":{},"rest":{}}}
	n.sprite=Sprite2D.new()
	n.add_child(n.sprite)
	n.target=Vector2(1000,0)
	n.exit_pt=Vector2(2000,0)
	n.speed=22.0
	n.stay=1.0
	n.skittish=false
	n.state="forage" if foraging else "enter"
	world.add_child(n)
	n.set_process(false)
	return n

func sample(rate: float,kind: String) -> Dictionary:
	var world=WorldStub.new()
	world.rate=rate
	root.add_child(world)
	var n=resident(world,kind=="work") if kind in ["resident","work"] else visitor(world,kind=="forage")
	for i in range(roundi(360.0/rate)): n._process(1.0/60.0)
	var out: Dictionary={"x":n.position.x,"phase":n.phase}
	if kind in ["resident","work"]:
		out["work_t"]=n.work_t
		out["shown"]=n.shown
		out["frame"]=n.shown_index
	else:
		out["state"]=n.state
		out["state_minutes"]=n.t_state
	world.free()
	return out

func model_sample(rate: float,midnight: bool=false) -> Dictionary:
	var v=ClockVale.new()
	root.add_child(v)
	v.sim=Scenarios.make({"profile":"campaign"})
	v.npcs={"helena":true}
	v.booting=false
	var initial_day: int=int(v.sim.state.farm.world.day)
	var start: float=float(initial_day)*1440.0+(1438.0 if midnight else 480.0)
	v.npc_acc=start
	var minutes: float=4.0 if midnight else 12.0
	for i in range(roundi(minutes*60.0/rate)):
		var now: float=start+float(i+1)*rate/60.0
		v.sim.state.farm.world.day=int(floor(now/1440.0))
		v.sim.state.minute=fposmod(now,1440.0)
		v._step_residents(1.0/60.0)
	var remainder: float=start+minutes+0.5
	v.sim.state.farm.world.day=int(floor(remainder/1440.0))
	v.sim.state.minute=fposmod(remainder,1440.0)
	v._step_residents(0.5/rate)
	var out: Dictionary={"residents":JSON.stringify(Mor.ensure(v.sim.state)),"elapsed":v.npc_acc-start,"remainder":remainder-v.npc_acc}
	v.free()
	return out

func run() -> void:
	for kind in ["resident","work","visitor","forage"]:
		var baseline: Dictionary=sample(1.0,kind)
		results[kind]={"1":baseline}
		for rate in [10.0,60.0]:
			var other: Dictionary=sample(rate,kind)
			results[kind][str(int(rate))]=other
			check(absf(float(other.x)-float(baseline.x))<0.01,"%s: posição equivalente em %dx" % [kind,int(rate)])
			check(absf(float(other.phase)-float(baseline.phase))<0.0001,"%s: fase por distância equivalente em %dx" % [kind,int(rate)])
			if kind=="work":
				check(absf(float(other.work_t)-float(baseline.work_t))<0.0001,"trabalho usa minutos em %dx" % int(rate))
				check(other.frame==baseline.frame,"quadro de trabalho equivalente em %dx" % int(rate))
			if kind=="forage":
				check(other.state==baseline.state,"transição de visita equivalente em %dx" % int(rate))
				check(absf(float(other.state_minutes)-float(baseline.state_minutes))<0.0001,"duração da visita equivalente em %dx" % int(rate))
	for midnight in [false,true]:
		var base: Dictionary=model_sample(1.0,midnight)
		for rate in [10.0,60.0]:
			var other: Dictionary=model_sample(rate,midnight)
			check(other.residents==base.residents,"modelo de moradores independente do ritmo %dx, meia-noite=%s" % [int(rate),str(midnight)])
			check(is_equal_approx(float(other.remainder),0.5),"modelo conserva meio minuto pendente %dx" % int(rate))
	var paused_world=WorldStub.new()
	root.add_child(paused_world)
	paused_world.halted=true
	var nr=resident(paused_world)
	var nv=visitor(paused_world)
	for i in range(10):
		nr._process(0.1)
		nv._process(0.1)
	check(nr.position==Vector2.ZERO and is_zero_approx(nr.phase),"pausa mantém posição e passada do morador")
	check(nv.position==Vector2.ZERO and is_zero_approx(nv.t_state),"pausa mantém posição e duração do visitante")
	paused_world.free()
	var switch_world=WorldStub.new()
	root.add_child(switch_world)
	var switched=visitor(switch_world)
	for rate in [1.0,10.0,60.0]:
		switch_world.rate=rate
		for i in range(roundi(120.0/rate)): switched._process(1.0/60.0)
	check(absf(switched.position.x-float(results.visitor["1"].x))<0.01,"trocar velocidade preserva distância acumulada")
	check(absf(switched.phase-float(results.visitor["1"].phase))<0.0001,"trocar velocidade preserva passada")
	switch_world.free()
	var v=ClockVale.new()
	root.add_child(v)
	check(v.has_method("world_minutes"),"Vale fornece contrato comum de minutos")
	if v.has_method("world_minutes"):
		v.booting=false
		v.title_open=false
		for i in range(3):
			v.speed_index=i
			check(is_equal_approx(v.world_minutes(0.1),0.1*float(v.SPEEDS[i])),"Vale usa multiplicador %d" % i)
		v.title_open=true
		check(is_zero_approx(v.world_minutes(1.0)),"título pausa minutos do mundo")
		v.title_open=false
		v.booting=true
		check(is_zero_approx(v.world_minutes(1.0)),"carregamento pausa minutos do mundo")
		v.booting=false
		v.smoke=true
		check(v.world_minutes(1.0)>0.0,"QA com relógio dirigido conserva avanço dos atores")
	v.free()
	print("PF39_NPC_TIME ",JSON.stringify({"checks":checks,"failures":failures,"samples":results}))
	if failures.is_empty(): print("PF39_NPC_TIME_OK")
	quit(0 if failures.is_empty() else 1)
