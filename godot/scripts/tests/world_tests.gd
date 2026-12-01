extends RefCounted
## M04 integrated world tests: multi-year autonomy, balances, determinism, saves.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Save=preload("res://scripts/sim/save_store.gd")

static func _new_world() -> Object:
	var field=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	var aq=JSON.parse_string(FileAccess.get_file_as_string("res://data/aquatic_fixture.json"))
	var w=WorldSim.new()
	w.setup(WorldSim.create(field.animals,aq.initial))
	return w

static func run(t) -> Dictionary:
	var out={}
	# 1. Five autonomous years (LOD only, no player), checked every 30 days.
	var w=_new_world()
	var series: Array=[]
	var max_land=0.0
	var max_fauna=0.0
	var rabbit_zero_days=0
	var fox_days=0
	var min_r=999
	var max_r=0
	for d in range(1825):
		w.advance(1440.0)
		var r=w.report()
		var rabbits: int=int(r.counts.get("rabbit",0))
		min_r=mini(min_r,rabbits)
		max_r=maxi(max_r,rabbits)
		if rabbits==0:
			rabbit_zero_days+=1
		if int(r.counts.get("fox",0))>0:
			fox_days+=1
		max_land=maxf(max_land,maxf(absf(r.landResidualC),absf(r.landResidualN)))
		max_fauna=maxf(max_fauna,maxf(absf(r.faunaResidualC),absf(r.faunaResidualN)))
		if d%30==0:
			var v=w.validate()
			t.check(v=="","validação mundo dia %d: %s" % [d,v])
			if v!="":
				break
			series.append([w.day(),rabbits,int(r.counts.get("fox",0)),snappedf(r.minDO,0.01),snappedf(_plant_total(w),0.1)])
	var f=w.state.fauna
	out.years=5
	out.series_every_30d=series
	out.rabbits_min=min_r
	out.rabbits_max=max_r
	out.rabbit_zero_days=rabbit_zero_days
	out.fox_present_days=fox_days
	out.births=f.births
	out.conceptions=f.conceptions
	out.kills=f.kills
	out.attempts=f.attempts
	out.deaths=f.deaths
	out.immigrants=f.immigrants
	out.emigrants=f.emigrants
	out.max_land_residual=max_land
	out.max_fauna_residual=max_fauna
	t.check(max_land<1e-6,"balanço terrestre integrado não fecha: "+str(max_land))
	t.check(max_fauna<1e-6,"balanço da fauna não fecha: "+str(max_fauna))
	t.check(int(f.births)>0 and int(f.conceptions)>0,"coelhos não reproduziram em 5 anos")
	t.check(rabbit_zero_days<365,"coelhos ausentes por mais de um ano")
	t.check(fox_days>365*4,"raposa sem território por tempo excessivo")
	t.check(max_r<=40,"explosão populacional de coelhos: "+str(max_r))
	# 2. Determinism and 3. save round trip.
	var a=_new_world()
	var b=_new_world()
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
	a=null
	var diff=deep_diff(b.state,c.state,"")
	t.check(diff=="","save/load altera a evolução determinística em "+diff)
	out.save_bytes=raw.length()
	out.roundtrip_identical=diff==""
	# 4. Corrupted save must be rejected.
	var env=JSON.parse_string(raw)
	var tampered: Dictionary=dec.get("state",{}).duplicate(true)
	tampered.farm.garden.stock.cropC=99.0
	env.payload=Marshalls.raw_to_base64(var_to_bytes(tampered))
	t.check(Save.decode(JSON.stringify(env)).has("error"),"save adulterado (checksum) aceito")
	env.sha256=env.payload.sha256_text()
	t.check(Save.decode(JSON.stringify(env)).has("error"),"save adulterado (balanço) aceito")
	# 5. Real-time feeding moves real stock (rabbit grazes its cell).
	var e=_new_world()
	var rabbit=null
	for an in e.state.fauna.animals:
		if an.kind=="rabbit":
			rabbit=an
			break
	var soil=e.state.farm.world.cells[int(floor(rabbit.y/112.0))*8+int(floor(rabbit.x/192.0))].soil
	var before: float=soil.plantC
	rabbit.fedToday=0.0
	var got=preload("res://scripts/sim/fauna_eco.gd").feed(e.state.fauna,e.state.farm,rabbit,60.0)
	t.check(got>0 and soil.plantC<before,"pastejo em tempo real não retirou biomassa")
	t.check(e.validate()=="","balanço após pastejo em tempo real")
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

static func _plant_total(w) -> float:
	var t=0.0
	for c in w.state.farm.world.cells:
		t+=c.soil.plantC*100.0
	return t
