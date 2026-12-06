extends RefCounted
## M05 native fauna ecology. Every intake, excretion, death and birth moves kg
## of elemental C and N between explicit stocks. Boundaries are classified:
##   ecological : landscape intake of species whose home range exceeds the 0.56 ha
##                map (fraction of need, random and independent of hunger),
##                immigration/emigration (rate independent of local state),
##                feces exported with landscape intake
##   managed    : purchased hay/grain for fenced livestock (future economy cost)
##   internal   : garden forage stock fed to livestock
## There is NO state-triggered compensation: no refill when an animal is hungry
## and no rescue immigrant when a sex is missing. Parameters are illustrative
## gameplay hypotheses scaled by Kleiber (M^0.75), not calibrated field values.
const Ecology=preload("res://scripts/sim/ecology.gd")
const PoultryCare=preload("res://scripts/sim/poultry_care.gd")
const AREA=100.0
const CELL_W=192.0
const CELL_H=112.0
const COLS=8
const ROWS=7
const SCHEMA=2
## M18: ponto de partida do 2o grupo de coelhos (livre de colisores, validado com a fisica real; ver smoke M18_SITIOS)
const RABBIT_SITE_OVERRIDE={5:Vector2(1099.0,199.0)}
## diet: ordered [pool, assimilation, floor kg C m-2 that must stay in the cell].
## landscape: share of daily intake obtained outside the map (home range > map).
## paddock: Chebyshev cell radius of the fenced range (-1 = free).
const SPECIES={
	"rabbit":{"body":0.18,"need":0.014,"bite":0.06,"reserve":0.16,"life":620,"cn":4.0,"assim":0.75,
		"diet":[["plant",0.75,0.02],["seed",0.6,0.0],["litter",0.3,0.05]],"landscape":0.12,"paddock":-1,"managed":false},
	"fox":{"body":0.65,"need":0.035,"bite":0.12,"reserve":0.55,"life":2600,"cn":4.0,"assim":0.85,
		"diet":[["berry",0.7,0.0]],"landscape":0.82,"paddock":-1,"managed":false},
	"cow":{"body":60.0,"need":1.09,"bite":2.6,"reserve":8.0,"life":6500,"cn":4.0,"assim":0.6,
		"diet":[["plant",0.6,0.06]],"landscape":0.0,"paddock":1,"managed":true},
	"hen":{"body":0.25,"need":0.018,"bite":0.06,"reserve":0.12,"life":2600,"cn":4.0,"assim":0.7,
		"diet":[["seed",0.7,0.0],["litter",0.35,0.08]],"landscape":0.0,"paddock":2,"managed":true},
	"rooster":{"body":0.3,"need":0.021,"bite":0.07,"reserve":0.14,"life":2400,"cn":4.0,"assim":0.7,
		"diet":[["seed",0.7,0.0],["litter",0.35,0.08]],"landscape":0.0,"paddock":2,"managed":true},
	"squirrel":{"body":0.07,"need":0.0069,"bite":0.025,"reserve":0.06,"life":2000,"cn":4.0,"assim":0.75,
		"diet":[["cache",0.8,0.0],["mast",0.8,0.0],["berry",0.7,0.0],["seed",0.7,0.0]],"landscape":0.4,"paddock":-1,"managed":false},
	"cardinal":{"body":0.006,"need":0.001,"bite":0.004,"reserve":0.004,"life":1500,"cn":4.0,"assim":0.75,
		"diet":[["seed",0.75,0.0],["berry",0.75,0.0]],"landscape":0.5,"paddock":-1,"managed":false}
}
## Eastern cottontail reproduction (illustrative; literature reports 3-8 kits,
## ~28-day gestation, several litters from late winter to early autumn).
const RABBIT={"maturity":100,"weaning":18,"gestation":28,"kits":4,"kitC":0.012,"postpartum":7,"breedFrom":1,"breedTo":8,"browseAssim":0.35}
const SNOW_BLOCK=25.0
const EGG_C=0.0073
const EGG_N=0.0011
const MILK_CN=6.5
const FEED_MINUTES=300.0
const HAY_CN=22.0
const LEDGER=["eatenPlantC","eatenPlantN","eatenLitterC","eatenLitterN","eatenSeedC","eatenSeedN","eatenMastC","eatenMastN",
	"eatenBerryC","eatenBerryN","returnedC","returnedN","respiredC","carcassDecayC","carcassDecayN",
	"landscapeC","landscapeN","migrantInC","migrantInN","exportC","exportN","stockFeedC","stockFeedN","purchasedC","purchasedN","eggC","eggN","hatchC","hatchN"]
static var seed_offset: int=0

static func cell_at(x: float,y: float) -> int:
	return clampi(int(floor(y/CELL_H)),0,ROWS-1)*COLS+clampi(int(floor(x/CELL_W)),0,COLS-1)

static func noise(day: int,id: int) -> float:
	var x: int=(((day+seed_offset*7919)+1)*0x9e3779b1)&0xFFFFFFFF
	x=x^(((id+9)*0x85ebca6b)&0xFFFFFFFF)
	x=((x^(x>>16))*0x7feb352d)&0xFFFFFFFF
	x=((x^(x>>15))*0x846ca68b)&0xFFFFFFFF
	return float((x^(x>>16))&0xFFFFFFFF)/4294967296.0

static func _stock(c: float=0.0,n: float=0.0) -> Dictionary:
	return {"C":c,"N":n}

static func individual(id: int,kind: String,x: float,y: float,sex: String,age: int,body_scale: float=1.0) -> Dictionary:
	var sp: Dictionary=SPECIES[kind]
	var c: float=sp.body*body_scale
	return {"id":id,"kind":kind,"x":x,"y":y,"home":[x,y],"sex":sex,"age":age,"alive":true,"cause":null,
		"C":c,"N":c/sp.cn,"reserve":_stock(sp.reserve*0.5*body_scale,sp.reserve*0.5*body_scale/sp.cn),
		"pregnancy":null,"cooldown":0,"hungryDays":0,"deficitToday":0.0,"fedToday":0.0,"motherId":-1,
		"away":false,"seekMate":null,"memory":{"food":[],"threat":null},"lastMeal":"none","hunger":0.0,"lactating":0,"peakC":c}

static func create(animals: Array,opts: Dictionary={}) -> Dictionary:
	var st={"schema":SCHEMA,"nextId":100,"animals":[],"carcasses":[],"births":0,"conceptions":0,"immigrants":0,"emigrants":0,
		"kills":0,"attempts":0,"escapes":0,"deaths":{"hunger":0,"age":0,"predation":0},"ledger":{},"opening":_stock(),
		"sources":{},"seed":int(opts.get("seed",4801)),"profile":str(opts.get("profile","qa"))}
	for k in LEDGER:
		st.ledger[k]=0.0
	var rabbit_sites: Array=[]
	var cows: int=int(opts.get("cows",1))
	var drop: Array=opts.get("drop",[])
	var cow_done: int=0
	for a in animals:
		var kind: String=a.kind
		if drop.has(kind):
			continue
		if kind=="cow":
			if cow_done>=maxi(cows,0):
				continue
			cow_done+=1
		var sex="F" if kind=="hen" else "M" if kind=="rooster" else ("F" if int(a.id)%2==0 else "M")
		var id: int=st.nextId
		st.nextId+=1
		var px: float=float(a.x)
		var py: float=float(a.y)
		if kind=="rabbit" and RABBIT_SITE_OVERRIDE.has(int(a.id)):
			px=RABBIT_SITE_OVERRIDE[int(a.id)].x          # M18: colonias em dois pontos distantes (antes: 6 coelhos a 60 px uns dos outros)
			py=RABBIT_SITE_OVERRIDE[int(a.id)].y
		var ind=individual(id,kind,px,py,sex,365 if kind!="rabbit" else 160)
		ind.source=str(a.kind)+"_"+str(a.id)
		st.animals.append(ind)
		if kind=="rabbit":
			rabbit_sites.append(Vector2(px,py))
	# Extra cows (stocking experiments) share the paddock of the first.
	while cow_done<cows and cow_done>0:
		var first=null
		for x in st.animals:
			if x.kind=="cow":
				first=x
				break
		var ind=individual(st.nextId,"cow",first.x+14.0*cow_done,first.y+6.0,"F",365)
		st.nextId+=1
		st.animals.append(ind)
		cow_done+=1
	# Six rabbit founders (3 F, 3 M) instead of the unviable Campo 20 pair.
	var extra=[["F",Vector2(-36,20)],["M",Vector2(32,-18)],["F",Vector2(42,24)],["M",Vector2(-28,-24)]]
	var sexes_present={"F":0,"M":0}
	for a in st.animals:
		if a.kind=="rabbit":
			a.sex="F" if sexes_present.F<=sexes_present.M else "M"
			sexes_present[a.sex]+=1
	var more: int=int(opts.get("rabbits_extra",0))
	if not rabbit_sites.is_empty():
		for i in range(extra.size()+more):
			var e=extra[i%extra.size()]
			var base: Vector2=rabbit_sites[i%rabbit_sites.size()]
			var p: Vector2=base+e[1]*(1.0+0.3*(i/extra.size()))
			var ind=individual(st.nextId,"rabbit",p.x,p.y,e[0] if i<extra.size() else ("F" if i%2==0 else "M"),130+i*9)
			st.nextId+=1
			st.animals.append(ind)
	st.opening=totals(st)
	return st

static func alive_of(st: Dictionary,kind: String) -> Array:
	var out: Array=[]
	for a in st.animals:
		if a.alive and a.kind==kind:
			out.append(a)
	return out

static func find(st: Dictionary,id: int):
	for a in st.animals:
		if int(a.id)==id:
			return a
	return null

static func totals(st: Dictionary) -> Dictionary:
	var s=_stock()
	for a in st.animals:
		if not a.alive:
			continue
		s.C+=a.C+a.reserve.C
		s.N+=a.N+a.reserve.N
		if a.pregnancy!=null:
			s.C+=a.pregnancy.C
			s.N+=a.pregnancy.N
	for d in st.carcasses:
		s.C+=d.C
		s.N+=d.N
	return s

static func _soil(farm: Dictionary,x: float,y: float) -> Dictionary:
	return farm.world.cells[cell_at(x,y)].soil

static func _return(st: Dictionary,soil: Dictionary,c: float,n: float) -> void:
	soil.litterC+=c/AREA
	soil.litterN+=n/AREA
	st.ledger.returnedC+=c
	st.ledger.returnedN+=n

static func _take_tissue(a: Dictionary,amount: float) -> Dictionary:
	var c=minf(a.C,maxf(0.0,amount))
	var n: float=a.N*c/a.C if a.C>0 else 0.0
	a.C=maxf(0.0,a.C-c)
	a.N=maxf(0.0,a.N-n)
	return _stock(c,n)

static func _scale(a: Dictionary) -> float:
	if a.kind=="rabbit":
		return minf(1.0,0.16+float(a.age)/RABBIT.maturity)
	if bool(a.get("chick",false)):
		return minf(1.0,CHICK_SCALE0+(1.0-CHICK_SCALE0)*float(a.age)/float(CHICK_DAYS))
	return 1.0

static func _lact(a: Dictionary) -> float:
	return 2.2 if int(a.get("lactating",0))>0 else 1.0

## Daily ingestion that maintains condition: maintenance / assimilation + margin.
static func intake_target(a: Dictionary) -> float:
	var sp: Dictionary=SPECIES[a.kind]
	var base: float=sp.need*1.15/sp.assim*_scale(a)*_lact(a)
	if a.kind=="hen" and str(a.get("owner",""))!="" and int(a.age)>=140:
		base+=0.72*EGG_C/sp.assim     # feed that pays for the eggs
	if a.kind=="cow" and str(a.get("owner",""))!="" and bool(a.get("dairy",false)):
		base+=MILK_L*MILK_C_L/sp.assim     # feed that pays for the milk
	if bool(a.get("chick",false)):
		base+=sp.body*(1.0-CHICK_SCALE0)/float(CHICK_DAYS)/sp.assim     # feed that pays for growth
	# Rebuild a two-day safety reserve (metabolism runs before the daily meal).
	var refill: float=maxf(0.0,sp.need*_scale(a)*2.0-a.reserve.C)/sp.assim
	return minf(base+refill,maxf(sp.bite*_scale(a)*_lact(a),base))

## Same meal start/intake criterion as the daily ecology, shared with the scene.
## Once eating began, complete its existing target within the actual minutes.
## Rechecking the reserve trigger mid-meal would stop well-fed laying hens early.
static func poultry_needs_food(a: Dictionary) -> bool:
	if not PoultryCare.is_owned(a) or not bool(a.get("alive",false)) or bool(a.get("away",false)):
		return false
	var cap: float=SPECIES[a.kind].reserve*_scale(a)*_lact(a)
	var begun: bool=float(a.fedToday)>1e-12
	return (float(a.reserve.C)<cap*0.9 or begun) and float(a.fedToday)<intake_target(a)*0.98

# ---- food pools --------------------------------------------------------
static func pool_available(s: Dictionary,pool: String,floor_m2: float,kind: String) -> float:
	if s.snow>SNOW_BLOCK:
		return 0.0
	match pool:
		"plant":
			return maxf(0.0,(s.plantC-floor_m2)*AREA)
		"litter":
			return maxf(0.0,(s.litterC-floor_m2)*AREA*0.2)
		"seed":
			return (s.get("seedC",0.0)+s.get("gseedC",0.0))*AREA
		"mast","cache","berry":
			return s.get(pool+"C",0.0)*AREA
	return 0.0

static func food_available(farm: Dictionary,kind: String,x: float,y: float) -> float:
	var s: Dictionary=_soil(farm,x,y)
	var total=0.0
	for d in SPECIES[kind].diet:
		total+=pool_available(s,d[0],d[2],kind)
	return total

## Removes up to `want` kg C of one pool from a cell. Returns {C,N,pool}.
static func _take(s: Dictionary,pool: String,floor_m2: float,want: float,kind: String) -> Dictionary:
	var avail=pool_available(s,pool,floor_m2,kind)
	var c=minf(want,avail*0.6)
	if c<=1e-12:
		return {"C":0.0,"N":0.0}
	var n=0.0
	match pool:
		"plant":
			var wg: float=s.grassCarbon
			var wl: float=s.legumeCarbon*(1.5 if kind=="rabbit" else 1.0)
			var tw: float=wg+wl
			for g in ["grass","legume"]:
				var share: float=((wg if g=="grass" else wl)/tw) if tw>0 else 0.5
				var gc: float=minf(s[g+"Carbon"],c*share/AREA)
				var gn: float=s[g+"Nitrogen"]*gc/s[g+"Carbon"] if s[g+"Carbon"]>0 else 0.0
				s[g+"Carbon"]-=gc
				s[g+"Nitrogen"]-=gn
				n+=gn*AREA
			s.plantC=s.grassCarbon+s.legumeCarbon
			s.plantN=s.grassNitrogen+s.legumeNitrogen
			c=minf(c,c)
		"litter":
			var ln: float=s.litterN*c/(s.litterC*AREA)
			s.litterC-=c/AREA
			s.litterN-=ln
			n=ln*AREA
		"seed":
			var total: float=s.get("seedC",0.0)+s.get("gseedC",0.0)
			for k in ["seed","gseed"]:
				var part: float=s.get(k+"C",0.0)
				var cc: float=c*(part/total) if total>0 else 0.0
				var nn: float=s[k+"N"]*cc/AREA/part if part>0 else 0.0
				s[k+"C"]-=cc/AREA
				s[k+"N"]-=nn
				n+=nn*AREA
		_:
			var pc: float=s[pool+"C"]
			var pn: float=s[pool+"N"]*c/AREA/pc if pc>0 else 0.0
			s[pool+"C"]-=c/AREA
			s[pool+"N"]-=pn
			n=pn*AREA
	return {"C":c,"N":n}

static func _account(st: Dictionary,kind: String,pool: String,got: Dictionary) -> void:
	var key: String="eaten"+pool.capitalize()
	if pool in ["cache","mast"]:
		key="eatenMast"
	st.ledger[key+"C"]+=got.C
	st.ledger[key+"N"]+=got.N
	var src: Dictionary=st.sources.get(kind,{})
	src[pool]=float(src.get(pool,0.0))+got.C
	st.sources[kind]=src

static func _tally(st: Dictionary,kind: String,source: String,c: float) -> void:
	var src: Dictionary=st.sources.get(kind,{})
	src[source]=float(src.get(source,0.0))+c
	st.sources[kind]=src

## Real-time feeding while an animal is in an eating pose: only the cell where it
## stands is eaten. Returns kg C ingested.
static func feed(st: Dictionary,farm: Dictionary,a: Dictionary,minutes: float) -> float:
	if not a.alive or a.away:
		return 0.0
	var sp: Dictionary=SPECIES[a.kind]
	var day_cap: float=maxf(sp.bite*_scale(a)*_lact(a),intake_target(a))
	var room: float=maxf(0.0,day_cap-a.fedToday)
	var want: float=minf(room,day_cap*minutes/FEED_MINUTES)
	if want<=1e-12:
		return 0.0
	var s: Dictionary=_soil(farm,a.x,a.y)
	var eaten=0.0
	var camp=farm.get("campaign")
	if camp!=null and PoultryCare.can_feed(farm,a) and camp.trough.C>1e-7:
		var tc: float=minf(want,camp.trough.C)
		var tn: float=camp.trough.N*tc/camp.trough.C
		camp.trough.C-=tc
		camp.trough.N-=tn
		st.ledger.purchasedC+=tc
		st.ledger.purchasedN+=tn
		_tally(st,a.kind,"purchased",tc)
		_assimilate(st,a,_stock(tc,tn),0.8,s)
		eaten+=tc
	if camp!=null and a.kind=="cow" and str(a.get("owner",""))!="" and camp.get("manger",{"C":0.0}).C>1e-7:
		var mc: float=minf(want,camp.manger.C)
		var mn: float=camp.manger.N*mc/camp.manger.C
		camp.manger.C-=mc
		camp.manger.N-=mn
		st.ledger.purchasedC+=mc
		st.ledger.purchasedN+=mn
		_tally(st,a.kind,"purchased",mc)
		_assimilate(st,a,_stock(mc,mn),0.6,s)
		eaten+=mc
	for d in sp.diet:
		if want-eaten<=1e-12:
			break
		var pool: String=d[0]
		var got=_take(s,pool,d[2],want-eaten,a.kind)
		if got.C<=0:
			continue
		var assim: float=d[1]
		if a.kind=="rabbit" and pool=="litter":
			assim=RABBIT.browseAssim
		_account(st,a.kind,pool,got)
		_assimilate(st,a,got,assim,s)
		eaten+=got.C
	a.fedToday+=eaten
	return eaten

static func _assimilate(st: Dictionary,a: Dictionary,got: Dictionary,assim: float,soil) -> void:
	var sp: Dictionary=SPECIES[a.kind]
	var cap: float=sp.reserve*_scale(a)*(1.5 if int(a.get("lactating",0))>0 else 1.0)
	var keep_c=minf(got.C*assim,maxf(0.0,cap-a.reserve.C))
	var keep_n=minf(got.N*assim,maxf(0.0,cap/sp.cn-a.reserve.N))
	a.reserve.C+=keep_c
	a.reserve.N+=keep_n
	var rc: float=got.C-keep_c
	var rn: float=got.N-keep_n
	if soil==null:
		st.ledger.exportC+=rc
		st.ledger.exportN+=rn
	else:
		_return(st,soil,rc,rn)

## Managed feeding of fenced livestock: garden forage stock first, then purchased.
static func _managed_feed(st: Dictionary,farm: Dictionary,a: Dictionary,c: float) -> float:
	var sp: Dictionary=SPECIES[a.kind]
	var soil=_soil(farm,a.x,a.y)
	var g: Dictionary=farm.garden
	var stock: Dictionary=g.stock
	var from_stock: float=minf(c,stock.cropC)
	var fed=0.0
	if from_stock>1e-9:
		var n: float=stock.cropN*from_stock/stock.cropC
		stock.cropC-=from_stock
		stock.cropN=maxf(0.0,stock.cropN-n)
		g.fedC=float(g.get("fedC",0.0))+from_stock
		g.fedN=float(g.get("fedN",0.0))+n
		st.ledger.stockFeedC+=from_stock
		st.ledger.stockFeedN+=n
		_tally(st,a.kind,"stock",from_stock)
		_assimilate(st,a,_stock(from_stock,n),0.6,soil)
		fed+=from_stock
	var rest: float=c-from_stock
	if rest>1e-9:
		var n2: float=rest/HAY_CN
		st.ledger.purchasedC+=rest
		st.ledger.purchasedN+=n2
		_tally(st,a.kind,"purchased",rest)
		_assimilate(st,a,_stock(rest,n2),0.6,soil)
		fed+=rest
	a.fedToday+=fed
	return fed

## Landscape intake: the home range extends beyond the map. Independent of hunger.
static func _landscape(st: Dictionary,a: Dictionary,day: int,month: int) -> void:
	var sp: Dictionary=SPECIES[a.kind]
	if sp.landscape<=0:
		return
	var winter: float=0.72 if (month<2 or month==11) else 1.0
	var c: float=intake_target(a)*sp.landscape*(0.55+0.9*noise(day*13+int(a.id),3))*winter
	var n: float=c/5.0
	st.ledger.landscapeC+=c
	st.ledger.landscapeN+=n
	_tally(st,a.kind,"landscape",c)
	_assimilate(st,a,_stock(c,n),sp.assim,null)
	a.fedToday+=c

## Continuous maintenance (minutes of game time). Reserve first, then tissue.
static func metabolize(st: Dictionary,farm: Dictionary,minutes: float,temp: float,skip_poultry: bool=false) -> void:
	for a in st.animals:
		if not a.alive or (skip_poultry and PoultryCare.is_owned(a)):
			continue
		metabolize_animal(st,farm,a,minutes,temp)

static func metabolize_animal(st: Dictionary,farm: Dictionary,a: Dictionary,minutes: float,temp: float) -> void:
	var sp: Dictionary=SPECIES[a.kind]
	var cold: float=clampf((8.0-temp)/20.0,0.0,1.0)*0.35
	# Weather shelter belongs to the bird actually inside the repaired building.
	if PoultryCare.sheltered(farm,a):
		cold*=0.5
	var need: float=sp.need*_scale(a)*(1.0+cold)*minutes/1440.0
	var used=minf(need,a.reserve.C)
	a.reserve.C-=used
	var tissue=_take_tissue(a,need-used)
	st.ledger.respiredC+=used+tissue.C
	if tissue.N>0:
		if a.away:
			st.ledger.exportN+=tissue.N
		else:
			_return(st,_soil(farm,a.x,a.y),0.0,tissue.N)
	a.deficitToday+=need-used
	a.hunger=1.0-clampf(a.reserve.C/(sp.need*_scale(a)*4.0),0.0,1.0)

static func die(st: Dictionary,a: Dictionary,cause: String) -> void:
	var body=_stock(a.C+a.reserve.C,a.N+a.reserve.N)
	if a.pregnancy!=null:
		body.C+=a.pregnancy.C
		body.N+=a.pregnancy.N
	if a.away:
		st.ledger.exportC+=body.C
		st.ledger.exportN+=body.N
	else:
		st.carcasses.append({"id":a.id,"kind":a.kind,"x":a.x,"y":a.y,"C":body.C,"N":body.N})
	a.C=0.0
	a.N=0.0
	a.reserve=_stock()
	a.pregnancy=null
	a.alive=false
	a.cause=cause
	st.deaths[cause]=int(st.deaths.get(cause,0))+1

static func attempt_kill(st: Dictionary,farm: Dictionary,fox: Dictionary,prey: Dictionary,day: int) -> bool:
	if not fox.alive or not prey.alive or PoultryCare.protected(farm,prey):
		return false
	seed_offset=int(st.get("seed",0))
	st.attempts+=1
	var cover: float=clampf(_soil(farm,prey.x,prey.y).plantC/0.25,0.0,1.0)
	var weak: float=0.15*prey.hunger
	var chance: float=(0.29+weak)*(1.0-cover*0.65)
	if noise(day*31+st.attempts,int(prey.id))<chance:
		st.kills+=1
		die(st,prey,"predation")
		return true
	st.escapes+=1
	return false

static func eat_carcass(st: Dictionary,farm: Dictionary,a: Dictionary,carcass: Dictionary,minutes: float) -> float:
	var sp: Dictionary=SPECIES[a.kind]
	var room: float=maxf(0.0,sp.bite-a.fedToday)
	var c=minf(minf(room,carcass.C),sp.bite*minutes/60.0)
	if c<=1e-12:
		return 0.0
	var n: float=carcass.N*c/carcass.C if carcass.C>0 else 0.0
	carcass.C-=c
	carcass.N-=n
	_tally(st,a.kind,"meat",c)
	_assimilate(st,a,_stock(c,n),sp.assim,_soil(farm,a.x,a.y))
	a.fedToday+=c
	a.lastMeal="meat"
	return c

## Moves one Chebyshev step toward the best neighbouring cell of the animal's diet,
## respecting the paddock. Off-screen walk only; observed animals walk for real.
static func _lod_move(farm: Dictionary,a: Dictionary) -> bool:
	if farm.has("campaign") and PoultryCare.is_owned(a):
		return false  # WorldSim advances owned poultry along swept, timed routes.
	var sp: Dictionary=SPECIES[a.kind]
	var here: int=cell_at(a.x,a.y)
	var home: int=cell_at(a.home[0],a.home[1])
	var best: int=here
	var best_food: float=food_available(farm,a.kind,a.x,a.y)
	var hx: int=here%COLS
	var hy: int=here/COLS
	for dy in [-1,0,1]:
		for dx in [-1,0,1]:
			var nx: int=hx+dx
			var ny: int=hy+dy
			if nx<0 or ny<0 or nx>=COLS or ny>=ROWS or (dx==0 and dy==0):
				continue
			if sp.paddock>=0 and maxi(absi(nx-home%COLS),absi(ny-home/COLS))>int(sp.paddock):
				continue
			var food: float=food_available(farm,a.kind,(nx+0.5)*CELL_W,(ny+0.5)*CELL_H)
			if food>best_food*1.15+1e-9:
				best_food=food
				best=ny*COLS+nx
	if best!=here:
		a.x=(best%COLS+0.5)*CELL_W
		a.y=(best/COLS+0.5)*CELL_H
		return true
	return false

## Daily demography and LOD foraging for animals not observed in real time.
static func daily(st: Dictionary,farm: Dictionary,day: int,cl: Dictionary,observed: bool=false) -> Dictionary:
	seed_offset=int(st.get("seed",0))
	var events: Array=[]
	var month: int=int(cl.month)
	for d in st.carcasses:
		var soil=_soil(farm,d.x,d.y)
		var k: float=0.03+0.08*clampf((cl.tempC+2.0)/22.0,0.0,1.0)
		var c: float=d.C*k
		var n: float=d.N*k
		if d.C<1e-6:
			c=d.C
			n=d.N
		d.C-=c
		d.N-=n
		soil.litterC+=c/AREA
		soil.litterN+=n/AREA
		st.ledger.carcassDecayC+=c
		st.ledger.carcassDecayN+=n
	st.carcasses=st.carcasses.filter(func(d): return d.C+d.N>1e-12)
	for a in st.animals:
		if not a.alive or a.kind=="fox":
			continue
		var sp: Dictionary=SPECIES[a.kind]
		if a.kind=="rabbit" and int(a.age)<RABBIT.weaning:
			continue
		var cap: float=sp.reserve*_scale(a)*_lact(a)
		_landscape(st,a,day,month)
		var target: float=intake_target(a)
		# Owned campaign poultry already ate during observed decisions or timed
		# WorldSim movement. Midnight must not grant another 8 x 100 min meal.
		var timed_poultry: bool=farm.has("campaign") and PoultryCare.is_owned(a)
		if a.reserve.C<cap*0.9 and not timed_poultry:
			var guard=0
			while a.fedToday<target*0.98 and guard<8:
				var got=feed(st,farm,a,FEED_MINUTES/3.0)
				guard+=1
				if got<=1e-9:
					if observed:
						break
					if not _lod_move(farm,a):
						break
			if sp.managed and a.fedToday<target*0.98 and str(st.get("profile","qa"))!="campaign":
				_managed_feed(st,farm,a,target-a.fedToday)
	_fox_daily(st,farm,day,cl,events,observed)
	_laying(st,farm,day,cl,events)
	_brooding(st,farm,day,events)
	_milking(st,farm,day,cl,events)
	var males_ok: Array=[]
	for a in alive_of(st,"rabbit"):
		if a.sex=="M" and int(a.age)>=RABBIT.maturity and a.hunger<0.75:
			males_ok.append(a)
	var newborn: Array=[]
	for a in st.animals:
		if a.alive:
			a.lactating=0
	for a in st.animals:
		if a.alive and a.kind=="rabbit" and int(a.age)<RABBIT.weaning:
			var mother=find(st,int(a.motherId))
			if mother!=null and mother.alive:
				mother.lactating=int(mother.get("lactating",0))+1
				# Milk C:N ~6.5 (fat+protein+lactose), supply sized to the kit's need.
				var kit_need: float=SPECIES.rabbit.need*_scale(a)*1.4
				var mc=minf(minf(kit_need,mother.reserve.C),mother.reserve.N*MILK_CN)
				mother.reserve.C-=mc
				mother.reserve.N-=mc/MILK_CN
				a.reserve.C+=mc
				a.reserve.N+=mc/MILK_CN
				a.x=mother.x
				a.y=mother.y
				a.deficitToday=0.0 if a.reserve.C>0 else a.deficitToday
	for a in st.animals:
		if not a.alive:
			continue
		var sp: Dictionary=SPECIES[a.kind]
		a.age=int(a.age)+1
		_growth(a)
		a.hungryDays=int(a.hungryDays)+1 if a.deficitToday>1e-8 else 0
		a.deficitToday=0.0
		a.fedToday=0.0
		a.cooldown=maxi(0,int(a.cooldown)-1)
		a.peakC=maxf(float(a.get("peakC",a.C)),a.C)
		if a.C<float(a.peakC)*0.5 or int(a.hungryDays)>=14:
			die(st,a,"hunger")
			events.append("%s %d morreu de fome" % [a.kind,a.id])
			continue
		# M15: senescência gradual (vidas M15: vaca 6500 d ~18 anos, galinha 2600 ~7, galo 2400, esquilo 2000, cardeal 1500): a partir de 70% da vida o risco diário sobe até a certeza
		var fr: float=float(a.age)/float(sp.life)
		var old_death: bool=int(a.age)>=int(sp.life) or (fr>0.7 and noise(int(a.age)+int(st.get("day",0)),int(a.id)+4242)<(fr-0.7)/0.3*0.012)
		if old_death:
			die(st,a,"age")
			events.append("%s %d morreu de velhice" % [a.kind,a.id])
			continue
		var target: float=sp.body*_scale(a)
		var g=minf(minf(minf(0.006 if a.kind=="rabbit" else 0.014,maxf(0.0,target-a.C)),a.reserve.C),a.reserve.N*sp.cn)
		a.reserve.C-=g
		a.reserve.N-=g/sp.cn
		a.C+=g
		a.N+=g/sp.cn
		if a.kind!="rabbit":
			continue
		if a.pregnancy!=null:
			if int(a.hungryDays)>=3:
				_return(st,_soil(farm,a.x,a.y),a.pregnancy.C,a.pregnancy.N)
				a.pregnancy=null
				a.cooldown=20
				events.append("gestação interrompida por fome")
			elif day>=int(a.pregnancy.due):
				var kits: int=int(a.pregnancy.kits)
				for k in range(kits):
					var kit=individual(st.nextId,"rabbit",a.x,a.y,"F" if noise(day,st.nextId)<0.5 else "M",0,0.16)
					kit.C=a.pregnancy.C/kits*0.8
					kit.N=a.pregnancy.N/kits*0.8
					kit.reserve=_stock(a.pregnancy.C/kits*0.2,a.pregnancy.N/kits*0.2)
					kit.peakC=kit.C
					kit.motherId=a.id
					kit.home=[a.x,a.y]
					st.nextId+=1
					newborn.append(kit)
					st.births+=1
				a.pregnancy=null
				a.cooldown=RABBIT.postpartum
				events.append("nasceram %d filhotes de coelho" % kits)
		elif a.sex=="F" and int(a.age)>=RABBIT.maturity and int(a.cooldown)==0 and month>=RABBIT.breedFrom and month<=RABBIT.breedTo:
			var kits2: int=RABBIT.kits
			var cost: float=kits2*RABBIT.kitC
			if a.reserve.C>=cost+0.04 and a.reserve.N>=cost/4.0+0.004:
				var mate=null
				for m in males_ok:
					if Vector2(m.x,m.y).distance_to(Vector2(a.x,a.y))<260:
						mate=m
						break
				if mate!=null:
					a.seekMate=null
					a.reserve.C-=cost
					a.reserve.N-=cost/4.0
					a.pregnancy={"C":cost,"N":cost/4.0,"due":day+RABBIT.gestation,"kits":kits2}
					st.conceptions+=1
				else:
					var best=null
					for m in alive_of(st,"rabbit"):
						if m.sex=="M" and int(m.age)>=RABBIT.maturity and (best==null or Vector2(m.x,m.y).distance_to(Vector2(a.x,a.y))<Vector2(best.x,best.y).distance_to(Vector2(a.x,a.y))):
							best=m
					if best!=null and observed:
						a.seekMate=[best.x,best.y]
					elif best!=null:
						var to=Vector2(best.x,best.y)-Vector2(a.x,a.y)
						var stepv=to.limit_length(120.0)
						a.x+=stepv.x
						a.y+=stepv.y
						a.home=[a.x,a.y]
	st.animals.append_array(newborn)
	_boundaries(st,farm,day,month,events)
	_fox_vacancy(st,day,events)
	st.animals=st.animals.filter(func(a): return a.alive)
	return {"events":events}

static func _fox_daily(st: Dictionary,farm: Dictionary,day: int,cl: Dictionary,events: Array,observed: bool) -> void:
	var month: int=int(cl.month)
	for a in alive_of(st,"fox"):
		var sp: Dictionary=SPECIES.fox
		_landscape(st,a,day,month)
		var target: float=intake_target(a)
		if not a.away:
			for d in st.carcasses:
				if a.fedToday>=target*1.4:
					break
				eat_carcass(st,farm,a,d,60.0)
		# Wild fruit on the map (omnivore): walk to the richest berry cell.
		if not a.away and a.fedToday<target*0.98:
			var guard=0
			while a.fedToday<target*0.98 and guard<6:
				var got=feed(st,farm,a,FEED_MINUTES/3.0)
				guard+=1
				if got<=1e-9:
					if observed or not _lod_move(farm,a):
						break
		var prey: Array=alive_of(st,"rabbit")
		var camp=farm.get("campaign")
		var exposed: Array=[]
		var owned_hens: Array=[]
		if camp!=null:
			for h in alive_of(st,"hen"):
				if str(h.get("owner",""))!="":
					owned_hens.append(h)
					if not PoultryCare.protected(farm,h):
						exposed.append(h)
		var shortfall: float=maxf(0.0,target*1.2-a.fedToday)
		if camp!=null and not a.away and not owned_hens.is_empty() and exposed.is_empty() and noise(day,21)<0.35:
			# Same decision as the observed fox: a closed, repaired coop blocks access.
			camp.flags.fox_visits+=1
			camp.flags.fox_blocked+=1
			events.append("Pegadas de raposa junto ao galinheiro: a porta fechada protegeu as galinhas.")
		if shortfall>1e-9 and a.reserve.C<sp.reserve*0.7:
			var pool: Array=prey+exposed
			if not observed and not a.away and not pool.is_empty() and noise(day,7)<0.3:
				var victim=pool[int(noise(day,11)*pool.size())%pool.size()]
				if victim.kind=="hen" and rooster_guard(st,day):
					camp.counters["galo_alarmes"]=int(camp.counters.get("galo_alarmes",0))+1
					events.append("O galo deu o alarme e a raposa recuou.")
				elif attempt_kill(st,farm,a,victim,day):
					if victim.kind=="hen":
						camp.flags.hens_lost+=1
						events.append("A raposa levou uma galinha que estava fora do abrigo fechado.")
					else:
						events.append("raposa capturou coelho %d" % victim.id)
					eat_carcass(st,farm,a,st.carcasses[-1],90.0)
		# The farm is ~0.5% of a gray fox home range: visits are episodic.
		var lure: float=0.15+0.04*prey.size()
		a.away=noise(day,5)>clampf(lure,0.15,0.5)

## Territorial guard (M10): an owned adult rooster raises the alarm against a predator at the flock about 45% of the nights,
## and the predator retreats without a kill. No rooster, no alarm (a species-specific consequence of keeping one).
static func rooster_guard(st: Dictionary,day: int) -> bool:
	for r in alive_of(st,"rooster"):
		if str(r.get("owner",""))!="" and not bool(r.get("chick",false)) and not r.away and noise(day,int(r.id)+31)<0.45:
			return true
	return false

## Eggs are laid only by adult owned hens that ate enough today, are in condition and have a
## hen-day light cycle. The egg is taken from the hen's reserve (C and N), never created.
## No rooster is needed; eggs are unfertilised in M06.
const MILK_L=6.0          ## litres per well-fed day (hypothesis, not calibrated)
const MILK_C_L=0.055      ## kg C per litre of milk (fat+protein+lactose)
const MILK_N_L=0.0053     ## kg N per litre (protein / 6.38)
const MILK_CAP_L=14.0     ## uncollected milk cap: beyond it the cow simply stops being milked (no matter is created)

## Owned lactating cows give milk from their own reserve when well fed (same accounting as eggs: ledger.eggC/eggN leaves the fauna, lands in campaign.milk).
static func _milking(st: Dictionary,farm: Dictionary,day: int,cl: Dictionary,events: Array) -> void:
	var camp=farm.get("campaign")
	if camp==null:
		return
	if not camp.has("milk"):
		camp["milk"]={"L":0.0,"C":0.0,"N":0.0,"stale":0}
	var pool: Dictionary=camp.milk
	pool["stale"]=int(pool.stale)+1 if float(pool.L)>=8.0 else 0
	for a in alive_of(st,"cow"):
		if str(a.get("owner",""))=="" or not bool(a.get("dairy",false)) or a.away:
			continue
		var ratio: float=clampf(float(a.fedToday)/maxf(intake_target(a),1e-9),0.0,1.0)
		if ratio<0.6:
			continue                                     # poorly fed cows dry up for the day (visible in the vet's report)
		var litres: float=MILK_L*ratio*(0.9+0.2*noise(day,int(a.id)+700))
		litres=minf(litres,MILK_CAP_L-float(pool.L))
		if int(pool.stale)>=3:
			litres*=0.4                                  # milk left in the udder for days: production falls
		var c_need: float=litres*MILK_C_L
		var n_need: float=litres*MILK_N_L
		if litres<=0.01 or a.reserve.C<c_need+0.05 or a.reserve.N<n_need+0.004:
			continue
		a.reserve.C-=c_need
		a.reserve.N-=n_need
		st.ledger.eggC+=c_need
		st.ledger.eggN+=n_need
		pool.L=float(pool.L)+litres
		pool.C=float(pool.C)+c_need
		pool.N=float(pool.N)+n_need
		camp.counters["milkL"]=float(camp.counters.get("milkL",0.0))+litres

## A purchased lactating cow arrives (boundary input accounted by the ledger, like hens).
static func spawn_cow(st: Dictionary,x: float,y: float) -> Dictionary:
	var ind=individual(st.nextId,"cow",x,y,"F",1100)
	st.nextId+=1
	ind.owner="player"
	ind["dairy"]=true     # separate from the per-day "lactating" flag (recomputed daily for rabbits)
	st.ledger.purchasedC+=ind.C+ind.reserve.C
	st.ledger.purchasedN+=ind.N+ind.reserve.N
	st.animals.append(ind)
	return ind

const CHICK_DAYS=140          ## days from hatching to adult (laying age for hens)
const CHICK_SCALE0=0.12       ## hatchling body share of the adult body
const BROOD_DAYS=21
const MAX_BROOD=4
const HATCH_RATE=0.75         ## fertile eggs that hatch (hypothesis); the rest returns to the soil with its carbon and nitrogen

## Broody hen: while a brood is active the chosen hen stays on the nest (does not lay). After BROOD_DAYS the eggs hatch into chicks that
## owe their body to the egg C/N (campaign.brood pool -> fauna ledger.hatchC/N); eggs that fail return to the soil at the nest.
static func _brooding(st: Dictionary,farm: Dictionary,day: int,events: Array) -> void:
	var camp=farm.get("campaign")
	if camp==null or not camp.has("brood") or int(camp.brood.eggs)<=0:
		return
	var b: Dictionary=camp.brood
	var hen: Variant=find(st,int(b.hen))
	var rooster_ok: bool=false
	for r in alive_of(st,"rooster"):
		if str(r.get("owner",""))!="":
			rooster_ok=true
	if hen==null or not hen.alive or not rooster_ok or int(hen.hungryDays)>=3:
		# abandoned: eggs go cold and return to the soil (matter conserved)
		var nx: float=902.0
		var ny: float=326.0
		st.ledger["hatchC"]=float(st.ledger.get("hatchC",0.0))+float(b.C)     # the pool passes through the fauna books and goes back to the soil
		st.ledger["hatchN"]=float(st.ledger.get("hatchN",0.0))+float(b.N)
		_return(st,_soil(farm,nx,ny),float(b.C),float(b.N))
		events.append("A choca foi interrompida: os ovos esfriaram.")
		b.eggs=0
		b.C=0.0
		b.N=0.0
		b.hen=-1
		if hen!=null:
			hen["brooding"]=false
		return
	if day-int(b.day)<BROOD_DAYS:
		return
	var n: int=int(b.eggs)
	var per_c: float=float(b.C)/float(n)
	var per_n: float=float(b.N)/float(n)
	var hatched: int=mini(n,int(floor(float(n)*HATCH_RATE+noise(day,int(hen.id)*10+900))))     # expected rate with one draw: 4 eggs -> 3 chicks
	var lost: int=n-hatched
	st.ledger["hatchC"]=float(st.ledger.get("hatchC",0.0))+float(b.C)
	st.ledger["hatchN"]=float(st.ledger.get("hatchN",0.0))+float(b.N)
	if lost>0:
		_return(st,_soil(farm,hen.x,hen.y),per_c*lost,per_n*lost)
	for i in range(hatched):
		var sex: String="F" if noise(day,int(hen.id)*10+i+950)<0.55 else "M"
		var kind: String="hen" if sex=="F" else "rooster"
		var ch=individual(st.nextId,kind,hen.x+float(i)*3.0,hen.y,sex,0,CHICK_SCALE0)
		ch.C=per_c*0.8
		ch.N=per_n*0.8
		ch.reserve=_stock(per_c*0.2,per_n*0.2)
		ch.peakC=ch.C
		ch["owner"]="player"
		ch["chick"]=true
		ch.motherId=hen.id
		ch.species_id="chicken"
		st.nextId+=1
		st.animals.append(ch)
		st.births+=1
	if hatched>0:
		events.append("Nasceram %d pintinhos!" % hatched)
	else:
		events.append("Nenhum ovo chocou desta vez.")
	camp.counters["chicks"]=int(camp.counters.get("chicks",0))+hatched
	hen["brooding"]=false
	b.eggs=0
	b.C=0.0
	b.N=0.0
	b.hen=-1

## Chicks grow: assimilated reserve becomes body (matter moves between pools of the same animal), until adult.
static func _growth(a: Dictionary) -> void:
	if not bool(a.get("chick",false)):
		return
	var sp: Dictionary=SPECIES[a.kind]
	var target: float=sp.body*_scale(a)
	var dc: float=minf(maxf(0.0,target-a.C),a.reserve.C*0.6)
	var dn: float=dc/sp.cn
	if dn>a.reserve.N:
		dn=a.reserve.N
		dc=dn*sp.cn
	a.C+=dc
	a.N+=dn
	a.reserve.C-=dc
	a.reserve.N-=dn
	a.peakC=maxf(float(a.get("peakC",a.C)),a.C)
	if int(a.age)>=CHICK_DAYS:
		a["chick"]=false

static func _laying(st: Dictionary,farm: Dictionary,day: int,cl: Dictionary,events: Array) -> void:
	var camp=farm.get("campaign")
	if camp==null:
		return
	for a in alive_of(st,"hen"):
		if str(a.get("owner",""))=="" or int(a.age)<140 or a.away or bool(a.get("brooding",false)) or bool(a.get("chick",false)):
			continue
		if a.reserve.C<EGG_C+0.03 or a.reserve.N<EGG_N+0.004:
			continue
		if a.fedToday<intake_target(a)*0.85:
			continue
		if float(cl.daylightHours)<11.5 and noise(day,int(a.id)+500)>0.25:
			continue
		if noise(day,int(a.id)+300)>0.72:
			continue
		a.reserve.C-=EGG_C
		a.reserve.N-=EGG_N
		st.ledger.eggC+=EGG_C
		st.ledger.eggN+=EGG_N
		camp.nest.eggs+=1
		camp.nest.C+=EGG_C
		camp.nest.N+=EGG_N
		camp.counters.eggsLaid+=1

## A purchased adult hen arrives: its body is a managed boundary input (ledger.purchased*).
static func spawn_hen(st: Dictionary,x: float,y: float) -> Dictionary:
	var ind=individual(st.nextId,"hen",x,y,"F",200)
	st.nextId+=1
	ind.owner="player"
	ind.species_id="chicken"
	var home: Vector2=PoultryCare.shelter_point({})
	if home.is_finite():
		ind.home=[home.x,home.y]
	st.ledger.purchasedC+=ind.C+ind.reserve.C
	st.ledger.purchasedN+=ind.N+ind.reserve.N
	st.animals.append(ind)
	return ind

## A purchased adult rooster arrives (boundary input accounted by the ledger, like hens).
static func spawn_rooster(st: Dictionary,x: float,y: float) -> Dictionary:
	var ind=individual(st.nextId,"rooster",x,y,"M",200)
	st.nextId+=1
	ind.owner="player"
	ind.species_id="chicken"
	var home: Vector2=PoultryCare.shelter_point({})
	if home.is_finite():
		ind.home=[home.x,home.y]
	st.ledger.purchasedC+=ind.C+ind.reserve.C
	st.ledger.purchasedN+=ind.N+ind.reserve.N
	st.animals.append(ind)
	return ind

static func _boundaries(st: Dictionary,farm: Dictionary,day: int,month: int,events: Array) -> void:
	var rabbits: Array=alive_of(st,"rabbit")
	# Carrying capacity from measured primary production (take-twice-less-than-half).
	var cap: float=capacity(st,farm,"rabbit")
	if float(rabbits.size())>cap:
		for a in rabbits:
			if int(a.age)>=RABBIT.weaning+10 and int(a.age)<RABBIT.maturity+60 and noise(day,int(a.id))<0.12:
				st.ledger.exportC+=a.C+a.reserve.C+(a.pregnancy.C if a.pregnancy!=null else 0.0)
				st.ledger.exportN+=a.N+a.reserve.N+(a.pregnancy.N if a.pregnancy!=null else 0.0)
				a.pregnancy=null
				a.C=0.0
				a.N=0.0
				a.reserve=_stock()
				a.alive=false
				a.cause="emigration"
				st.emigrants+=1
				events.append("coelho jovem dispersou para fora do vale")
	# Immigration: constant propagule rain (~7/yr in the breeding season), independent of local state (no rescue effect).
	if month>=1 and month<=8 and noise(day,99)<1.0/35.0:
		var sex: String="F" if noise(day,97)<0.5 else "M"
		var ind=individual(st.nextId,"rabbit",8.0,560.0+noise(day,98)*160.0,sex,120)
		st.nextId+=1
		st.ledger.migrantInC+=ind.C+ind.reserve.C
		st.ledger.migrantInN+=ind.N+ind.reserve.N
		st.animals.append(ind)
		st.immigrants+=1
		events.append("coelho disperso chegou pela borda oeste")

static func _fox_vacancy(st: Dictionary,day: int,events: Array) -> void:
	if alive_of(st,"fox").is_empty() and noise(day,77)<1.0/60.0:
		var ind=individual(st.nextId,"fox",1500.0,300.0+noise(day,76)*300.0,"M" if noise(day,75)<0.5 else "F",400)
		st.nextId+=1
		ind.away=true
		st.ledger.migrantInC+=ind.C+ind.reserve.C
		st.ledger.migrantInN+=ind.N+ind.reserve.N
		st.animals.append(ind)
		st.immigrants+=1
		events.append("nova raposa ocupou o território")

## Sustainable animal count from primary production (annualised EMA).
## offtake share: rabbit 0.12, cow 0.45 of net primary production.
static func capacity(st: Dictionary,farm: Dictionary,kind: String) -> float:
	var npp_year: float=float(farm.get("eco",{}).get("npp",0.0))*365.0
	if npp_year<=0:
		npp_year=1000.0
	var sp: Dictionary=SPECIES[kind]
	var share: float=0.12 if kind=="rabbit" else 0.45 if kind=="cow" else 0.05
	var per_animal: float=sp.need*1.15/sp.assim*365.0
	return maxf(2.0 if kind=="rabbit" else 0.0,share*npp_year/per_animal)

static func report(st: Dictionary) -> Dictionary:
	var t=totals(st)
	var l: Dictionary=st.ledger
	var o: Dictionary=st.opening
	var in_c: float=l.eatenPlantC+l.eatenLitterC+l.eatenSeedC+l.eatenMastC+l.eatenBerryC+l.landscapeC+l.migrantInC+l.stockFeedC+l.purchasedC+l.get("hatchC",0.0)
	var in_n: float=l.eatenPlantN+l.eatenLitterN+l.eatenSeedN+l.eatenMastN+l.eatenBerryN+l.landscapeN+l.migrantInN+l.stockFeedN+l.purchasedN+l.get("hatchN",0.0)
	var out_c: float=l.respiredC+l.returnedC+l.carcassDecayC+l.exportC+l.eggC
	var out_n: float=l.returnedN+l.carcassDecayN+l.exportN+l.eggN
	var counts={}
	for a in st.animals:
		if a.alive:
			counts[a.kind]=int(counts.get(a.kind,0))+1
	return {"stock":t,"residualC":o.C+in_c-out_c-t.C,"residualN":o.N+in_n-out_n-t.N,"counts":counts,
		"boundaries":{"ecologicalInC":l.landscapeC+l.migrantInC,"managedInC":l.purchasedC,"internalFeedC":l.stockFeedC,
			"artificialC":0.0,"onMapIntakeC":l.eatenPlantC+l.eatenLitterC+l.eatenSeedC+l.eatenMastC+l.eatenBerryC}}

## Fraction of each species' ingested carbon by source (diagnostic).
static func dependence(st: Dictionary) -> Dictionary:
	var out={}
	for kind in st.sources:
		var src: Dictionary=st.sources[kind]
		var total=0.0
		for k in src:
			total+=src[k]
		var ext=0.0
		for k in ["landscape","purchased"]:
			ext+=src.get(k,0.0)
		out[kind]={"total":total,"external":ext/total if total>0 else 0.0,"landscape":src.get("landscape",0.0)/maxf(total,1e-12),
			"purchased":src.get("purchased",0.0)/maxf(total,1e-12),"onMap":1.0-ext/maxf(total,1e-12)}
	return out

static func soil_exchange(st: Dictionary) -> Dictionary:
	var l: Dictionary=st.ledger
	return {"C":l.eatenPlantC+l.eatenLitterC+l.eatenSeedC+l.eatenMastC+l.eatenBerryC-l.returnedC-l.carcassDecayC,
		"N":l.eatenPlantN+l.eatenLitterN+l.eatenSeedN+l.eatenMastN+l.eatenBerryN-l.returnedN-l.carcassDecayN}

static func validate(st: Dictionary) -> String:
	if int(st.get("schema",0))!=SCHEMA:
		return "fauna schema"
	var ids={}
	for a in st.animals:
		if ids.has(a.id):
			return "id duplicado"
		ids[a.id]=true
		if not SPECIES.has(a.kind):
			return "espécie"
		for v in [a.C,a.N,a.reserve.C,a.reserve.N]:
			if not is_finite(v) or v<-1e-12:
				return "estoque animal"
	var r=report(st)
	if absf(r.residualC)>1e-6 or absf(r.residualN)>1e-6:
		return "balanço fauna C=%s N=%s" % [r.residualC,r.residualN]
	return ""
