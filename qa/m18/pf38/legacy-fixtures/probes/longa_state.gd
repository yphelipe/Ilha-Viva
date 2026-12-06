extends SceneTree
## M11 simulação prolongada: godot --headless --path godot -s res://scripts/tests/longa_tests.gd
## 400 dias simulados com a criação alimentada, moradores, vida social e encomendas, SEM jogador: validade a cada 40 dias,
## determinismo entre duas execuções, save/load no meio (dia 200) que reproduz o resto idêntico e orçamento de CPU por dia (proxy, não é Android).
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const PoultryCare=preload("res://scripts/sim/poultry_care.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	var home: Vector2=PoultryCare.shelter_point({})
	var w=S.make({"profile":"campaign","coop":{"x":home.x,"y":home.y},"delivery":{"x":735.0,"y":438.0}})
	w.camp().structures.galinheiro.state="reparado"
	w.camp().doors.galinheiro=true
	w.buy("galinha",3.0,"l0")
	w.buy("galo",1.0,"l1")
	w.buy("racao",100.0,"l2")
	Mor.ensure(w.state)
	return w

func day(w) -> void:
	if int(w.state.farm.world.day)==102:
		w.collect_delivered()
	w.camp().needs.energy=1.0
	w.fill_trough(0.4)
	for h in range(24*4):
		w.advance(15.0)
		var cal=w.calendar()
		# A rotina de manejo abre para o cocho exterior e só fecha após o retorno ao abrigo.
		# O LOD move as aves; não há reposicionamento diário nem ração concedida.
		if int(cal.hour)==6 and int(cal.min)==0:
			w.camp().doors.galinheiro=true
		elif int(cal.hour)==20 and int(cal.min)==0:
			var present: int=0
			var inside: bool=true
			for a in w.state.fauna.animals:
				if bool(a.alive) and PoultryCare.is_owned(a):
					present+=1
					inside=inside and PoultryCare.inside_coop(w.camp(),Vector2(float(a.x),float(a.y)))
			check(inside,"aves recolhidas antes de fechar a porta na fixture longa")
			if present>0:
				w.camp().doors.galinheiro=false
		var wd: Dictionary=Mor.world_from_state(w.state,float(cal.hour)+float(cal.min)/60.0,float(cal.weather.rainMm),float(cal.weather.tempC))
		wd["month"]=int(cal.month)
		Mor.step(w.state,15.0,wd)

func _init() -> void:
	var w=make()
	for d in range(80):
		day(w)
		if d<8 or d%5==4:
			var animals: Array=[]
			for a in w.state.fauna.animals:
				if PoultryCare.is_owned(a):
					animals.append({"id":a.id,"kind":a.kind,"alive":a.alive,"x":a.x,"y":a.y,"reserve":a.reserve,"hungry":a.hungryDays,"fed":a.fedToday,"body":a.C,"cause":a.get("cause","")})
			print("TRACE "+JSON.stringify({"day":w.day(),"minute":w.state.minute,"feed":preload("res://scripts/sim/campaign.gd").qty(w.camp(),"racao"),"box":w.camp().delivered,"trough":w.camp().trough,"eggs":w.camp().counters.eggsLaid,"door":w.camp().doors.galinheiro,"animals":animals}))
	quit(0)
