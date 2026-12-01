extends RefCounted
## M05 integrated world tests: multi-year autonomy under varied seeds, climate,
## stocking and grazing pressure; mass balance; boundary classification;
## determinism, save/load, adulteration and real-time feeding.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")

## name -> [opts, years]
const MATRIX={
	"base":[{},6],
	"semente17":[{"seed":17},5],
	"semente903":[{"seed":903},5],
	"seca":[{"rain":0.55},5],
	"umida":[{"rain":1.4},4],
	"quente":[{"temp":2.5},4],
	"fria":[{"temp":-2.5},4],
	"sem_vaca":[{"cows":0},4],
	"duas_vacas":[{"cows":2},4],
	"coelhos+8":[{"rabbits_extra":8},4],
	"superpastejo":[{"cows":3,"rabbits_extra":10,"rain":0.7},4],
}

static func run(t) -> Dictionary:
	var out={}
	var scen={}
	for name in MATRIX:
		var spec: Array=MATRIX[name]
		var m=S.run(spec[0],int(spec[1]))
		var days: int=int(spec[1])*365
		scen[name]={"years":spec[1],"plant_min":snappedf(m.plant_min,1.0),"plant_end":snappedf(m.plant_end,1.0),
			"rabbit":[m.rabbit_min,m.rabbit_max],"rabbit_zero_pct":snappedf(100.0*m.rabbit_zero_days/days,0.1),
			"fox_pct":snappedf(100.0*m.fox_days/days,0.1),"births":m.births,"kills":m.kills,"deaths":m.deaths,
			"imm":m.immigrants,"emi":m.emigrants,"land_res":m.max_land,"fauna_res":m.max_fauna,
			"cow_dep":m.dependence.get("cow",{}).get("external",0.0),"fox_dep":m.dependence.get("fox",{}).get("external",0.0),
			"rabbit_dep":m.dependence.get("rabbit",{}).get("external",0.0)}
		t.check(m.valid=="","%s: validação %s" % [name,m.valid])
		t.check(m.max_land<1e-6 and m.max_fauna<1e-6,"%s: balanço não fecha (%s, %s)" % [name,m.max_land,m.max_fauna])
		var floor_c: float=60.0 if name=="superpastejo" else 150.0
		t.check(m.plant_min>floor_c,"%s: biomassa colapsou (%s kg C)" % [name,m.plant_min])
		t.check(m.plant_end>floor_c*1.5,"%s: biomassa final baixa (%s)" % [name,m.plant_end])
		t.check(m.boundaries.artificialC==0.0,"%s: compensação artificial" % name)
		t.check(m.fox_days>0.85*days,"%s: raposa ausente do território" % name)
		t.check(m.rabbit_max<=70,"%s: explosão de coelhos %d" % [name,m.rabbit_max])
		if name!="superpastejo":
			t.check(m.rabbit_zero_days<0.25*days,"%s: coelhos ausentes %d dias" % [name,m.rabbit_zero_days])
		for wild in ["rabbit","fox","squirrel","cardinal"]:
			var d: Dictionary=m.dependence.get(wild,{})
			t.check(float(d.get("purchased",0.0))==0.0,"%s: %s recebeu ração comprada" % [name,wild])
	out.scenarios=scen
	# Determinism and save round trip (200 days, then 200 more from the loaded copy).
	var a=S.make({})
	var b=S.make({})
	for d in range(200):
		a.advance(1440.0)
		b.advance(1440.0)
	var raw=Save.encode(a.state)
	var dec=Save.decode(raw)
	t.check(dec.has("state"),"save não decodificou: "+str(dec.get("error","")))
	var c=WorldSim.new()
	c.setup(dec.get("state",{}))
	for d in range(200):
		b.advance(1440.0)
		if dec.has("state"):
			c.advance(1440.0)
	var diff=deep_diff(b.state,c.state,"")
	t.check(diff=="","save/load altera a evolução determinística em "+diff)
	out.save_bytes=raw.length()
	out.roundtrip_identical=diff==""
	var env=JSON.parse_string(raw)
	var tampered: Dictionary=dec.get("state",{}).duplicate(true)
	tampered.farm.garden.stock.cropC=99.0
	env.payload=Marshalls.raw_to_base64(var_to_bytes(tampered))
	t.check(Save.decode(JSON.stringify(env)).has("error"),"save adulterado (checksum) aceito")
	env.sha256=env.payload.sha256_text()
	t.check(Save.decode(JSON.stringify(env)).has("error"),"save adulterado (balanço) aceito")
	# Real-time feeding moves real stock (rabbit grazes its cell).
	var e=S.make({})
	var rabbit=null
	for an in e.state.fauna.animals:
		if an.kind=="rabbit":
			rabbit=an
			break
	var soil=e.state.farm.world.cells[Fauna.cell_at(rabbit.x,rabbit.y)].soil
	var before: float=soil.plantC
	rabbit.fedToday=0.0
	var got=Fauna.feed(e.state.fauna,e.state.farm,rabbit,60.0)
	t.check(got>0 and soil.plantC<before,"pastejo em tempo real não retirou biomassa")
	t.check(e.validate()=="","balanço após pastejo em tempo real")
	# Pasture residual floor: a cow cannot graze a cell below its stubble floor.
	var cow=null
	for an in e.state.fauna.animals:
		if an.kind=="cow":
			cow=an
	var cs=e.state.farm.world.cells[Fauna.cell_at(cow.x,cow.y)].soil
	for i in range(60):
		cow.fedToday=0.0
		Fauna.feed(e.state.fauna,e.state.farm,cow,300.0)
	t.check(cs.plantC>=Fauna.SPECIES.cow.diet[0][2]-1e-9,"vaca pastou abaixo do resíduo mínimo: %s" % cs.plantC)
	# Regeneration: a cell grazed bare must recover from its seed bank without magic.
	var r=S.make({})
	var cell: int=Fauna.cell_at(300.0,300.0)
	var rs=r.state.farm.world.cells[cell].soil
	var seeded: float=rs.gseedC+rs.seedC
	var lost: float=rs.plantC
	rs.plantC=0.0
	rs.grassCarbon=0.0
	rs.legumeCarbon=0.0
	rs.litterC+=lost
	rs.litterN+=rs.plantN
	rs.plantN=0.0
	rs.grassNitrogen=0.0
	rs.legumeNitrogen=0.0
	for d in range(240):
		r.advance(1440.0)
	var after: float=r.state.farm.world.cells[cell].soil.plantC
	t.check(seeded>0 and after>0.02,"célula pastada até zero não regenerou: %s" % after)
	out.regeneration_plantC_after_240d=snappedf(after,0.001)
	return out

static func deep_diff(a,b,path: String) -> String:
	if (a is float or a is int) and (b is float or b is int):
		return "" if float(a)==float(b) else path+" %s!=%s" % [a,b]
	if typeof(a)!=typeof(b):
		return path+" tipo"
	if a is Dictionary:
		if a.size()!=b.size():
			return path+" chaves"
		for k in a:
			if not b.has(k):
				return path+"."+str(k)+" ausente"
			var d=deep_diff(a[k],b[k],path+"."+str(k))
			if d!="":
				return d
		return ""
	if a is Array:
		if a.size()!=b.size():
			return path+" tamanho"
		for i in range(a.size()):
			var d=deep_diff(a[i],b[i],path+"["+str(i)+"]")
			if d!="":
				return d
		return ""
	return "" if a==b else path+" valor"
