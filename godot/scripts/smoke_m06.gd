extends RefCounted
## M06 smoke on the real scene (campaign profile): fences, coop door collider, menu, repair work,
## hen delivery and node, saves. Run with: godot --headless --path godot -- --smoke --campaign
const Campaign=preload("res://scripts/sim/campaign.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Save=preload("res://scripts/sim/save_store.gd")

static func fail(w,code: int,msg: String) -> void:
	push_error("M06 smoke: "+msg)
	w.get_tree().quit(code)

static func run(w) -> void:
	var tree=w.get_tree()
	await tree.physics_frame
	await tree.physics_frame
	if w.camps==null or not w.sim.is_campaign():
		fail(w,30,"perfil campanha não iniciou")
		return
	var c: Dictionary=w.camps.camp()
	if c.money!=500 or not Fauna.alive_of(w.sim.state.fauna,"hen").is_empty():
		fail(w,31,"estado inicial")
		return
	# 1. fences: four garden gaps while broken
	var hidden=0
	for f in w.fences:
		if not f.node.visible:
			hidden+=1
			if f.body==null or not f.body.get_child(0).disabled:
				fail(w,32,"vão da cerca ainda tem colisão")
				return
	if hidden!=4:
		fail(w,33,"vãos da cerca esperados 4, obtidos %d" % hidden)
		return
	# 2. coop door collider: only exists when repaired and closed
	var n: Vector2=(w.camps.door_a-w.camps.door_b).orthogonal().normalized()
	var inside_dir: Vector2=(w.camps.coop_center-w.camps.door_mid).normalized()
	if n.dot(inside_dir)<0:
		n=-n
	var outside: Vector2=w.camps.door_mid-n*10.0
	var inside: Vector2=w.camps.door_mid+n*10.0
	w.hero.position=outside
	await tree.physics_frame
	if w.hero.test_move(w.hero.global_transform,inside-outside):
		fail(w,34,"porta em ruína deveria estar aberta")
		return
	c.structures.galinheiro.state="reparado"
	c.doors.galinheiro=false
	w.camps.refresh()
	await tree.physics_frame
	await tree.physics_frame
	if not w.hero.test_move(w.hero.global_transform,inside-outside):
		fail(w,35,"porta fechada não bloqueia")
		return
	c.doors.galinheiro=true
	w.camps.refresh()
	await tree.physics_frame
	await tree.physics_frame
	if w.hero.test_move(w.hero.global_transform,inside-outside):
		fail(w,36,"porta aberta bloqueia")
		return
	c.structures.galinheiro.state="ruina"
	w.camps.refresh()
	# 3. menu builds every tab
	w.menu.toggle(true)
	for t in ["status","shop","sell","works","acts"]:
		w.menu._tab(t)
		await tree.process_frame
	w.menu.toggle(false)
	# 4. real repair through the scene work mode
	var guard=0
	while Campaign.qty(c,"madeira")<6.0 and guard<60:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(w.sim.state.farm.world.cells.size()):
			var v=w.sim.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not w.sim.collect_wood(best).ok:
			break
	w.hero.position=w.camps.coop_center+Vector2(0,40)
	await tree.physics_frame
	var acts: Array=w.camps.actions_here()
	var found=false
	for a in acts:
		if a.kind=="repair" and a.id=="galinheiro":
			w.camps.perform(a)
			found=true
	if not found:
		fail(w,37,"ação de reforma não oferecida perto do galinheiro")
		return
	var frames=0
	while c.work!=null and frames<900:
		frames+=1
		w.camps.process_work(1.0/30.0)
		await tree.physics_frame
	if c.work!=null or c.structures.galinheiro.state!="reparado":
		fail(w,38,"obra não concluiu")
		return
	# 5. buy hen, advance days, node appears
	c.money=500
	var b=w.sim.buy("galinha",1.0,"smoke-h")
	if not b.ok:
		fail(w,39,"compra da galinha: "+b.message)
		return
	w.sim.observed=true
	w.sim.advance(2.0*1440.0)
	w._sync_fauna()
	var hen_nodes=0
	for a in w.fauna:
		if a.kind=="hen":
			hen_nodes+=1
	if hen_nodes!=1 or w.sim.owned_hens()!=1:
		fail(w,40,"galinha não apareceu na cena (%d)" % hen_nodes)
		return
	# 6. save/load through the real store
	var dec=Save.decode(Save.encode(w.sim.state))
	if not dec.has("state"):
		fail(w,41,"save: "+str(dec.get("error")))
		return
	var v=w.sim.validate()
	if v!="":
		fail(w,42,"mundo inválido: "+v)
		return
	print("M06_SMOKE_OK fences_gap=",hidden," work_frames=",frames," hens=",hen_nodes," money=",c.money," structures=",JSON.stringify(c.structures))
	w.get_tree().quit()
