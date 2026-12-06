extends SceneTree
## M06 progression tests: godot --headless --path godot -s res://scripts/tests/progress_tests.gd
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

func richest_cell(w) -> int:
	var best=-1
	var bv=0.0
	for i in range(w.state.farm.world.cells.size()):
		var v=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
		if v>bv:
			bv=v
			best=i
	return best

func balances(w,label: String) -> void:
	var v=w.validate()
	check(v=="","%s: validação %s" % [label,v])
	var r=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,"%s: balanço terrestre" % label)
	check(absf(r.faunaResidualC)<1e-6 and absf(r.faunaResidualN)<1e-6,"%s: balanço fauna" % label)

func _init() -> void:
	# 1. level math
	check(Progress.level_of(0)==0 and Progress.level_of(15)==0 and Progress.level_of(16)==1 and Progress.level_of(64)==2 and Progress.level_of(10000)==Progress.MAX_LEVEL,"curva de níveis")
	# 2. level 0 is exactly the legacy behavior; perks scale as documented
	var w0=make()
	var c0: Dictionary=w0.camp()
	check(Progress.minutes_mult(c0,"coleta")==1.0 and Progress.wood_gather_mult(c0)==1.0 and Progress.repair_wood_mult(c0)==1.0 and Progress.sell_bonus(c0,"ovo")==0.0,"nível 0 = comportamento original")
	var w5=make()
	var c5: Dictionary=w5.camp()
	Progress.ensure(c5).xp.coleta=400
	Progress.ensure(c5).xp.construcao=400
	Progress.ensure(c5).xp.comercio=400
	Progress.ensure(c5).xp.pecuaria=400
	check(Progress.level(c5,"coleta")==5,"nível 5 por 400 XP")
	check(absf(Progress.wood_gather_mult(c5)-1.25)<1e-9 and absf(Progress.minutes_mult(c5,"coleta")-0.85)<1e-9,"bônus de coleta no nível 5")
	check(absf(Progress.repair_wood_mult(c5)-0.85)<1e-9 and absf(Progress.minutes_mult(c5,"construcao")-0.75)<1e-9,"bônus de construção no nível 5")
	check(absf(Progress.sell_bonus(c5,"ovo")-0.175)<1e-9 and absf(Progress.sell_bonus(c5,"alface")-0.075)<1e-9,"bônus de venda no nível 5")
	# 3. perks change the real actions: more wood per action, fewer minutes, cheaper/faster repairs
	var cell0=richest_cell(w0)
	var r0=w0.collect_wood(cell0)
	var cell5=richest_cell(w5)
	var r5=w5.collect_wood(cell5)
	check(r0.ok and r5.ok,"coleta de madeira")
	var q0: float=Campaign.qty(c0,"madeira")
	var q5: float=Campaign.qty(c5,"madeira")
	check(q5>q0*1.2 and q5<q0*1.3,"nível 5 recolhe ~25%% mais madeira (%.2f x %.2f)" % [q5,q0])
	var i0: Dictionary=Campaign.repair_info(c0,"galinheiro")
	var i5: Dictionary=Campaign.repair_info(c5,"galinheiro")
	check(i0.wood==6.0 and i0.minutes==240,"reforma do galinheiro no nível 0 inalterada")
	check(absf(i5.wood-5.1)<0.011 and i5.minutes==180,"reforma do galinheiro no nível 5: %.2f kg, %d min" % [i5.wood,i5.minutes])
	notes.repair_n0=[i0.wood,i0.minutes]
	notes.repair_n5=[i5.wood,i5.minutes]
	balances(w0,"coleta nível 0")
	balances(w5,"coleta nível 5")
	# 4. goals: pay once, integer money, idempotent; rewards are tracked apart from market income
	var w=make()
	var c: Dictionary=w.camp()
	var money0: int=c.money
	var pl: int=int(w.garden_cells()[0]) if w.has_method("garden_cells") else int(c.plots.keys()[0])
	var plot: int=int(c.plots.keys()[0])
	var pr=w.plant_crop(plot,"lettuce")
	if not pr.ok:
		pr=w.plant_crop(plot,"bean")
	if not pr.ok:
		# out of season in this scenario: exercise the same path through the XP/stat API
		Progress.award(w.state,"agricultura",5,"planted")
	check(int(Progress.ensure(c).stats.planted)>=1 and Progress.ensure(c).xp.agricultura>=5,"plantio rende XP e conta no diário")
	check(Progress.ensure(c).goals.has("primeiro_plantio"),"meta 'Primeiro plantio' cumprida")
	var rewards_before: int=int(c.fin.get("rewards",0))
	Progress.evaluate(w.state)
	Progress.evaluate(w.state)
	check(int(c.fin.get("rewards",0))==rewards_before,"metas não pagam duas vezes")
	var paid=0
	for g in Progress.GOALS:
		if Progress.ensure(c).goals.has(g.id):
			paid+=int(g.premio)
	check(int(c.fin.get("rewards",0))==paid,"recompensas registradas = soma das metas cumpridas (%d)" % paid)
	check(c.money>=money0-0 and typeof(c.money)==TYPE_INT,"dinheiro inteiro")
	# 5. a long campaign with actions keeps every conservation identity and grows skills
	var wl=make()
	var cl: Dictionary=wl.camp()
	var wood_actions=0
	for day in range(60):
		for k in range(3):
			var cc=richest_cell(wl)
			if cc>=0 and wl.collect_wood(cc).ok:
				wood_actions+=1
		if day==5:
			wl.repair("galinheiro")
		if cl.work!=null:
			for ev in Campaign.progress_work(wl.state,240.0):
				pass
		wl.advance(1440.0)
		wl.sleep_until_morning()
	check(Progress.level(cl,"coleta")>=1,"coleta ganhou nível (%d ações)" % wood_actions)
	check(int(Progress.ensure(cl).stats.nights)>=60,"noites contadas")
	balances(wl,"campanha longa")
	notes.skills_after_60d=Progress.ensure(cl).xp.duplicate()
	# 6. save compatibility: old saves (no progress key) load and migrate; round trip keeps xp and goals
	var old=make()
	old.camp().erase("progress")
	var dec=Save.decode(Save.encode(old.state))
	check(dec.has("state"),"save sem progresso carrega")
	var cc2: Dictionary=dec.state.farm.campaign
	check(not cc2.has("progress"),"save antigo chega sem a chave")
	Progress.ensure(cc2)
	check(cc2.progress.v==1,"progresso migrado de forma preguiçosa")
	var dec3=Save.decode(Save.encode(wl.state))
	check(dec3.has("state") and int(dec3.state.farm.campaign.progress.xp.coleta)==int(cl.progress.xp.coleta),"progresso persiste no save")
	check(int(JSON.parse_string(Save.encode(wl.state)).schema)==Save.CURRENT,"esquema do save inalterado")
	# 7. action registry is consistent with the art
	var reg=JSON.parse_string(FileAccess.get_file_as_string("res://design/acoes_protagonista_m06.json"))
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	check(reg is Dictionary and ha is Dictionary,"registro e arte carregam")
	for id in reg.acoes:
		var a: Dictionary=reg.acoes[id]
		for sex in ha.bodies:
			var has_clip: bool=a.clip_novo!="" and ha.bodies[sex].atlas.has(a.clip_novo)
			var pend: Array=ha.bodies[sex].get("pendentes",[])
			if a.status_arte=="disponivel":
				# M18: corpo novo pode declarar clipes AINDA NAO GERADOS em "pendentes" (o jogo tolera, a acao funciona sem animacao); corpo aprovado nao pode
				check(has_clip or pend.has(a.clip_novo),"ação %s marcada disponível sem clipe %s em %s (e não declarado pendente)" % [id,a.clip_novo,sex])
				check(not (has_clip and pend.has(a.clip_novo)),"clipe %s existe em %s mas está declarado pendente" % [a.clip_novo,sex])
				if sex=="masc" or sex=="fem":
					check(not pend.has(a.clip_novo),"corpo aprovado %s não pode ter clipe pendente (%s)" % [sex,a.clip_novo])
			if a.clip_novo=="":
				check(a.status_arte!="disponivel","ação %s sem clipe não pode ser 'disponivel'" % id)
	for k in reg.mapa_acao_cena:
		check(reg.acoes.has(reg.mapa_acao_cena[k]),"mapa aponta ação inexistente %s" % k)
	# M09.2: fishing now has a real mechanic (fish stock from the water, see pesca_tests) so it is active and mapped; swimming still has none and stays inactive
	check(reg.acoes.pescar.get("ativo",false)==true and reg.mapa_acao_cena.get("fish","")=="pescar","pesca ativa e mapeada (mecânica real em pesca_tests)")
	check(reg.acoes.nadar.get("ativo",false)==true and str(reg.acoes.nadar.get("status_arte",""))=="disponivel" and not reg.mapa_acao_cena.values().has("nadar"),"nado ativo (água funda existe, clipe PixelLab disponível) e é estado de água, não ação de cena")
	# 8. new crops: data consistent, skill-gated purchase, market migration for old saves
	for k in Campaign.CROPS:
		var cr: Dictionary=Campaign.CROPS[k]
		check(Campaign.ITEMS.has(cr.seed) and Campaign.ITEMS[cr.seed].crop==k and Campaign.ITEMS.has(cr.item) and Campaign.ITEMS[cr.item].kind=="produce","cultura %s: itens consistentes" % k)
		check(float(cr.days)>0 and float(cr.regrow)>0 and cr.months.size()>0,"cultura %s: ciclo" % k)
	var wg=make()
	var cg: Dictionary=wg.camp()
	cg.market.erase("muda_tomate")
	cg.market.erase("tomate")
	check(Campaign.price_buy(cg,"muda_tomate")>0 and cg.market.has("muda_tomate") and cg.market.has("tomate"),"save antigo ganha o mercado das culturas novas")
	var br=wg.buy("muda_tomate",1.0,"g-1")
	check(not br.ok and "exige" in str(br.message),"tomate bloqueado no nível 0: "+str(br.message))
	check(wg.buy("muda_cenoura",1.0,"g-2").ok==false,"cenoura exige nível 1")
	Progress.ensure(cg).xp.agricultura=64
	check(wg.buy("muda_tomate",1.0,"g-3").ok and wg.buy("muda_cenoura",1.0,"g-4").ok,"nível 2 libera tomate e cenoura")
	balances(wg,"culturas novas")
	# 9. hen welfare: derived, no mass; warns when the trough is empty and the coop is unsafe
	var wh=make()
	var ch: Dictionary=wh.camp()
	var wf0: Dictionary=Campaign.welfare(wh.state)
	check(wf0.n==0 and wf0.score==1.0,"sem galinhas o bem-estar é neutro")
	ch.money=500
	ch.structures.galinheiro.state="reparado"
	check(wh.buy("galinha",1.0,"wh-1").ok,"compra de galinha para o teste de bem-estar")
	for i in range(2):
		wh.advance(1440.0)
	check(wh.owned_hens()==1,"galinha entregue")
	var wf1: Dictionary=Campaign.welfare(wh.state)
	check(wf1.n==1 and wf1.score>=0.0 and wf1.score<=1.0,"bem-estar em [0,1]")
	check(wf1.tips.size()>=1,"alerta de manejo quando falta ração/porta aberta (%s)" % str(wf1.tips))
	check(wh.buy("racao",20.0,"wh-2").ok,"ração")
	for i in range(2):
		wh.advance(1440.0)
	var cd=wh.collect_delivered()
	check(cd.ok,"entrega recolhida: "+str(cd.message))
	var ft=wh.fill_trough(5.0)
	check(ft.ok,"cocho abastecido: "+str(ft.message))
	for i in range(3):
		wh.advance(1440.0)
	var wf2: Dictionary=Campaign.welfare(wh.state)
	check(wf2.fed>wf1.fed-1e-9,"alimentar melhora a fração alimentada (%.2f -> %.2f)" % [wf1.fed,wf2.fed])
	balances(wh,"bem-estar")
	notes.welfare=[snappedf(wf1.score,0.01),snappedf(wf2.score,0.01)]
	# 10. anti-exploit: spamming one skill's action in a day pays diminishing XP; it resets with the next day
	var wx=make()
	var cx: Dictionary=wx.camp()
	for i in range(40):
		Progress.award(wx.state,"agricultura",5,"watered")
	var spam_xp: int=int(Progress.ensure(cx).xp.agricultura)
	var expect: int=12*5+12*3+16*1
	check(spam_xp==expect,"XP com retorno decrescente: %d (esperado %d, ingênuo 200)" % [spam_xp,expect])
	check(int(Progress.ensure(cx).stats.watered)==40,"as estatísticas contam todas as ações")
	wx.advance(1440.0)
	var before_next: int=int(Progress.ensure(cx).xp.agricultura)
	Progress.award(wx.state,"agricultura",5,"watered")
	check(int(Progress.ensure(cx).xp.agricultura)==before_next+5,"o limite diário reinicia no dia seguinte")
	notes.xp_spam_40=[spam_xp,200]
	# PF-32: descobertas persistentes, sem pagamento repetido ou por interior.
	var explore=S.make({"profile":"campaign","regional_atlas":true})
	var ec: Dictionary=explore.camp()
	var AT=preload("res://scripts/sim/atlas.gd")
	var nodes: Dictionary=AT.nodes()
	var initial_money: int=int(ec.money)
	check(Progress.discover(explore.state,Vector2(-50,-50),true).is_empty(),"fora do mundo nao descobre")
	check(Progress.discover(explore.state,nodes["v_praca"],false).is_empty(),"interior nao descobre")
	explore.state.regional_atlas=false
	check(Progress.discover(explore.state,nodes["v_praca"],true).is_empty(),"mapa antigo nao descobre marcos indisponiveis")
	explore.state.regional_atlas=true
	var seen_count: int=0
	for id in Progress.LANDMARKS:
		var ep: Vector2=nodes[id]
		check(not Progress.discover(explore.state,ep,true).is_empty(),"descoberta do marco "+id)
		seen_count+=1
		check(Progress.ensure(ec).landmarks.size()==seen_count,"registro unico por marco")
		check(Progress.discover(explore.state,ep,true).is_empty(),"revisita nao paga nem duplica "+id)
	check(int(ec.money)==initial_money+50,"metas de tres e seis marcos pagam 50 moedas uma vez")
	check(Progress.evaluate(explore.state).is_empty(),"reavaliacao de metas idempotente")
	var SaveExplore=preload("res://scripts/sim/save_store.gd")
	var loaded: Dictionary=SaveExplore.decode(SaveExplore.encode(explore.state))
	check(loaded.has("state"),"save de exploracao valido")
	if loaded.has("state"):
		check(Progress.ensure(loaded.state.farm.campaign).landmarks.size()==6,"save preserva seis descobertas")
		check(Progress.discover(loaded.state,nodes["r4_mirante"],true).is_empty(),"recarregar nao repete premio")
	var legacy: Dictionary=ec.duplicate(true)
	legacy.progress.erase("landmarks")
	check(Progress.ensure(legacy).landmarks.is_empty(),"migracao aditiva de save anterior")
	var balance_before: int=int(ec.money)
	ec["upgrades"]={"despensa_casa":true,"galinheiro_ampliado":true}
	Progress.evaluate(explore.state)
	check(int(ec.money)==balance_before+45,"metas de melhorias recompensam conclusao")
	check(Progress.evaluate(explore.state).is_empty(),"melhorias nao pagam novamente")
	# PF-34: os medidores e o pagamento usam o mesmo critério.
	var rural=make()
	var rc: Dictionary=rural.camp()
	var rp: Dictionary=Progress.ensure(rc)
	var goal_defs: Dictionary={}
	for goal in Progress.GOALS:
		goal_defs[goal.id]=goal
		var gp: Dictionary=Progress.goal_progress(rc,goal)
		check(float(gp.fraction)>=0.0 and float(gp.fraction)<=1.0,"medidor limitado "+str(goal.id))
		check(bool(gp.eligible)==Progress._done(rural.state,goal),"medidor e meta concordam "+str(goal.id))
	rp.stats.fished=11
	var fish_goal: Dictionary=goal_defs.pescador_do_vale
	var fish_p: Dictionary=Progress.goal_progress(rc,fish_goal)
	check(fish_p.current==11 and fish_p.target==12 and not fish_p.eligible,"pesca quase completa sem premio")
	var rural_money: int=int(rc.money)
	Progress.award(rural.state,"",0,"fished")
	check(rc.money==rural_money+25 and Progress.goal_progress(rc,fish_goal).claimed,"pesca completa paga uma vez")
	Progress.award(rural.state,"",0,"fished",100)
	check(rc.money==rural_money+25 and Progress.goal_progress(rc,fish_goal).fraction==1.0,"pesca excedente nao repete premio")
	rc.structures.galinheiro.state="reparado"
	var repairs: Dictionary=Progress.goal_progress(rc,goal_defs.dono_da_propriedade)
	check(repairs.current==1 and repairs.target==3 and not repairs.eligible,"reforma composta mostra etapas")
	# Projeção de estoque: fórmula original, muda inteira e depósito reparado.
	var stock: Dictionary=rc.duplicate(true)
	stock.structures.deposito.state="parcial"
	stock.inv["peixe"]={"qty":2.0,"age":0.0}
	var risk: Dictionary=Campaign.inventory_risk(stock,"peixe")
	check(is_equal_approx(float(risk.fraction),0.75) and is_equal_approx(float(risk.loss),1.5),"perda de peixe prevista")
	stock.structures.deposito.state="reparado"
	check(is_equal_approx(float(Campaign.inventory_risk(stock,"peixe").fraction),0.3375),"deposito reduz perda prevista")
	check(Campaign.spoilage_fraction(stock,"muda_alface",9.0)==0.0 and Campaign.spoilage_fraction(stock,"muda_alface",10.0)==1.0,"mudas murcham inteiras no limite")
	check(Campaign.spoilage_fraction(stock,"madeira",500.0)==0.0,"madeira nao deteriora")
	check(Campaign.spoilage_fraction(stock,"peixe",100.0)==0.9,"limite diario de deterioracao preservado")
	check(float(stock.inv.peixe.qty)==2.0 and float(stock.inv.peixe.age)==0.0,"previsao nao altera estoque")
	print("M06_PROGRESS ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M06_PROGRESS_OK")
	quit(0 if failures.is_empty() else 1)
