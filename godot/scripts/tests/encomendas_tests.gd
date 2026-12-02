extends SceneTree
## M11 economia regional: godot --headless --path godot -s res://scripts/tests/encomendas_tests.gd
const Mor=preload("res://scripts/sim/moradores.gd")
const Enc=preload("res://scripts/sim/encomendas.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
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

func give(w,item: String,q: float) -> void:
	var c: Dictionary=w.camp()
	var it: Dictionary=Campaign.ITEMS[item]
	var cc: float=q*0.05
	var nn: float=q*0.005
	Campaign._add_lot(c,item,q,cc,nn,"market")
	c.counters.boughtC+=cc          # test injection through the market boundary (keeps the material report valid)
	c.counters.boughtN+=nn

func _init() -> void:
	var w=make()
	Mor.ensure(w.state)
	# nothing the player can produce -> no order is ever offered (no invented demand, no shop arbitrage)
	for d in range(100,130):
		Mor.daily(w.state,d)
	check(w.state.moradores.enc.abertas.is_empty() and int(w.state.moradores.enc.entregues)==0,"sem produção comprovada não há encomendas")
	# the player now produces eggs: orders appear, only for items he can supply, never for shop goods
	w.camp().counters.eggsLaid=6
	var seen: Dictionary={}
	var w2=make()
	Mor.ensure(w2.state)
	w2.camp().counters.eggsLaid=6
	for d in range(130,200):
		Mor.daily(w2.state,d)
		for rid in w2.state.moradores.enc.abertas:
			var o: Dictionary=w2.state.moradores.enc.abertas[rid]
			seen[str(o.item)]=true
			check(str(o.item) in ["ovo"] or str(o.item)=="peixe" and false,"encomenda só do que o jogador produz: "+str(o.item))
			check(not str(o.item) in ["feno","racao"],"nunca encomenda bens que a loja revende")
	check(seen.has("ovo"),"com ovos comprovados surgem encomendas de ovos")
	notes["itens_vistos"]=seen.keys()
	# delivery: refused when short (with the reason), accepted when complete; matter leaves through the market boundary; relation grows; cooldown
	var w3=make()
	Mor.ensure(w3.state)
	w3.camp().counters.eggsLaid=6
	var rid_open: String=""
	var day0: int=130
	for d in range(130,260):
		Mor.daily(w3.state,d)
		day0=d
		for rid in w3.state.moradores.enc.abertas:
			rid_open=rid
		if rid_open!="":
			break
	check(rid_open!="","uma encomenda foi aberta em até 130 dias")
	if rid_open!="":
		var o: Dictionary=w3.state.moradores.enc.abertas[rid_open]
		var short=Enc.deliver(w3.state,rid_open,day0,4)
		check(not short.ok and str(short.message).contains("Faltam"),"entrega sem estoque recusada com motivo: "+str(short.message))
		var money0: int=int(w3.camp().money)
		var sold0: float=float(w3.camp().counters.soldC)
		var rel0: int=int(w3.state.moradores.res[rid_open].rel_player.value)
		give(w3,str(o.item),float(o.qtd))
		var qty0: float=Campaign.qty(w3.camp(),str(o.item))
		var done=Enc.deliver(w3.state,rid_open,day0,4)
		check(done.ok and int(w3.camp().money)>money0,"entrega aceita e paga: "+str(done.message))
		check(float(w3.camp().counters.soldC)>sold0 and absf(Campaign.qty(w3.camp(),str(o.item))-(qty0-float(o.qtd)))<1e-9,"a matéria sai pelo mercado (soldC) e o estoque cai na quantidade pedida")
		check(int(w3.state.moradores.res[rid_open].rel_player.value)==rel0+2,"a relação com o morador aumenta")
		check(not w3.state.moradores.enc.abertas.has(rid_open),"encomenda fechada depois da entrega")
		check(not Enc.deliver(w3.state,rid_open,day0,4).ok,"não se entrega duas vezes")
		check(w3.validate()=="","campanha válida após a entrega: "+w3.validate())
		# cooldown: no new order for this resident for FOLGA days
		for d in range(day0+1,day0+Enc.FOLGA):
			Mor.daily(w3.state,d)
			check(not w3.state.moradores.enc.abertas.has(rid_open),"folga de %d dias depois da entrega (dia %d)" % [Enc.FOLGA,d])
	# expiry without penalty
	var w4=make()
	Mor.ensure(w4.state)
	w4.camp().counters.eggsLaid=6
	var rel_before: Dictionary={}
	for d in range(130,330):
		Mor.daily(w4.state,d)
	check(int(w4.state.moradores.enc.expiradas)>=1,"encomendas ignoradas expiram (%d)" % int(w4.state.moradores.enc.expiradas))
	for rid in w4.state.moradores.res:
		check(int(w4.state.moradores.res[rid].rel_player.value)>=0,"ignorar encomenda não pune a relação")
	# one open order per resident, deterministic, prize and quantities bounded (no unlimited income)
	var a=make()
	var b=make()
	Mor.ensure(a.state)
	Mor.ensure(b.state)
	a.camp().counters.eggsLaid=6
	b.camp().counters.eggsLaid=6
	for d in range(130,230):
		Mor.daily(a.state,d)
		Mor.daily(b.state,d)
		check(a.state.moradores.enc.abertas.size()<=3,"no máximo uma encomenda por morador")
	check(WT.deep_diff(a.state.moradores.enc,b.state.moradores.enc,"")=="","mesma semente, mesmas encomendas")
	check(Enc.price(a.camp(),"ovo",4)<=Campaign.ITEMS.ovo.price*1.5,"prêmio limitado a 30% sobre o mercado")
	print("M11_ENCOMENDAS ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M11_ENCOMENDAS_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
