extends RefCounted
## Native port of the Campo 20 land chain: us_soil_cell.stepSoil, us_world
## hydrology routing, us_microbiology fertility factors and us_flora grouped
## vegetation. Units: water mm; C/N kg m-2 per 10 m cell. Parameters are the
## same illustrative prototype values as the oracle (not field calibrated).
const Climate=preload("res://scripts/sim/climate.gd")
const SOIL_KEYS=["water","snow","plantC","plantN","litterC","litterN","microbeC","microbeN","mineralN"]
const FERT={"totalKgNHaYr":6.7,"wetInorganicKgNHaYr":3.69,"otherKgNHaYr":3.01,"stableTransferPerDay":0.0015,"stableReleasePerDay":0.00008,"initialStableFraction":0.55}
const FLORA={"grassCN":28.0,"legumeCN":18.0,"grassRate":0.014,"legumeRate":0.011,"initialLegumeFraction":0.25,"fixationMaxKgNHaYr":100.0,"fixationCost":8.0,"capacityC":0.65,"nodulationRate":0.04}
const LEDGER_KEYS=["depositionN","wetN","otherN","uptakeC","soilRespC","agentRespC","leachN","protectedC","protectedN","releasedC","releasedN"]
const AREA=100.0

static func c01(v: float) -> float:
	return maxf(0.0,minf(1.0,v))

static func initial_soil() -> Dictionary:
	return {"water":70.0,"snow":0.0,"plantC":0.18,"plantN":0.0072,"litterC":0.4,"litterN":0.018,"microbeC":0.04,"microbeN":0.005,"mineralN":0.006}

static func step_soil(state: Dictionary,cl: Dictionary,canopy_c: float) -> Dictionary:
	var s: Dictionary=state.duplicate()
	for k in SOIL_KEYS:
		if not is_finite(s[k]) or s[k]<0:
			push_error("invalid state "+k)
			return {}
	var rain_mm: float=cl.rainMm
	var temp: float=cl.tempC
	var light: float=cl.light
	var rain: float=0.0 if temp<=0 else rain_mm
	s.snow+=rain_mm-rain
	var melt=minf(s.snow,maxf(0.0,temp)*1.5)
	s.snow-=melt
	var liquid=rain+melt
	var infiltration=minf(minf(liquid,maxf(0.0,110.0-s.water)),0.0 if temp<=0 else 35.0*float(s.get("infil",1.0)))
	var runoff=liquid-infiltration
	s.water+=infiltration
	var drainage=minf(s.water,maxf(0.0,s.water-75.0)*0.14)
	s.water-=drainage
	var cover=canopy_c/(canopy_c+0.12)
	var demand=maxf(0.0,temp)*0.18*light
	var soil_evap=minf(s.water,demand*(1.0-cover))
	s.water-=soil_evap
	var transpiration=minf(s.water,demand*cover*clampf(s.water/45.0,0.0,1.0))
	s.water-=transpiration
	var evap=soil_evap+transpiration
	var wet=clampf(s.water/75.0,0.0,1.0)
	var oxygen=clampf((115.0-s.water)/40.0,0.0,1.0)
	var thermal=clampf((temp+2.0)/22.0,0.0,1.0)*clampf((42.0-temp)/17.0,0.0,1.0)
	var activity=wet*oxygen*thermal
	var leached=minf(s.mineralN,s.mineralN*drainage/110.0)
	s.mineralN-=leached
	var turnover=0.009*activity
	var dead_mc=s.microbeC*turnover
	var dead_mn=s.microbeN*turnover
	s.microbeC-=dead_mc
	s.microbeN-=dead_mn
	s.litterC+=dead_mc
	s.litterN+=dead_mn
	var frac=clampf(0.035*activity*s.microbeC/(0.025+s.microbeC),0.0,1.0)
	var dec_c=s.litterC*frac
	var dec_n=s.litterN*frac
	s.litterC-=dec_c
	s.litterN-=dec_n
	var mgrowth=minf(dec_c*0.35,(dec_n+s.mineralN)*8.0)
	var mneed=mgrowth/8.0
	s.microbeC+=mgrowth
	s.microbeN+=mneed
	s.mineralN+=dec_n-mneed
	var mresp=dec_c-mgrowth
	var pturn=clampf(0.002+0.015*(1.0-wet)+0.005*(1.0 if temp<=0 else 0.0),0.0,1.0)
	var fallen_c=s.plantC*pturn
	var fallen_n=s.plantN*pturn
	s.plantC-=fallen_c
	s.plantN-=fallen_n
	s.litterC+=fallen_c
	s.litterN+=fallen_n
	var presp=minf(s.plantC,s.plantC*0.006*thermal)
	s.plantC-=presp
	var potential=0.012*light*activity*clampf(s.plantC/0.08,0.0,1.0)
	var growth=minf(potential,s.mineralN*25.0)
	s.plantC+=growth
	s.plantN+=growth/25.0
	s.mineralN-=growth/25.0
	for k in SOIL_KEYS:
		if s[k]<-1e-12 or not is_finite(s[k]):
			push_error("invalid result "+k)
			return {}
		if s[k]<0:
			s[k]=0.0
	return {"state":s,"flux":{"precipitation":rain_mm,"melt":melt,"infiltration":infiltration,"runoff":runoff,"drainage":drainage,"evap":evap,"soilEvap":soil_evap,"transpiration":transpiration,"carbonUptake":growth,"respiredC":mresp+presp,"leachedN":leached,"detritusC":fallen_c,"decC":dec_c,"microbialGrowth":mgrowth}}

static func grouped_soil(state: Dictionary,cl: Dictionary,fixation: bool) -> Dictionary:
	var p=FLORA
	var input: Dictionary=state.duplicate()
	input.plantC=0.0
	input.plantN=0.0
	var r: Dictionary=step_soil(input,cl,state.grassCarbon+state.legumeCarbon)
	if r.is_empty():
		return {}
	var s: Dictionary=r.state
	var flux: Dictionary=r.flux
	var temp: float=cl.tempC
	var wet=c01(s.water/75.0)
	var oxygen=c01((115.0-s.water)/40.0)
	var thermal=c01((temp+2.0)/22.0)*c01((42.0-temp)/17.0)
	var activity=wet*oxygen*thermal
	for g in ["grass","legume"]:
		var ck: String=g+"Carbon"
		var nk: String=g+"Nitrogen"
		var turn=c01((0.002 if g=="grass" else 0.003)+0.015*(1.0-wet)+(0.005 if temp<=0 else 0.0))
		var fc: float=s[ck]*turn
		var fn: float=s[nk]*turn
		s[ck]-=fc
		s[nk]-=fn
		if s.has("leafC"):
			s.leafC+=fc
			s.leafN+=fn
		else:
			s.litterC+=fc
			s.litterN+=fn
		var respiration: float=s[ck]*0.006*thermal
		s[ck]-=respiration
		flux.respiredC+=respiration
		flux.detritusC+=fc
	var space=c01(1.0-(s.grassCarbon+s.legumeCarbon)/p.capacityC)
	var inhibition=1.0/(1.0+s.mineralN/0.002)
	var node_target=activity*inhibition if fixation and s.legumeCarbon>1e-12 else 0.0
	s.nodulation=c01(s.nodulation+(node_target-s.nodulation)*p.nodulationRate)
	var gross_g=p.grassRate*cl.light*activity*space*c01(s.grassCarbon/0.08)
	var gross_l=p.legumeRate*cl.light*activity*space*c01(s.legumeCarbon/0.06)
	var demand_g=gross_g/p.grassCN
	var demand_l=gross_l/p.legumeCN
	var scale=minf(1.0,s.mineralN/(demand_g+demand_l)) if demand_g+demand_l>0 else 0.0
	var ng=demand_g*scale
	var nl=demand_l*scale
	var fix=0.0
	if fixation:
		fix=minf(p.fixationMaxKgNHaYr/10000.0/365.0*c01(s.legumeCarbon/0.12)*s.nodulation*cl.light*activity,(demand_l-nl)/(1.0+p.fixationCost/p.legumeCN))
	var cost=fix*p.fixationCost
	var growth_g=ng*p.grassCN
	var growth_l=(nl+fix)*p.legumeCN
	s.mineralN=maxf(0.0,s.mineralN-ng-nl)
	s.grassCarbon+=growth_g
	s.grassNitrogen+=ng
	s.legumeCarbon+=growth_l
	s.legumeNitrogen+=nl+fix
	s.plantC=s.grassCarbon+s.legumeCarbon
	s.plantN=s.grassNitrogen+s.legumeNitrogen
	flux.carbonUptake+=growth_g+growth_l+cost
	flux.respiredC+=cost
	flux.fixedN=fix
	flux.fixCostC=cost
	return {"state":s,"flux":flux}

static func surface_evaporation(available: float,temp: float,light: float) -> float:
	if temp<=0 or available<=0:
		return 0.0
	return minf(available,minf(6.0,0.16*temp*maxf(0.0,minf(1.0,light))))

static func new_world(w: int,h: int,seed: int) -> Dictionary:
	var cells: Array=[]
	for i in range(w*h):
		var x: int=i%w
		var y: int=i/w
		var u: float=float(x)/(w-1)
		var v: float=float(y)/(h-1)
		var valley=0.49+0.14*sin(v*6.3)
		var sv=sin(u*5.7+v*2.9)
		var z=650.0+110.0*absf(u-valley)+45.0*(sv*sv)+30.0*(1.0-v)+8.0*(Climate.hash01(seed,x,y)-0.5)
		var s=initial_soil()
		s.water=45.0+32.0*(1.0-absf(u-valley))
		s.plantC=0.13+0.13*Climate.hash01(seed+9,x,y)
		s.plantN=s.plantC/25.0
		cells.append({"z":z,"soil":s,"surface":0.0})
	return {"w":w,"h":h,"seed":seed,"day":0,"cells":cells,"last":null}

static func totals(world: Dictionary) -> Dictionary:
	var t={"water":float(world.steward.tankMm) if world.get("steward") is Dictionary else 0.0,"C":0.0,"N":0.0}
	for c in world.cells:
		t.water+=c.soil.water+c.soil.snow+c.surface
		for k in c.soil:
			var name: String=k
			if name.ends_with("C"):
				t.C+=c.soil[k]
			elif name.ends_with("N"):
				t.N+=c.soil[k]
	return t

static func food_totals(sim: Dictionary) -> Dictionary:
	var t=totals(sim.world)
	return {"waterL":t.water*AREA,"C":t.C*AREA,"N":t.N*AREA}

## initFlora(w,h,seed) without the diagnostic food agents of Campo 20.
static func init_flora(w: int,h: int,seed: int) -> Dictionary:
	var world=new_world(w,h,seed)
	var f: float=FERT.initialStableFraction
	for c in world.cells:
		var s: Dictionary=c.soil
		s.stableC=s.litterC*f
		s.stableN=s.litterN*f
		s.litterC-=s.stableC
		s.litterN-=s.stableN
	var ledger={}
	for k in LEDGER_KEYS:
		ledger[k]=0.0
	var sim={"schema":1,"world":world,"factors":{"deposition":true,"protection":true,"initialPool":true,"fixation":true},
		"fertilityLedger":ledger,"foodLedger":{"harvestC":0.0,"harvestN":0.0},"floraLedger":{"fixedN":0.0,"fixCostC":0.0}}
	for c in world.cells:
		var q: Dictionary=c.soil
		q.legumeCarbon=q.plantC*FLORA.initialLegumeFraction
		q.grassCarbon=q.plantC-q.legumeCarbon
		q.legumeNitrogen=q.plantN*FLORA.initialLegumeFraction
		q.grassNitrogen=q.plantN-q.legumeNitrogen
		q.nodulation=0.0
	sim.baseline=food_totals(sim)
	return sim

static func world_advance(world: Dictionary,cl: Dictionary,fixation: bool) -> Dictionary:
	var w: int=world.w
	var h: int=world.h
	var cells: Array=world.cells
	var nxt: Array=[]
	nxt.resize(cells.size())
	var ledger={"precipitation":0.0,"evap":0.0,"soilEvap":0.0,"surfaceEvap":0.0,"transpiration":0.0,"drainage":0.0,"outflow":0.0,"carbonUptake":0.0,"respiredC":0.0,"leachedN":0.0,"routed":0.0,"fixedN":0.0,"fixCostC":0.0}
	var targets: PackedInt32Array=PackedInt32Array()
	var flows: PackedFloat64Array=PackedFloat64Array()
	targets.resize(cells.size())
	flows.resize(cells.size())
	for i in range(cells.size()):
		var c: Dictionary=cells[i]
		var x: int=i%w
		var y: int=i/w
		var temp: float=cl.tempC-(c.z-650.0)*0.0065
		var s: Dictionary=c.soil.duplicate()
		var intake: float=minf(minf(c.surface,maxf(0.0,110.0-s.water)),15.0*float(s.get("infil",1.0))) if temp>0 else 0.0
		s.water+=intake
		var r=grouped_soil(s,{"rainMm":cl.rainMm,"tempC":temp,"light":cl.light},fixation)
		if r.is_empty():
			return {}
		var flux: Dictionary=r.flux
		for k in ["precipitation","evap","soilEvap","transpiration","drainage","carbonUptake","respiredC","leachedN","fixedN","fixCostC"]:
			ledger[k]+=flux[k]
		var pooled: float=c.surface-intake+flux.runoff
		var loss=surface_evaporation(pooled,temp,cl.light)
		ledger.surfaceEvap+=loss
		ledger.evap+=loss
		var available: float=pooled-loss
		var target: int=-1
		var best: float=c.z
		for d in [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]:
			var nx: int=x+d.x
			var ny: int=y+d.y
			if nx<0 or ny<0 or nx>=w or ny>=h:
				continue
			var j: int=ny*w+nx
			if cells[j].z<best:
				best=cells[j].z
				target=j
		var edge: bool=x==0 or y==0 or x==w-1 or y==h-1
		var flow: float=available*0.65 if target>=0 or edge else 0.0
		nxt[i]={"z":c.z,"soil":r.state,"surface":available-flow}
		targets[i]=target
		flows[i]=flow
	for i in range(cells.size()):
		if targets[i]>=0:
			nxt[targets[i]].surface+=flows[i]
			ledger.routed+=flows[i]
		else:
			ledger.outflow+=flows[i]
	var out: Dictionary=world.duplicate()
	out.day=int(world.day)+1
	out.cells=nxt
	out.last={"climate":cl,"ledger":ledger}
	return out

static func reconcile_plants(s: Dictionary) -> void:
	var c: float=s.grassCarbon+s.legumeCarbon
	var n: float=s.grassNitrogen+s.legumeNitrogen
	var rc: float=s.plantC/c if c>0 else 0.0
	var rn: float=s.plantN/n if n>0 else 0.0
	s.grassCarbon*=rc
	s.legumeCarbon*=rc
	s.grassNitrogen*=rn
	s.legumeNitrogen*=rn
	s.plantC=s.grassCarbon+s.legumeCarbon
	s.plantN=s.grassNitrogen+s.legumeNitrogen

static func _activity(s: Dictionary,temp: float) -> float:
	return minf(1.0,s.water/75.0)*maxf(0.0,minf(1.0,(temp+2.0)/22.0))

## floraAdvance: fertility deposition/release, world tick, protection, ledgers.
static func flora_advance(sim: Dictionary,cl: Dictionary) -> Dictionary:
	var p=FERT
	var annual=Climate.annual_rain_mm()
	var daily={}
	for k in LEDGER_KEYS:
		daily[k]=0.0
	var world: Dictionary=sim.world.duplicate()
	var cells: Array=[]
	for c in sim.world.cells:
		var s: Dictionary=c.soil.duplicate()
		var temp: float=cl.tempC-(c.z-650.0)*0.0065
		var activity=minf(1.0,s.water/75.0)*maxf(0.0,minf(1.0,(temp+2.0)/22.0))
		var wet: float=p.wetInorganicKgNHaYr/10000.0*cl.rainMm/annual if sim.factors.deposition else 0.0
		var other: float=p.otherKgNHaYr/10000.0/365.0 if sim.factors.deposition else 0.0
		s.mineralN+=wet+other
		daily.wetN+=wet*AREA
		daily.otherN+=other*AREA
		daily.depositionN+=(wet+other)*AREA
		var release: float=p.stableReleasePerDay*activity if sim.factors.protection else 0.0
		var rc: float=s.stableC*release
		var rn: float=s.stableN*release
		s.stableC-=rc
		s.stableN-=rn
		s.litterC+=rc
		s.litterN+=rn
		daily.releasedC+=rc*AREA
		daily.releasedN+=rn*AREA
		cells.append({"z":c.z,"soil":s,"surface":c.surface})
	world.cells=cells
	var w=world_advance(world,cl,sim.factors.fixation)
	if w.is_empty():
		return {}
	for c in w.cells:
		reconcile_plants(c.soil)
	for c in w.cells:
		var s: Dictionary=c.soil
		var temp: float=cl.tempC-(c.z-650.0)*0.0065
		var f: float=p.stableTransferPerDay*_activity(s,temp) if sim.factors.protection else 0.0
		var cc: float=s.litterC*f
		var nn: float=s.litterN*f
		s.litterC-=cc
		s.litterN-=nn
		s.stableC+=cc
		s.stableN+=nn
		daily.protectedC+=cc*AREA
		daily.protectedN+=nn*AREA
	var l: Dictionary=w.last.ledger
	daily.uptakeC=l.carbonUptake*AREA
	daily.soilRespC=l.respiredC*AREA
	daily.leachN=l.leachedN*AREA
	daily.agentRespC=0.0
	var n: Dictionary=sim.duplicate()
	n.world=w
	var fl: Dictionary={}
	for k in LEDGER_KEYS:
		fl[k]=sim.fertilityLedger[k]+daily[k]
	n.fertilityLedger=fl
	n.dailyFertility=daily
	n.floraLedger={"fixedN":sim.floraLedger.fixedN+l.fixedN*AREA,"fixCostC":sim.floraLedger.fixCostC+l.fixCostC*AREA}
	return n

static func harvest(sim: Dictionary,i: int,fraction: float) -> Dictionary:
	var n: Dictionary=sim.duplicate()
	var w: Dictionary=sim.world.duplicate()
	w.cells=sim.world.cells.duplicate()
	var c: Dictionary=w.cells[i].duplicate()
	var soil: Dictionary=c.soil.duplicate()
	var cc: float=soil.plantC*fraction
	var nn: float=soil.plantN*fraction
	soil.plantC-=cc
	soil.plantN-=nn
	c.soil=soil
	w.cells[i]=c
	n.world=w
	n.foodLedger={"harvestC":sim.foodLedger.harvestC+cc*AREA,"harvestN":sim.foodLedger.harvestN+nn*AREA}
	reconcile_plants(soil)
	return n

static func report(sim: Dictionary) -> Dictionary:
	var t=food_totals(sim)
	var f: Dictionary=sim.fertilityLedger
	var b: Dictionary=sim.baseline
	return {"total":t,"residualC":b.C+f.uptakeC-f.soilRespC-f.agentRespC-sim.foodLedger.harvestC-t.C,
		"residualN":b.N+f.depositionN-f.leachN-sim.foodLedger.harvestN-t.N+sim.floraLedger.fixedN}
