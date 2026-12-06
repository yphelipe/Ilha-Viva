extends Control
## M06 Android-friendly menu: tabs of large buttons (status, shop, sell, works, actions).
## Every button calls WorldSim/Campaign through CampaignScene; the menu stores no state.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Appearance=preload("res://scripts/sim/appearance.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const Kit=preload("res://scripts/ui_kit.gd")
var tab_buttons: Dictionary={}
var vale
var camps
var tab: String="status"
var body: VBoxContainer
var tabs: GridContainer
var note: Label
var draft: Dictionary={}
var work_meter: Control
var work_remaining: Label
var work_refresh: float=0.0
var work_id: String=""
var scroll: ScrollContainer
var shop_history: bool=false
var shop_signature: String=""
var village_signature: String=""
var modal_backdrop: ColorRect

func setup(v,cs) -> void:
	vale=v
	camps=cs
	visible=false
	mouse_filter=Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events=false
	modal_backdrop=ColorRect.new()
	modal_backdrop.name="ModalBackdrop"
	modal_backdrop.color=Color(Kit.WOOD,0.55)
	modal_backdrop.mouse_filter=Control.MOUSE_FILTER_STOP
	modal_backdrop.mouse_force_pass_scroll_events=false
	add_child(modal_backdrop)
	_layout_menu()
	item_rect_changed.connect(_layout_backdrop)
	get_viewport().size_changed.connect(_layout_menu)
	var bg=Kit.panel()
	bg.position=Vector2(14,10)
	bg.size=Vector2(612,340)
	add_child(bg)
	tabs=GridContainer.new()
	tabs.columns=6
	tabs.position=Vector2(20,17)
	tabs.add_theme_constant_override("h_separation",3)
	tabs.add_theme_constant_override("v_separation",3)
	add_child(tabs)
	for t in [["status","Status"],["inv","Inventário"],["map","Mapa"],["shop","Loja"],["sell","Vender"],["works","Obras"],["acts","Ações"],["look","Aparência"],["village","Aldeia"],["diary","Diário"],["garden","Horta"]]:
		var b=Button.new()
		b.text=t[1]
		b.custom_minimum_size=Vector2(95,28)
		b.add_theme_font_size_override("font_size",12)
		Kit.style_button(b,"tab")
		b.pressed.connect(func(): _tab(t[0]))
		tabs.add_child(b)
		tab_buttons[t[0]]=b
	var close=Button.new()
	close.text="Fechar"
	close.custom_minimum_size=Vector2(92,24)
	close.add_theme_font_size_override("font_size",12)
	Kit.style_button(close,"danger")
	close.pressed.connect(func(): toggle(false))
	tabs.add_child(close)
	scroll=ScrollContainer.new()
	scroll.position=Vector2(20,84)
	scroll.size=Vector2(600,236)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	body=VBoxContainer.new()
	body.custom_minimum_size=Vector2(580,0)
	body.add_theme_constant_override("separation",6)
	scroll.add_child(body)
	note=Label.new()
	note.position=Vector2(24,326)
	note.size=Vector2(592,22)
	note.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	note.add_theme_font_size_override("font_size",12)
	note.add_theme_color_override("font_color",Kit.GOLD)
	add_child(note)

func _layout_menu() -> void:
	preload("res://scripts/ui_layout.gd").center_design(self)
	_layout_backdrop()

## O painel mantém o design de 640x360; o bloqueio cobre também as laterais
## e permanece no viewport enquanto a animação desloca o painel.
func _layout_backdrop() -> void:
	if is_instance_valid(modal_backdrop):
		modal_backdrop.global_position=Vector2.ZERO
		modal_backdrop.size=get_viewport_rect().size

func toggle(on: bool) -> void:
	if on:
		_tab(tab)
	Kit.animate_open(self,on,vale.smoke or vale._capture_mode())
	# Vale acompanha visibility_changed: o mundo só recupera o controle
	# quando o fechamento termina, respeitando obra, sono e cinemática.

func _tab(t: String) -> void:
	var changed: bool=tab!=t
	tab=t
	work_meter=null
	work_remaining=null
	work_id=""
	if changed and is_instance_valid(scroll):
		scroll.scroll_vertical=0
	for k in tab_buttons:
		Kit.style_button(tab_buttons[k],"tab_on" if k==t else "tab")
	for ch in body.get_children():
		body.remove_child(ch)
		ch.queue_free()
	match t:
		"status":
			_status()
		"inv":
			_inventory()
		"map":
			_map()
		"shop":
			_shop()
		"sell":
			_sell()
		"works":
			_works()
		"acts":
			_acts()
		"look":
			_look()
		"village":
			_village()
		"diary":
			_diary()
		"garden":
			_garden()

func _label(text: String) -> void:
	var l=Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",12)
	l.add_theme_color_override("font_color",Kit.CREAM)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size=Vector2(580,0)
	body.add_child(l)

func _heading(text: String) -> void:
	body.add_child(Kit.heading(text))

func _row(icon_kind: String,title: String,subtitle: String,price: String,btn: String,cb: Callable,blocked: String="") -> void:
	body.add_child(Kit.row(icon_kind,title,subtitle,price,btn,func():
		if vale.audio!=null:
			vale.audio.click()
		cb.call(),blocked))

func _button(text: String,cb: Callable) -> void:
	var b=Button.new()
	b.text=text
	b.custom_minimum_size=Vector2(580,36)
	b.add_theme_font_size_override("font_size",12)
	b.focus_mode=Control.FOCUS_NONE
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	Kit.style_button(b,"primary")
	b.pressed.connect(func():
		if vale.audio!=null:
			vale.audio.click()
		cb.call())
	body.add_child(b)

func _report(r: Dictionary) -> void:
	note.text=r.message
	vale._say(r.message)
	vale._refresh_world_visuals(false)
	camps.refresh()
	_tab(tab)

func _status() -> void:
	var c: Dictionary=camps.camp()
	var cond=Campaign.condition(c)
	_heading("Você")
	var hb=HBoxContainer.new()
	hb.add_theme_constant_override("separation",14)
	hb.add_child(Kit.icon("coin",24.0))
	hb.add_child(Kit.label("%d moedas" % c.money,13,Kit.GOLD,false))
	hb.add_child(Kit.label("Condição: %s" % cond.label,11,Kit.CREAM,false))
	body.add_child(hb)
	var mb=HBoxContainer.new()
	mb.add_theme_constant_override("separation",12)
	mb.add_child(Kit.meter("Fome",float(c.needs.hunger),false))
	mb.add_child(Kit.meter("Sede",float(c.needs.thirst),false))
	mb.add_child(Kit.meter("Energia",float(c.needs.energy),true))
	body.add_child(mb)
	var sv=HBoxContainer.new()
	sv.add_theme_constant_override("separation",8)
	for par in [["Salvar jogo",vale._save],["Carregar jogo",vale._load]]:
		var sb=Button.new()
		sb.text=par[0]
		sb.custom_minimum_size=Vector2(150,30)
		sb.focus_mode=Control.FOCUS_NONE
		sb.add_theme_font_size_override("font_size",12)
		Kit.style_button(sb,"primary")
		var fn: Callable=par[1]
		sb.pressed.connect(func():
			if vale.audio!=null:
				vale.audio.click()
			fn.call())
		sv.add_child(sb)
	body.add_child(sv)
	_heading("Despensa  (%.0f/%.0f kg)" % [Campaign.weight_kg(c),Campaign.capacity_kg(c)])
	var any: bool=false
	for k in c.inv:
		var it: Dictionary=Campaign.ITEMS[k]
		var q: float=float(c.inv[k].qty)
		if q<=0.0001:
			continue
		any=true
		var hr=HBoxContainer.new()
		hr.add_theme_constant_override("separation",6)
		hr.add_child(Kit.icon(Kit.icon_for_item(k,it),18.0))
		hr.add_child(Kit.label("%s: %.1f %s" % [it.name,q,it.unit],11,Kit.CREAM,false))
		body.add_child(hr)
	if not any:
		_label("A despensa está vazia.")
	_label("Ferramentas: "+", ".join(c.tools))
	_heading("Criação")
	_label("Cocho: %.1f kg de ração  |  Ninho: %d ovos  |  Galinhas: %d" % [c.trough.C/Campaign.FEED_C_PER_KG,int(c.nest.eggs),vale.sim.owned_hens()])
	var wf: Dictionary=Campaign.welfare(vale.sim.state)
	if wf.n>0:
		_label("Bem-estar das galinhas: %s (alimentadas %d%%). %s" % [wf.label,roundi(wf.fed*100.0)," ".join(wf.tips)])
	_heading("Vale hoje")
	var rep=vale.sim.report()
	var fox_txt: String="território vago"
	for fa in Fauna.alive_of(vale.sim.state.fauna,"fox"):
		fox_txt="fora do mapa" if fa.away else "no vale"
	_label("Oxigênio do córrego %.1f mg/L  |  Coelhos %d  |  Raposa %s  |  Cisterna %d L" % [rep.minDO,int(rep.counts.get("rabbit",0)),fox_txt,roundi(rep.tankMm*100.0)])
	var Solo=preload("res://scripts/sim/solo_vivo.gd")
	var sm: Dictionary=Solo.summary(vale.sim.state.farm,vale.hero.position)
	_label("Solo sob seus pés — umidade %d%%, poça %.1f mm, compactação %d%%, infiltração x%.2f, areia %d%% / argila %d%% / cascalho %d%%, orgânico %.2f kg C/m², erodido %.3f kg C/m²" % [roundi(float(sm.umidade)*100.0),float(sm.poca_mm),roundi(float(sm.compactacao)*100.0),float(sm.infiltracao),roundi(float(sm.areia)*100.0),roundi(float(sm.argila)*100.0),roundi(float(sm.cascalho)*100.0),float(sm.organico_kgC_m2),float(sm.erodido_kgC_m2)])
	_heading("Propriedade")
	for k in c.structures:
		var stt: String=str(c.structures[k].state)
		var good: bool=stt in ["reparado","reparada","habitavel","melhorada","melhorado"]
		body.add_child(Kit.row("home",Campaign.STRUCTS[k].name,"estado: "+stt,"","",func(): pass,""))
	if not c.orders.is_empty():
		var os: Array=[]
		for o in c.orders:
			if o.status=="in_transit":
				os.append("%s (%s x%s)" % [o.id,Campaign.ITEMS[o.item].name,str(o.qty)])
		if not os.is_empty():
			_label("Pedidos a caminho: " + ", ".join(os))
	_heading("Economia da propriedade")
	_label("Vendas: %d | Despesas líquidas: %d | Recompensas: %d moedas" % [c.fin.income,c.fin.expenses,int(c.fin.get("rewards",0))])
	_label("Resultado comercial acumulado: %+d moedas (sem recompensas)." % (int(c.fin.income)-int(c.fin.expenses)))
	_label("Saldo disponível: %d moedas." % int(c.money))
	if not c.fin.log.is_empty():
		_heading("Movimentações recentes")
		var records: Array=c.fin.log.duplicate()
		records.reverse()
		for line in records.slice(0,8):
			_label(str(line))

## Inventory: a grid of slots (icon, quantity, freshness bar), details of the picked item (what it is, where its matter came from, what to do with it).
var inv_pick: String=""
var inv_urgent: bool=false
var diary_completed: bool=false
func _inventory() -> void:
	var c: Dictionary=camps.camp()
	_heading("Inventário")
	var weight: float=Campaign.weight_kg(c)
	var capacity: float=Campaign.capacity_kg(c)
	var carry: Control=Kit.meter("Armazenamento %.0f / %.0f kg" % [weight,capacity],clampf(weight/maxf(capacity,1.0),0.0,1.0),false)
	carry.set("progress_mode",true)
	body.add_child(carry)
	_button("Ordenação: "+("maior risco de perda" if inv_urgent else "nome"),func():
		inv_urgent=not inv_urgent
		_tab("inv"))
	var grid=GridContainer.new()
	grid.columns=6
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	var keys: Array=[]
	for k in c.inv:
		if float(c.inv[k].qty)>0.0001:
			keys.append(k)
	keys.sort()
	if inv_urgent:
		keys.sort_custom(func(a,b):
			var ra: float=Campaign.inventory_risk(c,str(a)).fraction
			var rb: float=Campaign.inventory_risk(c,str(b)).fraction
			return str(a)<str(b) if is_equal_approx(ra,rb) else ra>rb)
	for k in keys:
		var it: Dictionary=Campaign.ITEMS[k]
		var kk=k
		var b=Button.new()
		b.custom_minimum_size=Vector2(88,92)
		b.text=""
		Kit.style_button(b,"tab_on" if inv_pick==k else "primary")
		var v=VBoxContainer.new()
		v.mouse_filter=Control.MOUSE_FILTER_IGNORE
		v.alignment=BoxContainer.ALIGNMENT_CENTER
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var ic=Kit.icon(Kit.icon_for_item(k,it),24.0)
		ic.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var ic_row=HBoxContainer.new()
		ic_row.alignment=BoxContainer.ALIGNMENT_CENTER
		ic_row.mouse_filter=Control.MOUSE_FILTER_IGNORE
		ic_row.add_child(ic)
		v.add_child(ic_row)
		var nl=Kit.label(str(it.name),9,Kit.MUTED,true)
		nl.custom_minimum_size=Vector2(78,0)
		nl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter=Control.MOUSE_FILTER_IGNORE
		v.add_child(nl)
		var ql=Kit.label("%.1f %s" % [float(c.inv[k].qty),str(it.unit)],10,Kit.CREAM,false)
		ql.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		ql.mouse_filter=Control.MOUSE_FILTER_IGNORE
		v.add_child(ql)
		var risk: float=Campaign.inventory_risk(c,str(k)).fraction
		var risk_label=Kit.label(("-%d%%/dia" % roundi(risk*100.0)) if risk>0.0 else "estável hoje",9,Kit.BAD if risk>=0.5 else (Kit.WARN if risk>0.0 else Kit.GOOD),false)
		risk_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		risk_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		v.add_child(risk_label)
		b.add_child(v)
		b.pressed.connect(func():
			inv_pick=kk
			_tab("inv"))
		grid.add_child(b)
	if keys.is_empty():
		_label("Nada guardado. Colha, pesque, ordenhe ou compre para encher a despensa.")
	else:
		body.add_child(grid)
	if inv_pick!="" and c.inv.has(inv_pick) and float(c.inv[inv_pick].qty)>0.0001:
		var it2: Dictionary=Campaign.ITEMS[inv_pick]
		var l: Dictionary=c.inv[inv_pick]
		_heading(str(it2.name))
		var shelf: float=float(it2.get("shelf",9999.0))
		var fresh: String=("idade média %.0f dias" % float(l.age)) if shelf<9000.0 else "não deteriora"
		var risk_info: Dictionary=Campaign.inventory_risk(c,inv_pick)
		if shelf<9000.0:
			var remain: Control=Kit.meter("Estoque previsto após próximo dia",1.0-float(risk_info.fraction),true)
			remain.set("progress_mode",true)
			body.add_child(remain)
			_label("Perda estimada: %.2f %s (%d%%), sem novas entradas ou retiradas." % [float(risk_info.loss),str(it2.unit),roundi(float(risk_info.fraction)*100.0)])
			if str(it2.kind)=="seed":
				_label("Mudas murcham ao atingir %.0f dias de idade média." % shelf)
			else:
				_label("Alimentos perdem quantidade a cada dia. O depósito reformado reduz a deterioração.")
		_label("%.2f %s • %s • origem: %s" % [float(l.qty),str(it2.unit),fresh,{"land":"da sua terra","market":"comprado","external":"entrega","mixed":"misto"}.get(str(l.origin),str(l.origin))])
		_label("Matéria guardada: %.3f kg de carbono e %.4f kg de nitrogênio (a mesma que sai da terra, dos animais e do mercado)." % [float(l.C),float(l.N)])
		if str(it2.kind) in ["produce","egg"]:
			var ik: String=inv_pick
			_row(Kit.icon_for_item(ik,it2),"Comer 1","reduz a fome; gasta uma unidade","","Comer",func(): _report(vale.sim.eat(ik,1.0)))
	_heading("Ferramentas")
	var trow=HFlowContainer.new()
	trow.add_theme_constant_override("h_separation",8)
	for tl in c.tools:
		var tb=PanelContainer.new()
		tb.add_theme_stylebox_override("panel",Kit.box(Color(1,1,1,0.05),Color(Kit.GOLD.r,Kit.GOLD.g,Kit.GOLD.b,0.35),5,1))
		var th=HBoxContainer.new()
		th.add_child(Kit.icon(str(tl),22.0))
		th.add_child(Kit.label(str(tl).capitalize(),11,Kit.CREAM,false))
		tb.add_child(th)
		trow.add_child(tb)
	body.add_child(trow)

## Interactive map of the property.
func _map() -> void:
	_heading("Mapa do Vale do Amieiro")
	var m=preload("res://scripts/ui_mapa.gd").new()
	m.setup(vale)
	body.add_child(m)

## Snapshot somente dos valores exibidos: o relógio continua durante os menus.
## A assinatura evita reconstruir controles a cada frame ou quando nada visível mudou.
func _shop_data() -> Dictionary:
	var c: Dictionary=camps.camp()
	var data: Dictionary={"money":int(c.money),"day":int(vale.sim.day()),"space":Campaign.storage_info(c),"offers":[],"pending":[],"box":{},"history":[],"history_count":0}
	var hens: int=vale.sim.owned_hens()
	for k in Campaign.ITEMS:
		var it: Dictionary=Campaign.ITEMS[k]
		if not it.has("stock"):
			continue
		# Um quilo continua acessível quando dez não cabem ou não há saldo para o lote.
		var amounts: Array=[1.0,10.0] if str(it.kind)=="feed" else [1.0]
		for amount in amounts:
			data.offers.append({"item":str(k),"qty":float(amount),"price":Campaign.price_buy(c,k)*ceili(float(amount)),"stock":float(c.market[k].stock),"blocked":Campaign.buy_block(vale.sim.state,k,float(amount),hens)})
	for order in c.orders:
		var o: Dictionary={"id":str(order.id),"item":str(order.item),"qty":float(order.qty),"price":int(order.price),"status":str(order.status),"due_day":int(order.due_day)}
		if o.status in ["reserved","in_transit"]:
			data.pending.append(o)
		else:
			data.history_count+=1
			data.history.push_front(o)
			if data.history.size()>6:
				data.history.pop_back()
	for lot in c.delivered:
		var item: String=str(lot.item)
		data.box[item]=float(data.box.get(item,0.0))+float(lot.qty)
	return data

static func order_arrival(order: Dictionary,day: int) -> String:
	if str(order.status)=="reserved":
		return "Reserva pendente"
	var remaining: int=int(order.due_day)-day
	if remaining<=0:
		return "Prazo atingido; aguarde o próximo fechamento do dia"
	return "Chega amanhã" if remaining==1 else "Chega em %d dias" % remaining

func _buy_offer(item: String,amount: float,shown_price: int) -> void:
	var c: Dictionary=camps.camp()
	var blocked: String=Campaign.buy_block(vale.sim.state,item,amount,vale.sim.owned_hens())
	if blocked!="":
		_report({"ok":false,"message":blocked})
		return
	var current_price: int=Campaign.price_buy(c,item)*ceili(amount)
	if current_price!=shown_price:
		_report({"ok":false,"message":"A cotação mudou para %d moedas. Confira o valor e toque em Comprar novamente." % current_price})
		return
	_report(vale.sim.buy(item,amount))

func _shop() -> void:
	var c: Dictionary=camps.camp()
	Campaign.ensure_market(c)
	var data: Dictionary=_shop_data()
	shop_signature=JSON.stringify(data)
	var space: Dictionary=data.space
	_heading("Loja do vale")
	_label("Saldo: %d moedas. Compras chegam na próxima virada do dia." % data.money)
	var meter: Control=Kit.meter("Guardado: %.1f / %.0f kg" % [float(space.stored),float(space.capacity)],float(space.stored)/maxf(1.0,float(space.capacity)),false)
	meter.set("progress_mode",true)
	body.add_child(meter)
	_label("A caminho: %.1f kg | Na caixa: %.1f kg | Livre para comprar: %.1f kg" % [float(space.in_transit),float(space.awaiting_pickup),float(space.free_for_orders)])
	if not data.box.is_empty():
		# Reservas limitam novas compras; a retirada depende só do espaço físico.
		var storage_full: bool=float(space.capacity)-float(space.stored)<=1e-9
		_heading("Entrega aguardando espaço" if storage_full else "Pronto para retirar")
		_label("Armazenamento cheio. Use ou venda itens e volte à caixa do portão." if storage_full else "Retire os produtos na caixa do portão. O que não couber fica lá.")
		var items: Array=data.box.keys()
		items.sort()
		for item in items:
			var it: Dictionary=Campaign.ITEMS[item]
			_row(Kit.icon_for_item(item,it),str(it.name),"%.2f %s na caixa do portão" % [float(data.box[item]),str(it.unit)],"","",func(): pass)
	else:
		_label("Caixa do portão vazia. Produtos serão retirados lá; animais chegam à propriedade.")
	_heading("Produtos e criação")
	for offer in data.offers:
		var it: Dictionary=Campaign.ITEMS[offer.item]
		var item: String=str(offer.item)
		var amount: float=float(offer.qty)
		var quoted: int=int(offer.price)
		var title: String="%s ×%d %s" % [str(it.name),int(amount),str(it.unit)]
		var storage: String="usa %.1f kg" % Campaign.item_weight_kg(item,amount) if str(it.kind)!="animal" else "vai para a criação"
		_row(Kit.icon_for_item(item,it),title,"Estoque: %.1f %s | %s" % [float(offer.stock),str(it.unit),storage],"%d" % quoted,"Comprar",func(): _buy_offer(item,amount,quoted),str(offer.blocked))
	_heading("Pedidos a caminho (%d)" % data.pending.size())
	if data.pending.is_empty():
		_label("Nenhum pedido a caminho.")
	for order in data.pending:
		var it: Dictionary=Campaign.ITEMS[order.item]
		var oid: String=str(order.id)
		var detail: String=order_arrival(order,int(data.day))
		if str(order.status)=="in_transit":
			detail+=" | Cancelar devolve %d moedas" % int(order.price)
		_row(Kit.icon_for_item(order.item,it),"%s: %s ×%.1f %s" % [oid,str(it.name),float(order.qty),str(it.unit)],detail,"","Cancelar" if str(order.status)=="in_transit" else "",func(): _report(Campaign.cancel_order(vale.sim.state,oid)))
	if int(data.history_count)>0:
		_button(("Ocultar" if shop_history else "Mostrar")+" histórico de pedidos (%d de %d)" % [data.history.size(),int(data.history_count)],func():
			shop_history=not shop_history
			_tab("shop"))
		if shop_history:
			for order in data.history:
				var it: Dictionary=Campaign.ITEMS[order.item]
				var status: String="Cancelado; %d moedas devolvidas" % int(order.price) if str(order.status)=="cancelled" else ("Animal recebido na propriedade" if str(it.kind)=="animal" else "Entrega realizada na caixa do portão")
				_row(Kit.icon_for_item(order.item,it),"%s: %s ×%.1f %s" % [str(order.id),str(it.name),float(order.qty),str(it.unit)],status,"","",func(): pass)

func _sell() -> void:
	var c: Dictionary=camps.camp()
	var month: int=int(vale.sim.calendar().month)
	_heading("Mercado regional")
	_label("O preço cai com a saturação e se recupera com os dias.")
	var fday: bool=Campaign.feira_dia(int(vale.sim.state.farm.world.day))
	var fira: bool=vale.feira_ativa()
	if fday:
		_label("Hoje é dia de feira no mercado comunitário do povoado: quem vende lá recebe +%d%%.%s" % [roundi(Campaign.FEIRA_BONUS*100.0),"  (Você está na feira: bônus ativo.)" if fira else "  (Vá até o mercado para aproveitar.)"])
	else:
		var falta: int=posmod(6-int(vale.sim.state.farm.world.day),7)
		_label("Próxima feira no mercado comunitário em %d dia(s)." % falta)
	var extra: float=Campaign.FEIRA_BONUS if (fira and fday) else 0.0
	_label("Valores incluem habilidades, saturação e bônus ativo; cada venda pode alterar a próxima cotação.")
	var any: bool=false
	for k in Campaign.ITEMS:
		var it: Dictionary=Campaign.ITEMS[k]
		if not it.has("sell_cap"):
			continue
		var q: float=Campaign.qty(c,k)
		if q<=0.0001:
			continue
		any=true
		var kk: String=str(k)
		var whole: bool=str(it.kind)=="egg"
		# Ovos são unidades inteiras; alimentos vendidos por kg/L admitem frações.
		var qq: float=floorf(q+1e-9) if whole else q
		if qq<=0.0:
			_label("%s: quantidade abaixo de uma unidade inteira." % it.name)
			continue
		var half: float=floorf(qq/2.0) if whole else qq/2.0
		var total: int=Campaign.sell_quote(c,k,qq,month,extra)
		var risk: int=roundi(float(Campaign.inventory_risk(c,k).fraction)*100.0)
		var detail: String="%.2f %s disponíveis | perda prevista: %d%%" % [qq,it.unit,risk]
		if half>0.0001:
			var ht: int=Campaign.sell_quote(c,k,half,month,extra)
			_row(Kit.icon_for_item(k,it),str(it.name),detail,"%d" % ht,"Vender ½",func(): _report(vale.sim.sell(kk,half,"",fira)),"Valor inferior a 1 moeda" if ht<=0 else "")
		_row(Kit.icon_for_item(k,it),"%s | tudo" % it.name,detail,"%d" % total,"Vender tudo",func(): _report(vale.sim.sell(kk,qq,"",fira)),"Valor inferior a 1 moeda" if total<=0 else "")
	if not any:
		_label("Você não tem produtos que o mercado compre.")

## Planejamento: sem plantar/colher remotamente; consulta o estado real da horta.
func _garden() -> void:
	var c: Dictionary=camps.camp()
	var month: int=int(vale.sim.calendar().month)
	var climate=preload("res://scripts/sim/climate.gd")
	var air: float=vale.sim.air_temp()
	_heading("Planejamento da horta")
	_label("%s | %s | ar %.1f °C" % [climate.MONTHS[month],climate.SEASONS[climate.season_index(month)],air])
	_label("Os dias restantes são um mínimo biológico do modelo; frio, biomassa e degelo podem atrasar a colheita.")
	var keys: Array=c.plots.keys()
	keys.sort_custom(func(a,b): return int(a)<int(b))
	var empty: Array=[]
	var ready: int=0
	for key in keys:
		var idx: int=int(key)
		var cp: Dictionary=Campaign.crop_progress(vale.sim.state,idx)
		if cp.kind=="empty":
			empty.append(idx)
		elif cp.kind=="ready":
			ready+=1
	_heading("%d canteiros | %d livres | %d prontos" % [keys.size(),empty.size(),ready])
	var number: int=0
	for key in keys:
		number+=1
		var idx: int=int(key)
		var cp: Dictionary=Campaign.crop_progress(vale.sim.state,idx)
		if cp.kind=="empty":
			_label("Canteiro %d: livre" % number)
			continue
		var d: Dictionary=Campaign.CROPS[cp.crop]
		var meter: Control=Kit.meter("Canteiro %d | %s | %d%%" % [number,d.name,roundi(float(cp.progress)*100.0)],float(cp.progress),true)
		meter.set("progress_mode",true)
		body.add_child(meter)
		var desc: String="Pronto para colher" if cp.kind=="ready" else ("Coberto por neve; aguarde o degelo" if cp.kind=="frozen" else ("No mínimo %d dia(s) de crescimento" % int(cp.min_days_left) if int(cp.min_days_left)>0 else "Aguardando biomassa suficiente"))
		_label(desc+(" | rebrota" if bool(cp.regrowing) else ""))
	_heading("Culturas e época de plantio")
	for crop in Campaign.CROPS:
		var d: Dictionary=Campaign.CROPS[crop]
		var months: Array=[]
		for m in d.months:
			months.append(climate.MONTHS[int(m)])
		var suitable: int=0
		var reason: String="Nenhum canteiro livre"
		for idx in empty:
			var local: float=air-(float(vale.sim.state.farm.world.cells[idx].z)-650.0)*0.0065
			var why: String=Campaign.plant_block(vale.sim.state,idx,str(crop),month,local)
			if why=="":
				suitable+=1
			else:
				reason=why
		_heading(str(d.name))
		_label("Mudas: %.0f | janela: %s | temperatura mín. %.0f °C" % [Campaign.qty(c,d.seed),", ".join(months),float(d.tmin)])
		_label("Primeira colheita: ≥%d dias | rebrota: ≥%d dias" % [int(d.days),int(d.regrow)])
		_label("%d de %d canteiros livres aptos agora" % [suitable,empty.size()] if suitable>0 else reason)
	_label("Para plantar ou colher, vá até o canteiro e use a ferramenta no mundo.")

## Village tab: residents, their state, the services with the reason when unavailable, carpenter commissions and the vet's last guidance.
func _village_state_signature() -> String:
	var Mor=vale.Moradores
	var Enc=preload("res://scripts/sim/encomendas.gd")
	var st: Dictionary=Mor.ensure(vale.sim.state)
	var enc: Dictionary=Enc.ensure(st)
	var world: Dictionary=vale.resident_world()
	var data: Array=[int(vale.sim.day())]
	for id in Mor.ids():
		var resident: Dictionary=st.res[id]
		data.append([id,vale.resident_status(id),int(resident.rel_player.value),resident.know.size(),resident.get("diagnostico",{}),Mor.service_block(vale.sim.state,id,world)])
		if id=="tobias":
			for sid in ["galinheiro","deposito","cerca_horta"]:
				data.append(Mor.commission_block(vale.sim.state,sid,world))
		if enc.abertas.has(id):
			data.append([enc.abertas[id],Enc.block(vale.sim.state,id),Enc.quote(vale.sim.state,id,int(vale.sim.calendar().month))])
	return JSON.stringify(data)

func _deliver_order(resident: String,shown_order: Dictionary,shown_price: int) -> void:
	var Enc=preload("res://scripts/sim/encomendas.gd")
	var enc: Dictionary=Enc.ensure(vale.Moradores.ensure(vale.sim.state))
	var current: Dictionary=enc.abertas.get(resident,{})
	# A encomenda pode vencer e ser substituída enquanto o menu está aberto.
	if current!=shown_order:
		_report({"ok":false,"message":"A encomenda mudou. Confira o pedido atual antes de entregar."})
		return
	var why: String=Enc.block(vale.sim.state,resident)
	if why!="":
		_report({"ok":false,"message":why})
		return
	if Enc.quote(vale.sim.state,resident,int(vale.sim.calendar().month))!=shown_price:
		_report({"ok":false,"message":"O valor da encomenda mudou. Confira a cotação e toque em Entregar novamente."})
		return
	vale.resident_deliver(resident)
	_tab("village")

func _village() -> void:
	var Mor=vale.Moradores
	var Cat=preload("res://scripts/sim/catalogo.gd")
	var Enc=preload("res://scripts/sim/encomendas.gd")
	var st: Dictionary=Mor.ensure(vale.sim.state)
	var world: Dictionary=vale.resident_world()
	var day: int=int(vale.sim.day())
	var month: int=int(vale.sim.calendar().month)
	_label("Aldeia do Vale do Amieiro. Serviços só no expediente e com o morador no lugar.")
	for id in Mor.ids():
		var d: Dictionary=Mor.defs().moradores[id]
		var r: Dictionary=st.res[id]
		var cm: Dictionary=Cat.data().moradores.get(id,{})
		var age: String=(", %d anos" % Cat.age(id,day)) if not cm.is_empty() else ""
		_heading("%s — %s%s" % [str(d.nome),str(d.profissao),age])
		_label("%s  |  amizade %d  |  conhece %d fatos" % [vale.resident_status(id),int(r.rel_player.value),r.know.size()])
		var idd: String=id
		var why: String=Mor.service_block(vale.sim.state,id,world)
		if id!="tobias":
			_row("coin" if id=="helena" else "animal",vale.resident_service_label(id),"","","Pedir",func():
				vale.resident_service(idd)
				_tab("village"),why)
		if id=="clara" and r.has("diagnostico"):
			_label("Última orientação da Clara (dia %d): %s" % [int(r.diagnostico.dia),str(r.diagnostico.texto)])
		if id=="tobias":
			_label("Encomendar obra ao Tobias (você fornece a madeira; ele cobra %d e trabalha junto):" % int(Mor.SERV.tobias.preco))
			for sid in ["galinheiro","deposito","cerca_horta"]:
				var cb: String=Mor.commission_block(vale.sim.state,sid,world)
				var sid2: String=sid
				_row("home","Obra: %s" % str(Campaign.STRUCTS[sid].name),"","","Encomendar",func():
					vale.resident_commission(sid2)
					_tab("village"),cb)
		# regional economy: this resident's open order (deadline, reason, price) with delivery blocked when stock is short
		var enc: Dictionary=Enc.ensure(st)
		if enc.abertas.has(id):
			var o: Dictionary=enc.abertas[id]
			var it: Dictionary=Campaign.ITEMS[str(o.item)]
			var left: int=int(o.limite)-day
			var eblock: String=Enc.block(vale.sim.state,id)
			var quoted: int=Enc.quote(vale.sim.state,id,month)
			var shown: Dictionary=o.duplicate(true)
			var deadline: String="vence hoje" if left==0 else "prazo: %d dias" % maxi(0,left)
			_row(Kit.icon_for_item(str(o.item),it),"Encomenda: %.0f × %s" % [float(o.qtd),str(it.name).to_lower()],"%s (%s)" % [str(o.motivo),deadline],"%d" % quoted,"Entregar",func(): _deliver_order(idd,shown,quoted),eblock)
	village_signature=_village_state_signature()

func _works() -> void:
	var c: Dictionary=camps.camp()
	if c.work!=null:
		_build_work_progress(c.work)
	_heading("Reformas e melhorias")
	_label("Obras exigem madeira recolhida (kg C) e tempo. Vá até o local e use a ação 'Reformar'. Madeira: %.1f kg C." % Campaign.qty(c,"madeira"))
	for id in ["galinheiro","deposito","cerca_horta","celeiro"]:
		var info: Dictionary=Campaign.repair_info(c,id)
		if info.is_empty():
			_label("%s: %s (não reformável nesta fase)." % [Campaign.STRUCTS[id].name,c.structures[id].state])
		elif info.done:
			_label("%s: reformado." % info.name)
		else:
			_label("%s (%s): precisa de %.1f kg C de madeira e %d min." % [info.name,info.state,info.wood,info.minutes])
	_label("Melhorias da propriedade (moedas + madeira + tempo; vá até o local e use 'Melhorar')")
	for uid in Campaign.UPGRADES:
		var ui: Dictionary=Campaign.upgrade_info(c,uid)
		if ui.done:
			_label("%s: construída. %s" % [ui.name,ui.efeito])
		elif not ui.req_ok:
			_label("%s: reforme primeiro a estrutura exigida. (%s)" % [ui.name,ui.efeito])
		else:
			_label("%s: %d moedas, %.1f kg C de madeira e %d min. %s" % [ui.name,ui.money,ui.wood,ui.minutes,ui.efeito])
	if c.work!=null:
		_button("Cancelar obra atual",func(): camps.perform({"kind":"cancel_work"}); _tab("works"))

## O timer lê os minutos restantes do modelo; nunca inventa um relógio paralelo.
func _build_work_progress(w: Dictionary) -> void:
	work_id=str(w.get("id",""))
	var catalog: Dictionary=Campaign.UPGRADES if str(w.get("kind",""))=="upgrade" else Campaign.STRUCTS
	var title: String=str(catalog.get(work_id,{}).get("name",work_id))
	_heading("Em construção: "+title)
	work_meter=Kit.meter("Progresso da obra",0.0,true)
	work_meter.set("progress_mode",true)
	body.add_child(work_meter)
	work_remaining=Kit.label("",12,Kit.GOLD)
	body.add_child(work_remaining)
	_update_work_progress(w)

static func work_fraction(w: Dictionary) -> float:
	return clampf(1.0-float(w.get("remaining",0.0))/maxf(float(w.get("total",1.0)),0.001),0.0,1.0)

static func work_time(w: Dictionary) -> String:
	var mins: int=maxi(0,ceili(float(w.get("remaining",0.0))))
	return "%dh %02dmin no jogo" % [floori(float(mins)/60.0),mins%60] if mins>=60 else "%d min no jogo" % mins

func _update_work_progress(w: Dictionary) -> void:
	if is_instance_valid(work_meter):
		work_meter.set("value",work_fraction(w))
		work_meter.queue_redraw()
	if is_instance_valid(work_remaining):
		work_remaining.text="Restante: "+work_time(w)

func _process(delta: float) -> void:
	if not visible or not tab in ["works","shop","village"] or camps==null:
		return
	work_refresh-=delta
	if work_refresh>0.0:
		return
	work_refresh=0.20
	if tab=="shop" or tab=="village":
		# Android emula mouse a partir do toque: não remover o botão sob um dedo.
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			return
		var changed: bool=JSON.stringify(_shop_data())!=shop_signature if tab=="shop" else _village_state_signature()!=village_signature
		if changed:
			_tab(tab)
		return
	var w=camps.camp().work
	if w==null:
		if work_id!="":
			_tab("works")
	elif str(w.get("id",""))!=work_id or not is_instance_valid(work_meter):
		_tab("works")
	else:
		_update_work_progress(w)

func _acts() -> void:
	var c: Dictionary=camps.camp()
	_label("Ações pessoais")
	for k in ["ovo","alface","feijao","cenoura","tomate"]:
		if Campaign.qty(c,k)>=1.0:
			var kk=k
			_button("Comer %s" % Campaign.ITEMS[k].name,func(): _report(vale.sim.eat(kk,1.0)))
	_label("Despensa (conservar alimentos: precisa do depósito reformado)")
	for rid in Campaign.RECIPES:
		var rr: Dictionary=Campaign.RECIPES[rid]
		var avail: float=Campaign.qty(c,str(rr.entrada))
		var kg: float=minf(2.0,floorf(avail*2.0)/2.0)
		var why: String=Campaign.recipe_block(c,rid,maxf(kg,0.5))
		var rid2: String=rid
		var b: Button=Button.new()
		b.text="%s (%.1f kg)%s" % [str(rr.nome),maxf(kg,0.5),"" if why=="" else "  — "+why]
		b.custom_minimum_size=Vector2(580,30)
		b.add_theme_font_size_override("font_size",12)
		b.focus_mode=Control.FOCUS_NONE
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		Kit.style_button(b,"blocked" if why!="" else "primary")
		b.disabled=why!=""
		var kg2: float=maxf(kg,0.5)
		b.pressed.connect(func():
			if vale.audio!=null:
				vale.audio.click()
			_report(vale.sim.process_food(rid2,kg2))
			_tab("acts"))
		body.add_child(b)
	_button("Beber água da cisterna",func(): _report(vale.sim.drink()))
	_button("Arte: alternar candidatas PixelLab ↔ arte antiga (reversível, tecla F8)",func(): note.text="Arte ativa: "+vale.toggle_art(); _tab("acts"))
	for a in camps.actions_here():
		var aa=a
		_button("Aqui: " + a.label,func(): camps.perform(aa); _tab("acts"))

# ------------------------------------------------------------------ appearance (editor with live preview)
func _look() -> void:
	if draft.is_empty():
		draft=Appearance.ensure(vale.sim.state).duplicate(true)
	var cat: Dictionary=Appearance.catalog()
	var ab: Dictionary=Appearance.art_body(draft)
	_label("Criador de personagem (só visual: não muda habilidades, atributos nem preços). "+Appearance.describe(draft))
	if ab.fallback:
		_label("Este corpo (%s) ainda não tem arte própria; o jogo usa o corpo-base como substituto reversível. Escolha um modelo com arte." % ab.pending)
	var prev=HBoxContainer.new()
	for tex in vale.preview_textures(draft):
		var tr=TextureRect.new()
		tr.texture=tex
		tr.custom_minimum_size=Vector2(144,144)
		tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		prev.add_child(tr)
	body.add_child(prev)
	_label("Corpo e cores iniciais:")
	var row=HFlowContainer.new()
	row.custom_minimum_size=Vector2(580,0)
	for pid in Appearance.preset_ids():
		var b=Button.new()
		var disp: bool=Appearance.preset_disponivel(str(pid))
		b.text=Appearance.preset_rotulo(str(pid)).replace("Modelo ","")+("" if disp else " [sem arte]")
		b.custom_minimum_size=Vector2(150,30)
		b.disabled=not disp          # corpo sem arte própria não é opção final
		b.focus_mode=Control.FOCUS_NONE
		var pp: String=pid
		b.pressed.connect(func():
			var keep: String=str(draft.get("conjunto_id","fazendeiro"))
			draft=Appearance.from_preset(pp,keep)
			_tab("look"))
		row.add_child(b)
	body.add_child(row)
	_label("Conjunto (o fazendeiro tradicional é o destaque inicial):")
	var crow=HFlowContainer.new()
	crow.custom_minimum_size=Vector2(580,0)
	for cj in cat.conjuntos:
		var b2=Button.new()
		b2.text=("★ " if cj.get("destaque",false) else "")+str(cj.rotulo)+("" if cj.status=="gerado" else " (parcial)")
		b2.custom_minimum_size=Vector2(140,30)
		b2.focus_mode=Control.FOCUS_NONE
		var cid: String=cj.id
		b2.pressed.connect(func():
			Appearance.apply_conjunto(draft,cid)
			_tab("look"))
		crow.add_child(b2)
	body.add_child(crow)
	_label("Chapéu (equipável: pode pôr e tirar):")
	var hrow=HFlowContainer.new()
	hrow.custom_minimum_size=Vector2(580,0)
	for h in cat.chapeus:
		var b3=Button.new()
		var ok: bool=h.status=="gerado"
		b3.text=str(h.rotulo)+("" if ok else " [pendente de arte]")
		b3.custom_minimum_size=Vector2(150,30)
		b3.focus_mode=Control.FOCUS_NONE
		b3.disabled=not ok
		var hid: String=h.id
		b3.pressed.connect(func():
			draft.hat_id=hid
			draft.conjunto_id="personalizado"
			_tab("look"))
		hrow.add_child(b3)
	body.add_child(hrow)
	_label("Penteado (a base original continua disponível; estilos pendentes dependem de arte nova):")
	var prow=HFlowContainer.new()
	prow.custom_minimum_size=Vector2(580,0)
	for e in Appearance.hair_options(str(draft.presentation_id)):
		var b4=Button.new()
		var ok4: bool=e.status=="gerado"
		b4.text=str(e.rotulo)+("" if ok4 else " [pendente de arte]")
		b4.custom_minimum_size=Vector2(150,30)
		b4.focus_mode=Control.FOCUS_NONE
		b4.disabled=not ok4
		b4.toggle_mode=false
		var eid: String=e.id
		b4.pressed.connect(func():
			draft.hair_id=eid
			draft.conjunto_id="personalizado"
			_tab("look"))
		prow.add_child(b4)
	body.add_child(prow)
	_label("Barba/bigode: pendentes de arte (ver catálogo).")
	var o: Dictionary=draft.outfit
	for spec in [["Pele","pele","skin_palette_id",""],["Cabelo","cabelo","hair_palette_id",""],["Jaqueta/camisa","jaqueta","upper_color_id","outfit"],["Camisa interna","camisa","shirt_color_id","outfit"],["Calça/saia","calca","lower_color_id","outfit"],["Botas","botas","shoes_color_id","outfit"]]:
		var cur: String=str(o[spec[2]]) if spec[3]=="outfit" else str(draft[spec[2]])
		var nome: String=""
		for e in cat.paletas[spec[1]]:
			if e.id==cur:
				nome=e.nome
		var fabric_note: String=""
		var tbl: Dictionary=Appearance.recolor_table(draft)
		if tbl[spec[1]] is Dictionary:
			fabric_note=" [tecido %s: cor não se aplica]" % tbl[spec[1]].fabric
		var sp=spec
		_button("%s: %s%s  (toque para trocar)" % [spec[0],nome,fabric_note],func():
			var nx: String=Appearance.cycle(sp[1],cur,1)
			if sp[3]=="outfit":
				draft.outfit[sp[2]]=nx
			else:
				draft[sp[2]]=nx
			draft.conjunto_id="personalizado"
			_tab("look"))
	_button("Confirmar aparência e começar",func():
		draft.confirmed=true
		vale.sim.state.appearance=Appearance.validate(draft).profile
		vale.apply_appearance()
		note.text="Aparência salva."
		draft={}
		_tab("look")
		vale.check_auto_cutscene.call_deferred())
	_button("Voltar (descartar mudanças)",func(): draft={}; _tab("status"))

# ------------------------------------------------------------------ diary: skills, goals, pending animations
func _diary() -> void:
	var c: Dictionary=camps.camp()
	var Op=preload("res://scripts/sim/oportunidades.gd")
	var ops: Dictionary=Op.ensure(vale.sim.state)
	if not ops.abertas.is_empty():
		_heading("Oportunidades (nada é obrigatório)")
		for gen in ops.abertas.keys():
			var o: Dictionary=ops.abertas[gen]
			_label("%s — %s" % [str(o.titulo),str(o.fato)])
			for opt in o.opcoes:
				var gg: String=str(gen)
				var oid: String=str(opt.id)
				_row("coin",str(opt.rotulo),str(opt.efeito),"","Escolher",func():
					_report(Op.decide(vale.sim.state,gg,oid,int(vale.sim.day()),int(vale.sim.calendar().month))))
	if not ops.historico.is_empty():
		_heading("O que você decidiu (memória)")
		var hs: Array=ops.historico.duplicate()
		hs.reverse()
		for h in hs.slice(0,4):
			_label("Dia %d: %s" % [int(h.dia)-99,str(h.texto)])
	_heading("Diário da propriedade — metas %d/%d" % [Progress.goals_done(c),Progress.GOALS.size()])
	var p: Dictionary=Progress.ensure(c)
	_heading("Habilidades")
	for sk in Progress.SKILLS:
		var xp: int=int(p.xp[sk])
		var lv: int=Progress.level_of(xp)
		var frac: float=1.0 if lv>=Progress.MAX_LEVEL else clampf(float(xp-Progress.xp_for_level(lv))/float(Progress.xp_for_level(lv+1)-Progress.xp_for_level(lv)),0.0,1.0)
		var m: Control=Kit.meter("%s • Nv. %d" % [Progress.SKILLS[sk].name,lv],frac,true)
		m.set("progress_mode",true)
		body.add_child(m)
		_label(str(Progress.SKILLS[sk].perk)+(" • nível máximo" if lv>=Progress.MAX_LEVEL else " • faltam %d XP" % (Progress.xp_for_level(lv+1)-xp)))
	if bool(vale.sim.state.get("regional_atlas",false)):
		_heading("Diário de exploração")
		var count: int=p.landmarks.size()
		var lm: Control=Kit.meter("Marcos %d/%d" % [count,Progress.LANDMARKS.size()],float(count)/float(Progress.LANDMARKS.size()),true)
		lm.set("progress_mode",true)
		body.add_child(lm)
		for id in Progress.LANDMARKS:
			var found: bool=p.landmarks.has(id)
			var rg: String=["","Propriedade","Povoado","Campos Baixos","Mata Alta"][int(Progress.LANDMARKS[id].region)]
			_label("%s %s | %s" % ["✔" if found else "○",Progress.LANDMARKS[id].name,rg])
	_heading("Metas em andamento")
	var pending: int=0
	for g in Progress.GOALS:
		var gp: Dictionary=Progress.goal_progress(c,g)
		if bool(gp.claimed):
			continue
		pending+=1
		var goal_meter: Control=Kit.meter("%s  %d/%d" % [g.titulo,int(gp.current),int(gp.target)],float(gp.fraction),true)
		goal_meter.set("progress_mode",true)
		body.add_child(goal_meter)
		_label("%s | Recompensa: %d moedas" % [g.desc,int(g.premio)])
	if pending==0:
		_label("Todas as metas disponíveis foram concluídas.")
	_button(("Ocultar" if diary_completed else "Mostrar")+" metas concluídas (%d)" % Progress.goals_done(c),func():
		diary_completed=not diary_completed
		_tab("diary"))
	if diary_completed:
		for g in Progress.GOALS:
			if p.goals.has(g.id):
				_label("✔ %s | Prêmio recebido: %d moedas" % [g.titulo,int(g.premio)])
	_heading("Cenas da história (rever não dá recompensa)")
	for cid in vale.Cutscenes.ids():
		var cd: Dictionary=vale.Cutscenes.get_def(cid)
		var stt: String=vale.Cutscenes.status(vale.sim.state,cid)
		var rid: String=cid
		_button("▶ %s — %s" % [str(cd.titulo),{"nao_vista":"ainda não vista","vista":"vista","pulada":"pulada"}[stt]],func():
			vale.start_cutscene(rid,stt!="nao_vista"))
	var miss: Array=[]
	for id in camps.missing_clips:
		miss.append("%s (%d vezes)" % [camps.acoes.acoes[id].nome,int(camps.missing_clips[id])])
	var pend: Array=[]
	for id in camps.acoes.acoes:
		var r: Dictionary=camps.acoes.acoes[id]
		if str(r.status_arte)!="disponivel":
			pend.append("%s: %s" % [r.nome,r.pendente])
	_label("Animações ainda em preparação: "+"; ".join(pend))
	if not miss.is_empty():
		_label("Feitas sem animação nesta sessão: "+", ".join(miss))
