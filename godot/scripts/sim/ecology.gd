extends RefCounted
## M05 ecology layers on top of the Campo 20 land chain. Every pool is a per-cell
## stock in kg m-2 (C and N) and takes part in Land.totals; flows between pools
## are internal transfers. The only boundaries are atmospheric carbon fixed by
## canopy/fruit/mast (added to fertilityLedger.uptakeC, as the oracle does for
## mast) and pollinator nectar respiration (added to soilRespC).
##   decomposition  woodC/N, leafC/N -> litter by temperature x moisture
##   canopy fall    autumn leaf litter + woody debris at tree cells (N from mineralN)
##   mast / berry   seasonal, interannual masting variability, decay to litter
##   legume repro   phenology heat -> flowers -> pollinators -> fruit -> seed -> germination
##   grass seed     seed rain, wind diffusion, germination = regeneration from zero
const Climate=preload("res://scripts/sim/climate.gd")
const AREA=100.0
const COLS=8
const ROWS=7
const POOLS=["woodC","woodN","leafC","leafN","seedC","seedN","gseedC","gseedN","fruitC","fruitN","mastC","mastN","cacheC","cacheN","berryC","berryN"]
const DC_RATE={"wood":0.00017,"leaf":0.022}
const LEAF_C_PER_TREE=8.0     ## kg C of leaf litter per tree-year (illustrative)
const LEAF_CN=50.0
const WOOD_C_PER_TREE=1.2
const WOOD_CN=200.0
const MAST_CN=45.0
const BERRY_CN=55.0
const POLLINATORS=8
const NECTAR=0.000002

static func c01(v: float) -> float:
	return maxf(0.0,minf(1.0,v))

static func activity(s: Dictionary,temp: float) -> float:
	return c01((temp-1.0)/20.0)*c01((42.0-temp)/17.0)*c01(s.water/50.0)*c01((115.0-s.water)/40.0)

static func cell_of(x: float,y: float) -> int:
	return clampi(int(floor(y/112.0)),0,ROWS-1)*COLS+clampi(int(floor(x/192.0)),0,COLS-1)

static func _aggregate(s: Dictionary) -> void:
	s.plantC=s.grassCarbon+s.legumeCarbon
	s.plantN=s.grassNitrogen+s.legumeNitrogen

static func init(farm: Dictionary,trees: Array) -> void:
	var cells: Array=farm.world.cells
	var tree_n: Array=[]
	tree_n.resize(cells.size())
	tree_n.fill(0)
	for t in trees:
		tree_n[cell_of(float(t[0]),float(t[1]))]+=1
	var garden: Array=[]
	for p in farm.garden.plots:
		garden.append(int(p.index))
	var pollinators: Array=[]
	var free: Array=[]
	for i in range(cells.size()):
		if not garden.has(i):
			free.append(i)
	for i in range(POLLINATORS):
		pollinators.append(free[i*free.size()/POLLINATORS])
	for i in range(cells.size()):
		var s: Dictionary=cells[i].soil
		for k in POOLS:
			s[k]=0.0
		if garden.has(i):
			continue
		var wf: float=0.36 if tree_n[i]>0 else 0.0
		var lf: float=0.24
		s.woodC=s.litterC*wf
		s.woodN=s.litterN*wf
		s.leafC=s.litterC*lf
		s.leafN=s.litterN*lf
		s.litterC-=s.woodC+s.leafC
		s.litterN-=s.woodN+s.leafN
		# Initial seed banks come from standing plants (reclassification, not creation).
		for pair in [["gseed","grass"],["seed","legume"]]:
			var fc: float=s[pair[1]+"Carbon"]*0.02
			var fn: float=s[pair[1]+"Nitrogen"]*0.02
			s[pair[0]+"C"]=fc
			s[pair[0]+"N"]=fn
			s[pair[1]+"Carbon"]-=fc
			s[pair[1]+"Nitrogen"]-=fn
		_aggregate(s)
	var heat: Array=[]
	var prev: Array=[]
	var last: Array=[]
	var fheat: Array=[]
	for c in cells:
		heat.append(120.0 if c.soil.legumeCarbon>0.025 else 0.0)
		prev.append(c.soil.legumeCarbon)
		last.append(-1)
		fheat.append(0.0)
	farm.eco={"schema":1,"trees":tree_n,"garden":garden,"heat":heat,"fheat":fheat,"prevLegume":prev,"lastRelease":last,
		"pollinators":pollinators,"npp":0.0,
		"ledger":{"canopyC":0.0,"mastC":0.0,"berryC":0.0,"nectarC":0.0,"fruitSetC":0.0,"seedMaturedC":0.0,"germinatedC":0.0,"visits":0,"crossVisits":0}}

## Decomposition of woody debris and leaf litter into the litter pool (internal).
static func pre(farm: Dictionary,cl: Dictionary) -> void:
	for c in farm.world.cells:
		var s: Dictionary=c.soil
		var temp: float=cl.tempC-(c.z-650.0)*0.0065
		var act=activity(s,temp)
		for kind in ["wood","leaf"]:
			var f: float=DC_RATE[kind]*act
			for e in ["C","N"]:
				var k: String=kind+e
				var amount: float=s[k]*f
				s[k]-=amount
				s["litter"+e]+=amount

static func stage(s: Dictionary,h: float) -> int:
	if s.snow>1 or s.legumeCarbon<0.002:
		return -1
	if s.legumeCarbon<0.008:
		return 0
	if s.legumeCarbon<0.025 or h<40:
		return 1
	if h<220 or s.legumeCarbon<0.045:
		return 2
	if h<420:
		return 3
	return 4

static func _move(s: Dictionary,from: String,to_key: String,fraction: float) -> Array:
	var out: Array=[0.0,0.0]
	var f=c01(fraction)
	for i in range(2):
		var e: String="C" if i==0 else "N"
		var x: float=s[from+e]*f
		s[from+e]-=x
		s[to_key+e]+=x
		out[i]=x*AREA
	return out

static func _germinate(s: Dictionary,seed: String,grass: bool,temp: float,light: float) -> float:
	if temp<6 or temp>32 or s.snow>0 or s.water<20 or s.water>100 or light<0.15:
		return 0.0
	var room=c01(1.0-(s.grassCarbon+s.legumeCarbon)/0.32)
	var suit=c01((temp-6.0)/12.0)*c01((32.0-temp)/8.0)*c01((s.water-20.0)/25.0)*c01((100.0-s.water)/25.0)*light
	var f: float=0.05*room*suit
	var c: float=s[seed+"C"]*f
	var n: float=s[seed+"N"]*f
	s[seed+"C"]-=c
	s[seed+"N"]-=n
	if grass:
		s.grassCarbon+=c
		s.grassNitrogen+=n
	else:
		s.legumeCarbon+=c
		s.legumeNitrogen+=n
	return c*AREA

static func _neighbors(i: int) -> Array:
	var x: int=i%COLS
	var y: int=i/COLS
	var out: Array=[]
	for d in [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]:
		var nx: int=x+d.x
		var ny: int=y+d.y
		if nx>=0 and ny>=0 and nx<COLS and ny<ROWS:
			out.append(ny*COLS+nx)
	return out

static func _cheb(a: int,b: int) -> int:
	return maxi(absi(a%COLS-b%COLS),absi(a/COLS-b/COLS))

## After the land tick (world.day already advanced). Mutates the new farm in place.
static func post(farm: Dictionary,cl: Dictionary,seed: int) -> void:
	var eco: Dictionary=farm.eco
	var w: Dictionary=farm.world
	var cells: Array=w.cells
	var day: int=int(w.day)-1
	var md: Array=Climate.month_of(day)
	var month: int=md[0]
	var doy: int=posmod(day,365)
	var year: int=day/365
	var led: Dictionary=eco.ledger
	var uptake: float=0.0
	var resp: float=0.0
	var garden: Array=eco.garden
	var mast_year: float=0.35+1.3*Climate.hash01(seed,year,77)
	var matured: Array=[]
	for i in range(cells.size()):
		var c: Dictionary=cells[i]
		var s: Dictionary=c.soil
		var temp: float=cl.tempC-(c.z-650.0)*0.0065
		var act=activity(s,temp)
		var trees: int=eco.trees[i]
		# Phenology heat of the legume cohort (growing degree-days above 5 C).
		var old_l: float=eco.prevLegume[i]
		if s.legumeCarbon<0.002 or temp<=0 or s.snow>1:
			eco.heat[i]=0.0
		else:
			var reset: bool=s.legumeCarbon<old_l*0.65 or s.legumeCarbon<0.008
			eco.heat[i]=minf(650.0,(0.0 if reset else eco.heat[i])+maxf(0.0,temp-5.0)*minf(1.0,s.water/45.0)*cl.light)
		if garden.has(i):
			eco.prevLegume[i]=s.legumeCarbon
			continue
		# Canopy leaf fall (autumn) and woody debris: atmosphere C, soil N.
		if trees>0:
			if doy>=280 and doy<=330:
				var wind: float=0.5+Climate.hash01(seed,day,31)
				var want_c: float=trees*LEAF_C_PER_TREE/51.0*wind
				var n_need: float=want_c/LEAF_CN
				var n_take: float=minf(n_need,s.mineralN*AREA*0.4)
				var cc: float=n_take*LEAF_CN
				s.mineralN-=n_take/AREA
				s.leafC+=cc/AREA
				s.leafN+=n_take/AREA
				uptake+=cc
				led.canopyC+=cc
			var wood_c: float=trees*WOOD_C_PER_TREE/365.0*(2.5 if cl.rainMm>15 else 0.6)
			var wn: float=minf(wood_c/WOOD_CN,s.mineralN*AREA*0.2)
			var wc: float=wn*WOOD_CN
			s.mineralN-=wn/AREA
			s.woodC+=wc/AREA
			s.woodN+=wn/AREA
			uptake+=wc
			led.canopyC+=wc
			# Mast (acorns/nuts): Aug-Nov, masting years vary the crop.
			if month>=7 and month<=10 and temp>5 and s.snow==0:
				var room: float=maxf(0.0,0.6*trees-s.mastC*AREA)
				var mc: float=minf(minf(0.014*trees*c01(cl.light)*c01(s.water/55.0)*c01((temp-5.0)/15.0)*mast_year,s.mineralN*AREA*MAST_CN),room)
				var mn: float=mc/MAST_CN
				s.mineralN-=mn/AREA
				s.mastC+=mc/AREA
				s.mastN+=mn/AREA
				uptake+=mc
				led.mastC+=mc
			# Wild fruit on forest-edge shrubs: Jun-Sep.
			if month>=5 and month<=8 and temp>10 and s.snow==0:
				var room_b: float=maxf(0.0,0.5*trees-s.berryC*AREA)
				var bc: float=minf(minf(0.03*trees*c01(cl.light)*c01(s.water/45.0)*c01((temp-10.0)/12.0),s.mineralN*AREA*BERRY_CN),room_b)
				var bn: float=bc/BERRY_CN
				s.mineralN-=bn/AREA
				s.berryC+=bc/AREA
				s.berryN+=bn/AREA
				uptake+=bc
				led.berryC+=bc
		# Decay of stored food to litter.
		_move(s,"berry","litter",0.018+0.035*act)
		_move(s,"mast","litter",0.007*act)
		_move(s,"cache","litter",0.002*act)
		_move(s,"seed","litter",0.0002+act*0.0004)
		_move(s,"gseed","litter",0.0002+act*0.0004)
		# Legume fruit maturation by heat.
		if s.fruitC>1e-12:
			if s.snow>1 or s.legumeCarbon<0.008:
				_move(s,"fruit","litter",1.0)
				eco.fheat[i]=0.0
			else:
				eco.fheat[i]=minf(150.0,eco.fheat[i]+maxf(0.0,temp-5.0)*c01(s.water/45.0))
				if eco.fheat[i]>=150.0:
					var m=_move(s,"fruit","seed",1.0)
					led.seedMaturedC+=m[0]
					matured.append([i,m[0],m[1]])
					eco.lastRelease[i]=day
					eco.fheat[i]=0.0
		else:
			eco.fheat[i]=0.0
		# Grass seed rain (Jul-Sep): small share of standing grass becomes seed.
		if month>=6 and month<=8 and s.snow==0 and s.grassCarbon>0.03 and temp>8:
			var f: float=0.0012
			var gc: float=s.grassCarbon*f
			var gn: float=s.grassNitrogen*f
			s.grassCarbon-=gc
			s.grassNitrogen-=gn
			s.gseedC+=gc
			s.gseedN+=gn
		var g1=_germinate(s,"seed",false,temp,cl.light)
		var g2=_germinate(s,"gseed",true,temp,cl.light)
		led.germinatedC+=g1+g2
		_aggregate(s)
	# Dispersal: legume seeds 15% to a neighbour; grass seed diffuses by wind.
	for m in matured:
		var near: Array=_neighbors(int(m[0])).filter(func(j): return not garden.has(j))
		if near.is_empty():
			continue
		var j: int=near[int(Climate.hash01(seed,day+int(m[0])*17,191)*near.size())%near.size()]
		var fc: float=float(m[1])*0.15/AREA
		var fn: float=float(m[2])*0.15/AREA
		cells[int(m[0])].soil.seedC-=fc
		cells[int(m[0])].soil.seedN-=fn
		cells[j].soil.seedC+=fc
		cells[j].soil.seedN+=fn
	var delta: Array=[]
	delta.resize(cells.size())
	for i in range(cells.size()):
		delta[i]=[0.0,0.0]
	for i in range(cells.size()):
		if garden.has(i):
			continue
		var s: Dictionary=cells[i].soil
		var near2: Array=_neighbors(i).filter(func(j): return not garden.has(j))
		if near2.is_empty() or s.gseedC<=1e-12:
			continue
		var out_c: float=s.gseedC*0.004
		var out_n: float=s.gseedN*0.004
		delta[i][0]-=out_c
		delta[i][1]-=out_n
		for j in near2:
			delta[j][0]+=out_c/near2.size()
			delta[j][1]+=out_n/near2.size()
	for i in range(cells.size()):
		cells[i].soil.gseedC+=delta[i][0]
		cells[i].soil.gseedN+=delta[i][1]
	# Pollination of flowering legume cells by a limited cohort (none in rain/dark).
	var flowering: Array=[]
	for i in range(cells.size()):
		var s: Dictionary=cells[i].soil
		var temp: float=cl.tempC-(cells[i].z-650.0)*0.0065
		if not garden.has(i) and stage(s,eco.heat[i])==3 and s.legumeCarbon>0.045 and s.legumeNitrogen>1e-6 and temp>10:
			flowering.append(i)
	var nectar: float=0.0
	for a in range(POLLINATORS):
		if cl.rainMm>4 or cl.light<0.3 or flowering.is_empty():
			break
		var here: int=eco.pollinators[a]
		var near3: Array=flowering.filter(func(i): return _cheb(i,here)<=3)
		near3.sort_custom(func(p,q): return _cheb(p,here)<_cheb(q,here) or (_cheb(p,here)==_cheb(q,here) and p<q))
		if near3.is_empty():
			continue
		var i1: int=near3[(a+day)%mini(near3.size(),4)]
		var s1: Dictionary=cells[i1].soil
		if s1.legumeCarbon-0.045<NECTAR:
			continue
		s1.legumeCarbon-=NECTAR
		nectar+=NECTAR*AREA
		led.visits+=1
		_aggregate(s1)
		eco.pollinators[a]=i1
		var other: Array=near3.filter(func(j): return j!=i1 and _cheb(j,i1)<=2)
		if other.is_empty():
			continue
		var i2: int=other[(a+day)%other.size()]
		var s2: Dictionary=cells[i2].soil
		if s2.legumeCarbon-0.045<NECTAR:
			continue
		s2.legumeCarbon-=NECTAR
		nectar+=NECTAR*AREA
		led.visits+=1
		led.crossVisits+=1
		eco.pollinators[a]=i2
		if s2.fruitC<=0.0005:
			var frac: float=minf(0.003,0.00008/s2.legumeCarbon)
			var fc2: float=s2.legumeCarbon*frac
			var fn2: float=s2.legumeNitrogen*frac
			s2.legumeCarbon-=fc2
			s2.legumeNitrogen-=fn2
			s2.fruitC+=fc2
			s2.fruitN+=fn2
			led.fruitSetC+=fc2*AREA
		_aggregate(s2)
	resp+=nectar
	led.nectarC+=nectar
	var fl: Dictionary=farm.fertilityLedger
	fl.uptakeC+=uptake
	fl.soilRespC+=resp
	for i in range(cells.size()):
		var sc: Dictionary=cells[i].soil
		# Floating-point dust from many small transfers must not become a negative stock.
		for k in POOLS:
			if sc[k]<0.0 and sc[k]>-1e-12:
				sc[k]=0.0
		eco.prevLegume[i]=sc.legumeCarbon
	eco.npp=eco.npp*0.97+w.last.ledger.carbonUptake*AREA*0.03

static func stocks(farm: Dictionary) -> Dictionary:
	var out={}
	for k in POOLS:
		out[k]=0.0
	for c in farm.world.cells:
		for k in POOLS:
			out[k]+=c.soil.get(k,0.0)*AREA
	return out

static func plant_total(farm: Dictionary) -> float:
	var t=0.0
	for c in farm.world.cells:
		t+=c.soil.plantC*AREA
	return t
