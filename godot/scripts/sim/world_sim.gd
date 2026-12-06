extends RefCounted
## M04 global world: one deterministic clock drives land, garden, freshwater
## and fauna. Presentation reads this state; it never owns the simulation.
const SoloVivo=preload("res://scripts/sim/solo_vivo.gd")
const Oport=preload("res://scripts/sim/oportunidades.gd")
const Climate=preload("res://scripts/sim/climate.gd")
const Farm=preload("res://scripts/sim/farm.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const PoultryCare=preload("res://scripts/sim/poultry_care.gd")
const Movimento=preload("res://scripts/sim/movimento.gd")
const Regional=preload("res://scripts/sim/fauna_regional.gd")
const Reimplantacao=preload("res://scripts/sim/reimplantacao.gd")
const Aquatic=preload("res://scripts/aquatic.gd")
const Gelo=preload("res://scripts/sim/gelo.gd")
const Ecology=preload("res://scripts/sim/ecology.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const Appearance=preload("res://scripts/sim/appearance.gd")
const SCHEMA=3
const SEED=4801
const START_MINUTE=6*60+30
const POULTRY_STEP_MINUTES: float=10.0

var state: Dictionary={}
var events: Array=[]
var observed: bool=false
var sleeping: bool=false
## Runtime adapters are not serialized. The scene supplies real swept physics;
## a standalone model uses PoultryCare's canonical geometry with declared limits.
var poultry_route_provider: Callable=Callable()
var dirty_positions: Dictionary={}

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
	var profile: String=str(opts.get("profile","qa"))
	if profile=="campaign":
		var drop: Array=fo.get("drop",[]).duplicate()
		for k in ["cow","hen","rooster"]:
			if not drop.has(k):
				drop.append(k)
		fo.drop=drop
		var camp=Campaign.create(beds if not beds.is_empty() else Farm.bed_indices(farm.world))
		camp.coop=opts.get("coop",{"x":1245.0,"y":325.0})
		camp.layout_v=Reimplantacao.LAYOUT_V        # campanha nova já nasce no layout reimplantado
		camp.delivery=opts.get("delivery",{"x":735.0,"y":438.0})
		farm.campaign=camp
	var st: Dictionary={"schema":SCHEMA,"game":"ilha-viva","milestone":"M06","profile":profile,"seed":seed,"minute":float(START_MINUTE),
		"env":{"rain":float(opts.get("rain",1.0)),"temp":float(opts.get("temp",0.0))},
		"farm":farm,"aquatic":aq,"fauna":Fauna.create(animals,fo),"journal":[]}
	if profile=="campaign":
		st["regional_atlas"]=bool(opts.get("regional_atlas",false))
		st["appearance"]=Appearance.default_profile()     # NEW game: traditional farmer, not yet confirmed -> the creator opens first
	return st

static func tree_positions(sprites: Array) -> Array:
	var out: Array=[]
	for e in sprites:
		if e.has("tree") and float(e.x)<1536.0 and float(e.y)<784.0:       # M16: a grade ecológica/hidrológica é só da região 1; árvores do povoado não sombreiam as células
			out.append([float(e.x),float(e.y)])
	return out

static func _climate(world: Dictionary,seed: int,rain: float,temp: float) -> Dictionary:
	var c=Climate.weather(int(world.day),seed)
	c.rainMm*=rain
	c.tempC+=temp+Climate.cold_snap(int(world.day),seed)      # M15: ondas de frio persistentes no inverno (base do gelo)
	return c

func setup(s: Dictionary) -> void:
	state=s
	dirty_positions.clear()
	Reimplantacao.migrate(state)       # M17-B: saves anteriores à reimplantação do galinheiro (idempotente)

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

## Contexto diário estável: independe da posição, câmera e hora de visita.
func regional_context() -> Dictionary:
	var cl: Dictionary=climate()
	var season: int=Climate.season_index(int(cl.month))
	return {"month":int(cl.month)+1,"hour":state.minute/60.0,"tempC":float(cl.tempC),"rain":float(cl.rainMm),"food":[0.9,0.95,0.8,0.45][season],"shelter":0.75,"snow":float(cl.tempC)<=0.5 and float(cl.rainMm)>0.0,"gelo":Gelo.mean_cover(state)}

func sync_regional_fauna() -> void:
	if not is_campaign() or int(state.get("fauna_regional",{}).get("last_day",-1))>=day():
		return
	var ctx: Dictionary=regional_context()
	var regions: Dictionary=Regional.territory_contexts(ctx,bool(state.get("regional_atlas",false)))
	Regional.daily(state,Regional.valley_context(ctx,regions),day())

func advance(minutes: float) -> Array:
	var out: Array=[]
	while minutes>0:
		sync_regional_fauna()
		var step=minf(minutes,1440.0-state.minute)
		var poultry_lod: bool=is_campaign() and (not observed or sleeping)
		var temperature: float=air_temp()
		Fauna.metabolize(state.fauna,state.farm,step,temperature,poultry_lod)
		if poultry_lod:
			_advance_poultry(step,temperature)
		if state.farm.has("campaign"):
			Campaign.tick_needs(state.farm.campaign,step,sleeping,sleeping and air_temp()<5.0 and not Campaign.stove_lit(state))
			for e in Campaign.progress_work(state,step):
				out.append(e)
				state.journal.append("D%d %s" % [day(),e])
		state.minute+=step
		minutes-=step
		if state.minute>=1440.0-1e-9:
			out.append_array(end_day())
			state.minute=0.0
			sync_regional_fauna()
	return out

## Owned poultry walks only while unobserved or during an explicit time skip.
## The other species retain their existing ecology and timing. No animal is
## repositioned to a destination, and empty/blocked routes consume no food.
func _advance_poultry(minutes: float,temperature: float) -> void:
	var owned: Array=[]
	for animal in state.fauna.animals:
		if bool(animal.alive) and PoultryCare.is_owned(animal):
			owned.append(animal)
	if owned.is_empty():
		return
	var elapsed: float=0.0
	var home: Vector2=PoultryCare.shelter_point(camp())
	while elapsed<minutes-1e-9:
		var clock: float=float(state.minute)+elapsed
		var step: float=minf(POULTRY_STEP_MINUTES,minutes-elapsed)
		# A step may not straddle dawn or the existing 19:30 rest boundary.
		for boundary in [PoultryCare.DAY_START*60.0,PoultryCare.DAY_END*60.0]:
			if clock<boundary-1e-9:
				step=minf(step,boundary-clock)
		var hour: float=clock/60.0
		var daylight: bool=hour>=PoultryCare.DAY_START and hour<PoultryCare.DAY_END
		for animal in owned:
			Fauna.metabolize_animal(state.fauna,state.farm,animal,step,temperature)
			if bool(animal.away):
				continue
			if home.is_finite():
				animal.home=[home.x,home.y]
			var needs_food: bool=Fauna.poultry_needs_food(animal)
			if daylight and needs_food and PoultryCare.can_feed(state.farm,animal):
				Fauna.feed(state.fauna,state.farm,animal,step)
				continue
			var target: Vector2=PoultryCare.desired_target(state.farm,animal,hour,needs_food)
			if target.is_finite():
				var remaining: float=_walk_poultry(animal,target,step,"forage" if daylight else "home")
				if daylight and remaining>0.0 and Fauna.poultry_needs_food(animal) and PoultryCare.can_feed(state.farm,animal):
					Fauna.feed(state.fauna,state.farm,animal,remaining)
			elif daylight and needs_food:
				# No purchased ration: only biomass at this actual position.
				Fauna.feed(state.fauna,state.farm,animal,step)
		elapsed+=step

func _walk_poultry(animal: Dictionary,target: Vector2,minutes: float,behavior: String) -> float:
	var origin: Vector2=Vector2(float(animal.x),float(animal.y))
	if origin.distance_to(target)<=0.1:
		return minutes
	var route: PackedVector2Array=PackedVector2Array()
	if poultry_route_provider.is_valid():
		var result=poultry_route_provider.call(animal,origin,target)
		if result is PackedVector2Array:
			route=result
	else:
		route=PoultryCare.route(camp(),origin,target)
	if route.size()<2 or route[0].distance_to(origin)>0.1 or route[-1].distance_to(target)>0.1:
		return 0.0
	var speed: float=Movimento.speed_px(str(animal.kind),behavior)
	if speed<=0.0:
		return 0.0
	var budget: float=speed*minutes
	var at: Vector2=origin
	for i in range(1,route.size()):
		var distance: float=at.distance_to(route[i])
		if not route[i].is_finite():
			return 0.0
		if distance>budget:
			at=at.move_toward(route[i],budget)
			budget=0.0
			break
		at=route[i]
		budget-=distance
	if at!=origin:
		animal.x=at.x
		animal.y=at.y
		dirty_positions[int(animal.id)]=at
	return budget/speed

func take_poultry_positions() -> Dictionary:
	var positions: Dictionary=dirty_positions.duplicate()
	dirty_positions.clear()
	return positions

func end_day() -> Array:
	var cl=climate()
	var r=Fauna.daily(state.fauna,state.farm,day(),cl,observed)
	if state.farm.has("campaign"):
		var cd=Campaign.daily(state,int(cl.month),float(cl.tempC))
		for e in cd.events:
			r.events.append(e)
		var dl: Dictionary=state.farm.campaign.delivery
		for sp in cd.spawn:
			for i in range(int(sp.qty)):
				if str(sp.item)=="vaca":
					Fauna.spawn_cow(state.fauna,float(dl.x)+20.0,float(dl.y)+10.0)
				elif str(sp.item)=="galo":
					# Future deliveries start south of the crate's solid foot.
					# Existing birds and saved positions are never relocated here.
					Fauna.spawn_rooster(state.fauna,float(dl.x)+i*6.0,float(dl.y)+6.0)
				else:
					Fauna.spawn_hen(state.fauna,float(dl.x)+i*6.0,float(dl.y)+6.0)
	SoloVivo.daily(state.farm,state.fauna)       # animals trample, grass recovers, infiltration refreshes (feeds the soil step below)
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
	if state.farm.has("campaign") and state.has("moradores"):
		Oport.daily(state,day())
	SoloVivo.after_step(state.farm)              # runoff on slopes moves litter downslope (C and N conserved)
	# M15: gelo (graus-dia) usa o ar, a temperatura da água e a neve do dia anterior; a cobertura reduz a troca de gás deste passo
	var aq=Aquatic.step(state.aquatic,next.world.last.climate,int(next.world.day),{"gas_by_reach":Gelo.gas_mults(state)})
	if aq.is_empty() or not Aquatic.validate(aq):
		push_error("Tick aquático rejeitado")
	else:
		state.aquatic=aq
		var wts: Array=[]
		for rr in aq.reaches:
			wts.append(float(rr.temp))
		var snow_sum: float=0.0
		for cell in state.farm.world.cells:
			snow_sum+=float(cell.soil.snow)
		Gelo.daily(state,float(next.world.last.climate.tempC),wts,snow_sum/maxf(1.0,float(state.farm.world.cells.size())),float(next.world.last.climate.rainMm))
		if state.farm.has("campaign"):
			Campaign.fish_daily(state)      # fish take their body matter from the water's detritus (and return it on death)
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
		"tankMm":state.farm.world.steward.tankMm if state.farm.world.get("steward") is Dictionary else 0.0,
		"campaign":Campaign.material_report(state) if state.farm.has("campaign") else {}}

func validate() -> String:
	var v=Farm.validate(state.farm)
	if v!="":
		return "farm: "+v
	v=Campaign.validate(state)
	if v!="":
		return "campaign: "+v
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


# ---------------------------------------------------------------- campaign actions
func is_campaign() -> bool:
	return state.farm.has("campaign")

func camp() -> Dictionary:
	return state.farm.campaign

func owned_hens() -> int:
	var n=0
	for a in Fauna.alive_of(state.fauna,"hen"):
		if str(a.get("owner",""))!="":
			n+=1
	return n

func _tx() -> String:
	var c: Dictionary=camp()
	var id="t%d" % c.next_id
	c.next_id+=1
	return id

func _with(r: Dictionary,notes: Array) -> Dictionary:
	if not notes.is_empty():
		r.message=str(r.message)+" "+" ".join(notes)
		r["notes"]=notes
	return r

func buy(item: String,amount: float,tx: String="") -> Dictionary:
	var r=Campaign.buy(state,item,amount,tx if tx!="" else _tx(),owned_hens())
	if r.ok and not r.get("duplicate",false) and item=="galinha":
		_with(r,Progress.award(state,"pecuaria",3,"hens_bought",int(amount)))
	return r

func sell(item: String,amount: float,tx: String="",feira: bool=false) -> Dictionary:
	var extra: float=Campaign.FEIRA_BONUS if (feira and Campaign.feira_dia(int(state.farm.world.day))) else 0.0
	var r=Campaign.sell(state,item,amount,tx if tx!="" else _tx(),int(calendar().month),extra)
	if r.ok and not r.get("duplicate",false):
		var total: int=int(r.get("total",0))
		_with(r,Progress.award(state,"comercio",1+total/8,"sold_value",total))
	return r

func plant_crop(index: int,crop: String) -> Dictionary:
	var cl=climate()
	var cell: Dictionary=state.farm.world.cells[index]
	var temp: float=air_temp()-(cell.z-650.0)*0.0065
	var r=Campaign.plant(state,index,crop,int(calendar().month),temp)
	if r.ok:
		_with(r,Progress.award(state,"agricultura",5,"planted"))
	return r

func harvest_crop(index: int) -> Dictionary:
	var r=Campaign.harvest(state,index)
	if r.ok:
		advance(float(r.get("minutes",0))*Progress.minutes_mult(camp(),"agricultura"))
		_with(r,Progress.award(state,"agricultura",8,"harvested"))
	return r

func water_crop(index: int) -> Dictionary:
	var r=Farm.water(state.farm,index)
	if r.ok:
		state.farm=r.farm
		advance(10.0*Progress.minutes_mult(camp(),"agricultura"))
		_with(r,Progress.award(state,"agricultura",1,"watered"))
	return r

func repair(id: String) -> Dictionary:
	return Campaign.start_repair(state,id)

func upgrade(id: String) -> Dictionary:
	return Campaign.start_upgrade(state,id)

func collect_wood(cell: int) -> Dictionary:
	var r=Campaign.collect_wood(state,cell)
	if r.ok:
		advance(float(r.get("minutes",0)))
		_with(r,Progress.award(state,"coleta",3,"wood_actions"))
	return r

func process_food(id: String,kg: float) -> Dictionary:
	var r=Campaign.process(state,id,kg)
	if r.ok:
		Campaign.light_stove(state,3.0,"cozinhar")      # cooking lights the stove: that is the smoke's cause
		advance(25.0*kg*Progress.minutes_mult(camp(),"agricultura"))
		_with(r,Progress.award(state,"agricultura",3,"processed"))
	return r

func eat(item: String,amount: float=1.0) -> Dictionary:
	return Campaign.eat(state,item,amount)

func drink() -> Dictionary:
	return Campaign.drink(state)

func fill_trough(kg: float) -> Dictionary:
	var r=Campaign.fill_trough(state,kg)
	if r.ok:
		_with(r,Progress.award(state,"pecuaria",1,"fed"))
	return r

func toggle_door() -> Dictionary:
	return Campaign.toggle_door(state,"galinheiro")

func fill_manger(kg: float) -> Dictionary:
	var r=Campaign.fill_manger(state,kg)
	if r.ok:
		_with(r,Progress.award(state,"pecuaria",1,"fed"))
	return r

func fish() -> Dictionary:
	var r=Campaign.fish_attempt(state,day())
	if r.ok:
		advance(25.0)
		_with(r,Progress.award(state,"pesca",4 if bool(r.get("caught",false)) else 1,"fished",1 if bool(r.get("caught",false)) else 0))
	return r

func milk_cow() -> Dictionary:
	var l: float=float(camp().get("milk",{"L":0.0}).L)
	var r=Campaign.milk_cow(state)
	if r.ok:
		advance(15.0)
		_with(r,Progress.award(state,"pecuaria",3+int(l),"milked"))
	return r

## Starts a brood: picks the best candidate hen (owned adult, not already brooding, fed today) and requires an owned rooster.
func brood() -> Dictionary:
	var hen_id: int=-1
	for a in Fauna.alive_of(state.fauna,"hen"):
		if str(a.get("owner",""))!="" and int(a.age)>=140 and not bool(a.get("brooding",false)) and not a.away and int(a.hungryDays)<2:
			hen_id=int(a.id)
			break
	var rooster: bool=false
	for r in Fauna.alive_of(state.fauna,"rooster"):
		if str(r.get("owner",""))!="":
			rooster=true
	var res=Campaign.start_brood(state,hen_id,rooster)
	if res.ok:
		Fauna.find(state.fauna,hen_id)["brooding"]=true
	return res

func collect_eggs() -> Dictionary:
	var n: int=int(camp().nest.eggs)
	var r=Campaign.collect_eggs(state)
	if r.ok:
		_with(r,Progress.award(state,"pecuaria",2*n,"eggs",n))
	return r

func collect_delivered() -> Dictionary:
	return Campaign.collect_delivered(state)

## Sleep in the bed until 06:00 (or 06:00 next day). Needs recover; the world keeps simulating.
func sleep_until_morning() -> Array:
	var target: float=6.0*60.0
	var minutes: float=target-state.minute if state.minute<target else 1440.0-state.minute+target
	if minutes<60.0:
		minutes+=1440.0
	sleeping=true
	var ev=advance(minutes)
	sleeping=false
	if is_campaign():
		camp().flags.first_night_done=true
		for m in Progress.award(state,"",0,"nights"):
			ev.append(m)
	return ev
