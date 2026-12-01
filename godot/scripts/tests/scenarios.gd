extends RefCounted
## Multi-year ecological scenarios (seeds, climate, stocking). Shared by tests and
## the diagnostic script. Everything runs headless on the real WorldSim.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")

static func make(opts: Dictionary):
	var field=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	var aq=JSON.parse_string(FileAccess.get_file_as_string("res://data/aquatic_fixture.json"))
	var garden: Array=[]
	for k in field.garden:
		garden.append(int(k))
	garden.sort()
	var o=opts.duplicate()
	o.trees=WorldSim.tree_positions(field.sprites)
	var w=WorldSim.new()
	w.setup(WorldSim.create(field.animals,aq.initial,garden,o))
	return w

## Returns metrics of a run of `years` simulated years.
static func run(opts: Dictionary,years: int) -> Dictionary:
	var w=make(opts)
	var m={"plant_min":1e9,"plant_end":0.0,"rabbit_min":999,"rabbit_max":0,"rabbit_zero_days":0,"fox_days":0,
		"max_land":0.0,"max_fauna":0.0,"valid":"","cow_alive":0,"plant_series":[]}
	var days: int=years*365
	var first_year_min=1e9
	for d in range(days):
		w.advance(1440.0)
		var r=w.report()
		m.plant_min=minf(m.plant_min,r.plantC)
		var rb: int=int(r.counts.get("rabbit",0))
		m.rabbit_min=mini(m.rabbit_min,rb)
		m.rabbit_max=maxi(m.rabbit_max,rb)
		if rb==0:
			m.rabbit_zero_days+=1
		if int(r.counts.get("fox",0))>0:
			m.fox_days+=1
		m.max_land=maxf(m.max_land,maxf(absf(r.landResidualC),absf(r.landResidualN)))
		m.max_fauna=maxf(m.max_fauna,maxf(absf(r.faunaResidualC),absf(r.faunaResidualN)))
		if d%90==89:
			m.plant_series.append(snappedf(r.plantC,1.0))
			var v=w.validate()
			if v!="" and m.valid=="":
				m.valid="dia %d: %s" % [d,v]
	var f=w.state.fauna
	var r2=w.report()
	m.plant_end=r2.plantC
	m.cow_alive=Fauna.alive_of(f,"cow").size()
	m.births=f.births
	m.kills=f.kills
	m.immigrants=f.immigrants
	m.emigrants=f.emigrants
	m.deaths=f.deaths
	m.dependence=Fauna.dependence(f)
	m.boundaries=r2.boundaries
	m.eco=w.state.farm.get("eco",{}).get("ledger",{})
	m.world=w
	return m
