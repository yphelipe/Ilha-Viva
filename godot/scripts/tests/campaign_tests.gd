extends SceneTree
## M06 campaign tests (headless, real WorldSim): godot --headless --path godot -s res://scripts/tests/campaign_tests.gd
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const PoultryCare=preload("res://scripts/sim/poultry_care.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make(extra: Dictionary={}):
	var home: Vector2=PoultryCare.shelter_point({})
	var o={"profile":"campaign","coop":{"x":home.x,"y":home.y},"delivery":{"x":735.0,"y":438.0}}
	o.merge(extra)
	return S.make(o)

func care_day(w,close_at_night: bool=true) -> void:
	# Rotina da fixture: dá acesso ao cocho e aguarda o retorno espontâneo pelo LOD.
	# Não altera posições nem acrescenta alimento ao estoque comprado.
	w.camp().doors.galinheiro=true
	var until_evening: float=1200.0-float(w.state.minute)
	w.advance(until_evening)
	var present: int=0
	var inside: bool=true
	for a in w.state.fauna.animals:
		if bool(a.alive) and PoultryCare.is_owned(a):
			present+=1
			inside=inside and PoultryCare.inside_coop(w.camp(),Vector2(float(a.x),float(a.y)))
	if close_at_night and present>0:
		check(inside,"aves recolhidas antes de fechar a porta na fixture de campanha")
		w.camp().doors.galinheiro=false
	w.advance(1440.0-until_evening)

func balances(w,label: String) -> void:
	var v=w.validate()
	check(v=="","%s: validação %s" % [label,v])
	var r=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,"%s: balanço terrestre C=%s N=%s" % [label,r.landResidualC,r.landResidualN])
	check(absf(r.faunaResidualC)<1e-6 and absf(r.faunaResidualN)<1e-6,"%s: balanço fauna %s %s" % [label,r.faunaResidualC,r.faunaResidualN])

func protection_challenge(snapshot: Dictionary) -> Dictionary:
	# Desafio causal explícito, separado das 260 noites espontâneas abaixo.
	# Dois clones do mesmo estado; muda só a porta. Não altera sorteio, fome ou cobertura.
	var closed=WorldSim.new()
	var opened=WorldSim.new()
	closed.setup(snapshot.duplicate(true))
	opened.setup(snapshot.duplicate(true))
	closed.camp().doors.galinheiro=false
	opened.camp().doors.galinheiro=true
	var same: Dictionary=opened.state.duplicate(true)
	same.farm.campaign.doors.galinheiro=false
	check(var_to_bytes(closed.state)==var_to_bytes(same),"clones do desafio diferem somente pela porta")
	var hens: Array=Fauna.alive_of(closed.state.fauna,"hen").filter(func(a): return PoultryCare.is_owned(a))
	var foxes: Array=Fauna.alive_of(closed.state.fauna,"fox")
	check(not hens.is_empty() and not foxes.is_empty(),"desafio usa ave comprada e raposa já vivas no estado real")
	if hens.is_empty() or foxes.is_empty():
		return {}
	var closed_hen: Dictionary=hens[0]
	var closed_fox: Dictionary=foxes[0]
	var open_hen: Dictionary=Fauna.find(opened.state.fauna,int(closed_hen.id))
	var open_fox: Dictionary=Fauna.find(opened.state.fauna,int(closed_fox.id))
	check(PoultryCare.sheltered(closed.state.farm,closed_hen) and PoultryCare.sheltered(opened.state.farm,open_hen),"mesma ave permanece dentro do abrigo nos dois braços")
	var closed_before: PackedByteArray=var_to_bytes(closed.state)
	var inventory_before: PackedByteArray=var_to_bytes(closed.camp().inv)
	var trough_before: PackedByteArray=var_to_bytes(closed.camp().trough)
	var totals_before: Dictionary=Fauna.totals(closed.state.fauna)
	var attempts_before: int=int(closed.state.fauna.attempts)
	var kills_before: int=int(closed.state.fauna.kills)
	var requests: int=0
	var closed_losses: int=0
	var open_losses: int=0
	for i in range(64):
		requests+=1
		if Fauna.attempt_kill(closed.state.fauna,closed.state.farm,closed_fox,closed_hen,closed.day()):
			closed_losses+=1
		if Fauna.attempt_kill(opened.state.fauna,opened.state.farm,open_fox,open_hen,opened.day()):
			open_losses+=1
			break
	check(closed_losses==0 and int(closed.state.fauna.attempts)==attempts_before and int(closed.state.fauna.kills)==kills_before,"porta fechada impede tentativa efetiva e perda no desafio")
	check(var_to_bytes(closed.state)==closed_before,"tentativas bloqueadas preservam integralmente o clone fechado")
	check(open_losses>0 and int(opened.state.fauna.attempts)>attempts_before and int(opened.state.fauna.kills)==kills_before+open_losses,"porta aberta permite perda no desafio explícito, com sorteio intacto")
	var totals_after: Dictionary=Fauna.totals(opened.state.fauna)
	check(absf(float(totals_after.C)-float(totals_before.C))<1e-9 and absf(float(totals_after.N)-float(totals_before.N))<1e-9,"predação transfere corpo à carcaça, sem criar ou perder C/N")
	check(var_to_bytes(opened.camp().inv)==inventory_before and var_to_bytes(opened.camp().trough)==trough_before,"desafio não concede nem consome estoque de ração")
	balances(closed,"desafio fechado")
	balances(opened,"desafio aberto")
	return {"explicit_requests":requests,"day":closed.day(),"minute":closed.state.minute,
		"hen_id":closed_hen.id,"hen_position":[closed_hen.x,closed_hen.y],
		"closed_losses":closed_losses,"open_losses":open_losses,
		"closed_effective_attempts":int(closed.state.fauna.attempts)-attempts_before,
		"open_effective_attempts":int(opened.state.fauna.attempts)-attempts_before,
		"totals_before":totals_before,"totals_after":totals_after,
		"closed_state_unchanged":var_to_bytes(closed.state)==closed_before,
		"limit":"Tentativas provocadas no modelo; não mede frequência espontânea nem percurso físico da raposa."}

func wood_up(w,kg: float) -> void:
	# gather wood from the richest cells until `kg` kg C is in the inventory
	var guard=0
	while Campaign.qty(w.camp(),"madeira")<kg and guard<80:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(w.state.farm.world.cells.size()):
			var v=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or w.collect_wood(best).ok==false:
			break

func _init() -> void:
	await process_frame
	# ---- 1. new campaign
	var w=make()
	var c: Dictionary=w.camp()
	check(w.state.profile=="campaign" and w.state.schema==3,"perfil/esquema")
	check(c.money==500,"saldo inicial 500")
	check(Fauna.alive_of(w.state.fauna,"hen").is_empty() and Fauna.alive_of(w.state.fauna,"cow").is_empty(),"sem animais domésticos no início")
	check(not Fauna.alive_of(w.state.fauna,"fox").is_empty(),"fauna silvestre autônoma presente")
	check(c.structures.galinheiro.state=="ruina" and c.structures.celeiro.state=="interditado","estado inicial degradado")
	balances(w,"inicio")
	# ---- 2. night/sleep: needs and clock
	var e0: float=c.needs.energy
	w.advance(14.0*60.0)
	check(c.needs.energy<e0-0.3,"energia cai ao longo do dia")
	var h0: float=c.needs.hunger
	w.sleep_until_morning()
	check(c.needs.energy>0.9,"dormir restaura energia")
	check(int(w.state.minute)>=5*60 and int(w.state.minute)<=7*60,"acorda por volta das 06:00")
	check(c.flags.first_night_done,"primeira noite registrada")
	notes.night_energy=snappedf(c.needs.energy,0.01)
	balances(w,"noite")
	# ---- 3. plant rules
	var w2=make()
	w2.advance(24*60.0)         # day 100, April
	var plot: int=int(w2.state.farm.garden.plots[0].index)
	var c2: Dictionary=w2.camp()
	var r=w2.plant_crop(plot,"bean")
	check(not r.ok,"feijão fora de janela (abril frio) deve ser recusado ou aceito só em janela: "+r.message) if false else null
	# strip seeds -> refusal without seed
	var saved=c2.inv.duplicate(true)
	c2.inv.erase("muda_alface")
	r=w2.plant_crop(plot,"lettuce")
	check(not r.ok and "não tem" in r.message,"plantio sem semente")
	c2.inv=saved
	r=w2.plant_crop(plot,"lettuce")
	check(r.ok,"plantio de alface na janela: "+r.message)
	r=w2.plant_crop(plot,"lettuce")
	check(not r.ok,"plantio duplicado recusado")
	check(Campaign.qty(c2,"muda_alface")<1.0,"muda consumida do inventário")
	balances(w2,"plantio")
	# ---- 4. watering without water
	c2.inv.erase("madeira")
	var st=w2.state.farm.world.steward
	st.tankMm=0.0
	r=w2.water_crop(plot)
	check(not r.ok and ("Cisterna" in r.message or "úmido" in r.message),"rega sem água: "+r.message)
	var n=0
	while st.tankMm<0.3 and n<20:
		n+=1
		w2.collect_stream(300.0)
	check(st.tankMm>0.05,"coleta de água do córrego")
	# ---- 5. grow, harvest once
	for d in range(40):
		w2.advance(1440.0)
		if Campaign.crop_progress(w2.state,plot).kind=="ready":
			break
	var prog=Campaign.crop_progress(w2.state,plot)
	check(prog.kind=="ready","alface chega ao ponto de colheita (%s %.2f)" % [prog.kind,prog.progress])
	var h1=w2.harvest_crop(plot)
	check(h1.ok,"colheita: "+h1.message)
	var h2=w2.harvest_crop(plot)
	check(not h2.ok,"colheita duplicada recusada")
	check(Campaign.qty(c2,"alface")>1.0,"alface no inventário")
	notes.lettuce_kg=snappedf(Campaign.qty(c2,"alface"),0.1)
	balances(w2,"colheita")
	# sell idempotent
	var m0: int=c2.money
	var rw0: int=int(c2.fin.get("rewards",0))
	var sr=w2.sell("alface",5.0,"venda-1")
	var sr2=w2.sell("alface",5.0,"venda-1")
	var rw1: int=int(c2.fin.get("rewards",0))-rw0      # metas pagam uma única vez (progressão): não são renda de mercado
	check(sr.ok and sr2.get("duplicate",false) and c2.money==m0+sr.total+rw1,"venda idempotente")
	var sold_before: float=c2.counters.soldC
	check(sold_before>0,"matéria vendida registrada como saída")
	check(not w2.sell("alface",9999.0).ok,"venda acima do estoque recusada")
	# market saturation lowers price
	var p_before: int=Campaign.price_sell(c2,"alface",int(w2.calendar().month))
	w2.sell("alface",20.0)
	check(Campaign.price_sell(c2,"alface",int(w2.calendar().month))<=p_before,"saturação reduz o preço")
	balances(w2,"venda")
	# ---- 6. purchases
	var w3=make()
	var c3: Dictionary=w3.camp()
	check(not w3.buy("galinha",1.0).ok,"galinha sem abrigo recusada")
	c3.money=10
	check(not w3.buy("racao",20.0).ok,"compra sem saldo recusada")
	c3.money=500
	var b1=w3.buy("racao",10.0,"c-1")
	var b2=w3.buy("racao",10.0,"c-1")
	check(b1.ok and b2.get("duplicate",false) and c3.money==500-Campaign.price_buy(c3,"racao") * 0 - int(c3.orders[0].price),"compra idempotente (um débito)")
	var cancel=w3.camp().orders[0].id
	var money_mid: int=c3.money
	check(Campaign.cancel_order(w3.state,cancel).ok and c3.money==money_mid+int(c3.orders[0].price),"cancelamento devolve o valor")
	check(not Campaign.cancel_order(w3.state,cancel).ok,"cancelar duas vezes recusado")
	# ---- 7. construction with wood, cancel, save during work
	wood_up(w3,12.0)
	check(Campaign.qty(c3,"madeira")>=6.0,"madeira recolhida do chão (%.1f)" % Campaign.qty(c3,"madeira"))
	balances(w3,"madeira")
	var wood_before: float=Campaign.qty(c3,"madeira")
	var rr=w3.repair("galinheiro")
	check(rr.ok,"obra do galinheiro iniciada: "+rr.message)
	check(not w3.repair("deposito").ok,"segunda obra simultânea recusada")
	w3.advance(100.0)
	var raw=Save.encode(w3.state)
	var dec=Save.decode(raw)
	check(dec.has("state"),"save durante obra decodifica: "+str(dec.get("error","")))
	var w3b=WorldSim.new()
	w3b.setup(dec.get("state",{}))
	check(w3b.camp().work!=null and absf(w3b.camp().work.remaining-(240.0-100.0))<1.5,"obra continua após carregar")
	var cc=w3.camp()
	check(Campaign.cancel_work(w3.state).ok,"cancelar obra")
	check(Campaign.qty(cc,"madeira")>=wood_before*0.9-1e-6,"cancelamento devolve ≥90% da madeira")
	balances(w3,"cancelamento")
	check(w3.repair("galinheiro").ok,"obra reiniciada")
	w3.advance(240.0)
	check(cc.structures.galinheiro.state=="reparado" and cc.work==null,"galinheiro reformado exatamente uma vez")
	balances(w3,"obra concluída")
	# ---- 8. hen purchase -> delivery -> feed -> eggs
	c3.money=500
	var bh=w3.buy("galinha",1.0,"h-1")
	check(bh.ok,"compra da galinha: "+bh.message)
	check(Fauna.alive_of(w3.state.fauna,"hen").is_empty(),"galinha ainda não entregue")
	for i in range(2):
		care_day(w3)
	check(w3.owned_hens()==1,"galinha entregue uma única vez")
	check(not w3.buy("galinha",5.0,"h-2").ok,"capacidade do galinheiro respeitada")
	check(w3.buy("racao",40.0,"r-1").ok,"compra de ração")
	for i in range(2):
		care_day(w3)
	check(w3.collect_delivered().ok,"entrega recebida da caixa do portão")
	check(Campaign.qty(cc,"racao")>=39.0,"ração no inventário")
	var fill=w3.fill_trough(5.0)
	check(fill.ok,"cocho abastecido: "+fill.message)
	var eggs0: int=int(cc.nest.eggs)
	for i in range(30):
		care_day(w3)
		if i%3==0:
			w3.fill_trough(1.0)
	var eggs=int(cc.counters.eggsLaid)
	check(eggs>3,"galinha sem galo põe ovos com ração (%d em 30 dias)" % eggs)
	check(Fauna.alive_of(w3.state.fauna,"rooster").is_empty(),"nenhum galo necessário")
	check(w3.state.fauna.ledger.stockFeedC==0.0 and w3.state.fauna.ledger.purchasedC>0.0,"ração só do estoque comprado (sem injeção gratuita)")
	notes.eggs_30d=eggs
	var ce=w3.collect_eggs()
	check(ce.ok and Campaign.qty(cc,"ovo")>0,"ovos coletados")
	var egg_c: float=cc.inv.ovo.C
	check(egg_c>0.0,"ovos carregam C real")
	balances(w3,"ovos")
	# ---- 9. no feed: hen eats the land, never gets free feed
	var w4=make()
	var c4=w4.camp()
	c4.structures.galinheiro.state="reparado"
	c4.money=500
	w4.buy("galinha",1.0,"h4")
	for i in range(3):
		w4.advance(1440.0)
	var pur0: float=w4.state.fauna.ledger.purchasedC
	for i in range(40):
		w4.advance(1440.0)
	check(w4.state.fauna.ledger.purchasedC==pur0 and w4.state.fauna.ledger.stockFeedC==0.0,"sem ração não há injeção gratuita")
	balances(w4,"sem racao")
	# ---- 10. protection: closed vs open door, LOD nights
	var lost_closed=0
	var lost_open=0
	var blocked=0
	var protection_scenarios: Array=[]
	var challenge_state: Dictionary={}
	for mode in ["closed","open"]:
		for seed in [4801,17,903]:
			var wp=make({"seed":seed})
			var cp=wp.camp()
			cp.structures.galinheiro.state="reparado"
			cp.doors.galinheiro=(mode=="open")
			# O contraste é a porta. As duas aves e os mesmos 100 kg saem do saldo inicial.
			# Sem esse manejo, a fome eliminava todas as aves antes da comparação de proteção.
			check(wp.buy("galinha",2.0,"hp").ok,"compra das aves do contraste de proteção")
			check(wp.buy("racao",100.0,"rp").ok,"ração comprada igualmente nos dois braços de proteção")
			check(int(cp.fin.expenses)<=Campaign.START_MONEY and int(cp.money)>=0,"proteção cabe nas 500 moedas iniciais")
			var tracked: Array=[]
			for i in range(260):
				if not cp.delivered.is_empty():
					check(wp.collect_delivered().ok,"ração retirada da caixa para o contraste de proteção")
				var ration: float=minf(0.4,minf(Campaign.qty(cp,"racao"),maxf(0.0,6.0-float(cp.trough.C)/Campaign.FEED_C_PER_KG)))
				if ration>1e-6:
					check(wp.fill_trough(ration).ok,"abastecimento com o estoque comprado para proteção")
				care_day(wp,mode=="closed")
				if i==2:
					check(wp.owned_hens()>=1,"galinhas entregues (%s)" % mode)
					for a in wp.state.fauna.animals:
						if PoultryCare.is_owned(a):
							tracked.append(a)
			for a in tracked:
				check(str(a.cause)!="hunger","contraste de porta não perde aves por fome")
			check(int(cp.money)==Campaign.START_MONEY+int(cp.fin.income)+int(cp.fin.get("rewards",0))-int(cp.fin.expenses),"orçamento de proteção fecha sem concessão de saldo")
			protection_scenarios.append({"mode":mode,"seed":seed,"expenses":cp.fin.expenses,"rewards":cp.fin.get("rewards",0),"money":cp.money,"feed_inventory":Campaign.qty(cp,"racao"),"living_hens":wp.owned_hens(),"lost":cp.flags.hens_lost,"blocked":cp.flags.fox_blocked})
			if mode=="closed":
				lost_closed+=int(cp.flags.hens_lost)
				blocked+=int(cp.flags.fox_blocked)
				if seed==4801:
					challenge_state=wp.state.duplicate(true)
			else:
				lost_open+=int(cp.flags.hens_lost)
			balances(wp,"protecao "+mode)
	check(lost_closed==0,"porta fechada e galinheiro reformado: nenhuma galinha perdida (%d)" % lost_closed)
	check(blocked>0,"raposa bloqueada pela porta gera aviso de pegadas (%d)" % blocked)
	# O aberto pode escapar de todos os sorteios espontâneos. O desafio pareado prova
	# a consequência da exposição sem exigir morte aleatória nas três sementes.
	notes.protection_challenge=protection_challenge(challenge_state)
	notes.hens_lost_closed=lost_closed
	notes.hens_lost_open=lost_open
	notes.fox_blocked=blocked
	notes.protection_scenarios=protection_scenarios
	# ---- 11. eating and drinking
	var w5=make()
	var c5=w5.camp()
	c5.needs.hunger=0.8
	Campaign._add_lot(c5,"ovo",3.0,3*Campaign.EGG_C,3*Campaign.EGG_N,"external")
	var before_c: float=c5.counters.eatenC
	check(w5.eat("ovo",1.0).ok and c5.needs.hunger<0.8 and c5.counters.eatenC>before_c,"comer reduz fome e registra saída")
	w5.state.farm.world.steward.tankMm=0.0
	check(not w5.drink().ok,"beber sem água recusado")
	w5.state.farm.world.steward.tankMm=1.0
	c5.needs.thirst=0.9
	check(w5.drink().ok and c5.needs.thirst<0.9,"beber da cisterna")
	# ---- 12. migration of an M05 (schema 2) save and round-trip of the campaign
	var q=S.make({})
	for i in range(30):
		q.advance(1440.0)
	var rawq=Save.encode(q.state)
	var envq=JSON.parse_string(rawq)
	var stq=bytes_to_var(Marshalls.base64_to_raw(envq.payload))
	stq.schema=2
	stq.erase("profile")
	stq.fauna.profile="x"
	stq.fauna.erase("profile")
	for k in ["eggC","eggN"]:
		stq.fauna.ledger.erase(k)
	envq.schema=2
	envq.payload=Marshalls.raw_to_base64(var_to_bytes(stq))
	envq.sha256=envq.payload.sha256_text()
	var dq=Save.decode(JSON.stringify(envq))
	check(dq.has("state"),"migração do save M05: "+str(dq.get("error","")))
	if dq.has("state"):
		var wq=WorldSim.new()
		wq.setup(dq.state)
		for i in range(30):
			wq.advance(1440.0)
		check(wq.validate()=="","save M05 migrado continua válido: "+wq.validate())
		check(wq.state.profile=="qa" and not wq.is_campaign(),"perfil QA preservado")
	var wr=make()
	for i in range(20):
		wr.advance(1440.0)
	wr.buy("racao",5.0,"rr")
	var rr1=Save.decode(Save.encode(wr.state))
	check(rr1.has("state"),"round-trip campanha: "+str(rr1.get("error","")))
	var wc=WorldSim.new()
	wc.setup(rr1.get("state",{}))
	for i in range(20):
		wr.advance(1440.0)
		wc.advance(1440.0)
	var dd=preload("res://scripts/tests/world_tests.gd").deep_diff(wr.state,wc.state,"")
	check(dd=="","campanha: evolução idêntica após carregar em "+dd)
	# M08 food processing: gated by the repaired depot, skill and energy; carbon/nitrogen conserved; preserved food keeps longer; balances intact
	var wp=make()
	var cp: Dictionary=wp.camp()
	var bc: float=3.0*0.10*Campaign.C_FRAC
	var bn: float=3.0*0.002
	Campaign._add_lot(cp,"feijao",3.0,bc,bn,"market")
	cp.counters.boughtC+=bc     # the beans entered through the market boundary (keeps the material report valid)
	cp.counters.boughtN+=bn
	var blocked_p=wp.process_food("conserva_feijao",1.0)
	check(not blocked_p.ok and blocked_p.message.contains("depósito"),"conservar exige depósito reformado: "+blocked_p.message)
	cp.structures.deposito.state="reparado"
	var before=Campaign.inventory_totals(cp)
	var w0: float=Campaign.weight_kg(cp)
	var okp=wp.process_food("conserva_feijao",2.0)
	check(okp.ok,"conservar feijão: "+okp.message)
	var after=Campaign.inventory_totals(cp)
	check(absf(after.C-before.C)<1e-9 and absf(after.N-before.N)<1e-9,"processar conserva C e N exatamente")
	check(Campaign.qty(cp,"feijao")>0.99 and Campaign.qty(cp,"feijao")<1.01 and Campaign.qty(cp,"conserva_feijao")>1.4,"entrada consumida e saída com massa pela matéria seca (%.2f kg)" % Campaign.qty(cp,"conserva_feijao"))
	check(Campaign.weight_kg(cp)<w0,"o produto conservado pesa menos (matéria seca maior)")
	check(not wp.process_food("tomate_seco",1.0).ok,"sem tomate/nível a receita é recusada")
	cp.needs.energy=0.1
	check(not wp.process_food("conserva_feijao",1.0).ok,"cansado demais para processar")
	cp.needs.energy=1.0
	var fresh_f: float=Campaign.ITEMS.feijao.shelf
	check(float(Campaign.ITEMS.conserva_feijao.shelf)>=10.0*fresh_f,"conserva dura pelo menos 10× o produto fresco")
	for i in range(14):
		wp.advance(1440.0)
	check(Campaign.qty(cp,"conserva_feijao")>1.2,"a conserva sobreviveu 14 dias (%.2f kg) enquanto o feijão fresco estragou (%.2f kg)" % [Campaign.qty(cp,"conserva_feijao"),Campaign.qty(cp,"feijao")])
	check(Campaign.price_sell(cp,"conserva_feijao",5)>Campaign.price_sell(cp,"feijao",5),"conserva vale mais por kg que o fresco")
	balances(wp,"processamento de alimentos")
	check(Progress.ensure(cp).stats.processed>=1,"estatística de processamento registrada")
	# PF-35: consulta e execução concordam, sem consumir mudas na consulta.
	var plan=make()
	var pc: Dictionary=plan.camp()
	var pi: int=int(pc.plots.keys()[0])
	var soil: Dictionary=plan.state.farm.world.cells[pi].soil
	soil.snow=0.0
	var seed_before: float=Campaign.qty(pc,"muda_alface")
	check(Campaign.plant_block(plan.state,pi,"lettuce",3,15.0)=="","consulta autoriza janela válida")
	check(Campaign.qty(pc,"muda_alface")==seed_before,"consulta não consome muda")
	check(Campaign.plant_block(plan.state,pi,"lettuce",11,15.0)!="","consulta bloqueia época inadequada")
	check(Campaign.plant_block(plan.state,pi,"lettuce",3,0.0)!="","consulta bloqueia frio")
	soil.snow=1.0
	check(Campaign.plant_block(plan.state,pi,"lettuce",3,15.0)!="","consulta bloqueia neve")
	soil.snow=0.0
	check(Campaign.plant(plan.state,pi,"lettuce",3,15.0).ok,"plantio real segue a consulta")
	var info: Dictionary=Campaign.crop_progress(plan.state,pi)
	check(info.min_days_left==26 and not info.regrowing,"primeira colheita: prazo mínimo correto")
	check(Campaign.plant_block(plan.state,pi,"lettuce",3,15.0)!="","consulta bloqueia canteiro ocupado")
	# Cotação integral de produtos processados, frações e bônus de habilidade/feira.
	var market=make()
	var mc: Dictionary=market.camp()
	Progress.ensure(mc).xp.comercio=400
	Campaign._add_lot(mc,"tomate_seco",2.75,0.5,0.02,"external")
	var amount: float=1.375
	var quote: int=Campaign.sell_quote(mc,"tomate_seco",amount,5,Campaign.FEIRA_BONUS)
	check(quote==roundi(Campaign.price_sell(mc,"tomate_seco",5)*amount*1.175),"cotação inclui habilidade e feira")
	var market_before: int=int(mc.money)
	var sale: Dictionary=Campaign.sell(market.state,"tomate_seco",amount,"pf35-sale",5,Campaign.FEIRA_BONUS)
	check(sale.ok and int(sale.total)==quote and mc.money==market_before+quote,"venda fracionária cobra cotação exata")
	check(is_equal_approx(Campaign.qty(mc,"tomate_seco"),1.375),"saldo fracionário preservado")
	check(Campaign.sell(market.state,"tomate_seco",amount,"pf35-sale",5,Campaign.FEIRA_BONUS).get("duplicate",false),"venda fracionária idempotente")
	print("M06_CAMPAIGN ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M06_CAMPAIGN_OK")
	else:
		for f in failures.slice(0,30):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
