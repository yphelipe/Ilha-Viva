extends RefCounted
## PF-36: capturas da cena real com estado de QA controlado, sem gravar save.
## Compras, chegada e retirada usam o mesmo modelo e a mesma ação de campo do jogo.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Enc=preload("res://scripts/sim/encomendas.gd")
const Capture=preload("res://scripts/field_capture.gd")

static func _contains_label(node: Node,prefix: String) -> bool:
	if node is Label and str(node.text).begins_with(prefix):
		return true
	for child in node.get_children():
		if _contains_label(child,prefix):
			return true
	return false

static func _shot(world: Node2D,folder: String,name: String,tab: String,bottom: bool=false,focus_prefix: String="") -> bool:
	world.menu.toggle(true)
	world.menu._tab(tab)
	await world.get_tree().process_frame
	await world.get_tree().process_frame
	world.menu.scroll.scroll_vertical=int(world.menu.scroll.get_v_scroll_bar().max_value) if bottom else 0
	if focus_prefix!="":
		var target: Control=null
		for row in world.menu.body.get_children():
			if row is Control and _contains_label(row,focus_prefix):
				target=row
				break
		if target==null:
			push_error("PF36 captura: linha de encomenda não encontrada")
			return false
		world.menu.scroll.ensure_control_visible(target)
		await world.get_tree().process_frame
		var viewport_rect: Rect2=world.menu.scroll.get_global_rect()
		var row_rect: Rect2=target.get_global_rect()
		if row_rect.position.y<viewport_rect.position.y-1.0 or row_rect.end.y>viewport_rect.end.y+1.0:
			push_error("PF36 captura: encomenda fora da área visível")
			return false
	return await Capture.save_view(world,folder+"/"+name+".png")

static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	var c: Dictionary=world.sim.camp()
	var day0: int=world.sim.day()
	for order in [["racao",20.0],["feno",10.0]]:
		var bought: Dictionary=world.sim.buy(str(order[0]),float(order[1]))
		if not bool(bought.ok):
			push_error("PF36 captura: compra recusada: "+str(bought.message))
			return false
	if not await _shot(world,folder,"pf36_01_loja_reserva","shop"):
		return false
	if not await _shot(world,folder,"pf36_02_pedidos","shop",true):
		return false
	world.sim.observed=false
	world.sim.advance(1440.0-float(world.sim.state.minute))
	world.sim.observed=true
	c=world.sim.camp()
	if int(world.sim.day())!=day0+1 or c.delivered.size()!=2:
		push_error("PF36 captura: entrega não chegou na primeira virada")
		return false
	Capture._set_time(world,7.0*60.0)
	world.camps.refresh()
	if not await _shot(world,folder,"pf36_03_caixa","shop"):
		return false
	# Fixture explícita: estoque encheu depois da compra. A retirada deve caber
	# parcialmente e conservar na caixa a carga que não cabe, sem sumir matéria.
	var fill: float=Campaign.capacity_kg(c)-Campaign.weight_kg(c)-2.0
	if fill>0.0:
		Campaign._add_lot(c,"racao",fill,fill*Campaign.FEED_C_PER_KG,fill*Campaign.FEED_N_PER_KG,"external")
		c.counters.boughtC+=fill*Campaign.FEED_C_PER_KG
		c.counters.boughtN+=fill*Campaign.FEED_N_PER_KG
	world.menu.toggle(false)
	Capture._place(world,world.camps.delivery_pos+Vector2(0,24))
	var received: bool=false
	for action in world.camps.actions_here():
		if str(action.kind)=="collect_delivered":
			world.camps.perform(action)
			received=true
			break
	if not received or absf(Campaign.storage_info(c).awaiting_pickup-28.0)>0.000001:
		push_error("PF36 captura: retirada parcial na caixa não conservou 28 kg restantes")
		return false
	if not await _shot(world,folder,"pf36_04_retirada_parcial","shop"):
		return false
	# Fixture do morador: cotação com relação intermediária e estoque insuficiente.
	# O pagamento exato é validado nas suites encomendas/pedidos_ui.
	var resident: Dictionary=world.sim.state.moradores.res.helena
	resident.rel_player.value=6
	var enc: Dictionary=Enc.ensure(world.sim.state.moradores)
	enc.abertas.helena={"item":"queijo_fresco","qtd":2.0,"limite":world.sim.day(),"aberta":day0,"motivo":"Os fregueses pediram queijo para hoje."}
	if not await _shot(world,folder,"pf36_05_encomendas","village",false,"Encomenda: 2 × queijo fresco"):
		return false
	world.menu.toggle(false)
	print("PF36_CAPTURE_OK ",JSON.stringify({"width":world.get_viewport_rect().size.x,"day":world.sim.day(),"remaining_kg":Campaign.storage_info(c).awaiting_pickup,"quote":Enc.quote(world.sim.state,"helena",int(world.sim.calendar().month))}))
	return true
