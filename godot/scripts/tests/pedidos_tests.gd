extends SceneTree
## PF-36: real purchase boundaries, reservation accounting, midnight delivery,
## partial pickup and legacy saves. Run with the same Godot version as the game.
const Campaign=preload("res://scripts/sim/campaign.gd")
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
var rules=Campaign.new()
var failures: Array=[]
var checks: int=0
var notes: Dictionary={}

func check(condition: bool,message: String) -> void:
	checks+=1
	if not condition:
		failures.append(message)
		push_error("FALHA: "+message)

func close(a: float,b: float) -> bool:
	return absf(a-b)<1e-8

func state() -> Dictionary:
	return {"farm":{"campaign":Campaign.create([]),"world":{"day":99}},"fauna":{"animals":[]}}

func goods(item: String,amount: float,cc: float=-1.0,nn: float=-1.0) -> Dictionary:
	var it: Dictionary=Campaign.ITEMS[item]
	return {"item":item,"qty":amount,"C":amount*float(it.get("C",0.0)) if cc<0.0 else cc,
		"N":amount*float(it.get("N",0.0)) if nn<0.0 else nn}

func order(item: String,amount: float,status: String="in_transit") -> Dictionary:
	return {"id":"legacy-"+item,"item":item,"qty":amount,"price":20,"status":status,"due_day":100,"tx":""}

func totals(c: Dictionary) -> Dictionary:
	var result: Dictionary=Campaign.inventory_totals(c)
	for d in c.delivered:
		result.C+=float(d.C)
		result.N+=float(d.N)
	return result

func unchanged(before: PackedByteArray,after: Dictionary,message: String) -> void:
	check(before==var_to_bytes(after),message)

func has_helper(name: String) -> bool:
	return rules.has_method(name)

func helpers_and_purity() -> void:
	# Dynamic guards allow the same behavior suite to reproduce failures on
	# the old revision, where these read-only helpers did not exist yet.
	var present: bool=has_helper("storage_info") and has_helper("buy_block") and has_helper("item_weight_kg")
	check(present,"consultas compartilhadas de compras e massa disponíveis")
	if not present:
		return
	var st=state()
	var c: Dictionary=st.farm.campaign
	c.market.erase("muda_tomate")
	c.market.erase("racao")
	c.erase("progress")
	var before: PackedByteArray=var_to_bytes(st)
	check(rules.call("buy_block",st,"racao",10.0,0)=="","consulta usa estoque inicial do catálogo ausente no save")
	check(str(rules.call("buy_block",st,"muda_tomate",1.0,0)).contains("nível"),"consulta mantém trava real de habilidade")
	var info: Dictionary=rules.call("storage_info",c)
	check(close(info.capacity,150.0) and close(info.stored,1.0) and close(info.free_for_orders,149.0),"capacidade inicial desconta as duas bandejas")
	unchanged(before,st,"consultas não criam mercado, progresso nem alteram estado")
	for row in [["madeira",2.0,4.4],["racao",2.0,2.0],["leite",2.0,2.0],["ovo",10.0,0.58],["muda_alface",2.0,1.0],["vaca",1.0,0.0]]:
		check(close(float(rules.call("item_weight_kg",str(row[0]),float(row[1]))),float(row[2])),"massa consistente: "+str(row[0]))
	var bought=Campaign.buy(st,"racao",10.0,"catalog-migration")
	check(bought.ok and c.market.has("racao"),"compra válida migra entrada ausente sem reiniciar demais estoques")

func quantities_and_animals() -> void:
	for item in ["galinha","galo","vaca","muda_alface"]:
		var st=state()
		var c: Dictionary=st.farm.campaign
		c.structures.galinheiro.state="reparado"
		c.structures.cerca_horta.state="reparada"
		c.structures.deposito.state="reparado"
		var before: PackedByteArray=var_to_bytes(st)
		check(not Campaign.buy(st,item,0.5,"fraction-"+item).ok,"compra fracionária recusada: "+item)
		unchanged(before,st,"fração recusada sem débito/estoque/pedido: "+item)
	for amount in [0.0,-1.0,INF,-INF,NAN]:
		var st=state()
		var before: PackedByteArray=var_to_bytes(st)
		check(not Campaign.buy(st,"racao",amount,"invalid").ok,"quantidade inválida recusada: "+str(amount))
		unchanged(before,st,"quantidade inválida não altera estado: "+str(amount))
	var fractional=state()
	check(Campaign.buy(fractional,"racao",2.5,"feed-fraction").ok,"ração continua aceitando kg fracionários")
	check(int(fractional.farm.campaign.orders[0].price)==6,"arredondamento legado da compra fracionária preservado")

	var cow_state=state()
	var cow_c: Dictionary=cow_state.farm.campaign
	cow_c.money=10000
	cow_c.structures.cerca_horta.state="reparada"
	cow_c.structures.deposito.state="reparado"
	cow_c.market.vaca.stock=2.0
	check(not Campaign.buy(cow_state,"vaca",2.0,"two-cows").ok,"quantidade do pedido respeita limite de uma vaca mesmo havendo estoque")
	cow_c.market.vaca.stock=1.0
	Campaign._add_lot(cow_c,"feno",499.0,499.0*0.42,499.0*0.0105,"external")
	check(Campaign.buy(cow_state,"vaca",1.0,"cow-full-store").ok,"vaca não ocupa mochila ou depósito cheio")
	check(not Campaign.buy(cow_state,"vaca",1.0,"cow-second").ok,"vaca pendente já ocupa a capacidade da criação")
	cow_c.orders.clear()
	cow_c.market.vaca.stock=1.0
	cow_state.fauna.animals=[{"alive":true,"kind":"cow","owner":"player"}]
	check(not Campaign.buy(cow_state,"vaca",1.0,"cow-alive").ok,"vaca viva ocupa capacidade depois da entrega")

	var hen_state=state()
	var hen_c: Dictionary=hen_state.farm.campaign
	hen_c.structures.galinheiro.state="reparado"
	for i in range(3):
		hen_state.fauna.animals.append({"alive":true,"kind":"hen","owner":"player"})
	hen_c.orders.append(order("galinha",1.0))
	check(not Campaign.buy(hen_state,"galinha",1.0,"hen-over",0).ok,"API direta conta galinhas vivas mais pedido, mesmo sem contagem fornecida")
	# Reset only the fixture, so a baseline failure cannot consume the stock
	# and falsely make the separate upgrade case fail.
	hen_state=state()
	hen_c=hen_state.farm.campaign
	hen_c.structures.galinheiro.state="reparado"
	for i in range(3):
		hen_state.fauna.animals.append({"alive":true,"kind":"hen","owner":"player"})
	hen_c.orders.append(order("galinha",1.0))
	hen_c.upgrades={"galinheiro_ampliado":true}
	check(Campaign.buy(hen_state,"galinha",3.0,"hen-upgrade",0).ok,"ampliação real libera capacidade para galinhas")
	var rooster_state=state()
	rooster_state.farm.campaign.structures.galinheiro.state="reparado"
	Campaign._add_lot(rooster_state.farm.campaign,"racao",149.0,149.0*0.378,149.0*0.024,"external")
	check(Campaign.buy(rooster_state,"galo",1.0,"rooster-full").ok,"galo não ocupa armazenamento cheio")

func reservations_and_cancellation() -> void:
	var st=state()
	var c: Dictionary=st.farm.campaign
	c.money=10000
	var first=Campaign.buy(st,"feno",100.0,"hay-100")
	check(first.ok,"primeira compra cabe na capacidade")
	var before: PackedByteArray=var_to_bytes(st)
	check(not Campaign.buy(st,"racao",60.0,"ration-overbook").ok,"pedidos sucessivos não excedem capacidade conjunta")
	unchanged(before,st,"reserva insuficiente não debita nem consome estoque")
	var second=Campaign.buy(st,"racao",49.0,"ration-exact")
	check(second.ok,"compra cabe exatamente no espaço após reservas")
	before=var_to_bytes(st)
	check(not Campaign.buy(st,"racao",0.1,"ration-no-room").ok,"não aceita fração acima da capacidade comprometida")
	unchanged(before,st,"pedido sem espaço não altera estado")
	before=var_to_bytes(st)
	check(Campaign.buy(st,"feno",100.0,"hay-100").get("duplicate",false),"transação repetida reconhecida com estoque já reservado")
	unchanged(before,st,"transação repetida não cobra nem reserva duas vezes")
	var paid: int=int(c.orders[0].price)
	var money_before: int=int(c.money)
	var expenses_before: int=int(c.fin.expenses)
	check(Campaign.cancel_order(st,str(first.order)).ok,"pedido em trânsito pode ser cancelado")
	check(int(c.money)==money_before+paid and int(c.fin.expenses)==expenses_before-paid,"cancelamento devolve dinheiro e despesa exatamente")
	check(close(float(c.market.feno.stock),150.0),"cancelamento restaura estoque do vendedor até o limite")
	check(Campaign.buy(st,"feno",100.0,"hay-replacement").ok,"cancelamento libera reserva para novo pedido")
	before=var_to_bytes(st)
	check(not Campaign.cancel_order(st,str(first.order)).ok,"segundo cancelamento recusado")
	unchanged(before,st,"segundo cancelamento não duplica reembolso")

	var crate_state=state()
	var crate: Dictionary=crate_state.farm.campaign
	crate.money=10000
	crate.delivered=[goods("racao",140.0)]
	crate.orders=[order("racao",140.0,"delivered"),order("feno",120.0,"cancelled"),order("galinha",2.0)]
	before=var_to_bytes(crate_state)
	check(not Campaign.buy(crate_state,"feno",10.0,"crate-overbook").ok,"caixa aguardando retirada também compromete espaço")
	unchanged(before,crate_state,"bloqueio por caixa cheia não altera estado")
	check(Campaign.buy(crate_state,"feno",9.0,"crate-exact").ok,"pedidos entregues/cancelados não duplicam reserva nem animais pesam")
	if has_helper("storage_info"):
		var info: Dictionary=rules.call("storage_info",crate)
		check(close(info.in_transit,9.0) and close(info.awaiting_pickup,140.0) and close(info.free_for_orders,0.0),"resumo separa trânsito, caixa e estoque sem dupla contagem")
	var reserved=state()
	reserved.farm.campaign.orders=[order("feno",145.0,"reserved")]
	check(not Campaign.buy(reserved,"racao",5.0,"legacy-reserved").ok,"estado reservado legado também compromete a capacidade")

func partial_pickup() -> void:
	var st=state()
	var c: Dictionary=st.farm.campaign
	c.inv.clear()
	Campaign._add_lot(c,"feno",140.0,58.8,1.47,"external")
	c.delivered=[goods("racao",20.0)]
	c.delivered[0]["legacy_note"]="preservar metadados"
	var mass_before: Dictionary=totals(c)
	var received=Campaign.collect_delivered(st)
	check(received.ok and close(Campaign.qty(c,"racao"),10.0),"retirada aproveita os 10 kg livres sem exigir lote inteiro")
	check(c.delivered.size()==1 and close(float(c.delivered[0].qty),10.0),"metade restante permanece na caixa")
	check(str(c.delivered[0].get("legacy_note",""))=="preservar metadados","retirada parcial preserva campos legados")
	var mass_after: Dictionary=totals(c)
	check(close(mass_before.C,mass_after.C) and close(mass_before.N,mass_after.N),"C/N exatos conservados entre inventário e caixa")
	check(close(Campaign.weight_kg(c),150.0),"retirada parcial aproveita exatamente a capacidade disponível")
	var before: PackedByteArray=var_to_bytes(st)
	check(not Campaign.collect_delivered(st).ok,"retirada repetida com inventário cheio recusada")
	unchanged(before,st,"retirada repetida não duplica nem perde a carga")
	Campaign._take(c,"feno",20.0)
	check(Campaign.collect_delivered(st).ok and c.delivered.is_empty() and close(Campaign.qty(c,"racao"),20.0),"restante retirado após liberar espaço")
	check(not Campaign.collect_delivered(st).ok,"caixa vazia não entrega novamente")

	var seed_state=state()
	var seed_c: Dictionary=seed_state.farm.campaign
	seed_c.inv.clear()
	Campaign._add_lot(seed_c,"racao",149.3,149.3*0.378,149.3*0.024,"external")
	seed_c.delivered=[goods("muda_alface",3.0)]
	check(Campaign.collect_delivered(seed_state).ok and close(Campaign.qty(seed_c,"muda_alface"),1.0),"retirada parcial de bandejas mantém unidades inteiras")
	check(seed_c.delivered.size()==1 and close(float(seed_c.delivered[0].qty),2.0),"duas bandejas inteiras permanecem na caixa")
	check(not Campaign.collect_delivered(seed_state).ok,"espaço menor que uma bandeja não a fraciona")
	var legacy=state()
	legacy.farm.campaign.delivered=[goods("muda_alface",0.25)]
	check(Campaign.collect_delivered(legacy).ok and close(Campaign.qty(legacy.farm.campaign,"muda_alface"),1.25),"bandeja fracionária já paga no save legado continua recuperável quando cabe inteira")
	var tiny=state()
	tiny.farm.campaign.delivered=[goods("racao",1e-10)]
	check(Campaign.collect_delivered(tiny).ok and tiny.farm.campaign.delivered.is_empty(),"resto positivo minúsculo continua recuperável sem ficar preso na caixa")

	var milk_state=state()
	var milk_c: Dictionary=milk_state.farm.campaign
	milk_c.inv.clear()
	Campaign._add_lot(milk_c,"racao",149.0,149.0*0.378,149.0*0.024,"external")
	milk_c.delivered=[goods("leite",4.0,0.225,0.012)]
	check(Campaign.collect_delivered(milk_state).ok and close(Campaign.qty(milk_c,"leite"),1.0),"caixa usa 1 kg por litro de leite, como o inventário")
	check(close(Campaign.weight_kg(milk_c),150.0),"retirada de produto não usa fator genérico 0,5")

func clock_and_save() -> void:
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	var c: Dictionary=w.camp()
	c.structures.galinheiro.state="reparado"
	check(Campaign.buy(w.state,"racao",10.0,"clock-feed").ok,"compra real antes da virada")
	check(Campaign.buy(w.state,"galinha",1.0,"clock-hen").ok,"compra real de galinha antes da virada")
	var due: int=int(c.orders[0].due_day)
	var bought_c: float=float(c.counters.boughtC)
	var bought_n: float=float(c.counters.boughtN)
	check(w.validate()=="","estado com pedidos válido antes do save")
	var decoded: Dictionary=Save.decode(Save.encode(w.state))
	check(decoded.has("state"),"save em trânsito decodifica")
	if not decoded.has("state"):
		return
	var restored=WorldSim.new()
	restored.setup(decoded.state)
	var until_midnight: float=1440.0-float(w.state.minute)
	for sim in [w,restored]:
		sim.advance(until_midnight-1.0)
		check(sim.camp().delivered.is_empty() and sim.owned_hens()==0,"nenhuma entrega um minuto antes da virada")
		sim.advance(1.0)
		check(int(sim.day())==due and sim.camp().delivered.size()==1 and sim.owned_hens()==1,"carga e animal chegam na primeira meia-noite prometida")
		check(int(sim.camp().orders[0].due_day)==due,"data salva de entrega preservada")
	check(WT.deep_diff(w.state,restored.state,"")=="","continuação do save em trânsito idêntica")
	check(close(float(c.counters.boughtC)-bought_c,10.0*0.378) and close(float(c.counters.boughtN)-bought_n,10.0*0.024),"matéria comprada entra uma única vez na chegada da caixa")
	w.advance(1440.0)
	check(c.delivered.size()==1 and w.owned_hens()==1 and close(float(c.counters.boughtC)-bought_c,10.0*0.378),"outra meia-noite não duplica caixa, animal ou entrada material")
	check(not Campaign.cancel_order(w.state,str(c.orders[0].id)).ok,"pedido entregue não pode ser reembolsado")
	# Real save with a partial legacy-format box, without requiring new fields.
	Campaign._add_lot(c,"feno",145.0,145.0*0.42,145.0*0.0105,"external")
	c.counters.boughtC+=145.0*0.42
	c.counters.boughtN+=145.0*0.0105
	check(w.collect_delivered().ok and not c.delivered.is_empty(),"retirada parcial integrada ao WorldSim")
	var partial: Dictionary=Save.decode(Save.encode(w.state))
	check(partial.has("state"),"save com caixa parcialmente retirada válido")
	if partial.has("state"):
		var loaded=WorldSim.new()
		loaded.setup(partial.state)
		check(WT.deep_diff(w.state,loaded.state,"")=="","save preserva exatamente C/N, saldo e quantidade pendente")
		var old_box: Dictionary=totals(loaded.camp())
		Campaign._take(loaded.camp(),"feno",10.0)
		old_box=totals(loaded.camp())
		check(loaded.collect_delivered().ok and loaded.camp().delivered.is_empty(),"retirada do restante funciona após recarregar")
		var new_box: Dictionary=totals(loaded.camp())
		check(close(old_box.C,new_box.C) and close(old_box.N,new_box.N),"recarga não duplica nem perde matéria da caixa")
	notes["delivery_due_day"]=due
	notes["first_midnight_minutes"]=until_midnight
	check(w.validate()=="","estado integrado segue válido depois da entrega/retirada")
	# Existing due dates are authoritative, including later deliveries that
	# were already saved. Do not rewrite them to today/tomorrow on loading.
	var future=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	var future_c: Dictionary=future.camp()
	check(Campaign.buy(future.state,"feno",8.0,"legacy-future").ok,"fixture de pedido com data futura criada")
	future_c.orders[0].due_day=int(future.day())+2
	var future_due: int=int(future_c.orders[0].due_day)
	var future_save: Dictionary=Save.decode(Save.encode(future.state))
	check(future_save.has("state"),"save de pedido com data futura decodifica")
	if future_save.has("state"):
		var future_loaded=WorldSim.new()
		future_loaded.setup(future_save.state)
		future_loaded.advance(1440.0-float(future_loaded.state.minute))
		check(future_loaded.camp().delivered.is_empty(),"data futura salva não é antecipada na primeira virada")
		future_loaded.advance(1440.0)
		check(future_loaded.day()==future_due and future_loaded.camp().delivered.size()==1,"entrega futura chega exatamente na data preservada")

func _init() -> void:
	await process_frame
	helpers_and_purity()
	quantities_and_animals()
	reservations_and_cancellation()
	partial_pickup()
	clock_and_save()
	print("PF36_PEDIDOS ",JSON.stringify({"checks":checks,"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("PF36_PEDIDOS_OK")
	else:
		for failure in failures:
			print("  - ",failure)
	quit(0 if failures.is_empty() else 1)
