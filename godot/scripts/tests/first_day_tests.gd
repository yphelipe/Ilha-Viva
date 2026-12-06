extends SceneTree
## PF-37: first session and its rural cycle, using only the starting campaign,
## real actions, earned rewards, natural resident orders and elapsed game time.
## No money, stock, animal, upgrade, crop age or weather is granted by this route.
const S=preload("res://scripts/tests/scenarios.gd")
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const Enc=preload("res://scripts/sim/encomendas.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
const WOOD_CELLS=[27,28,35,43,44,45]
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

static func absolute_minute(w) -> float:
	return float(w.day())*1440.0+float(w.state.minute)

## The scene drives residents from the elapsed simulation clock after actions
## and sleeping. Reproduce that orchestration without inventing another clock.
static func sync_residents(w,previous: float) -> void:
	var weather: Dictionary=w.climate()
	var world: Dictionary=Mor.world_from_state(w.state,float(w.state.minute)/60.0,float(weather.rainMm),float(weather.tempC))
	world.day=int(floor(previous/1440.0))
	world.hour=fposmod(previous,1440.0)/60.0
	world.month=int(w.calendar().month)
	Mor.step(w.state,absolute_minute(w)-previous,world)

static func advance(w,minutes: float) -> void:
	var previous: float=absolute_minute(w)
	w.advance(minutes)
	sync_residents(w,previous)

static func sleep(w) -> void:
	var previous: float=absolute_minute(w)
	w.sleep_until_morning()
	sync_residents(w,previous)

func gather(w,amount: float) -> bool:
	for attempt in range(24):
		if Campaign.qty(w.camp(),"madeira")>=amount:
			return true
		var best: int=-1
		var available: float=0.0
		for cell in WOOD_CELLS:
			var stock: float=float(w.state.farm.world.cells[cell].soil.get("woodC",0.0))*100.0
			if stock>available:
				available=stock
				best=cell
		if best<0:
			return false
		var previous: float=absolute_minute(w)
		var result: Dictionary=w.collect_wood(best)
		sync_residents(w,previous)
		if not result.ok:
			return false
	return false

func balances(w,label: String) -> void:
	var error: String=w.validate()
	check(error=="",label+": validação do estado: "+error)
	var r: Dictionary=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,label+": C e N terrestres conservados")
	check(absf(r.faunaResidualC)<1e-6 and absf(r.faunaResidualN)<1e-6,label+": C e N dos animais conservados")
	var c: Dictionary=w.camp()
	check(int(c.money)==Campaign.START_MONEY+int(c.fin.income)+int(c.fin.get("rewards",0))-int(c.fin.expenses),label+": saldo explicado por capital inicial, compras, vendas e metas")

func reload_world(w,label: String,disk: bool=false):
	var loaded: Dictionary
	if disk:
		# A unique test file, never the player's campaign or its backup.
		var path: String="user://pf37-first-day-%d.json" % OS.get_process_id()
		var error: String=Save.write(path,w.state)
		check(error=="",label+": gravação real do save: "+error)
		loaded=Save.read(path)
		for suffix in ["",".bak",".tmp"]:
			if FileAccess.file_exists(path+suffix):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	else:
		loaded=Save.decode(Save.encode(w.state))
	check(loaded.has("state"),label+": save aceito: "+str(loaded.get("error","")))
	if not loaded.has("state"):
		return null
	var result=WorldSim.new()
	result.setup(loaded.state)
	var difference: String=WT.deep_diff(w.state,result.state,"")
	check(difference=="",label+": save preserva integralmente o estado: "+difference)
	return result

func legacy_crop_evidence(w,label: String) -> void:
	# Old saves lack the new history but retain their specific harvest evidence.
	# Remove only optional metadata from a copy of the real completed route.
	var legacy: Dictionary=w.state.duplicate(true)
	legacy.farm.campaign.counters.erase("harvested_crops")
	var before: PackedByteArray=var_to_bytes(legacy)
	check(Enc.can_supply(legacy,"alface") and not Enc.can_supply(legacy,"feijao") and not Enc.can_supply(legacy,"cenoura") and not Enc.can_supply(legacy,"tomate"),label+": save antigo usa evidência da cultura concreta")
	check(before==var_to_bytes(legacy),label+": consultar elegibilidade não reescreve o save antigo")
	check(Save.decode(Save.encode(legacy)).has("state"),label+": ausência do campo novo não invalida save antigo")

func first_day(w) -> bool:
	var c: Dictionary=w.camp()
	sync_residents(w,absolute_minute(w))
	check(int(c.money)==500 and Campaign.qty(c,"muda_alface")==1.0 and Campaign.qty(c,"muda_feijao")==1.0,"kit inicial real: 500 moedas e duas bandejas")
	check(w.owned_hens()==0 and c.structures.galinheiro.state=="ruina" and c.structures.deposito.state=="parcial","primeiro dia sem animais ou reformas concedidas")
	check(w.state.moradores.enc.abertas.is_empty(),"campanha nova ainda não oferece produtos nunca produzidos")
	check(not w.buy("galinha",1.0,"pf37-before-coop").ok,"galinha bloqueada enquanto o abrigo está em ruínas")
	check(not w.sell("ovo",1.0,"pf37-before-eggs").ok and not Enc.deliver(w.state,"helena",w.day(),int(w.calendar().month)).ok,"venda e encomenda não criam produtos ausentes no primeiro dia")
	check(int(c.money)==500 and c.orders.is_empty(),"recusas iniciais não cobram nem encomendam")
	check(w.plant_crop(36,"lettuce").ok,"alface do kit planta na temperatura real da primeira manhã")
	var bean: Dictionary=w.plant_crop(37,"bean")
	check(not bean.ok and str(bean.message).contains("Temperatura") and Campaign.qty(c,"muda_feijao")==1.0,"feijão aguarda aquecimento sem consumir a bandeja")
	check(w.collect_stream(434.0).ok,"água vem do riacho real para a cisterna")
	var soil_before: float=float(w.state.farm.world.cells[36].soil.water)
	var before: float=absolute_minute(w)
	check(w.water_crop(36).ok,"rega do canteiro plantado usa a água coletada")
	sync_residents(w,before)
	check(close(float(w.state.farm.world.cells[36].soil.water)-soil_before,0.4) and close(float(w.state.farm.garden.manualWaterL),40.0),"rega transfere os 40 litros sem água gratuita")
	check(w.buy("racao",10.0,"pf37-feed").ok and w.buy("muda_alface",1.0,"pf37-seed").ok,"ração e próxima bandeja compradas com o orçamento inicial")
	var gathered: bool=gather(w,6.0)
	check(gathered,"madeira para a primeira reforma coletada de células reais")
	if not gathered:
		return false
	var repair: Dictionary=w.repair("galinheiro")
	check(repair.ok,"galinheiro inicia reforma com a madeira coletada")
	if not repair.ok:
		return false
	check(c.structures.galinheiro.state=="ruina" and c.work!=null,"iniciar obra ainda não libera compra de animal")
	advance(w,float(c.work.remaining))
	check(c.work==null and c.structures.galinheiro.state=="reparado","240 minutos de trabalho concluem a primeira reforma")
	check(w.plant_crop(37,"bean").ok,"feijão do mesmo kit planta após o aquecimento do meio-dia")
	check(w.buy("galinha",1.0,"pf37-hen").ok,"primeira galinha comprada somente após concluir o abrigo")
	check(int(c.fin.expenses)==82 and int(c.fin.get("rewards",0))==45 and int(c.money)==463,"dia inicial: 82 gastos, 45 de metas reais, saldo 463")
	check(c.orders.size()==3 and c.delivered.is_empty() and w.owned_hens()==0 and Campaign.qty(c,"racao")==0.0,"compras seguem em trânsito até a próxima virada")
	check(not c.counters.has("soldWoodC") and not c.counters.has("harvested_crops"),"campos aditivos não são obrigatórios antes da primeira venda de madeira ou colheita")
	var due_next: bool=true
	for order in c.orders:
		due_next=due_next and int(order.due_day)==int(w.day())+1
	check(due_next,"os três pedidos prometem a manhã seguinte")
	balances(w,"primeiro dia antes de dormir")
	notes.first_day={"day":w.day(),"minute":w.state.minute,"money":c.money,"expenses":c.fin.expenses,"rewards":c.fin.rewards,"planted":c.progress.stats.planted,"orders":c.orders.size()}
	return true

func second_morning(w):
	var restored=reload_world(w,"antes de dormir",true)
	if restored==null:
		return null
	var yesterday: int=int(w.day())
	sleep(w)
	sleep(restored)
	check(int(w.day())==yesterday+1 and close(float(w.state.minute),360.0),"primeiro descanso termina às 06h da primeira virada")
	check(close(float(w.camp().needs.energy),1.0) and bool(w.camp().flags.first_night_done),"primeiro sono recupera energia e registra a noite")
	check(WT.deep_diff(w.state,restored.state,"")=="","salvar antes de dormir mantém a mesma entrega e evolução")
	check(int(w.state.moradores.day)==int(w.day()),"moradores e encomendas chegam ao mesmo dia ao acordar")
	check(not w.state.moradores.has("moradores"),"a virada não cria moradores aninhados no save")
	check(w.owned_hens()==1 and w.camp().delivered.size()==2,"galinha e duas cargas chegam depois de uma única noite")
	check(not w.collect_eggs().ok,"galinha recém-chegada ainda não oferece ovos fabricados")
	var pickup: Dictionary=w.collect_delivered()
	check(pickup.ok and close(float(pickup.get("received_kg",0.0)),10.5),"retirada da compra real recebe 10 kg de ração e uma bandeja")
	check(Campaign.qty(w.camp(),"racao")==10.0 and w.camp().delivered.is_empty(),"retirada conclui a carga sem incluir o peso do animal")
	check(w.fill_trough(1.0).ok and Campaign.qty(w.camp(),"racao")==9.0,"manejo disponível transfere ração comprada para o cocho")
	check(w.plant_crop(44,"lettuce").ok and Campaign.qty(w.camp(),"muda_alface")==0.0,"bandeja entregue permite o terceiro plantio no dia seguinte")
	check(w.collect_stream(434.0).ok and w.drink().ok,"água coletada atende também a sede após o descanso")
	var loaded=reload_world(w,"segunda manhã após retirar",true)
	if loaded!=null:
		check(not loaded.state.moradores.has("moradores") and int(loaded.state.moradores.day)==int(loaded.day()),"recarga da segunda manhã preserva um único estado dos moradores")
		w=loaded
	balances(w,"segunda manhã")
	notes.second_morning={"day":w.day(),"minute":w.state.minute,"hens":w.owned_hens(),"feed_inventory":Campaign.qty(w.camp(),"racao"),"feed_trough":float(w.camp().trough.C)/Campaign.FEED_C_PER_KG}
	return w

func rural_cycle(w) -> void:
	var sold_egg: bool=false
	var delivered_wood: bool=false
	var harvested_day: int=-1
	var impossible_orders: Array=[]
	var max_land: float=0.0
	var max_fauna: float=0.0
	for morning in range(40):
		# Let actual resident schedules reach their working day. No NPC is moved.
		advance(w,maxf(0.0,600.0-float(w.state.minute)))
		var c: Dictionary=w.camp()
		if int(c.nest.eggs)>0:
			w.collect_eggs()
		if not sold_egg and Campaign.qty(c,"ovo")>=1.0:
			var before_qty: float=Campaign.qty(c,"ovo")
			var sale: Dictionary=w.sell("ovo",1.0,"pf37-first-sale")
			check(sale.ok and int(sale.get("total",0))>0 and close(Campaign.qty(c,"ovo"),before_qty-1.0),"primeira venda usa ovo realmente produzido e coletado")
			sold_egg=bool(sale.ok)
			notes.first_sale={"day":w.day(),"item":"ovo","total":sale.get("total",0)}
		var opened: Dictionary=w.state.moradores.enc.abertas
		var tobias: Dictionary=opened.get("tobias",{})
		if not delivered_wood and str(tobias.get("item",""))=="madeira":
			var amount: float=float(tobias.qtd)
			check(gather(w,amount),"madeira de encomenda natural coletada antes do prazo")
			var money: int=int(c.money)
			var qty: float=Campaign.qty(c,"madeira")
			var cc: float=float(c.counters.soldC)
			var nn: float=float(c.counters.soldN)
			var expected_n: float=float(c.inv.madeira.N)*amount/qty
			var quote: int=Enc.quote(w.state,"tobias",int(w.calendar().month))
			var delivery: Dictionary=Enc.deliver(w.state,"tobias",w.day(),int(w.calendar().month))
			check(delivery.ok and int(c.money)==money+quote and close(Campaign.qty(c,"madeira"),qty-amount),"encomenda natural de Tobias paga e retira a quantidade exibida")
			check(close(float(c.counters.soldC)-cc,amount) and close(float(c.counters.soldN)-nn,expected_n),"saída de madeira conserva C e N na fronteira de venda")
			var rejected_corruption: bool=true
			for invalid in [float(c.counters.get("soldWoodC",0.0))+0.5,-1.0,NAN]:
				var corrupted: Dictionary=w.state.duplicate(true)
				corrupted.farm.campaign.counters["soldWoodC"]=invalid
				rejected_corruption=rejected_corruption and str(Save.decode(Save.encode(corrupted)).get("error","")).contains("madeira")
			check(rejected_corruption,"validador recusa saída de madeira adulterada, negativa ou não finita")
			var legacy_broken: Dictionary=w.state.duplicate(true)
			legacy_broken.farm.campaign.counters.erase("soldWoodC")
			legacy_broken.farm.campaign.counters.erase("soldWoodN")
			check(str(Save.decode(Save.encode(legacy_broken)).get("error","")).contains("madeira"),"save antigo já inconsistente não é reparado por venda presumida")
			var paid_state: PackedByteArray=var_to_bytes(w.state)
			check(not Enc.deliver(w.state,"tobias",w.day(),int(w.calendar().month)).ok and paid_state==var_to_bytes(w.state),"repetir entrega concluída não paga nem retira novamente")
			delivered_wood=bool(delivery.ok)
			var loaded=reload_world(w,"após encomenda real de madeira",true)
			if loaded!=null:
				var clock: float=absolute_minute(w)
				advance(w,10.0)
				advance(loaded,10.0)
				check(WT.deep_diff(w.state,loaded.state,"")=="" and close(absolute_minute(w),clock+10.0),"save após encomenda continua evoluindo identicamente")
				notes.wood_save_resumed=true
			balances(w,"após encomenda real de madeira")
			notes.wood_order={"day":w.day(),"amount":amount,"quote":quote,"money":c.money}
		if harvested_day<0 and Campaign.crop_progress(w.state,36).kind=="ready":
			var before: float=absolute_minute(w)
			var harvest: Dictionary=w.harvest_crop(36)
			sync_residents(w,before)
			check(harvest.ok and Campaign.qty(c,"alface")>0.0,"primeira alface amadurece e rende produto real")
			harvested_day=int(w.day())
			notes.first_harvest={"day":harvested_day,"kg":Campaign.qty(c,"alface"),"bean_min_days_left":Campaign.crop_progress(w.state,37).min_days_left}
			check(Enc.can_supply(w.state,"alface") and not Enc.can_supply(w.state,"feijao") and not Enc.can_supply(w.state,"cenoura") and not Enc.can_supply(w.state,"tomate"),"colher alface não promete culturas que ainda não produziram")
			legacy_crop_evidence(w,"com estoque colhido")
			check(not w.buy("feijao",2.0,"pf37-no-produce-resale").ok,"o mercado não fornece feijão pronto para antecipar essa produção")
			check(w.eat("alface",1.0).ok,"primeira colheita pode alimentar o jogador")
			check(w.sell("alface",Campaign.qty(c,"alface"),"pf37-harvest-sale").ok,"restante da primeira colheita pode ser vendido")
			check(Campaign.qty(c,"alface")==0.0 and Enc.can_supply(w.state,"alface"),"vender todo o estoque não apaga a capacidade já demonstrada")
			legacy_crop_evidence(w,"depois de vender o estoque")
		for rid in opened:
			var order: Dictionary=opened[rid]
			if str(order.item) in ["feijao","cenoura","tomate"]:
				impossible_orders.append({"resident":rid,"observed_day":w.day(),"order":order.duplicate(),"bean_min_days_left":Campaign.crop_progress(w.state,37).min_days_left})
		if float(c.needs.thirst)>0.4:
			w.collect_stream(434.0)
			w.drink()
		if float(c.needs.hunger)>0.5 and Campaign.qty(c,"ovo")>=1.0:
			w.eat("ovo",1.0)
		if float(c.trough.C)/Campaign.FEED_C_PER_KG<0.5 and Campaign.qty(c,"racao")>=1.0:
			w.fill_trough(1.0)
		var report: Dictionary=w.report()
		max_land=maxf(max_land,maxf(absf(report.landResidualC),absf(report.landResidualN)))
		max_fauna=maxf(max_fauna,maxf(absf(report.faunaResidualC),absf(report.faunaResidualN)))
		if harvested_day>=0 and int(w.day())>=harvested_day+10:
			break
		sleep(w)
	check(sold_egg and delivered_wood and harvested_day>=0,"ciclo alcança venda, encomenda natural e colheita sem concessões")
	check(impossible_orders.is_empty(),"encomendas posteriores respeitam os produtos que o jogador já conseguiu produzir")
	check(max_land<1e-6 and max_fauna<1e-6,"todas as manhãs do ciclo conservam os balanços de C e N")
	balances(w,"fim do ciclo rural")
	var loaded=reload_world(w,"fim do ciclo rural",true)
	if loaded!=null:
		check(Enc.can_supply(loaded.state,"alface") and not Enc.can_supply(loaded.state,"feijao"),"recarga preserva o histórico específico da primeira produção")
	notes.cycle={"day":w.day(),"money":w.camp().money,"hens":w.owned_hens(),"max_land_residual":max_land,"max_fauna_residual":max_fauna,"impossible_orders":impossible_orders}

func _init() -> void:
	var w=S.make({"profile":"campaign","regional_atlas":true})
	if first_day(w):
		w=second_morning(w)
		if w!=null:
			rural_cycle(w)
	print("PF37_FIRST_DAY ",JSON.stringify({"checks":checks,"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("PF37_FIRST_DAY_OK")
	quit(0 if failures.is_empty() else 1)
