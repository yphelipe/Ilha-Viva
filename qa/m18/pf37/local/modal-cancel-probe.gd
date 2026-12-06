extends SceneTree
const Fixtures=preload("res://scripts/tests/modal_ui_tests.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const Player=preload("res://scripts/player.gd")
const Menu=preload("res://scripts/campaign_menu.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
class Camp extends "res://scripts/campaign_scene.gd":
	func refresh() -> void: pass
func _init() -> void:
	await process_frame
	var v=Fixtures.TestVale.new()
	root.add_child(v)
	v.sim=S.make({"profile":"campaign"})
	v.hero=Player.new()
	var directions: Dictionary={}
	for dir in ["up","down","left","right"]:
		directions[dir]=[{"id":"fixture","cyc":104.0}]
	v.hero.atlas={"idle":directions,"walk":directions,"run":directions}
	v.add_child(v.hero)
	v.hero.set_physics_process(false)
	v._build_ui()
	v.camps=Camp.new()
	v.camps.vale=v
	var c: Dictionary=v.sim.camp()
	for attempt in range(40):
		if Campaign.qty(c,"madeira")>=6.0:
			break
		var chosen: int=0
		var available: float=0.0
		for i in range(v.sim.state.farm.world.cells.size()):
			var wood: float=float(v.sim.state.farm.world.cells[i].soil.get("woodC",0.0))
			if wood>available:
				available=wood
				chosen=i
		v.sim.collect_wood(chosen)
	var repair: Dictionary=v.sim.repair("galinheiro")
	v.camps.working=true
	v.menu=Menu.new()
	v.ui_layer.add_child(v.menu)
	v.menu.setup(v,v.camps)
	v.menu.tab="works"
	v.menu.set_process(false)
	v.menu.visibility_changed.connect(v._sync_world_modal)
	v.menu.toggle(true)
	await physics_frame
	var before: Dictionary={"repair_ok":repair.ok,"menu":v.menu.visible,"frozen":v.hero.frozen,"blocked":v.touch.blocked,"position":str(v.hero.position)}
	for button in v.menu.body.find_children("*","Button",true,false):
		if button.text=="Cancelar obra atual":
			button.pressed.emit()
			break
	var after: Dictionary={"work_cancelled":c.work==null,"menu":v.menu.visible,"frozen":v.hero.frozen,"blocked":v.touch.blocked,"position":str(v.hero.position)}
	var p: Vector2=v.hero.position
	Input.action_press("ui_right")
	v.hero._physics_process(1.0/60.0)
	Input.action_release("ui_right")
	var moved: float=v.hero.position.distance_to(p)
	print("PF37_CANCEL_PROBE ",JSON.stringify({"before":before,"after_callback":after,"after_physics":str(v.hero.position),"travel_px":moved}))
	v.free()
	quit(1 if moved>0.0 else 0)
