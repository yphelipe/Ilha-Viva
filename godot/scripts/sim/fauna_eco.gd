extends RefCounted
## M04 native fauna ecology. Every intake, excretion, death and birth moves
## kg of elemental C and N between explicit stocks: plant/litter pools of the
## 10 m land cells, animal bodies and reserves, carcasses, and declared
## boundaries (respiration to atmosphere, landscape outside the 0.56 ha map,
## purchased livestock ration). Parameters are illustrative gameplay
## hypotheses scaled by Kleiber (M^0.75), not calibrated field values.
const AREA=100.0
const CELL_W=192.0
const CELL_H=112.0
const COLS=8
const ROWS=7
const SCHEMA=1
## need: maintenance kg C/day; bite: max intake kg C/day; body: adult C;
## reserve: reserve C cap; diet: plant|litter|meat; life: max age days.
const SPECIES={
	"rabbit":{"body":0.18,"need":0.014,"bite":0.05,"reserve":0.16,"diet":"plant","life":620,"cn":4.0,"assim":0.75},
	"fox":{"body":0.65,"need":0.035,"bite":0.095,"reserve":0.55,"diet":"meat","life":2600,"cn":4.0,"assim":0.85},
	"cow":{"body":60.0,"need":1.09,"bite":3.0,"reserve":8.0,"diet":"plant","life":99999,"cn":4.0,"assim":0.6,"ration":true},
	"hen":{"body":0.25,"need":0.018,"bite":0.05,"reserve":0.12,"diet":"litter","life":99999,"cn":4.0,"assim":0.7,"ration":true},
	"rooster":{"body":0.3,"need":0.021,"bite":0.055,"reserve":0.14,"diet":"litter","life":99999,"cn":4.0,"assim":0.7,"ration":true},
	"squirrel":{"body":0.07,"need":0.0069,"bite":0.02,"reserve":0.06,"diet":"litter","life":99999,"cn":4.0,"assim":0.75},
	"cardinal":{"body":0.006,"need":0.001,"bite":0.003,"reserve":0.004,"diet":"litter","life":99999,"cn":4.0,"assim":0.75}
}
## Eastern cottontail reproduction (illustrative; literature reports 3–8 kits,
## ~28-day gestation, several litters from late winter to early autumn).
const RABBIT={"maturity":100,"weaning":18,"gestation":28,"kits":4,"kitC":0.012,"postpartum":7,"capacityAdults":6,"capacityTotal":14,"breedFrom":1,"breedTo":8,"browseAssim":0.35}
const SNOW_BLOCK=25.0
const FEED_MINUTES=300.0
const LEDGER=["grazedC","grazedN","litterEatenC","litterEatenN","returnedC","returnedN","respiredC","meatC","meatN",
	"carcassDecayC","carcassDecayN","importC","importN","exportC","exportN","rationC","rationN"]

static func cell_at(x: float,y: float) -> int:
	return clampi(int(floor(y/CELL_H)),0,ROWS-1)*COLS+clampi(int(floor(x/CELL_W)),0,COLS-1)

static func noise(day: int,id: int) -> float:
	var x: int=((day+1)*0x9e3779b1)&0xFFFFFFFF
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
		"away":false,"seekMate":null,"memory":{"food":[],"threat":null},"lastMeal":"none","hunger":0.0}

static func create(animals: Array) -> Dictionary:
	var st={"schema":SCHEMA,"nextId":100,"animals":[],"carcasses":[],"births":0,"conceptions":0,"immigrants":0,"emigrants":0,
		"kills":0,"attempts":0,"escapes":0,"deaths":{"hunger":0,"age":0,"predation":0},"ledger":{},"opening":_stock()}
	for k in LEDGER:
		st.ledger[k]=0.0
	var rabbit_sites: Array=[]
	for a in animals:
		var kind: String=a.kind
		var sex="F" if kind=="hen" else "M" if kind=="rooster" else ("F" if int(a.id)%2==0 else "M")
		var id: int=st.nextId
		st.nextId+=1
		var ind=individual(id,kind,float(a.x),float(a.y),sex,365 if kind!="rabbit" else 160)
		ind.source=str(a.kind)+"_"+str(a.id)
		st.animals.append(ind)
		if kind=="rabbit":
			rabbit_sites.append(Vector2(a.x,a.y))
	# Six founders (3 F, 3 M) instead of the unviable Campo 20 pair. Same art anchors.
	var extra=[["F",Vector2(-26,14)],["M",Vector2(22,-12)],["F",Vector2(30,18)],["M",Vector2(-18,-16)]]
	var sexes_present={"F":0,"M":0}
	for a in st.animals:
		if a.kind=="rabbit":
			a.sex="F" if sexes_present.F<=sexes_present.M else "M"
			sexes_present[a.sex]+=1
	for i in range(extra.size()):
		var base: Vector2=rabbit_sites[i%rabbit_sites.size()] if not rabbit_sites.is_empty() else Vector2(700,560)
		var p: Vector2=base+extra[i][1]
		var ind=individual(st.nextId,"rabbit",p.x,p.y,extra[i][0],130+i*9)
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

static func food_available(farm: Dictionary,kind: String,x: float,y: float) -> float:
	var s: Dictionary=_soil(farm,x,y)
	if s.snow>SNOW_BLOCK:
		return 0.0
	var diet: String=SPECIES[kind].diet
	if diet=="plant":
		return s.plantC*AREA+(s.litterC*AREA*0.2 if kind=="rabbit" else 0.0)
	if diet=="litter":
		return s.litterC*AREA
	return 0.0

## Real-time feeding: called by the behaviour layer while an animal is in an
## eat pose. Transfers actual C/N from the cell it stands on. Returns kg C.
static func feed(st: Dictionary,farm: Dictionary,a: Dictionary,minutes: float) -> float:
	if not a.alive or a.away:
		return 0.0
	var sp: Dictionary=SPECIES[a.kind]
	var scale: float=_scale(a)
	var bite: float=sp.bite*scale*(2.2 if a.get("lactating",0)>0 else 1.0)
	var room: float=maxf(0.0,bite-a.fedToday)
	var want: float=minf(room,bite*minutes/FEED_MINUTES)
	if want<=1e-12:
		return 0.0
	var s: Dictionary=_soil(farm,a.x,a.y)
	if s.snow>SNOW_BLOCK:
		return 0.0
	var got=_stock()
	if sp.diet=="plant":
		var pool=s.plantC*AREA
		var c=minf(want,pool*0.5)
		if c<want*0.25 and a.kind=="rabbit":
			# Winter/overgrazed fallback: dry stems, bark and twigs (litter proxy),
			# poorly digested. Still a real transfer from the cell's litter pool.
			var lc=minf(want-c,s.litterC*AREA*0.2)
			if lc>1e-12:
				var ln: float=s.litterN*lc/(s.litterC*AREA)
				s.litterC-=lc/AREA
				s.litterN-=ln
				st.ledger.litterEatenC+=lc
				st.ledger.litterEatenN+=ln*AREA
				var browse=_stock(lc*RABBIT.browseAssim/sp.assim,ln*AREA*RABBIT.browseAssim/sp.assim)
				var waste=_stock(lc-browse.C,ln*AREA-browse.N)
				_return(st,s,waste.C,waste.N)
				_assimilate(st,a,browse,s)
				a.fedToday+=lc
		if c<=1e-12:
			return 0.0
		var ratio: float=s.plantN/s.plantC if s.plantC>0 else 0.0
		var total: float=s.grassCarbon+s.legumeCarbon
		for g in ["grass","legume"]:
			var share: float=s[g+"Carbon"]/total if total>0 else 0.5
			var gc: float=minf(s[g+"Carbon"],c*share/AREA)
			var gn: float=s[g+"Nitrogen"]*gc/s[g+"Carbon"] if s[g+"Carbon"]>0 else 0.0
			s[g+"Carbon"]-=gc
			s[g+"Nitrogen"]-=gn
			got.C+=gc*AREA
			got.N+=gn*AREA
		s.plantC=s.grassCarbon+s.legumeCarbon
		s.plantN=s.grassNitrogen+s.legumeNitrogen
		st.ledger.grazedC+=got.C
		st.ledger.grazedN+=got.N
	elif sp.diet=="litter":
		var c2=minf(want,s.litterC*AREA*0.2)
		if c2<=1e-12:
			return 0.0
		var n2: float=s.litterN*c2/(s.litterC*AREA)
		s.litterC-=c2/AREA
		s.litterN-=n2
		got=_stock(c2,n2*AREA)
		st.ledger.litterEatenC+=got.C
		st.ledger.litterEatenN+=got.N
	else:
		return 0.0
	_assimilate(st,a,got,s)
	a.fedToday+=got.C
	return got.C

static func _assimilate(st: Dictionary,a: Dictionary,got: Dictionary,soil) -> void:
	var sp: Dictionary=SPECIES[a.kind]
	var cap: float=sp.reserve*_scale(a)*(1.5 if a.get("lactating",0)>0 else 1.0)
	var keep_c=minf(got.C*sp.assim,maxf(0.0,cap-a.reserve.C))
	var keep_n=minf(got.N*sp.assim,maxf(0.0,cap/sp.cn-a.reserve.N))
	a.reserve.C+=keep_c
	a.reserve.N+=keep_n
	var rc: float=got.C-keep_c
	var rn: float=got.N-keep_n
	if soil==null:
		st.ledger.exportC+=rc
		st.ledger.exportN+=rn
	else:
		_return(st,soil,rc,rn)

static func _scale(a: Dictionary) -> float:
	if a.kind=="rabbit":
		return minf(1.0,0.16+float(a.age)/RABBIT.maturity)
	return 1.0

## Continuous maintenance (minutes of game time). Reserve first, then tissue.
static func metabolize(st: Dictionary,farm: Dictionary,minutes: float,temp: float) -> void:
	for a in st.animals:
		if not a.alive:
			continue
		var sp: Dictionary=SPECIES[a.kind]
		var cold: float=clampf((8.0-temp)/20.0,0.0,1.0)*0.35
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

## Capture attempt resolved by the behaviour layer on real contact. Vegetation
## cover and prey condition lower success; deterministic per day/prey.
static func attempt_kill(st: Dictionary,farm: Dictionary,fox: Dictionary,prey: Dictionary,day: int) -> bool:
	if not fox.alive or not prey.alive:
		return false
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

## Real-time scavenging/eating from a carcass near the predator.
static func eat_carcass(st: Dictionary,farm: Dictionary,a: Dictionary,carcass: Dictionary,minutes: float) -> float:
	var sp: Dictionary=SPECIES[a.kind]
	var room: float=maxf(0.0,sp.bite-a.fedToday)
	var c=minf(minf(room,carcass.C),sp.bite*minutes/60.0)
	if c<=1e-12:
		return 0.0
	var n: float=carcass.N*c/carcass.C if carcass.C>0 else 0.0
	carcass.C-=c
	carcass.N-=n
	st.ledger.meatC+=c
	st.ledger.meatN+=n
	_assimilate(st,a,_stock(c,n),_soil(farm,a.x,a.y))
	a.fedToday+=c
	a.lastMeal="meat"
	return c

## Daily demography and LOD foraging for animals not observed in real time.
static func daily(st: Dictionary,farm: Dictionary,day: int,cl: Dictionary,observed: bool=false) -> Dictionary:
	var events: Array=[]
	var month: int=int(cl.month)
	# Carcass decomposition to litter (scavengers/decomposers), temperature driven.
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
	# LOD foraging: complete the daily ration of animals that ate little live.
	for a in st.animals:
		if not a.alive or a.kind=="fox":
			continue
		var sp: Dictionary=SPECIES[a.kind]
		if a.kind=="rabbit" and int(a.age)<RABBIT.weaning:
			continue
		var lact: float=2.2 if a.get("lactating",0)>0 else 1.0
		var target: float=minf(sp.bite,sp.need*4.0)*_scale(a)*lact
		if a.reserve.C<sp.reserve*_scale(a)*0.8*lact and a.fedToday<target:
			var guard=0
			while a.fedToday<target and guard<6:
				var got=feed(st,farm,a,FEED_MINUTES/3.0)
				guard+=1
				if got<=1e-9:
					if observed:
						break
					_lod_move_to_food(farm,a)
		if sp.get("ration",false) and a.reserve.C<sp.reserve*0.35:
			var rc: float=sp.reserve*0.6-a.reserve.C
			st.ledger.rationC+=rc
			st.ledger.rationN+=rc/20.0
			_assimilate(st,a,_stock(rc,rc/20.0),_soil(farm,a.x,a.y))
	_fox_daily(st,farm,day,cl,events,observed)
	# Ageing, starvation, growth, reproduction.
	var males_ok: Array=[]
	for a in alive_of(st,"rabbit"):
		if a.sex=="M" and int(a.age)>=RABBIT.maturity and a.hunger<0.75:
			males_ok.append(a)
	var newborn: Array=[]
	for a in st.animals:
		if a.alive:
			a.lactating=0
	# Nursing first: the mother's reserve feeds each kit; no new matter.
	for a in st.animals:
		if a.alive and a.kind=="rabbit" and int(a.age)<RABBIT.weaning:
			var mother=find(st,int(a.motherId))
			if mother!=null and mother.alive:
				mother.lactating=int(mother.get("lactating",0))+1
				var mc=minf(minf(0.0075,mother.reserve.C),mother.reserve.N*4.0)
				mother.reserve.C-=mc
				mother.reserve.N-=mc/4.0
				a.reserve.C+=mc
				a.reserve.N+=mc/4.0
				a.x=mother.x
				a.y=mother.y
				a.deficitToday=0.0 if a.reserve.C>0 else a.deficitToday
	for a in st.animals:
		if not a.alive:
			continue
		var sp: Dictionary=SPECIES[a.kind]
		a.age=int(a.age)+1
		a.hungryDays=int(a.hungryDays)+1 if a.deficitToday>1e-8 else 0
		a.deficitToday=0.0
		a.fedToday=0.0
		a.cooldown=maxi(0,int(a.cooldown)-1)
		a.peakC=maxf(float(a.get("peakC",a.C)),a.C)
		if a.C<float(a.peakC)*0.5 or int(a.hungryDays)>=14:
			die(st,a,"hunger")
			events.append("%s %d morreu de fome" % [a.kind,a.id])
			continue
		if int(a.age)>=int(sp.life):
			die(st,a,"age")
			events.append("%s %d morreu de velhice" % [a.kind,a.id])
			continue
		# Structural growth of juveniles from reserves (C:N 4).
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
					# Mate seeking: move toward the nearest adult male.
					var best=null
					for m in alive_of(st,"rabbit"):
						if m.sex=="M" and int(m.age)>=RABBIT.maturity and (best==null or Vector2(m.x,m.y).distance_to(Vector2(a.x,a.y))<Vector2(best.x,best.y).distance_to(Vector2(a.x,a.y))):
							best=m
					if best!=null and observed:
						a.seekMate=[best.x,best.y]
					elif best!=null:
						# Mate search: she travels toward him (≤120 px/day off-screen).
						var to=Vector2(best.x,best.y)-Vector2(a.x,a.y)
						var stepv=to.limit_length(120.0)
						a.x+=stepv.x
						a.y+=stepv.y
						a.home=[a.x,a.y]
	st.animals.append_array(newborn)
	_boundaries(st,day,month,events)
	_fox_vacancy(st,day,events)
	st.animals=st.animals.filter(func(a): return a.alive)
	return {"events":events}

static func _lod_move_to_food(farm: Dictionary,a: Dictionary) -> void:
	# Move one cell toward the best neighbouring food (abstracted off-screen walk).
	var here: int=cell_at(a.x,a.y)
	var best: int=here
	var best_food: float=-1.0
	var hx: int=here%COLS
	var hy: int=here/COLS
	for dy in [-1,0,1]:
		for dx in [-1,0,1]:
			var nx: int=hx+dx
			var ny: int=hy+dy
			if nx<0 or ny<0 or nx>=COLS or ny>=ROWS:
				continue
			var j: int=ny*COLS+nx
			var food: float=food_available(farm,a.kind,(nx+0.5)*CELL_W,(ny+0.5)*CELL_H)
			if food>best_food+1e-9:
				best_food=food
				best=j
	if best!=here:
		a.x=(best%COLS+0.5)*CELL_W
		a.y=(best/COLS+0.5)*CELL_H

## Gray fox: the 0.56 ha farm is a small part of its home range. Days away are
## modelled as an explicit landscape boundary (import of prey, export of excreta).
static func _fox_daily(st: Dictionary,farm: Dictionary,day: int,cl: Dictionary,events: Array,observed: bool=false) -> void:
	for a in alive_of(st,"fox"):
		var sp: Dictionary=SPECIES.fox
		# On-map LOD scavenging of carcasses not consumed in real time.
		if not a.away:
			for d in st.carcasses:
				if a.fedToday>=sp.need*1.5:
					break
				eat_carcass(st,farm,a,d,60.0)
		var prey: Array=alive_of(st,"rabbit")
		var shortfall: float=maxf(0.0,sp.need*1.6-a.fedToday)
		if shortfall>1e-9 and a.reserve.C<sp.reserve*0.7:
			if not observed and not a.away and not prey.is_empty() and noise(day,7)<0.3:
				# Unobserved night hunt on the farm.
				var victim=prey[int(noise(day,11)*prey.size())%prey.size()]
				if attempt_kill(st,farm,a,victim,day):
					events.append("raposa capturou coelho %d" % victim.id)
					eat_carcass(st,farm,a,st.carcasses[-1],90.0)
					shortfall=maxf(0.0,sp.need*1.6-a.fedToday)
			if shortfall>1e-9:
				# Landscape foraging off the map: rodents, insects, fruit.
				var success: float=0.55+0.4*noise(day,3)
				var c: float=minf(shortfall,sp.bite)*success
				st.ledger.importC+=c
				st.ledger.importN+=c/5.0
				_assimilate(st,a,_stock(c,c/5.0),null)
				a.fedToday+=c
		# Presence on the farm tomorrow: rabbits attract it; otherwise roams away.
		# The farm is ~0.5% of a gray fox home range: visits are episodic.
		var lure: float=0.15+0.04*prey.size()
		a.away=noise(day,5)>clampf(lure,0.15,0.5)

static func _boundaries(st: Dictionary,day: int,month: int,events: Array) -> void:
	var rabbits: Array=alive_of(st,"rabbit")
	var adults: Array=rabbits.filter(func(a): return int(a.age)>=RABBIT.maturity)
	var f: int=adults.filter(func(a): return a.sex=="F").size()
	var m: int=adults.size()-f
	# Dispersal: juveniles leave when the farm holds its social capacity.
	if adults.size()>=RABBIT.capacityAdults or rabbits.size()>RABBIT.capacityTotal:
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
	# Rescue effect: rare dispersers arrive when a sex is missing (explicit import).
	if (f==0 or m==0) and month>=1 and month<=8 and noise(day,99)<1.0/40.0:
		var sex: String="F" if f==0 else "M"
		var ind=individual(st.nextId,"rabbit",8.0,560.0+noise(day,98)*160.0,sex,120)
		st.nextId+=1
		st.ledger.importC+=ind.C+ind.reserve.C
		st.ledger.importN+=ind.N+ind.reserve.N
		st.animals.append(ind)
		st.immigrants+=1
		events.append("coelho disperso chegou pela borda oeste")

## Vacant fox territory is recolonised by a disperser after some weeks (import).
static func _fox_vacancy(st: Dictionary,day: int,events: Array) -> void:
	if alive_of(st,"fox").is_empty() and noise(day,77)<1.0/60.0:
		var ind=individual(st.nextId,"fox",1500.0,300.0+noise(day,76)*300.0,"M" if noise(day,75)<0.5 else "F",400)
		st.nextId+=1
		ind.away=true
		st.ledger.importC+=ind.C+ind.reserve.C
		st.ledger.importN+=ind.N+ind.reserve.N
		st.animals.append(ind)
		st.immigrants+=1
		events.append("nova raposa ocupou o território")

static func report(st: Dictionary) -> Dictionary:
	var t=totals(st)
	var l: Dictionary=st.ledger
	var o: Dictionary=st.opening
	var in_c: float=l.grazedC+l.litterEatenC+l.importC+l.rationC
	var in_n: float=l.grazedN+l.litterEatenN+l.importN+l.rationN
	var out_c: float=l.respiredC+l.returnedC+l.carcassDecayC+l.exportC
	var out_n: float=l.returnedN+l.carcassDecayN+l.exportN
	var counts={}
	for a in st.animals:
		if a.alive:
			counts[a.kind]=int(counts.get(a.kind,0))+1
	return {"stock":t,"residualC":o.C+in_c-out_c-t.C,"residualN":o.N+in_n-out_n-t.N,"counts":counts}

## Soil-side boundary for the land balance: what fauna removed minus returned.
static func soil_exchange(st: Dictionary) -> Dictionary:
	var l: Dictionary=st.ledger
	return {"C":l.grazedC+l.litterEatenC-l.returnedC-l.carcassDecayC,"N":l.grazedN+l.litterEatenN-l.returnedN-l.carcassDecayN}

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
