extends SceneTree
## M08 (Opus) professions as services + AI integrity, on the real campaign WorldSim:
## godot --headless --path godot -s res://scripts/tests/servicos_tests.gd
const Mor=preload("res://scripts/sim/moradores.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

func world_at(w,hour: float) -> Dictionary:
	var wd: Dictionary=Mor.world_from_state(w.state,hour,0.0,15.0)
	wd["month"]=5
	return wd

func run_hours(w,from_h: float,hours: float) -> Dictionary:
	var wd: Dictionary=world_at(w,from_h)
	Mor.step(w.state,hours*60.0,wd)
	return world_at(w,fposmod(from_h+hours,24.0))

func gather(w,kg: float) -> void:
	var guard=0
	while Campaign.qty(w.camp(),"madeira")<kg and guard<120:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(w.state.farm.world.cells.size()):
			var v=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not w.collect_wood(best).ok:
			break

func balances(w,label: String) -> void:
	var v=w.validate()
	check(v=="","%s: validação %s" % [label,v])
	var r=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,"%s: balanço terrestre" % label)

func _init() -> void:
	var w=make()
	var c: Dictionary=w.camp()
	Mor.ensure(w.state)
	var wd: Dictionary=run_hours(w,5.0,5.0)      # 10:00, everyone at work
	var st: Dictionary=w.state.moradores
	check(st.res.helena.pos.distance_to(Mor.node_pos("venda"))<5.0,"Helena na venda às 10h")
	# ---- Helena buys: daily demand, relationship bonus, accounting through the market boundary, learns from the goods
	var n_eggs=20.0
	Campaign._add_lot(c,"ovo",n_eggs,Campaign.EGG_C*n_eggs,Campaign.EGG_N*n_eggs,"market")
	c.counters.boughtC+=Campaign.EGG_C*n_eggs
	c.counters.boughtN+=Campaign.EGG_N*n_eggs
	var m0: int=int(c.money)
	var sold0: float=float(c.counters.soldC)
	var r1: Dictionary=Mor.sell_to_helena(w.state,wd)
	check(r1.ok,"Helena compra ovos: "+str(r1.message))
	check(absf(Campaign.qty(c,"ovo")-8.0)<1e-6,"demanda diária de 12 ovos respeitada (sobraram %.0f)" % Campaign.qty(c,"ovo"))
	# the sale (+ friendship bonus) enters once; a one-time goal reward ("Primeira venda", idempotent) may add a few coins on top
	check(int(c.money)-m0>=int(r1.get("total",0)) and int(r1.get("total",0))>0 and int(c.money)-m0<=int(r1.get("total",0))+10,"dinheiro entra uma vez (%d)" % (int(c.money)-m0))
	check(float(c.counters.soldC)-sold0>Campaign.EGG_C*11.9,"carbono vendido sai pela fronteira do mercado")
	check(st.res.helena.know.has("tem_galinhas") and str(st.res.helena.know.tem_galinhas.fonte)=="jogador","Helena sabe das galinhas porque o jogador vendeu ovos (fonte: jogador)")
	check(not Mor.sell_to_helena(w.state,wd).ok,"sem demanda restante no mesmo dia")
	st.res.helena.rel_player.value=10
	var wd2: Dictionary=world_at(w,10.0)
	wd2.day=int(wd.day)+1
	var m1: int=int(c.money)
	var r2: Dictionary=Mor.sell_to_helena(w.state,wd2)
	check(r2.ok and int(c.money)-m1>0,"no dia seguinte ela volta a comprar")
	balances(w,"vendas à Helena")
	# ---- Tobias: refuses without a repair; paid help progresses the repair while he is there, even with the player away
	check(Mor.service_block(w.state,"tobias",world_at(w,10.0)).contains("obra"),"Tobias recusa sem obra")
	var guard=0
	while Campaign.qty(c,"madeira")<8.0 and guard<120:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(w.state.farm.world.cells.size()):
			var v=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not w.collect_wood(best).ok:
			break
	var sr=Campaign.start_repair(w.state,"galinheiro")
	check(sr.ok,"obra iniciada: "+str(sr.message))
	var rem0: float=float(c.work.remaining)
	var m2: int=int(c.money)
	var wd3: Dictionary=world_at(w,10.0)
	var rq: Dictionary=Mor.request_service(w.state,"tobias",wd3)
	check(rq.ok and m2-int(c.money)==20,"Tobias contratado por 20 moedas")
	check(not Mor.request_service(w.state,"tobias",wd3).ok,"não aceita dois pedidos ao mesmo tempo")
	Mor.step(w.state,120.0,wd3)
	check(c.work!=null and float(c.work.remaining)<rem0-20.0,"a obra avançou sem o jogador (%.0f -> %.0f min)" % [rem0,float(c.work.remaining) if c.work!=null else 0.0])
	Mor.step(w.state,600.0,world_at(w,12.0))
	check(not st.res.tobias.has("servico"),"o serviço termina no fim do expediente ou ao concluir")
	balances(w,"obra com Tobias")
	# ---- commission: refuses without wood/at night/with work in progress; success starts the real repair AND hires him; never half done
	var w2=make()
	var c2: Dictionary=w2.camp()
	Mor.ensure(w2.state)
	run_hours(w2,5.0,5.0)
	var wdc: Dictionary=world_at(w2,10.0)
	check(Mor.commission_block(w2.state,"galinheiro",wdc).contains("madeira"),"encomenda recusada sem madeira")
	gather(w2,8.0)
	check(Mor.commission_block(w2.state,"galinheiro",world_at(w2,22.0)).contains("trabalhando"),"fora do expediente o carpinteiro não aceita")
	var m_w: float=Campaign.qty(c2,"madeira")
	var money_w: int=int(c2.money)
	var cm: Dictionary=Mor.commission(w2.state,"galinheiro",wdc)
	check(cm.ok and c2.work!=null and str(c2.work.id)=="galinheiro" and w2.state.moradores.res.tobias.has("servico"),"encomenda: obra real iniciada e Tobias contratado: "+str(cm.message))
	check(Campaign.qty(c2,"madeira")<m_w and money_w-int(c2.money)==20,"madeira consumida e 20 moedas pagas")
	check(not Mor.commission(w2.state,"deposito",wdc).ok,"não aceita segunda encomenda enquanto há obra")
	Mor.step(w2.state,60.0*9.0,wdc)       # M16: moradores caminham a 1,26 m/s (antes 1,75): o carpinteiro leva mais tempo para chegar
	check(c2.work==null and c2.structures.galinheiro.state=="reparado","a obra encomendada termina sem o jogador ficar parado")
	balances(w2,"encomenda ao carpinteiro")
	# ---- Clara: needs animals; the diagnosis comes from the real welfare she inspected
	# negative control: with NO hen owned by the player the consultation must be refused (and nothing charged) — the check can never be skipped silently
	var wd_c: Dictionary=run_hours(w,5.0,4.5)     # next morning 9:30, Clara at work
	var m_c: int=int(c.money)
	var refused: Dictionary=Mor.request_service(w.state,"clara",wd_c)
	check(not refused.ok and str(refused.message).contains("animais") and int(c.money)==m_c,"sem galinhas a consulta é recusada e nada é cobrado: "+str(refused.message))
	var Fauna=load("res://scripts/sim/fauna_eco.gd")
	var hen: Dictionary=Fauna.spawn_hen(w.state.fauna,915.0,300.0)       # a real, player-owned hen (boundary input accounted by the ledger)
	hen.fedToday=0.0
	check(Mor._owned_hens(w.state)==1,"a galinha do jogador existe (obrigatório para o teste veterinário)")
	var q: Dictionary=Mor.request_service(w.state,"clara",wd_c)
	check(q.ok,"consulta da Clara: "+str(q.message))
	Mor.step(w.state,120.0,wd_c)
	var dg: String=str(st.res.clara.get("diagnostico",{}).get("texto",""))
	check(dg.contains("galinha") and dg.contains("cocho"),"diagnóstico reflete o estado real (galinha com fome e cocho vazio): "+dg)
	var found=false
	for e in Mor.pop_events(w.state):
		if str(e).begins_with("Clara:"):
			found=true
	check(found,"o diagnóstico chega ao jogador como evento")
	balances(w,"consulta veterinária")
	# ---- knowledge revision: a believed fact that is no longer true is dropped only when the place is seen again
	var h: Dictionary=st.res.helena
	h.know["galinheiro_reformado"]={"dia":1,"fonte":"tobias"}
	var wf: Dictionary=world_at(w,10.0)
	wf.fatos=[]
	h.on_map=true
	h.pos=Mor.node_pos("venda")
	Mor._perceive(h,wf)
	check(h.know.has("galinheiro_reformado"),"longe do galinheiro ela continua acreditando (sem onisciência)")
	h.pos=Mor.node_pos("galinheiro")
	Mor._perceive(h,wf)
	check(not h.know.has("galinheiro_reformado"),"ao ver o lugar ela revisa a crença falsa")
	# ---- consequences: friendship cools when neglected; memory opens consequence lines
	var tb: Dictionary=st.res.tobias
	tb.rel_player.value=5
	tb.rel_player.talks=3
	tb.rel_player.last_talk_day=int(w.state.farm.world.day)-10
	Mor.daily(w.state,int(w.state.farm.world.day))
	check(int(tb.rel_player.value)==4,"amizade esfria após 7 dias sem conversa")
	var said: Dictionary={}
	var wt: Dictionary=world_at(w,10.0)
	for i in range(12):
		wt.day=int(w.state.farm.world.day)+i*2
		said[Mor.talk(w.state,"helena",wt,float(i)/12.0).id]=true
	check(said.has("h_compras") or said.has("h_sumido"),"falas de consequência aparecem (memória de compras/ausência): %s" % str(said.keys()))
	balances(w,"fim")
	print("M08_SERVICOS ",JSON.stringify({"failures":failures.size()}))
	if failures.is_empty():
		print("M08_SERVICOS_OK")
	quit(0 if failures.is_empty() else 1)
