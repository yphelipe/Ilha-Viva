extends RefCounted
## M04 global world: one deterministic clock drives land, garden, freshwater
## and fauna. Presentation reads this state; it never owns the simulation.
const Climate=preload("res://scripts/sim/climate.gd")
const Farm=preload("res://scripts/sim/farm.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Aquatic=preload("res://scripts/aquatic.gd")
const Ecology=preload("res://scripts/sim/ecology.gd")
const SCHEMA=2
const SEED=4801
const START_MINUTE=6*60+30

var state: Dictionary={}
var events: Array=[]
var observed: bool=false

## opts: seed, rain (precipitation multiplier), temp (offset C), cows, rabbits_extra,
## drop (species list to omit), trees (array of [x,y] canopy positions).
static func create(animals: Array,aquatic_initial: Dictionary,beds: Array=[],opts: Dictionary={}) -> Dictionary:
	var seed: int=int(opts.get("seed",SEED))
	var farm=Farm.create(8,7,seed,beds)
	var trees: Array=opts.get("trees",[])
	if not trees.is_empty():
		Ecology.init(farm,trees)
	farm=Farm.step(farm,_climate(farm.world,seed,opts.get("rain",1.0),opts.get("temp",0.0)))
	var aq: Dictionary=aquatic_initial.duplicate(true)
	aq.day=int(farm.world.day)
	var fo: Dictionary=opts.duplicate()
	fo.seed=seed
	return {"schema":SCHEMA,"game":"ilha-viva","milestone":"M05","seed":seed,"minute":float(START_MINUTE),
		"env":{"rain":float(opts.get("rain",1.0)),"temp":float(opts.get("temp",0.0))},
		"farm":farm,"aquatic":aq,"fauna":Fauna.create(animals,fo),"journal":[]}

static func tree_positions(sprites: Array) -> Array:
	var out: Array=[]
	for e in sprites:
		if e.has("tree"):
			out.append([float(e.x),float(e.y)])
	return out

static func _climate(world: Dictionary,seed: int,rain: float,temp: float) -> Dictionary:
	var c=Climate.weather(int(world.day),seed)
	c.rainMm*=rain
	c.tempC+=temp
	return c

func setup(s: Dictionary) -> void:
	state=s

func day() -> int:
	return int(state.farm.world.day)

func climate() -> Dictionary:
	var env: Dictionary=state.get("env",{"rain":1.0,"temp":0.0})
	return _climate(state.farm.world,int(state.seed),env.rain,env.temp)

## Calendar: day 0 = 1 Jan of year 1 (365-day years, as the oracle).
func calendar() -> Dictionary:
	var d: int=day()
	var md: Array=Climate.month_of(d)
	var cl=climate()
	return {"year":d/365+1,"month":md[0],"dom":md[1]+1,"season":Climate.season_index(md[0]),"minute":state.minute,
		"hour":int(state.minute)/60,"min":int(state.minute)%60,"sun":Climate.sun_height(d,state.minute),"weather":cl}

## Hourly air temperature around the daily mean (min near dawn, max mid-afternoon).
func air_temp() -> float:
	var cl=climate()
	return cl.tempC+5.0*sin((state.minute/60.0-9.0)/24.0*TAU)

func advance(minutes: float) -> Array:
	var out: Array=[]
	while minutes>0:
		var step=minf(minutes,1440.0-state.minute)
		Fauna.metabolize(state.fauna,state.farm,step,air_temp())
		state.minute+=step
		minutes-=step
		if state.minute>=1440.0-1e-9:
			out.append_array(end_day())
			state.minute=0.0
	return out

func end_day() -> Array:
	var cl=climate()
	var r=Fauna.daily(state.fauna,state.farm,day(),cl,observed)
	var has_eco: bool=state.farm.has("eco")
	if has_eco:
		Ecology.pre(state.farm,cl)
	var next=Farm.step(state.farm,cl)
	if next.is_empty():
		push_error("Tick de solo rejeitado")
		return []
	if has_eco:
		Ecology.post(next,cl,int(state.seed))
	state.farm=next
	var aq=Aquatic.step(state.aquatic,next.world.last.climate,int(next.world.day))
	if aq.is_empty() or not Aquatic.validate(aq):
		push_error("Tick aquático rejeitado")
	else:
		state.aquatic=aq
	events=r.events
	for e in events:
		state.journal.append("D%d %s" % [day(),e])
	if state.journal.size()>60:
		state.journal=state.journal.slice(state.journal.size()-60)
	return events

func act(kind: String,index: int) -> Dictionary:
	var r=Farm.act(state.farm,kind,index)
	if r.ok:
		state.farm=r.farm
	return r

## Integrated balance: land + garden + fauna, with fauna exchanges added.
func report() -> Dictionary:
	var land=Farm.report(state.farm)
	var ex=Fauna.soil_exchange(state.fauna)
	var fauna=Fauna.report(state.fauna)
	var aq=Aquatic.report(state.aquatic)
	return {"landResidualC":land.residualC-ex.C,"landResidualN":land.residualN-ex.N,"faunaResidualC":fauna.residualC,
		"faunaResidualN":fauna.residualN,"counts":fauna.counts,"minDO":aq.minDO,"stored":land.storedCarbonKg,
		"boundaries":fauna.boundaries,"plantC":Ecology.plant_total(state.farm),"npp":float(state.farm.get("eco",{}).get("npp",0.0)),
		"tankMm":state.farm.world.steward.tankMm if state.farm.world.get("steward") is Dictionary else 0.0}

func validate() -> String:
	var v=Farm.validate(state.farm)
	if v!="":
		return "farm: "+v
	v=Fauna.validate(state.fauna)
	if v!="":
		return "fauna: "+v
	if not Aquatic.validate(state.aquatic):
		return "aquatic"
	var r=report()
	if absf(r.landResidualC)>1e-6 or absf(r.landResidualN)>1e-6:
		return "land balance %s %s" % [r.landResidualC,r.landResidualN]
	return ""

## Stream water to the cistern: a transfer between two explicit stocks.
## The reach records it as outflow, so the freshwater ledger stays closed.
func collect_stream(y: float) -> Dictionary:
	var st=state.farm.world.get("steward")
	if not st is Dictionary:
		return {"ok":false,"message":"Cisterna indisponível."}
	var cl=climate()
	if cl.tempC<=0:
		return {"ok":false,"message":"O córrego está congelado."}
	var reaches: Array=state.aquatic.reaches
	var r: Dictionary=reaches[mini(reaches.size()-1,int(floor(y/112.0)))]
	var liters=minf(minf(40.0,(4.0-st.tankMm)*100.0),r.water*0.01)
	if liters<=1e-6:
		return {"ok":false,"message":"Cisterna cheia." if st.tankMm>=4.0-1e-9 else "Pouca água neste trecho."}
	var frac: float=liters/r.water
	var ox: float=r.oxygen*frac
	var mn: float=r.minN*frac
	r.water-=liters
	r.oxygen-=ox
	r.minN-=mn
	state.aquatic.ledger.waterOut+=liters
	state.aquatic.ledger.oxygenOut+=ox
	state.aquatic.ledger.nitrogenOut+=mn
	st.tankMm+=liters/100.0
	state.farm.garden.collectedWaterL=float(state.farm.garden.get("collectedWaterL",0.0))+liters
	return {"ok":true,"message":"Balde cheio: %d L levados à cisterna." % roundi(liters)}
