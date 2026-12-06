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
	var a=make()
	var b=make()
	var t0: int=Time.get_ticks_usec()
	var saved=null
	for d in range(400):
		day(a)
		day(b)
		if d==199:
			saved=Save.encode(a.state)
		if d%40==39:
			check(a.validate()=="","dia %d: validação %s" % [d,a.validate()])
			check(Mor.validate(a.state)=="","dia %d: moradores %s" % [d,Mor.validate(a.state)])
	var ms_day: float=float(Time.get_ticks_usec()-t0)/1000.0/800.0
	notes["ms_por_dia_simulado"]=snappedf(ms_day,0.1)
	check(ms_day<200.0,"orçamento de CPU: %.1f ms por dia simulado (limite de teste 200)" % ms_day)
	check(WT.deep_diff(a.state.moradores,b.state.moradores,"")=="","dois mundos iguais: moradores")
	check(WT.deep_diff(a.state.fauna,b.state.fauna,"")=="","dois mundos iguais: fauna")
	var r=a.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.faunaResidualC)<1e-6 and absf(r.faunaResidualN)<1e-6,"balanços após 400 dias: terra %s fauna %s/%s" % [r.landResidualC,r.faunaResidualC,r.faunaResidualN])
	# save/load in the middle: the restored world must follow the same future
	var dec=Save.decode(saved)
	check(dec.has("state"),"save do dia 200 decodifica")
	if dec.has("state"):
		var c=WorldSim.new()
		c.setup(dec.state)
		for d in range(200,400):
			day(c)
		check(WT.deep_diff(a.state.moradores,c.state.moradores,"")=="","carregado no dia 200, os moradores chegam iguais ao dia 400")
		check(WT.deep_diff(a.state.farm.campaign,c.state.farm.campaign,"")=="","carregado no dia 200, a campanha chega igual ao dia 400")
	var chicks: int=int(a.camp().counters.get("chicks",0))
	notes["pintinhos_400d"]=chicks
	notes["encomendas_entregues"]=int(a.state.moradores.get("enc",{}).get("entregues",0))
	notes["encomendas_expiradas"]=int(a.state.moradores.get("enc",{}).get("expiradas",0))
	notes["eventos_sociais"]=int(a.state.moradores.get("n_social",0))
	notes["ovos_postos"]=int(a.camp().counters.eggsLaid)
	check(int(a.camp().counters.eggsLaid)>50,"as galinhas alimentadas botam ovos ao longo de 400 dias (%d)" % int(a.camp().counters.eggsLaid))
	check(int(a.state.moradores.get("n_social",0))>=5,"vida social acontece sem o jogador")
	check(int(a.state.moradores.get("enc",{}).get("expiradas",0))>=1,"encomendas surgem e expiram sozinhas sem punir")
	print("M11_LONGA ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M11_LONGA_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
