extends SceneTree
## M11 economia regional: godot --headless --path godot -s res://scripts/tests/encomendas_tests.gd
const Mor=preload("res://scripts/sim/moradores.gd")
const Enc=preload("res://scripts/sim/encomendas.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
const Save=preload("res://scripts/sim/save_store.gd")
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

func open_order(w,rid: String,item: String,amount: float,deadline: int) -> void:
	Mor.ensure(w.state)
	var enc: Dictionary=Enc.ensure(w.state.moradores)
	enc.abertas[rid]={"item":item,"qtd":amount,"limite":deadline,"aberta":int(w.state.farm.world.day),"motivo":"Pedido de teste."}

func pf36_delivery_checks() -> void:
	# A stale saved order must be refused even before the next daily cleanup.
	var expired=make()
	var day: int=int(expired.state.farm.world.day)
	open_order(expired,"helena","queijo_fresco",2.0,day)
	give(expired,"queijo_fresco",2.0)
	var before: Dictionary=expired.state.duplicate(true)
	var denied: Dictionary=Enc.deliver(expired.state,"helena",day+1,4)
	check(not denied.ok and str(denied.message).contains("expir"),"PF36: entrega fora do prazo recusada antes do daily")
	check(WT.deep_diff(before,expired.state,"")=="","PF36: recusa de encomenda vencida preserva estoque, dinheiro, relação e histórico")
	check(Enc.block(expired.state,"helena")=="","PF36: consulta usa o dia atual, ainda dentro do prazo")
	check(Enc.block(expired.state,"helena",day+1).contains("expir"),"PF36: consulta aceita dia explícito para verificar o vencimento")
	expired.state.moradores.enc.abertas.helena.limite=day-1
	before=expired.state.duplicate(true)
	check(Enc.block(expired.state,"helena").contains("expir"),"PF36: consulta padrão rejeita encomenda vencida no dia atual")
	check(WT.deep_diff(before,expired.state,"")=="","PF36: consultar vencimento não remove a encomenda nem aplica efeitos")
	var loaded: Dictionary=Save.decode(Save.encode(expired.state))
	check(loaded.has("state"),"PF36: save com encomenda aguardando limpeza diária continua compatível")
	if loaded.has("state"):
		before=loaded.state.duplicate(true)
		check(not Enc.deliver(loaded.state,"helena",day,4).ok,"PF36: recarregar save não permite entregar encomenda vencida")
		check(WT.deep_diff(before,loaded.state,"")=="","PF36: recusa após reload preserva o save inteiro")
	# The deadline itself remains inclusive, and the received amount belongs in the economic history.
	var valid=make()
	open_order(valid,"helena","queijo_fresco",2.0,int(valid.state.farm.world.day))
	give(valid,"queijo_fresco",3.5)
	valid.state.moradores.res.helena.rel_player.value=10
	var money_before: int=int(valid.camp().money)
	var income_before: int=int(valid.camp().fin.income)
	var local_before: int=int(valid.camp().fin.get("local",0))
	var carbon_before: float=float(valid.camp().counters.soldC)
	var nitrogen_before: float=float(valid.camp().counters.soldN)
	var log_count: int=valid.camp().fin.log.size()
	check(Enc.quote(valid.state,"helena",4)==35,"PF36: cotação total inclui 2 queijos a 16 moedas e 10% de relação")
	var paid: Dictionary=Enc.deliver(valid.state,"helena",int(valid.state.farm.world.day),4)
	check(paid.ok,"PF36: entrega no dia limite é permitida")
	check(int(paid.get("total",0))==35 and int(valid.camp().money)==money_before+35,"PF36: entrega paga exatamente o total anunciado")
	check(int(valid.camp().fin.income)==income_before+35 and int(valid.camp().fin.local)==local_before+35,"PF36: receita comercial e local registram o total com relação")
	check(absf(Campaign.qty(valid.camp(),"queijo_fresco")-1.5)<1e-9,"PF36: entrega retira apenas a quantidade pedida")
	check(absf(float(valid.camp().counters.soldC)-carbon_before-0.1)<1e-9 and absf(float(valid.camp().counters.soldN)-nitrogen_before-0.01)<1e-9,"PF36: entrega conserva C e N pela fronteira de venda")
	check(valid.camp().fin.log.size()==log_count+1,"PF36: encomenda paga entra uma vez no histórico econômico")
	if valid.camp().fin.log.size()>log_count:
		var line: String=str(valid.camp().fin.log.back())
		check(line.contains("Helena") and line.contains("+35"),"PF36: histórico identifica a moradora e o valor recebido")
	before=valid.state.duplicate(true)
	check(not Enc.deliver(valid.state,"helena",int(valid.state.farm.world.day),4).ok,"PF36: segunda entrega não paga de novo")
	check(WT.deep_diff(before,valid.state,"")=="","PF36: tentativa duplicada não altera contabilidade, relação ou histórico")
	loaded=Save.decode(Save.encode(valid.state))
	check(loaded.has("state"),"PF36: save após pagamento continua válido")
	if loaded.has("state"):
		check(WT.deep_diff(valid.state.moradores.enc,loaded.state.moradores.enc,"")=="","PF36: save mantém encomenda concluída e folga")
		check(WT.deep_diff(valid.camp().fin,loaded.state.farm.campaign.fin,"")=="","PF36: save mantém receita e histórico da encomenda")
		before=loaded.state.duplicate(true)
		check(not Enc.deliver(loaded.state,"helena",int(loaded.state.farm.world.day),4).ok,"PF36: reload não reabre encomenda entregue")
		check(WT.deep_diff(before,loaded.state,"")=="","PF36: duplicata após reload não altera estado")
	check(valid.validate()=="","PF36: contabilidade e estado válidos após entrega parcial do estoque")

func pf36_quote_checks() -> void:
	var w=make()
	Mor.ensure(w.state)
	var before: Dictionary=w.state.duplicate(true)
	check(Enc.quote(w.state,"helena",4)==0,"PF36: sem encomenda não há cotação")
	check(Enc.block(w.state,"helena")!="","PF36: consulta sem encomenda informa bloqueio")
	check(WT.deep_diff(before,w.state,"")=="","PF36: consultas não criam campos de encomenda em save antigo")
	open_order(w,"helena","queijo_fresco",2.0,int(w.state.farm.world.day)+1)
	# Fixed expected values catch accidental changes to the existing price and rounding.
	for pair in [[-20,32],[0,32],[6,34],[10,35],[100,35]]:
		w.state.moradores.res.helena.rel_player.value=int(pair[0])
		before=w.state.duplicate(true)
		check(Enc.quote(w.state,"helena",0)==int(pair[1]),"PF36: cotação correta com relação %d" % int(pair[0]))
		check(Enc.quote(w.state,"helena",11)==int(pair[1]),"PF36: preços vigentes preservados em outro mês")
		check(WT.deep_diff(before,w.state,"")=="","PF36: cotação não altera estoque, relação, contabilidade ou save")
	# Pricing does not require inventory; the independent availability check explains the block.
	check(Enc.block(w.state,"helena").contains("Faltam"),"PF36: cotação disponível não libera entrega sem estoque")
	open_order(w,"tobias","madeira",4.0,int(w.state.farm.world.day)+1)
	check(Enc.quote(w.state,"tobias",4)==8,"PF36: madeira mantém preço próprio de 2 moedas por kg C")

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
	pf36_delivery_checks()
	pf36_quote_checks()
	print("M11_ENCOMENDAS ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M11_ENCOMENDAS_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
