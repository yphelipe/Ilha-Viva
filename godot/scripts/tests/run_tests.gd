extends SceneTree
## Headless M04 regression: godot --headless --path godot -s res://scripts/tests/run_tests.gd
const Climate=preload("res://scripts/sim/climate.gd")
const Land=preload("res://scripts/sim/land.gd")
const Farm=preload("res://scripts/sim/farm.gd")
var failures: Array=[]
var notes: Array=[]

func check(cond: bool,msg: String) -> void:
	if not cond:
		failures.append(msg)
		push_error("FALHA: "+msg)

func _init() -> void:
	var t0=Time.get_ticks_msec()
	var fx=JSON.parse_string(FileAccess.get_file_as_string("res://data/m04_fixture.json"))
	check(fx is Dictionary,"fixture M04 ausente")
	if fx is Dictionary:
		test_climate(fx)
		test_land(fx)
	var extra=load("res://scripts/tests/world_tests.gd")
	if extra!=null:
		var r: Dictionary=extra.run(self)
		notes.append(r)
	print("M04_TESTS ",JSON.stringify({"failures":failures.size(),"notes":notes,"ms":Time.get_ticks_msec()-t0}))
	if failures.is_empty():
		print("M04_TESTS_OK")
	else:
		for f in failures.slice(0,30):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)

func test_climate(fx: Dictionary) -> void:
	var max_err=0.0
	var month_mismatch=0
	for d in range(fx.climate.size()):
		var e: Array=fx.climate[d]
		var w=Climate.weather(d,4801)
		max_err=maxf(max_err,absf(w.tempC-e[0]))
		max_err=maxf(max_err,absf(w.light-e[1]))
		max_err=maxf(max_err,absf(w.rainMm-e[2]))
		max_err=maxf(max_err,absf(w.daylightHours-e[4]))
		if int(w.month)!=int(e[3]):
			month_mismatch+=1
	check(max_err<1e-9 and month_mismatch==0,"clima diverge do oráculo: erro "+str(max_err)+" meses "+str(month_mismatch))
	notes.append({"climate_days":fx.climate.size(),"climate_max_error":max_err})

func cmp(a: float,b: float) -> float:
	return absf(a-b)/maxf(1.0,absf(b))

func test_land(fx: Dictionary) -> void:
	var farm=Farm.create(int(fx.consts.COLS),int(fx.consts.ROWS),4801)
	# Initial state parity (before the first tick).
	var init_err=0.0
	for i in range(farm.world.cells.size()):
		var a: Dictionary=farm.world.cells[i]
		var b: Dictionary=fx.initial.world.cells[i]
		init_err=maxf(init_err,cmp(a.z,b.z))
		for k in b.soil:
			init_err=maxf(init_err,cmp(a.soil[k],b.soil[k]))
	check(init_err<1e-12,"estado inicial solo diverge "+str(init_err))
	farm=Farm.step(farm)
	var max_err=0.0
	var compared=0
	var log_index=0
	var checkpoint=0
	var max_residual=0.0
	for i in range(1,731):
		var plan=fx.plan.get(str(i))
		if plan!=null:
			var idx: int=int(fx.river) if plan[1]==null else int(farm.garden.plots[int(plan[1])].index)
			var r=Farm.act(farm,plan[0],idx)
			var expect: Dictionary=fx.log[log_index]
			log_index+=1
			check(r.ok==expect.ok and r.message==expect.message,"ação %s dia %d: %s vs %s" % [plan[0],i,r.message,expect.message])
			farm=r.farm
		farm=Farm.step(farm)
		var rep=Farm.report(farm)
		max_residual=maxf(max_residual,maxf(absf(rep.residualC),absf(rep.residualN)))
		var v=Farm.validate(farm)
		if v!="":
			check(false,"validação dia %d: %s" % [i,v])
			return
		if checkpoint<fx.checkpoints.size() and int(fx.checkpoints[checkpoint].index)==i:
			var e: Dictionary=fx.checkpoints[checkpoint].state
			for c in range(e.world.cells.size()):
				var a: Dictionary=farm.world.cells[c]
				var b: Dictionary=e.world.cells[c]
				max_err=maxf(max_err,cmp(a.surface,b.surface))
				compared+=1
				for k in b.soil:
					max_err=maxf(max_err,cmp(a.soil[k],b.soil[k]))
					compared+=1
			for k in e.fertilityLedger:
				max_err=maxf(max_err,cmp(farm.fertilityLedger[k],e.fertilityLedger[k]))
				compared+=1
			max_err=maxf(max_err,cmp(farm.world.steward.tankMm,e.world.steward.tankMm))
			for k in ["cropC","cropN","starts"]:
				max_err=maxf(max_err,cmp(farm.garden.stock[k],e.garden.stock[k]))
			check(int(farm.world.day)==int(e.world.day),"dia diverge")
			var er: Dictionary=fx.checkpoints[checkpoint].report
			max_err=maxf(max_err,cmp(rep.storedCarbonKg,er.storedCarbonKg))
			compared+=4
			checkpoint+=1
	check(checkpoint==fx.checkpoints.size(),"checkpoints não alcançados")
	check(max_err<1e-7,"solo/flora/horta divergem do oráculo: "+str(max_err))
	check(max_residual<1e-6,"balanço C/N do solo não fecha: "+str(max_residual))
	notes.append({"land_days":730,"land_comparisons":compared,"land_max_rel_error":max_err,"land_max_residual_kg":max_residual,"actions":log_index})
