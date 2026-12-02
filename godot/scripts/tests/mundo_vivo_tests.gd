extends SceneTree
## M09: the living world with NO player input: godot --headless --path godot -s res://scripts/tests/mundo_vivo_tests.gd
## 60 simulated days of ecology + campaign + residents; determinism; save/load mid-run; CPU budget of the resident model; balances.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
const Save=preload("res://scripts/sim/save_store.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

## One simulated day, residents integrated in 5-minute slices exactly like the scene does (clock-driven, not frame-driven).
func day(w,max_jump: Array) -> void:
	var d0: int=int(w.state.farm.world.day)
	for h in range(24*12):
		w.advance(5.0)
		var cal=w.calendar()
		var wd: Dictionary=Mor.world_from_state(w.state,float(cal.hour)+float(cal.min)/60.0,float(cal.weather.rainMm),float(cal.weather.tempC))
		wd["month"]=int(cal.month)
		var before: Dictionary={}
		for id in w.state.moradores.res:
			before[id]=w.state.moradores.res[id].pos
		Mor.step(w.state,5.0,wd)
		for id in w.state.moradores.res:
			var r: Dictionary=w.state.moradores.res[id]
			max_jump[0]=maxf(max_jump[0],r.pos.distance_to(before[id])-float(Mor.defs().velocidade_px_min)*5.0)

func _init() -> void:
	var w=make()
	Mor.ensure(w.state)
	var mj=[0.0]
	var t0=Time.get_ticks_usec()
	var steps_us=0
	var on_map_days: Dictionary={}
	var known_total=0
	for d in range(60):
		day(w,mj)
		for id in w.state.moradores.res:
			if w.state.moradores.res[id].trace.size()>0:
				on_map_days[id]=int(on_map_days.get(id,0))+1
	var total_ms: float=float(Time.get_ticks_usec()-t0)/1000.0
	check(mj[0]<=0.01,"sem teleporte em 60 dias (excesso %.2f px)" % mj[0])
	check(w.validate()=="","mundo válido após 60 dias: "+w.validate())
	check(Mor.validate(w.state)=="","moradores válidos após 60 dias")
	for id in w.state.moradores.res:
		var r: Dictionary=w.state.moradores.res[id]
		check(r.trace.size()>=5,"%s tem rastro de decisões (%d)" % [id,r.trace.size()])
		check(r.needs.energia>=0.0 and r.needs.energia<=1.0 and r.needs.social>=0.0 and r.needs.social<=1.0,"necessidades de %s na faixa" % id)
		check(r.pos.x>=0.0 and r.pos.x<=3076.0 and r.pos.y>=0.0 and r.pos.y<=790.0,"%s dentro do mapa" % id)
		known_total+=r.know.size()
	var gossip: int=int(w.state.moradores.get("n_conversas",0))
	check(gossip>=1,"conversas independentes do jogador ocorreram sozinhas (%d no log)" % gossip)
	var rp=w.report()
	check(absf(rp.landResidualC)<1e-6 and absf(rp.landResidualN)<1e-6,"balanço terrestre após 60 dias sem jogador")
	check(absf(rp.faunaResidualC)<1e-6 and absf(rp.faunaResidualN)<1e-6,"balanço da fauna após 60 dias sem jogador")
	# CPU budget of the resident model: one simulated day (288 slices x 3 residents) must stay far below one frame budget per slice
	var wd: Dictionary=Mor.world_from_state(w.state,10.0,0.0,15.0)
	var tm=Time.get_ticks_usec()
	for i in range(288):
		wd.hour=fposmod(float(i)*5.0/60.0,24.0)
		Mor.step(w.state,5.0,wd)
	var per_slice_us: float=float(Time.get_ticks_usec()-tm)/288.0
	check(per_slice_us<2500.0,"modelo dos moradores: %.0f µs por fatia de 5 min (orçamento 2.500)" % per_slice_us)
	# determinism + save/load in the middle of the run
	var a=make()
	var b=make()
	Mor.ensure(a.state)
	Mor.ensure(b.state)
	var j1=[0.0]
	var j2=[0.0]
	for d in range(6):
		day(a,j1)
		day(b,j2)
	check(WT.deep_diff(a.state.moradores,b.state.moradores,"")=="","mesma semente, mesma evolução dos moradores: "+WT.deep_diff(a.state.moradores,b.state.moradores,""))
	var dec=Save.decode(Save.encode(a.state))
	check(dec.has("state"),"save no meio da simulação: "+str(dec.get("error")))
	var c2=WorldSim.new()
	c2.setup(dec.get("state",{}))
	var j3=[0.0]
	for d in range(4):
		day(a,j1)
		day(c2,j3)
	var dd: String=WT.deep_diff(a.state.moradores,c2.state.moradores,"")
	check(dd=="","após carregar, os moradores evoluem de forma idêntica: "+dd)
	check(WT.deep_diff(a.state.farm.campaign,c2.state.farm.campaign,"")=="","após carregar, a campanha evolui de forma idêntica")
	# M09.2: corpos próprios dos moradores (PixelLab): conjunto completo, texturas carregáveis, escala coerente com o protagonista
	var mc=JSON.parse_string(FileAccess.get_file_as_string("res://data/moradores_corpos.json"))
	check(mc is Dictionary and mc.get("bodies",{}).size()==3,"conjunto de corpos dos 3 moradores presente")
	for rid in ["helena","tobias","clara"]:
		var bd: Dictionary=mc.get("bodies",{}).get(rid,{})
		for dname in ["right","left","down","up"]:
			check(bd.get("atlas",{}).get("walk",{}).get(dname,[]).size()==8,"%s anda em %s com 8 quadros" % [rid,dname])
			check(bd.get("atlas",{}).get("idle",{}).get(dname,[]).size()==1,"%s tem repouso em %s" % [rid,dname])
		check(bd.get("atlas",{}).has("work") and not bd.atlas.work.is_empty(),"%s tem clipe de ofício (trabalhar/atender/examinar)" % rid)
		for wdir in bd.get("atlas",{}).get("work",{}):
			check(bd.atlas.work[wdir].size()>=8,"%s: clipe de ofício em %s com ao menos 8 quadros" % [rid,wdir])
		for fid in bd.get("images",{}):
			var tx=load("res://data/"+str(bd.images[fid]))
			check(tx is Texture2D,"textura carregável: "+str(fid))
			if tx is Texture2D:
				check(tx.get_height()>=30 and tx.get_height()<=48,"altura coerente com o protagonista: %s (%d)" % [fid,tx.get_height()])
				break
	notes={"dias":60,"ms_total":snappedf(total_ms,1.0),"us_por_fatia":snappedf(per_slice_us,1.0),"fatos_conhecidos":known_total,"conversas":gossip}
	print("M09_MUNDO_VIVO ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M09_MUNDO_VIVO_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
