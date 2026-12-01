extends RefCounted
## Native port of Campo 20 us_steward + us_farm: kitchen garden, cistern and
## inventory exchange kg C/N with the grouped vegetation pools. Conservative:
## every action moves an existing stock; nothing is created from nothing.
const Climate=preload("res://scripts/sim/climate.gd")
const Land=preload("res://scripts/sim/land.gd")
const AREA=100.0
const INITIAL_STARTS=6
const START_C=0.8
const START_N=0.8/18.0
const POLICY={"tankCapacityMm":4.0,"dailyWorkMm":0.4,"targetWaterMm":70.0,"maxObservedLossMm":12.0,"dailyRetention":0.95,"observationWeight":0.4}

static func home_index(world: Dictionary) -> int:
	return int(world.h)/2*int(world.w)+int(world.w)/2

static func bed_indices(world: Dictionary) -> Array:
	var home=home_index(world)
	return [home,home+1,home+int(world.w)]

static func steward_indices(world: Dictionary) -> Array:
	var home=home_index(world)
	return [home-int(world.w),home-1,home+1,home+int(world.w)]

static func create(w: int,h: int,seed: int,beds: Array=[]) -> Dictionary:
	var farm=Land.init_flora(w,h,seed)
	farm.world.day=99
	var plots: Array=[]
	for index in (beds if not beds.is_empty() else bed_indices(farm.world)):
		var s: Dictionary=farm.world.cells[index].soil
		s.litterC+=s.plantC
		s.litterN+=s.plantN
		for k in ["plantC","plantN","grassCarbon","grassNitrogen","legumeCarbon","legumeNitrogen"]:
			s[k]=0.0
		plots.append({"index":index,"plantedDay":null,"cutDay":null})
	farm.garden={"schema":1,"plots":plots,"stock":{"starts":INITIAL_STARTS,"cropC":0.0,"cropN":0.0}}
	return farm

static func cell_temp(cl: Dictionary,cell: Dictionary) -> float:
	return cl.tempC-(cell.z-650.0)*0.0065

static func step_steward(world: Dictionary) -> void:
	var prev: Dictionary
	if world.get("steward") is Dictionary:
		prev=world.steward
	else:
		var plots: Array=[]
		for index in steward_indices(world):
			plots.append({"index":index,"lossMm":0.0,"waterAfterMm":world.cells[index].soil.water})
		prev={"id":"hortelao-01","home":home_index(world),"tankMm":0.0,"day":null,"plots":plots,
			"last":{"action":"inspect","target":null,"mm":0.0,"capturedMm":0.0,"reason":"Primeira ronda da horta."}}
	if prev.day!=null and int(prev.day)==int(world.day):
		return
	var elapsed: int=0 if prev.day==null else int(world.day)-int(prev.day)
	var yard: Dictionary=world.cells[int(prev.home)]
	var climate=world.get("last")
	var above: bool=climate is Dictionary and climate.climate.tempC-(yard.z-650.0)*0.0065>0
	var captured: float=minf(yard.surface,POLICY.tankCapacityMm-prev.tankMm) if above else 0.0
	yard.surface-=captured
	var tank: float=prev.tankMm+captured
	var candidate=null
	var best_deficit: float=0.0
	var records: Array=[]
	for p in prev.plots:
		var cell: Dictionary=world.cells[int(p.index)]
		var water: float=cell.soil.water
		var loss: float=p.lossMm*pow(POLICY.dailyRetention,elapsed)
		var thawed: bool=climate is Dictionary and climate.climate.tempC-(cell.z-650.0)*0.0065>0 and cell.soil.snow==0
		if elapsed==1 and thawed and climate.climate.rainMm==0:
			var observed=minf(POLICY.maxObservedLossMm,maxf(0.0,p.waterAfterMm-water))
			loss+=POLICY.observationWeight*(observed-loss)
		var record={"index":p.index,"lossMm":loss,"waterAfterMm":water}
		var deficit: float=POLICY.targetWaterMm-water+loss
		if thawed and cell.soil.plantC>0 and water<POLICY.targetWaterMm and deficit>best_deficit:
			candidate=record
			best_deficit=deficit
		records.append(record)
	var last={"action":"inspect","target":null,"mm":0.0,"capturedMm":captured,"reason":"Os talhões dispensam rega hoje."}
	if not above:
		last.reason="A rega está suspensa pelo frio."
	elif candidate!=null and tank<=0:
		last.reason="Talhão seco, cisterna vazia."
	elif candidate!=null:
		var cell: Dictionary=world.cells[int(candidate.index)]
		var mm=minf(minf(tank,POLICY.dailyWorkMm),POLICY.targetWaterMm-cell.soil.water)
		tank-=mm
		cell.soil.water+=mm
		candidate.waterAfterMm=cell.soil.water
		last={"action":"irrigate","target":candidate.index,"mm":mm,"capturedMm":captured,"reason":"Rega pela umidade medida e pela perda aprendida no talhão."}
	world.steward={"id":prev.id,"home":prev.home,"day":world.day,"tankMm":tank,"plots":records,"last":last}

## One simulated day for land + garden. Returns the new farm (input unchanged
## except shared steward reference, which is replaced, never mutated in place).
static func step(farm: Dictionary,cl=null) -> Dictionary:
	if cl==null:
		cl=Climate.weather(int(farm.world.day),int(farm.world.seed))
	var n=Land.flora_advance(farm,cl)
	if n.is_empty():
		return {}
	step_steward(n.world)
	return n

static func _plot(farm: Dictionary,index: int):
	for p in farm.garden.plots:
		if int(p.index)==index:
			return p
	return null

static func _copy_cell(farm: Dictionary,index: int) -> Dictionary:
	var n: Dictionary=farm.duplicate()
	n.world=farm.world.duplicate()
	n.world.cells=farm.world.cells.duplicate()
	var c: Dictionary=farm.world.cells[index].duplicate()
	c.soil=c.soil.duplicate()
	n.world.cells[index]=c
	n.garden=farm.garden.duplicate(true)
	return n

static func _result(farm: Dictionary,ok: bool,message: String) -> Dictionary:
	return {"farm":farm,"ok":ok,"message":message}

static func plant(farm: Dictionary,index: int) -> Dictionary:
	var plot=_plot(farm,index)
	if plot==null:
		return _result(farm,false,"Aproxime-se de um dos canteiros.")
	if plot.plantedDay!=null:
		return _result(farm,false,"Este canteiro já está plantado.")
	if int(farm.garden.stock.starts)<1:
		return _result(farm,false,"Os lotes de mudas acabaram.")
	if farm.world.cells[index].soil.snow>0:
		return _result(farm,false,"Aguarde o degelo para plantar.")
	var n=_copy_cell(farm,index)
	var soil: Dictionary=n.world.cells[index].soil
	soil.legumeCarbon+=START_C/AREA
	soil.legumeNitrogen+=START_N/AREA
	soil.plantC=soil.grassCarbon+soil.legumeCarbon
	soil.plantN=soil.grassNitrogen+soil.legumeNitrogen
	_plot(n,index).plantedDay=farm.world.day
	n.garden.stock.starts=int(n.garden.stock.starts)-1
	return _result(n,true,"Mudas de leguminosa plantadas.")

static func crop_status(farm: Dictionary,index: int) -> Dictionary:
	var p=_plot(farm,index)
	if p==null:
		return {"kind":"outside","days":0,"progress":0.0}
	if p.plantedDay==null:
		return {"kind":"empty","days":0,"progress":0.0}
	var s: Dictionary=farm.world.cells[index].soil
	var days: int=int(farm.world.day)-int(p.cutDay if p.cutDay!=null else p.plantedDay)
	var progress=minf(minf(1.0,days/14.0),s.legumeCarbon*AREA/(START_C*1.5))
	var kind="growing"
	if progress>=1 and s.snow==0:
		kind="ready"
	elif s.snow>0:
		kind="frozen"
	return {"kind":kind,"days":days,"progress":progress}

static func harvest(farm: Dictionary,index: int) -> Dictionary:
	var plot=_plot(farm,index)
	if plot==null or plot.plantedDay==null:
		return _result(farm,false,"Plante um canteiro para colher.")
	if crop_status(farm,index).kind!="ready":
		return _result(farm,false,"Aguarde o crescimento do canteiro para cortar a forragem.")
	var n=Land.harvest(farm,index,0.35)
	n.garden=farm.garden.duplicate(true)
	var cc: float=n.foodLedger.harvestC-farm.foodLedger.harvestC
	var nn: float=n.foodLedger.harvestN-farm.foodLedger.harvestN
	_plot(n,index).cutDay=farm.world.day
	n.garden.stock.cropC+=cc
	n.garden.stock.cropN+=nn
	return _result(n,true,"Forragem guardada. A vegetação remanescente pode rebrotar.")

static func water(farm: Dictionary,index: int) -> Dictionary:
	var plot=_plot(farm,index)
	if plot==null or plot.plantedDay==null:
		return _result(farm,false,"Plante um canteiro antes de regar.")
	var world: Dictionary=farm.world
	var steward=world.get("steward")
	var cell: Dictionary=world.cells[index]
	var soil: Dictionary=cell.soil
	if soil.snow>0 or not world.get("last") is Dictionary or cell_temp(world.last.climate,cell)<=0:
		return _result(farm,false,"Aguarde o degelo para regar.")
	var tank: float=steward.tankMm if steward is Dictionary else 0.0
	var mm=minf(minf(tank,0.4),maxf(0.0,75.0-soil.water))
	if mm<=1e-12:
		return _result(farm,false,"O solo já está úmido." if soil.water>=75 else "Cisterna vazia. Aguarde a chuva.")
	var n=_copy_cell(farm,index)
	var w: float=soil.water+mm
	n.world.cells[index].soil.water=w
	var st: Dictionary=steward.duplicate(true)
	st.tankMm=steward.tankMm-mm
	for p in st.plots:
		if int(p.index)==index:
			p.waterAfterMm=w
	n.world.steward=st
	n.garden.manualWaterL=float(farm.garden.get("manualWaterL",0.0))+mm*AREA
	return _result(n,true,"Rega: %d litros retirados da cisterna." % roundi(mm*AREA))

static func collect_water(farm: Dictionary,index: int) -> Dictionary:
	var w: Dictionary=farm.world
	if index<0 or index>=w.cells.size() or not w.get("steward") is Dictionary:
		return _result(farm,false,"Fonte indisponível.")
	var c: Dictionary=w.cells[index]
	var s: Dictionary=w.steward
	if not w.get("last") is Dictionary or cell_temp(w.last.climate,c)<=0:
		return _result(farm,false,"A água superficial está congelada.")
	var mm=minf(minf(c.surface,0.4),maxf(0.0,4.0-s.tankMm))
	if mm<=1e-12:
		return _result(farm,false,"Cisterna cheia." if s.tankMm>=4 else "Não há água disponível neste trecho.")
	var n=_copy_cell(farm,index)
	n.world.cells[index].surface=c.surface-mm
	var st: Dictionary=s.duplicate(true)
	st.tankMm=s.tankMm+mm
	n.world.steward=st
	n.garden.collectedWaterL=float(farm.garden.get("collectedWaterL",0.0))+mm*AREA
	return _result(n,true,"Água coletada: %d L para a cisterna." % roundi(mm*AREA))

static func mulch(farm: Dictionary,index: int) -> Dictionary:
	var p=_plot(farm,index)
	var s: Dictionary=farm.garden.stock
	if p==null:
		return _result(farm,false,"A cobertura deve ser aplicada a um canteiro.")
	if farm.world.cells[index].soil.snow>0:
		return _result(farm,false,"Aguarde o degelo.")
	if s.cropC<=1e-12:
		return _result(farm,false,"Não há forragem armazenada.")
	var cc=minf(s.cropC,0.5)
	var nn: float=s.cropN*cc/s.cropC
	var n=_copy_cell(farm,index)
	var soil: Dictionary=n.world.cells[index].soil
	soil.litterC+=cc/AREA
	soil.litterN+=nn/AREA
	n.garden.stock.cropC=s.cropC-cc
	n.garden.stock.cropN=maxf(0.0,s.cropN-nn)
	n.garden.mulchedC=float(farm.garden.get("mulchedC",0.0))+cc
	n.garden.mulchedN=float(farm.garden.get("mulchedN",0.0))+nn
	return _result(n,true,"Cobertura orgânica aplicada. A decomposição liberará nutrientes gradualmente.")

static func act(farm: Dictionary,kind: String,index: int) -> Dictionary:
	match kind:
		"plant": return plant(farm,index)
		"water": return water(farm,index)
		"harvest": return harvest(farm,index)
		"mulch": return mulch(farm,index)
		"collect": return collect_water(farm,index)
	return _result(farm,false,"Ação desconhecida.")

## Land + garden balance. External boundary terms are explicit; fauna exchanges
## (grazing, excreta, carcasses) are added by the caller from its own ledger.
static func report(farm: Dictionary) -> Dictionary:
	var r=Land.report(farm)
	var g: Dictionary=farm.garden
	var s: Dictionary=g.stock
	var planted: int=INITIAL_STARTS-int(s.starts)
	r.residualC+=planted*START_C+float(g.get("mulchedC",0.0))+float(g.get("extraInC",0.0))-float(g.get("woodTakenC",0.0))
	r.residualN+=planted*START_N+float(g.get("mulchedN",0.0))+float(g.get("extraInN",0.0))-float(g.get("woodTakenN",0.0))
	r.storedCarbonKg=s.cropC+int(s.starts)*START_C
	r.storedNitrogenKg=s.cropN+int(s.starts)*START_N
	return r

static func validate(farm: Dictionary) -> String:
	var g=farm.get("garden")
	if not g is Dictionary or int(g.get("schema",0))!=1:
		return "garden schema"
	var s: Dictionary=g.stock
	if int(s.starts)<0 or int(s.starts)>INITIAL_STARTS or s.cropC<0 or s.cropN<0:
		return "stock"
	var campaign: bool=farm.has("campaign")
	if not campaign and absf(s.cropC+float(g.get("mulchedC",0.0))+float(g.get("fedC",0.0))-farm.foodLedger.harvestC)>1e-8:
		return "harvest C ledger"
	var planted: int=0
	for p in g.plots:
		if p.plantedDay!=null:
			planted+=1
	if not campaign and int(s.starts)+planted!=INITIAL_STARTS:
		return "starts inventory"
	for c in farm.world.cells:
		for k in c.soil:
			if not is_finite(float(c.soil[k])) or float(c.soil[k])<0:
				return "soil "+str(k)
		if c.surface<0:
			return "surface"
	var st=farm.world.get("steward")
	if st is Dictionary and (st.tankMm<0 or st.tankMm>POLICY.tankCapacityMm+1e-9):
		return "tank"
	return ""
