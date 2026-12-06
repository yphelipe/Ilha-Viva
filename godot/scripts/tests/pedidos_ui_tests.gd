extends SceneTree
## PF-36: controles reais da loja/aldeia e seus callbacks, com o WorldSim de campanha.
## godot --headless --path godot -s res://scripts/tests/pedidos_ui_tests.gd
const Campaign=preload("res://scripts/sim/campaign.gd")
const Menu=preload("res://scripts/campaign_menu.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const Enc=preload("res://scripts/sim/encomendas.gd")
const S=preload("res://scripts/tests/scenarios.gd")

class TestVale extends Node:
	const Moradores=preload("res://scripts/sim/moradores.gd")
	const Encomendas=preload("res://scripts/sim/encomendas.gd")
	var sim
	var audio=null
	var messages: Array=[]
	var deliveries: int=0
	var last_delivery: Dictionary={}
	func _say(message: String) -> void:
		messages.append(message)
	func _refresh_world_visuals(_force: bool) -> void:
		pass
	func resident_world() -> Dictionary:
		return Moradores.world_from_state(sim.state,10.0,0.0,15.0)
	func resident_status(id: String) -> String:
		return str(Moradores.ensure(sim.state).res[id].act)
	func resident_service_label(_id: String) -> String:
		return "Serviço do morador"
	func resident_service(_id: String) -> void:
		pass
	func resident_commission(_id: String) -> void:
		pass
	func resident_deliver(id: String) -> void:
		deliveries+=1
		last_delivery=Encomendas.deliver(sim.state,id,int(sim.day()),int(sim.calendar().month))

class TestCamp extends RefCounted:
	var sim
	func camp() -> Dictionary:
		return sim.camp()
	func refresh() -> void:
		pass

var failures: Array=[]
var checks: int=0

func check(value: bool,message: String) -> void:
	checks+=1
	if not value:
		failures.append(message)
		push_error("FALHA: "+message)

func make():
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

func labels(node: Node) -> Array:
	var out: Array=[]
	if node is Label:
		out.append(node.text)
	for child in node.get_children():
		out.append_array(labels(child))
	return out

func buttons(node: Node) -> Array:
	var out: Array=[]
	if node is Button:
		out.append(node)
	for child in node.get_children():
		out.append_array(buttons(child))
	return out

func text_of(node: Node) -> String:
	return "\n".join(labels(node))

func row_with(menu,fragment: String) -> Control:
	for child in menu.body.get_children():
		if child is PanelContainer and text_of(child).contains(fragment):
			return child
	return null

func button_for(menu,fragment: String,caption: String) -> Button:
	var row: Control=row_with(menu,fragment)
	if row!=null:
		for button in buttons(row):
			if button.text==caption:
				return button
	return null

func enabled(button: Button) -> bool:
	return button!=null and not button.disabled

func press(button: Button,description: String) -> void:
	check(enabled(button),description+": botão habilitado")
	if enabled(button):
		button.pressed.emit()

func use_world(vale,camps,menu,w,tab: String="shop") -> void:
	vale.sim=w
	camps.sim=w
	menu.shop_history=false
	menu._tab(tab)

func cheese_order(w,limit: int) -> void:
	var st: Dictionary=Mor.ensure(w.state)
	Enc.ensure(st).abertas={"helena":{"item":"queijo_fresco","qtd":2.0,"aberta":int(w.day())-1,"limite":limit,"motivo":"Almoço da vila."}}
	st.res.helena.rel_player.value=10
	Campaign._add_lot(w.camp(),"queijo_fresco",2.0,0.495,0.04,"external")

func _init() -> void:
	await process_frame
	var vale=TestVale.new()
	var camps=TestCamp.new()
	var menu=Menu.new()
	root.add_child(vale)
	root.add_child(menu)
	var w=make()
	vale.sim=w
	camps.sim=w
	menu.setup(vale,camps)
	menu.set_process(false)
	menu.visible=true
	menu._tab("shop")
	var c: Dictionary=w.camp()
	var feed_one: String="Ração de postura ×1 kg"
	var feed_ten: String="Ração de postura ×10 kg"
	check(enabled(button_for(menu,feed_one,"Comprar")),"lote de 1 kg disponível")
	check(enabled(button_for(menu,feed_ten,"Comprar")),"lote de 10 kg disponível")
	check(text_of(menu.body).contains("Livre para comprar: 149.0 kg"),"capacidade inicial desconta as duas bandejas")
	var hen: Button=button_for(menu,"Galinha poedeira adulta","Comprar")
	check(hen!=null and hen.disabled,"compra de galinha já mostra o requisito de reforma")
	var hen_row: Control=row_with(menu,"Galinha poedeira adulta")
	check(hen_row!=null and text_of(hen_row).contains("reformado"),"motivo de bloqueio da galinha aparece no controle")
	var stable_button: Button=button_for(menu,feed_one,"Comprar")
	var stable_id: int=stable_button.get_instance_id() if stable_button!=null else 0
	menu._process(0.25)
	var same_button: Button=button_for(menu,feed_one,"Comprar")
	check(same_button!=null and same_button.get_instance_id()==stable_id,"estado inalterado não reconstrói a loja")
	# O menu continua aberto quando o dinheiro muda pela simulação.
	c.money=0
	menu._process(0.25)
	var poor: Button=button_for(menu,feed_one,"Comprar")
	check(poor!=null and poor.disabled and text_of(menu.body).contains("Saldo: 0 moedas"),"saldo e bloqueio atualizam sem reabrir a loja")
	c.money=500
	menu._process(0.25)
	await process_frame
	menu.scroll.scroll_vertical=180
	await process_frame
	var scroll_before: int=menu.scroll.scroll_vertical
	c.money=501
	menu._process(0.25)
	await process_frame
	check(scroll_before>0 and menu.scroll.scroll_vertical==scroll_before,"mudança de saldo preserva a posição de rolagem")
	c.money=500
	menu._process(0.25)
	# Um dedo segurando a tela não perde o controle por atualização automática.
	var old_button: Button=button_for(menu,feed_one,"Comprar")
	var old_id: int=old_button.get_instance_id() if old_button!=null else 0
	var down=InputEventMouseButton.new()
	down.button_index=MOUSE_BUTTON_LEFT
	down.button_mask=MOUSE_BUTTON_MASK_LEFT
	down.pressed=true
	down.position=Vector2(-100,-100)
	Input.parse_input_event(down)
	Input.flush_buffered_events()
	c.money=499
	menu._process(0.25)
	var held: Button=button_for(menu,feed_one,"Comprar")
	check(held!=null and held.get_instance_id()==old_id,"atualização adiada enquanto mouse/toque está pressionado")
	var up=InputEventMouseButton.new()
	up.button_index=MOUSE_BUTTON_LEFT
	up.button_mask=0
	up.pressed=false
	up.position=Vector2(-100,-100)
	Input.parse_input_event(up)
	Input.flush_buffered_events()
	menu._process(0.25)
	check(text_of(menu.body).contains("Saldo: 499 moedas"),"atualização retomada depois de soltar")
	# O callback consulta o preço atual, mas não cobra um aumento não exibido.
	w=make()
	use_world(vale,camps,menu,w)
	c=w.camp()
	var stale: Button=button_for(menu,feed_ten,"Comprar")
	c.market.racao.stock=20.0
	press(stale,"cotação antiga")
	check(c.orders.is_empty() and int(c.money)==500,"preço alterado não debita nem cria pedido")
	check(menu.note.text.contains("cotação mudou"),"alteração de preço informa o jogador")
	press(button_for(menu,feed_ten,"Comprar"),"cotação atual")
	check(c.orders.size()==1 and int(c.money)==470 and c.orders[0].qty==10.0,"novo toque compra os 10 kg pelo valor exibido de 30")
	var oid: String=str(c.orders[0].id) if not c.orders.is_empty() else "missing"
	check(text_of(menu.body).contains("Chega amanhã"),"pedido anuncia a próxima virada")
	press(button_for(menu,oid+":","Cancelar"),"cancelamento real")
	check(c.orders.size()==1 and str(c.orders[0].status)=="cancelled" and int(c.money)==500,"cancelar pelo controle devolve o valor uma vez")
	check(text_of(menu.body).contains("A caminho: 0.0 kg"),"cancelamento libera a reserva na interface")
	# Capacidade comprometida inclui duas compras diferentes, não apenas o inventário.
	w=make()
	c=w.camp()
	check(Campaign.buy(w.state,"racao",120.0,"ui-racao").ok,"fixture: 120 kg pedidos")
	check(Campaign.buy(w.state,"feno",29.0,"ui-feno").ok,"fixture: 29 kg completam a capacidade")
	use_world(vale,camps,menu,w)
	var full: Button=button_for(menu,feed_one,"Comprar")
	check(full!=null and full.disabled,"reserva cheia desabilita novo quilo antes da compra")
	check(text_of(menu.body).contains("A caminho: 149.0 kg") and text_of(menu.body).contains("Livre para comprar: 0.0 kg"),"reserva real aparece no resumo")
	w.advance(1440.0)
	menu._process(0.25)
	check(text_of(menu.body).contains("Pronto para retirar") and text_of(menu.body).contains("Pedidos a caminho (0)"),"virada muda o menu para entrega pronta sem reabrir")
	var pickup_hint: Label=null
	for child in menu.body.get_children():
		if child is Label and child.text.begins_with("Retire os produtos na caixa do portão"):
			pickup_hint=child
	var box_row: Control=row_with(menu,"kg na caixa do portão")
	check(pickup_hint!=null and box_row!=null and pickup_hint.get_index()<box_row.get_index(),"orientação de retirada vem antes dos itens da caixa")
	var reserved_space: Dictionary=Campaign.storage_info(c)
	check(float(reserved_space.free_for_orders)==0.0 and float(reserved_space.stored)<float(reserved_space.capacity) and not text_of(menu.body).contains("Armazenamento cheio"),"caixa reservada impede novas compras sem alegar falta de espaço para retirar")
	var remote_pickup: bool=false
	for button in buttons(menu.body):
		if str(button.text).contains("Retirar") or str(button.text).contains("Receber"):
			remote_pickup=true
	check(not remote_pickup,"loja não cria retirada remota")
	# Uma coleta posterior pode ocupar o espaço físico reservado para a entrega.
	var fill_kg: float=Campaign.capacity_kg(c)-Campaign.weight_kg(c)
	Campaign._add_lot(c,"feno",fill_kg,fill_kg*float(Campaign.ITEMS.feno.C),fill_kg*float(Campaign.ITEMS.feno.N),"external")
	menu._process(0.25)
	var box_before: float=float(Campaign.storage_info(c).awaiting_pickup)
	var blocked_pickup: Dictionary=Campaign.collect_delivered(w.state)
	check(not blocked_pickup.ok and float(Campaign.storage_info(c).awaiting_pickup)==box_before and text_of(menu.body).contains("Entrega aguardando espaço") and text_of(menu.body).contains("Armazenamento cheio. Use ou venda itens"),"aviso de estoque cheio corresponde à retirada realmente bloqueada sem perder produtos")
	Campaign._take(c,"feno",1.0)
	menu._process(0.25)
	check(text_of(menu.body).contains("Pronto para retirar") and not text_of(menu.body).contains("Armazenamento cheio"),"liberar espaço físico retoma a orientação de retirada sem reabrir")
	# Legados: caixa sem order_id, frações e mais pedidos encerrados que cabem na tela.
	w=make()
	c=w.camp()
	c.delivered=[{"item":"racao","qty":2.5,"C":0.945,"N":0.06}]
	for i in range(12):
		c.orders.append({"id":"h%d" % i,"item":"galinha" if i==11 else "feno","qty":1.0,"price":2,"status":"delivered" if i%2 else "cancelled","due_day":int(w.day())})
	use_world(vale,camps,menu,w)
	check(text_of(menu.body).contains("2.50 kg na caixa do portão"),"caixa legada mantém quantidade fracionária legível")
	check(not text_of(menu.body).contains("h11:"),"histórico começa recolhido")
	var history: Button=null
	for button in buttons(menu.body):
		if str(button.text).begins_with("Mostrar histórico"):
			history=button
	press(history,"abrir histórico")
	var history_rows: int=0
	for child in menu.body.get_children():
		if child is PanelContainer:
			var texts: Array=labels(child)
			if not texts.is_empty() and str(texts[0]).begins_with("h"):
				history_rows+=1
	check(history_rows==6 and not text_of(menu.body).contains("h0:"),"histórico limita a seis pedidos recentes")
	check(text_of(menu.body).contains("Animal recebido na propriedade") and text_of(menu.body).contains("Cancelado; 2 moedas devolvidas"),"histórico distingue criação recebida e cancelamento")
	# A oferta da aldeia usa a mesma cotação, inclusive amizade, e o último dia é válido.
	w=make()
	c=w.camp()
	cheese_order(w,int(w.day()))
	use_world(vale,camps,menu,w,"village")
	var offer: Control=row_with(menu,"Encomenda: 2 × queijo fresco")
	check(offer!=null and labels(offer).has("35") and text_of(offer).contains("vence hoje"),"aldeia mostra 35 moedas com amizade e vencimento hoje")
	var before: int=int(c.money)
	press(button_for(menu,"Encomenda: 2 × queijo fresco","Entregar"),"entrega no último dia")
	check(int(c.money)==before+35 and Campaign.qty(c,"queijo_fresco")==0.0 and int(vale.last_delivery.get("total",0))==35,"callback entrega a quantidade e paga exatamente o preço mostrado")
	# Relação/cotação mudou entre render e clique: não entrega por valor diferente.
	w=make()
	c=w.camp()
	cheese_order(w,int(w.day())+3)
	use_world(vale,camps,menu,w,"village")
	var order_button: Button=button_for(menu,"Encomenda: 2 × queijo fresco","Entregar")
	w.state.moradores.res.helena.rel_player.value=0
	press(order_button,"encomenda com preço alterado")
	check(int(c.money)==500 and Campaign.qty(c,"queijo_fresco")==2.0 and menu.note.text.contains("valor da encomenda mudou"),"cotação nova exige novo toque sem consumir produto")
	# Uma encomenda substituída pelo mesmo morador também não usa a ação antiga.
	order_button=button_for(menu,"Encomenda: 2 × queijo fresco","Entregar")
	Enc.ensure(w.state.moradores).abertas.helena={"item":"peixe","qtd":1.0,"aberta":int(w.day()),"limite":int(w.day())+6,"motivo":"Outro almoço."}
	Campaign._add_lot(c,"peixe",1.0,0.1125,0.02,"external")
	press(order_button,"encomenda substituída")
	check(Campaign.qty(c,"peixe")==1.0 and Campaign.qty(c,"queijo_fresco")==2.0 and menu.note.text.contains("encomenda mudou"),"botão antigo não entrega um pedido novo")
	# Vencimento e estoque insuficiente aparecem enquanto a aba continua aberta.
	w.state.farm.world.day+=7
	menu._process(0.25)
	var expired: Button=button_for(menu,"Encomenda: 1 × peixe","Entregar")
	check(expired!=null and expired.disabled,"encomenda vencida desabilitada no menu aberto")
	menu.free()
	vale.free()
	await process_frame
	await process_frame
	print("PF36_PEDIDOS_UI "+JSON.stringify({"checks":checks,"failures":failures.size()}))
	if failures.is_empty():
		print("PF36_PEDIDOS_UI_OK")
	quit(0 if failures.is_empty() else 1)
