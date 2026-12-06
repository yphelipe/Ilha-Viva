extends SceneTree
## PF38: real first purchase, timed poultry routes, spatial feeding/shelter,
## observation ownership and save continuity. The journey never moves a bird
## by assignment. Explicit spatial unit fixtures below are separate from it.
## The pure fallback covers field/layout geometry; scene physics is a separate QA.
const S=preload("res://scripts/tests/scenarios.gd")
const W=preload("res://scripts/sim/world_sim.gd")
const C=preload("res://scripts/sim/campaign.gd")
const F=preload("res://scripts/sim/fauna_eco.gd")
const Care=preload("res://scripts/sim/poultry_care.gd")
const Motion=preload("res://scripts/sim/movimento.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
var checks: int=0
var failures: Array=[]
var notes: Dictionary={}
var routes: Array=[]

func check(condition: bool,message: String) -> void:
	checks+=1
	if not condition:
		failures.append(message)
		push_error("FALHA: "+message)

func near(a: float,b: float) -> bool:
	return absf(a-b)<1e-8

func hen(w) -> Dictionary:
	for a in w.state.fauna.animals:
		if a.kind=="hen" and str(a.get("owner",""))=="player":
			return a
	return {}

func position(a: Dictionary) -> Vector2:
	return Vector2(float(a.get("x",0.0)),float(a.get("y",0.0)))

func copy_world(state: Dictionary):
	var w=W.new()
	w.setup(state.duplicate(true))
	return w

func balances(w,label: String) -> void:
	check(w.validate()=="",label+": save e estoques válidos: "+w.validate())
	var r: Dictionary=w.report()
	check(maxf(absf(r.landResidualC),absf(r.landResidualN))<1e-6,label+": C/N terrestres conservados")
	check(maxf(absf(r.faunaResidualC),absf(r.faunaResidualN))<1e-6,label+": C/N da fauna conservados")
	var c: Dictionary=w.camp()
	check(int(c.money)==C.START_MONEY+int(c.fin.income)+int(c.fin.get("rewards",0))-int(c.fin.expenses),label+": dinheiro explicado pelas transações reais")

func reload_world(w,label: String):
	var decoded: Dictionary=Save.decode(Save.encode(w.state))
	check(decoded.has("state"),label+": save aceito: "+str(decoded.get("error","")))
	if not decoded.has("state"):
		return copy_world(w.state)
	var loaded=copy_world(decoded.state)
	check(WT.deep_diff(w.state,loaded.state,"")=="",label+": recarga preserva todo o estado")
	return loaded

func prepare():
	var w=S.make({"profile":"campaign","regional_atlas":true})
	var ok: bool=w.plant_crop(36,"lettuce").ok and w.collect_stream(434.0).ok and w.water_crop(36).ok
	ok=ok and w.buy("racao",10.0,"pf38-feed").ok and w.buy("muda_alface",1.0,"pf38-seed").ok
	for attempt in range(24):
		if C.qty(w.camp(),"madeira")>=6.0:
			break
		var best: int=-1
		var available: float=0.0
		for cell in [27,28,35,43,44,45]:
			var stock: float=float(w.state.farm.world.cells[cell].soil.get("woodC",0.0))*100.0
			if stock>available:
				available=stock
				best=cell
		if best<0 or not w.collect_wood(best).ok:
			ok=false
			break
	ok=ok and w.repair("galinheiro").ok
	if w.camp().work!=null:
		w.advance(float(w.camp().work.remaining))
	ok=ok and w.plant_crop(37,"bean").ok and w.buy("galinha",1.0,"pf38-hen").ok
	check(ok,"percurso usa plantio, água, madeira e reforma reais antes de comprar a ave")
	check(int(w.camp().money)==463 and int(w.camp().fin.expenses)==82,"manejo começa com o orçamento real do primeiro dia")
	check(w.owned_hens()==0,"ave não existe antes da entrega")
	w.advance(1440.0-float(w.state.minute))
	check(w.day()==101 and near(float(w.state.minute),0.0) and w.owned_hens()==1,"ave nasce exatamente na primeira virada")
	check(w.collect_delivered().ok and near(C.qty(w.camp(),"racao"),10.0),"dez quilos comprados são retirados uma única vez")
	return w

func traced_route(a: Dictionary,from: Vector2,to: Vector2,camp: Dictionary) -> PackedVector2Array:
	var path: PackedVector2Array=Care.route(camp,from,to)
	routes.append({"id":int(a.id),"from":from,"to":to,"open":bool(camp.doors.galinheiro),"path":path})
	return path

func journey(w) -> Dictionary:
	var a: Dictionary=hen(w)
	if a.is_empty():
		check(false,"sem ave para verificar percurso")
		return {}
	var birth: Vector2=position(a)
	var delivery: Vector2=Vector2(w.camp().delivery.x,w.camp().delivery.y)
	check(birth.distance_to(delivery+Vector2(0,6))<0.01,"nova entrega nasce livre da caixa, seis pixels ao sul")
	check(Care.segment_clear(w.camp(),birth,birth),"ponto de nascimento não penetra a caixa nem outro sólido canônico")
	var recovered: Vector2=delivery+Vector2(0,2.076)
	check(Care.segment_clear(w.camp(),recovered,recovered),"pé já fora da caixa não é rejeitado por estar na folga de recuperação")
	check(Care.shelter_point(w.camp()).distance_to(Vector2(a.home[0],a.home[1]))<0.01,"lar aponta ao abrigo sem alterar o ponto de nascimento")
	check(w.fill_trough(1.0).ok and near(C.qty(w.camp(),"racao"),9.0),"cocho recebe só um dos dez quilos pagos")
	var stock_before: float=float(w.camp().trough.C)
	F.feed(w.state.fauna,w.state.farm,a,1.0)
	check(near(float(w.camp().trough.C),stock_before),"ave no portão não recebe ração remota")
	var supports_lod: bool=w.has_method("take_poultry_positions")
	check(supports_lod,"WorldSim expõe sincronização runtime das posições do LOD")
	if supports_lod:
		w.poultry_route_provider=Callable(self,"traced_route").bind(w.camp())
	w.advance(1.0)
	var moved: float=birth.distance_to(position(a))
	check(moved>1.0 and moved<=Motion.speed_px("hen","home")+0.01,"um minuto move continuamente, limitado à velocidade noturna")
	var loaded=reload_world(w,"no meio do caminho")
	w.advance(9.0)
	loaded.advance(9.0)
	check(WT.deep_diff(w.state,loaded.state,"")=="","recarga no caminho continua determinística sem rota obrigatória no save")
	if supports_lod:
		var changed: Dictionary=w.take_poultry_positions()
		check(changed.has(int(a.id)) and w.take_poultry_positions().is_empty(),"fila de posição é consumida uma vez")
	else:
		check(false,"fila de posição é consumida uma vez")
	w.advance(360.0-float(w.state.minute))
	check(not Care.inside_coop(w.camp(),position(a)) and position(a).distance_to(Care.doorway(w.camp()).outside)<1.0,"porta fechada deixa ave do lado externo do vão")
	check(not Care.sheltered(w.state.farm,a) and not Care.protected(w.state.farm,a),"reforma e porta fechada não abrigam ave ainda fora")
	var before_feed_walk: Vector2=position(a)
	w.advance(1.0)
	check(before_feed_walk.distance_to(position(a))>0.0 and before_feed_walk.distance_to(position(a))<=Motion.speed_px("hen","forage")+0.01,"cocho usa velocidade de forrageio, igual ao estado da cena")
	w.advance(179.0)
	check(Care.can_feed(w.state.farm,a) and float(w.camp().trough.C)<stock_before,"ave chega por conta própria ao cocho externo e come com porta fechada")
	check(float(w.state.fauna.sources.get("hen",{}).get("purchased",0.0))>0.0,"consumo observado no estoque aparece na fronteira de matéria")
	var at_feeder: Dictionary=w.state.duplicate(true)
	w.advance(Care.DAY_END*60.0-float(w.state.minute)+20.0)
	check(not Care.inside_coop(w.camp(),position(a)) and position(a).distance_to(Care.doorway(w.camp()).outside)<1.0,"ao anoitecer a ave volta ao vão e espera a porta fechada")
	check(w.toggle_door().ok,"jogador abre a porta funcional")
	w.advance(5.0)
	check(Care.inside_coop(w.camp(),position(a)) and Care.sheltered(w.state.farm,a),"ave entra pelo vão aberto e alcança o abrigo")
	check(not Care.protected(w.state.farm,a),"abrigo aberto protege do frio mas mantém exposição a predador")
	var inside: Dictionary=w.state.duplicate(true)
	check(w.toggle_door().ok and Care.protected(w.state.farm,a),"fechar depois da entrada protege esta ave")
	w.sleep_until_morning()
	var trapped_stock: float=float(w.camp().trough.C)
	w.advance(240.0)
	check(Care.inside_coop(w.camp(),position(a)) and not Care.can_feed(w.state.farm,a),"ave fechada dentro espera do lado interno, sem atravessar a parede")
	check(near(float(w.camp().trough.C),trapped_stock),"cocho externo não alimenta através da porta fechada")
	loaded=reload_world(w,"ave dentro e porta fechada")
	check(Care.inside_coop(loaded.camp(),position(hen(loaded))),"recarga mantém a ave dentro do galinheiro")
	check(w.toggle_door().ok,"porta reabre no dia seguinte")
	w.advance(90.0)
	check(not Care.inside_coop(w.camp(),position(a)) and float(w.camp().trough.C)<trapped_stock,"reabrir permite saída e consumo real")
	var all_clear: bool=not routes.is_empty()
	for route in routes:
		var camp_copy: Dictionary=w.camp().duplicate(true)
		camp_copy.doors.galinheiro=route.open
		for i in range(1,route.path.size()):
			all_clear=all_clear and Care.segment_clear(camp_copy,route.path[i-1],route.path[i])
	check(all_clear,"todas as arestas usadas respeitam os obstáculos canônicos e a porta de cada instante")
	notes.journey={"birth":[birth.x,birth.y],"routes":routes.size(),"first_minute_px":moved,"managed_feed_C":w.state.fauna.sources.get("hen",{}).get("purchased",0.0),"inside_after_open":Care.inside_coop(inside.farm.campaign,position(inside.fauna.animals.filter(func(v): return v.kind=="hen" and v.get("owner","")=="player")[0]))}
	balances(w,"percurso de entrada e saída")
	return {"feeder":at_feeder,"inside":inside}

func spatial_contracts(states: Dictionary) -> void:
	if states.is_empty():
		return
	# These isolated comparisons do not claim any autonomous journey. They vary
	# one spatial/ownership condition, using the purchased bird and real stocks.
	for specimen in ["outside","inside","unowned","too_far","ruined"]:
		var w=copy_world(states.inside if specimen=="inside" else states.feeder)
		var a: Dictionary=hen(w)
		var fixture_position: Vector2=Care.shelter_point(w.camp()) if specimen=="inside" else Care.feeding_point(w.camp())
		a.x=fixture_position.x
		a.y=fixture_position.y
		w.camp().doors.galinheiro=false
		a.fedToday=0.0
		if specimen=="unowned":
			a.owner=""
		if specimen=="too_far":
			var p: Vector2=Care.feeding_point(w.camp())+Vector2(20,0)
			a.x=p.x
			a.y=p.y
		if specimen=="ruined":
			w.camp().structures.galinheiro.state="ruina"
		var c0: float=float(w.camp().trough.C)
		var n0: float=float(w.camp().trough.N)
		var ledger_c: float=float(w.state.fauna.ledger.purchasedC)
		var ledger_n: float=float(w.state.fauna.ledger.purchasedN)
		var money: int=int(w.camp().money)
		F.feed(w.state.fauna,w.state.farm,a,60.0)
		var consumed: float=c0-float(w.camp().trough.C)
		check(consumed>0.0 if specimen=="outside" else near(consumed,0.0),specimen+": consumo depende de acesso real, dono, distância curta e reforma")
		check(near(float(w.state.fauna.ledger.purchasedC)-ledger_c,consumed) and near(float(w.state.fauna.ledger.purchasedN)-ledger_n,n0-float(w.camp().trough.N)),specimen+": transferência do cocho conserva C e N")
		check(int(w.camp().money)==money,specimen+": comer não compra ração escondida")
	var sheltered=copy_world(states.inside)
	var exposed=copy_world(states.feeder)
	var warm_hen: Dictionary=hen(sheltered)
	var cold_hen: Dictionary=hen(exposed)
	# Use identical matter/age, changing only actual location for the cold test.
	var inside_point: Vector2=Care.shelter_point(sheltered.camp())
	warm_hen.x=inside_point.x
	warm_hen.y=inside_point.y
	var point: Vector2=Care.feeding_point(exposed.camp())
	exposed=copy_world(states.inside)
	cold_hen=hen(exposed)
	cold_hen.x=point.x
	cold_hen.y=point.y
	F.metabolize(sheltered.state.fauna,sheltered.state.farm,120.0,-6.0)
	F.metabolize(exposed.state.fauna,exposed.state.farm,120.0,-6.0)
	check(float(warm_hen.reserve.C)>float(cold_hen.reserve.C),"só posição interna reduz gasto com frio, com a mesma reforma")
	for pair in [[sheltered,true],[exposed,false]]:
		var w=pair[0]
		w.camp().doors.galinheiro=false
		var foxes: Array=F.alive_of(w.state.fauna,"fox")
		var attempts: int=int(w.state.fauna.attempts)
		if not foxes.is_empty():
			F.attempt_kill(w.state.fauna,w.state.farm,foxes[0],hen(w),w.day())
		check(int(w.state.fauna.attempts)==attempts if pair[1] else int(w.state.fauna.attempts)==attempts+1,"porta fechada bloqueia ataque apenas à ave que está dentro: "+str(pair[1]))
		balances(w,"predação espacial "+str(pair[1]))

func ownership_and_save(start: Dictionary) -> void:
	var w=copy_world(start)
	var a: Dictionary=hen(w)
	var before: Vector2=position(a)
	w.observed=true
	w.advance(10.0)
	check(position(a)==before,"observação ativa deixa posição sob responsabilidade exclusiva da cena")
	w.sleep_until_morning()
	check(position(a).distance_to(before)>100.0,"sono avança rota mesmo quando a campanha estava observada")
	if w.has_method("take_poultry_positions"):
		check(w.take_poultry_positions().has(int(a.id)),"sono entrega a posição final à cena")
		w.poultry_route_provider=func(_animal,_from,_to): return PackedVector2Array()
		w.setup(start.duplicate(true))
		check(w.take_poultry_positions().is_empty() and w.poultry_route_provider.is_valid(),"setup limpa posições antigas e preserva adaptador runtime")
		w.observed=false
		before=position(hen(w))
		w.advance(60.0)
		check(position(hen(w))==before,"adaptador que informa bloqueio não é substituído por rota permissiva")
	else:
		check(false,"sono entrega a posição final à cena")
		check(false,"setup limpa posições antigas e preserva adaptador runtime")
		check(false,"adaptador que informa bloqueio não é substituído por rota permissiva")
	var old=copy_world(start)
	var old_hen: Dictionary=hen(old)
	old_hen.home=[735.0,438.0]
	var old_position: Vector2=position(old_hen)
	var loaded=reload_world(old,"save sem metadados novos de manejo")
	check(position(hen(loaded))==old_position,"ler save legado não teleporta nem recria a ave")
	loaded.advance(1.0)
	check(position(hen(loaded)).distance_to(old_position)>0.0 and position(hen(loaded)).distance_to(old_position)<=Motion.speed_px("hen","home")+0.01,"lar legado não impede retomada contínua da rota canônica")
	check(loaded.owned_hens()==1 and int(hen(loaded).id)==int(old_hen.id),"retomada preserva identidade e quantidade do animal")
	balances(loaded,"recarga legada")

func rooster_delivery(start: Dictionary) -> void:
	var w=copy_world(start)
	check(w.buy("galo",1.0,"pf38-rooster").ok,"galo adicional é pago com o saldo disponível")
	w.advance(1440.0-float(w.state.minute))
	var roosters: Array=F.alive_of(w.state.fauna,"rooster")
	check(roosters.size()==1,"galo comprado chega uma única vez")
	if roosters.is_empty():
		return
	var a: Dictionary=roosters[0]
	var delivery: Vector2=Vector2(w.camp().delivery.x,w.camp().delivery.y)
	check(position(a).distance_to(delivery+Vector2(0,6))<0.01 and Care.segment_clear(w.camp(),position(a),position(a)),"galo também nasce fora da caixa sólida")
	check(w.fill_trough(1.0).ok,"galo compartilha apenas ração retirada do estoque pago")
	w.advance(600.0)
	check(float(w.state.fauna.sources.get("rooster",{}).get("purchased",0.0))>0.0 and Care.can_feed(w.state.farm,a),"galo percorre a rota e consome o cocho externo")
	balances(w,"galo entregue e alimentado")

func midnight_budget(start: Dictionary) -> void:
	var w=copy_world(start)
	check(w.fill_trough(1.0).ok,"teste de virada usa um quilo da compra real")
	w.advance(369.0)
	var a: Dictionary=hen(w)
	check(Care.can_feed(w.state.farm,a),"ave alcança cocho por rota antes do teste de relógio")
	# Once observed, only explicit scene decisions may feed this bird. Suppress
	# those decisions here while advancing the real clock to the last minute.
	w.observed=true
	w.advance(1439.0-float(w.state.minute))
	var before_c: float=float(w.camp().trough.C)
	var before_n: float=float(w.camp().trough.N)
	var purchased: float=float(w.state.fauna.sources.get("hen",{}).get("purchased",0.0))
	var previous_day: int=w.day()
	w.advance(1.0)
	check(w.day()==previous_day+1 and near(float(w.state.minute),0.0),"orçamento alimentar é verificado na virada real")
	var extra_c: float=before_c-float(w.camp().trough.C)
	check(near(extra_c,0.0) and near(before_n,float(w.camp().trough.N)),"virada não acrescenta refeição fora dos minutos de comer")
	check(near(purchased,float(w.state.fauna.sources.get("hen",{}).get("purchased",0.0))),"daily não transfere ração adicional à ave observada")
	balances(w,"virada sem refeição extra")
	notes.midnight={"extra_feed_C":extra_c,"observed":true,"minute":w.state.minute}

func meal_completion(start: Dictionary) -> void:
	var w=copy_world(start)
	w.toggle_door()
	var found: bool=false
	var measured: Dictionary={}
	for step in range(40*144):
		if float(w.camp().trough.C)/C.FEED_C_PER_KG<0.25:
			w.fill_trough(1.0)
		w.advance(10.0)
		var a: Dictionary=hen(w)
		if a.is_empty():
			break
		var hour: float=float(w.state.minute)/60.0
		var target: float=F.intake_target(a)
		# Observe a naturally begun meal crossing the old 90% reserve trigger.
		# No position, reserve, age, fedToday or stock is assigned for this case.
		if hour>=6.0 and hour<15.5 and Care.can_feed(w.state.farm,a) and float(a.fedToday)>0.0 and float(a.fedToday)<target*0.98 and float(a.reserve.C)>float(F.SPECIES.hen.reserve)*0.9+0.0002:
			found=true
			measured={"day":w.day(),"minute":w.state.minute,"reserve_before":a.reserve.C,"fed_before":a.fedToday,"target_before":target}
			var stock: float=float(w.camp().trough.C)
			w.advance(240.0)
			measured["fed_after"]=a.fedToday
			measured["target_after"]=F.intake_target(a)
			measured["consumed_C"]=stock-float(w.camp().trough.C)
			break
	check(found,"ciclo real reproduz refeição parcial com reserva recuperada e ração disponível")
	check(found and float(measured.get("fed_after",0.0))>=float(measured.get("target_after",INF))*0.98,"refeição iniciada termina o alvo existente mesmo após recuperar 90% da reserva")
	check(found and float(measured.get("fed_after",INF))<=float(F.SPECIES.hen.bite)+1e-8 and float(measured.get("consumed_C",0.0))>0.0,"completar refeição respeita teto diário, minutos passados e débito do cocho")
	balances(w,"continuidade da refeição")
	notes.meal_completion=measured

func long_care(start: Dictionary,closed_outside: bool) -> void:
	var w=copy_world(start)
	var all_inside: bool=true
	var all_outside: bool=true
	var refills_ok: bool=true
	var max_land: float=0.0
	var max_fauna: float=0.0
	var start_day: int=w.day()
	for day in range(36):
		if not closed_outside and not bool(w.camp().doors.galinheiro):
			w.toggle_door()
		if float(w.camp().trough.C)/C.FEED_C_PER_KG<0.25:
			refills_ok=bool(w.fill_trough(1.0).ok) and refills_ok
		w.advance(Care.DAY_END*60.0-float(w.state.minute)+20.0)
		var a: Dictionary=hen(w)
		if not a.is_empty():
			all_inside=all_inside and Care.inside_coop(w.camp(),position(a))
			all_outside=all_outside and not Care.inside_coop(w.camp(),position(a))
		if not closed_outside and bool(w.camp().doors.galinheiro):
			w.toggle_door()
		w.sleep_until_morning()
		if int(w.camp().nest.eggs)>0:
			w.collect_eggs()
		var r: Dictionary=w.report()
		max_land=maxf(max_land,maxf(absf(r.landResidualC),absf(r.landResidualN)))
		max_fauna=maxf(max_fauna,maxf(absf(r.faunaResidualC),absf(r.faunaResidualN)))
	check(w.day()-start_day==36,"ciclo acompanha 36 dias completos: fora="+str(closed_outside))
	check(refills_ok and int(w.camp().fin.expenses)==82,"reposição usa os dez quilos já comprados, sem nova renda/ração concedida")
	if closed_outside:
		check(all_outside and int(w.camp().flags.fox_blocked)==0,"porta fechada antes da entrada não dá proteção remota nas 36 noites")
	else:
		check(all_inside,"manejo abre de dia e só fecha depois de entrada autônoma em cada noite")
		check(w.owned_hens()==1 and int(w.state.fauna.deaths.hunger)==0,"galinha alimentada sobrevive aos 36 dias sem reposicionamento")
		check(int(w.camp().flags.hens_lost)==0,"ave efetivamente abrigada não é perdida para raposa")
		check(int(w.camp().counters.eggsLaid)>10,"produção usa o mesmo animal alimentado e sua matéria")
	check(max_land<1e-6 and max_fauna<1e-6,"balanços fecham em todos os dias do manejo")
	var consumed: float=float(w.state.fauna.sources.get("hen",{}).get("purchased",0.0))
	check(consumed>0.0 and consumed<=10.0*C.FEED_C_PER_KG+1e-8,"consumo total é positivo e limitado à ração paga")
	check(near(float(w.state.fauna.ledger.stockFeedC),0.0),"perfil campanha não injeta alimento de manejo automático")
	balances(w,"manejo longo fora="+str(closed_outside))
	var loaded=reload_world(w,"fim de 36 dias")
	w.advance(30.0)
	loaded.advance(30.0)
	check(WT.deep_diff(w.state,loaded.state,"")=="","save após manejo mantém evolução e estoques idênticos")
	notes["closed_outside" if closed_outside else "managed_cycle"]={"days":36,"hens":w.owned_hens(),"eggs":w.camp().counters.eggsLaid,"consumed_C":consumed,"ration_left_kg":C.qty(w.camp(),"racao")+float(w.camp().trough.C)/C.FEED_C_PER_KG,"fox_blocked":w.camp().flags.fox_blocked,"max_land_residual":max_land,"max_fauna_residual":max_fauna}

func _init() -> void:
	var began: int=Time.get_ticks_msec()
	var w=prepare()
	var start: Dictionary=w.state.duplicate(true)
	var states: Dictionary=journey(w)
	spatial_contracts(states)
	ownership_and_save(start)
	rooster_delivery(start)
	midnight_budget(start)
	meal_completion(start)
	long_care(start,false)
	long_care(start,true)
	notes.scope="Modelos reais e obstáculos canônicos; física adicional, movimento observado e arte exigem o harness de cena. Fixtures espaciais isoladas não provam percurso."
	print("PF38_HUSBANDRY ",JSON.stringify({"checks":checks,"failures":failures.size(),"elapsed_ms":Time.get_ticks_msec()-began,"notes":notes}))
	if failures.is_empty():
		print("PF38_HUSBANDRY_OK")
	quit(0 if failures.is_empty() else 1)
