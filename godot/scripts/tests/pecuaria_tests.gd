extends SceneTree
## M09.2 cow husbandry: godot --headless --path godot -s res://scripts/tests/pecuaria_tests.gd
## purchase gates, daily milk from the cow's own reserve (fed vs starved), milking, spoilage, cheese, sales, vet visibility, balances, save round trip.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

func balances(w,label: String) -> void:
	var v=w.validate()
	check(v=="","%s: validação %s" % [label,v])
	var r=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,"%s: balanço terrestre C=%s N=%s" % [label,r.landResidualC,r.landResidualN])
	check(absf(r.faunaResidualC)<1e-6 and absf(r.faunaResidualN)<1e-6,"%s: balanço fauna %s %s" % [label,r.faunaResidualC,r.faunaResidualN])

func owned_cow(w):
	for a in Fauna.alive_of(w.state.fauna,"cow"):
		if str(a.get("owner",""))!="":
			return a
	return null

func _init() -> void:
	var w=make()
	var c: Dictionary=w.camp()
	# ---- purchase gates (real reasons)
	var b0=w.buy("vaca",1.0,"v0")
	check(not b0.ok and str(b0.message).contains("cerca"),"vaca recusada sem cerca refeita: "+str(b0.message))
	c.structures.cerca_horta.state="reparada"
	var b1=w.buy("vaca",1.0,"v1")
	check(not b1.ok and str(b1.message).contains("depósito"),"vaca recusada sem depósito: "+str(b1.message))
	c.structures.deposito.state="reparado"
	var m0: int=int(c.money)
	var b2=w.buy("vaca",1.0,"v2")
	check(b2.ok and m0-int(c.money)==340,"vaca comprada por 340: "+str(b2.message))
	check(not w.buy("vaca",1.0,"v3").ok,"limite de 1 vaca leiteira (inclui pedido em trânsito)")
	# PF-36: start the husbandry window at the actual promised arrival.
	# Waiting a fixed two days gave the cow an extra unobserved day of fasting.
	var due_day: int=int(c.orders[0].due_day)
	check(due_day==int(w.day())+1,"vaca encomendada para a próxima virada")
	var until_delivery: float=float(due_day-int(w.day()))*1440.0-float(w.state.minute)
	w.advance(until_delivery-1.0)
	check(owned_cow(w)==null,"vaca não chega antes do prazo")
	w.advance(1.0)
	check(int(w.day())==due_day and is_zero_approx(float(w.state.minute)),"relógio chega exatamente à primeira virada")
	var cow=owned_cow(w)
	check(cow!=null and bool(cow.get("dairy",false)),"a vaca chegou leiteira e é do jogador")
	if cow==null:
		print("M09_PECUARIA FALHOU: sem vaca")
		quit(1)
		return
	var arrival_day: int=int(w.day())
	# ---- 20 days: fed (pasture) -> milk from the cow's reserve; accounting through the fauna ledger
	var milk_days=0
	var fed_ratio=0.0
	var reserve0: float=float(cow.reserve.C)
	for d in range(20):
		w.advance(1440.0)
		cow=owned_cow(w)
		if cow==null:
			break
		var p: Dictionary=c.get("milk",{"L":0.0})
		fed_ratio+=clampf(float(cow.fedToday)/maxf(Fauna.intake_target(cow),1e-9),0.0,1.0)
		if float(p.L)>0.0:
			milk_days+=1
	check(cow!=null and cow.alive,"a vaca sobreviveu 20 dias")
	check(int(w.day())-arrival_day==20,"janela de pecuária contém 20 dias completos após a chegada")
	notes["arrival_day"]=arrival_day
	notes["observed_days_after_arrival"]=int(w.day())-arrival_day
	notes["alimentada_media"]=snappedf(fed_ratio/20.0,0.01)
	notes["leite_L_20d"]=snappedf(float(c.counters.get("milkL",0.0)),0.1)
	check(float(c.counters.get("milkL",0.0))>10.0,"produziu leite (%.1f L em 20 dias)" % float(c.counters.get("milkL",0.0)))
	check(float(c.milk.L)<=Fauna.MILK_CAP_L+1e-9,"o leite não ordenhado respeita o teto do úbere (%.1f L)" % float(c.milk.L))
	balances(w,"vaca em lactação")
	# ---- milking: pool -> inventory, same C/N; action refuses when empty
	var pool_c: float=float(c.milk.C)
	var pool_n: float=float(c.milk.N)
	var inv0=Campaign.inventory_totals(c)
	var mk=w.milk_cow()
	check(mk.ok and Campaign.qty(c,"leite")>0.5,"ordenha: "+str(mk.message))
	var inv1=Campaign.inventory_totals(c)
	check(absf((inv1.C-inv0.C)-pool_c)<1e-9 and absf((inv1.N-inv0.N)-pool_n)<1e-9,"C e N do úbere vão exatamente para o inventário")
	check(not w.milk_cow().ok,"sem leite novo a ordenha é recusada")
	# ---- cheese keeps; raw milk spoils; sale; Helena buys
	var litres: float=Campaign.qty(c,"leite")
	c.needs.energy=1.0
	check(Campaign.recipe_block(c,"queijo_fresco",1.0)=="" ,"receita de queijo disponível com leite, depósito e energia")
	c.needs.energy=1.0
	var pr=w.process_food("queijo_fresco",minf(litres,4.0))
	check(pr.ok and Campaign.qty(c,"queijo_fresco")>0.05,"queijo fresco: "+str(pr.message))
	var inv2=Campaign.inventory_totals(c)
	check(absf(inv2.C-inv1.C)<1e-9,"queijo conserva o carbono do leite")
	var sold0: float=float(c.counters.soldC)
	var money0: int=int(c.money)
	var sale=w.sell("queijo_fresco",Campaign.qty(c,"queijo_fresco"))
	check(sale.ok and int(c.money)>money0 and float(c.counters.soldC)>sold0,"venda de queijo entra pela fronteira do mercado")
	for i in range(6):
		w.advance(1440.0)
	check(Campaign.qty(c,"leite")<litres-0.01 or litres<0.6,"o leite cru estraga em poucos dias (era %.1f L, agora %.1f)" % [litres,Campaign.qty(c,"leite")])
	balances(w,"leite estragado/queijo")
	# ---- consequence of feeding: hay in the manger raises the milk (compared against an identical world without hay)
	var wa=make()
	var wb=make()
	for ww in [wa,wb]:
		ww.camp().structures.cerca_horta.state="reparada"
		ww.camp().structures.deposito.state="reparado"
		Fauna.spawn_cow(ww.state.fauna,735.0,438.0)
	for d in range(25):
		if d%2==0 and Campaign.qty(wa.camp(),"feno")<1.0:
			Campaign._add_lot(wa.camp(),"feno",8.0,8.0*0.42,8.0*0.0105,"market")
			wa.camp().counters.boughtC+=8.0*0.42
			wa.camp().counters.boughtN+=8.0*0.0105
		wa.fill_manger(minf(Campaign.qty(wa.camp(),"feno"),4.0))
		wa.advance(1440.0)
		wb.advance(1440.0)
		wa.milk_cow()      # both worlds are milked every day, so the cap never hides the difference
		wb.milk_cow()
		wa.camp().needs.energy=1.0
		wb.camp().needs.energy=1.0
	var la: float=float(wa.camp().counters.get("milkL",0.0))
	var lb: float=float(wb.camp().counters.get("milkL",0.0))
	notes["leite_com_feno"]=snappedf(la,0.1)
	notes["leite_sem_feno"]=snappedf(lb,0.1)
	check(la>lb+15.0,"alimentar com feno aumenta o leite (%.1f L contra %.1f L sem feno)" % [la,lb])
	balances(wa,"vaca com feno")
	balances(wb,"vaca sem feno")
	check(owned_cow(w)==null,"sem feno e sem ordenha a vaca não sobrevive indefinidamente (consequência coerente, avisada pelo bem-estar)")
	check(Campaign.welfare_cows(w.state).n==0,"bem-estar sem vacas diz isso explicitamente")
	# ---- the vet sees the cow's state (real data, never skipped): welfare covers cows
	cow=owned_cow(wa)
	notes["vaca_final"]={"viva":cow!=null,"reserva":snappedf(float(cow.reserve.C),0.01) if cow!=null else -1.0}
	var wf=Campaign.welfare_cows(wa.state)
	check(int(wf.n)==1 and str(wf.label)!="sem vacas" and float(wf.fed)>0.5,"bem-estar da vaca é calculado: "+str(wf))
	# ---- save round trip continues identically
	var dec=Save.decode(Save.encode(wa.state))
	check(dec.has("state"),"save com vaca/leite: "+str(dec.get("error")))
	var w3=WorldSim.new()
	w3.setup(dec.get("state",{}))
	for i in range(10):
		wa.advance(1440.0)
		w3.advance(1440.0)
	var dd: String=WT.deep_diff(wa.state,w3.state,"")
	check(dd=="","após carregar a pecuária evolui de forma idêntica: "+dd)
	print("M09_PECUARIA ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M09_PECUARIA_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
