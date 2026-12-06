extends SceneTree
## PF40: real HUD formatting and real speed-button signals, without a world scene.
## This reuses PF38's fixture classes; physics, art and touch hit testing are not claimed.
const HudFixture=preload("res://scripts/tests/hud_layout_tests.gd")
const Scenario=preload("res://scripts/tests/scenarios.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const WorldTests=preload("res://scripts/tests/world_tests.gd")

var checks: int=0
var failures: Array=[]
var samples: Array=[]

func _init() -> void:
	_run.call_deferred()

func _check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		push_error("PF40_CLOCK_HUD: "+label)

func _clock(v) -> String:
	return str(v.status.text.split("\n")[1].split("•")[1]).strip_edges()

func _sample(v,minute: float,expected: String,width: int) -> void:
	v.sim.state.minute=minute
	var before: Dictionary=v.sim.state.duplicate(true)
	var calendar_before: Dictionary=v.sim.calendar().duplicate(true)
	v._update_hud()
	var shown: String=_clock(v)
	_check(shown==expected,"%d: %.15f apresenta %s, recebido %s" % [width,minute,expected,shown])
	_check(WorldTests.deep_diff(before,v.sim.state,"")=="","formatar HUD não altera estado em %.15f" % minute)
	_check(WorldTests.deep_diff(calendar_before,v.sim.calendar(),"")=="","formatar HUD não altera calendário usado pelos sistemas")
	samples.append({"width":width,"minute":minute,"expected":expected,"shown":shown})

func _run() -> void:
	await process_frame
	var v=HudFixture.TestVale.new()
	root.add_child(v)
	v.data=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	v.sim=Scenario.make({"profile":"campaign"})
	v.hero=HudFixture.TestHero.new()
	v.add_child(v.hero)
	v.beds=Node2D.new()
	v.add_child(v.beds)
	v.rooms={"galinheiro":{"label":"Galinheiro"}}
	v._build_ui()
	v.camps=HudFixture.TestCamp.new()
	v.camps.vale=v
	v._update_hud()
	var cases: Array=[
		[0.0,"00:00"],[0.5,"00:00"],[59.9999,"00:59"],
		[59.999999999985,"01:00"],[60.0,"01:00"],
		[375.0,"06:15"],[375.5,"06:15"],[375.9999,"06:15"],
		[375.999999999985,"06:16"],[376.0,"06:16"],[376.000000000002,"06:16"],
		[419.999999999985,"07:00"],[1439.999999999985,"23:59"]]
	for width in [640,780]:
		root.size=Vector2i(width,360)
		await process_frame
		for c in cases:
			_sample(v,float(c[0]),str(c[1]),width)
		v.speed_index=0
		v.speed_button.text="1×"
		for rate in [10.0,60.0,1.0]:
			v.speed_button.pressed.emit()
			_check(v.time_scale()==rate and v.speed_button.text=="%d×" % int(rate),"sinal real do botão mantém ritmo e rótulo em %d×" % int(rate))
	# A new day is displayed only after the simulation actually rolls it over.
	v.sim.state.minute=1439.5
	var day_before: int=v.sim.day()
	v.sim.advance(0.5)
	v._update_hud()
	_check(v.sim.day()==day_before+1 and _clock(v)=="00:00","virada real avança data e mostra 00:00")
	var saved: Dictionary=v.sim.state.duplicate(true)
	var decoded: Dictionary=Save.decode(Save.encode(saved))
	_check(decoded.has("state") and WorldTests.deep_diff(saved,decoded.get("state",{}),"")=="","formatação preserva o contrato de save")
	print("PF40_CLOCK_HUD_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"samples":samples,"rendered":false}))
	v.queue_free()
	await process_frame
	await process_frame
	if failures.is_empty():
		print("PF40_CLOCK_HUD_OK")
	quit(0 if failures.is_empty() else 1)
