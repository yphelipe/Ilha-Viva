extends RefCounted
## M13 oportunidades emergentes (pura, determinística, aditiva ao save em state.oportunidades):
## FATO REAL da simulação -> OPORTUNIDADE contextual -> ALTERNATIVAS (todas válidas, com custo e consequência) -> DECISÃO do jogador -> CONSEQUÊNCIA aplicada
## nos sistemas existentes -> MEMÓRIA (histórico que alimenta o diário e os moradores). Sem missões obrigatórias, sem prazo punitivo, sem número que só cresce:
## uma oportunidade expira sozinha quando o fato que a criou desaparece. Três geradores: excedente de ovos, canteiro encharcado, leite sobrando.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Solo=preload("res://scripts/sim/solo_vivo.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const EGGS_SURPLUS=10.0
const MILK_SURPLUS=6.0
const WET_BEDS_MM=6.0
const DRAIN_DAYS=10
const COOLDOWN=6

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("oportunidades") or not state.oportunidades is Dictionary:
		state["oportunidades"]={"v":1,"abertas":{},"historico":[],"folga":{}}
	return state.oportunidades

static func _can(op: Dictionary,gen: String,day: int) -> bool:
	return not op.abertas.has(gen) and day-int(op.folga.get(gen,-99))>=COOLDOWN

## Scans the real state once a day; opens at most one new opportunity per generator and closes those whose fact is gone.
static func daily(state: Dictionary,day: int) -> void:
	if not state.farm.has("campaign"):
		return
	var op: Dictionary=ensure(state)
	var c: Dictionary=state.farm.campaign
	var eggs: float=Campaign.qty(c,"ovo")
	var milk: float=Campaign.qty(c,"leite")
	var wet: int=_wet_bed_cell(state)
	# close what is no longer true
	for gen in op.abertas.keys():
		var gone: bool=(gen=="excedente_ovos" and eggs<EGGS_SURPLUS*0.6) or (gen=="leite_sobrando" and milk<MILK_SURPLUS*0.5) or (gen=="canteiro_encharcado" and wet<0)
		if gone:
			op.abertas.erase(gen)
			op.folga[gen]=day
	if eggs>=EGGS_SURPLUS and _can(op,"excedente_ovos",day):
		op.abertas["excedente_ovos"]={"dia":day,"titulo":"Ovos de sobra","fato":"%d ovos na despensa e o ninho continua enchendo." % int(eggs),
			"opcoes":[{"id":"vender_helena","rotulo":"Vender uma boa parte à Helena","efeito":"dinheiro, a venda ganha prateleira"},
				{"id":"presente_tobias","rotulo":"Levar uma dúzia ao Tobias","efeito":"sem dinheiro; ele lembra do gesto e a confiança sobe"},
				{"id":"guardar","rotulo":"Guardar para comer e esperar o preço","efeito":"nada muda agora"}]}
	if milk>=MILK_SURPLUS and _can(op,"leite_sobrando",day):
		op.abertas["leite_sobrando"]={"dia":day,"titulo":"Leite sobrando","fato":"%.0f L de leite cru, que estraga em poucos dias." % milk,
			"opcoes":[{"id":"queijo","rotulo":"Fazer queijo fresco agora","efeito":"dura 40 dias e vale mais; gasta energia"},
				{"id":"vender_leite","rotulo":"Vender o leite no mercado","efeito":"dinheiro hoje, preço cai com a saturação"},
				{"id":"deixar","rotulo":"Deixar como está","efeito":"o leite cru estraga"}]}
	if wet>=0 and _can(op,"canteiro_encharcado",day):
		op.abertas["canteiro_encharcado"]={"dia":day,"titulo":"Canteiro encharcado","fato":"A horta acumulou água na superfície depois da chuva (%.0f mm)." % float(state.farm.world.cells[wet].surface),"cell":wet,
			"opcoes":[{"id":"valeta","rotulo":"Abrir uma valeta de drenagem","efeito":"a água escoa melhor por %d dias; gasta energia" % DRAIN_DAYS},
				{"id":"esperar","rotulo":"Esperar o sol e o solo drenarem","efeito":"nada muda; a água evapora e infiltra no ritmo do solo"}]}

static func _wet_bed_cell(state: Dictionary) -> int:
	var seen: Dictionary={}
	for p in state.farm.garden.plots:
		var i: int=int(p.index)
		if seen.has(i):
			continue
		seen[i]=true
		if float(state.farm.world.cells[i].surface)>=WET_BEDS_MM:
			return i
	return -1

## Applies a decision. Returns {ok,message}; the choice is recorded as memory (history) and, when it involves people, in their relation.
static func decide(state: Dictionary,gen: String,option: String,day: int,month: int) -> Dictionary:
	var op: Dictionary=ensure(state)
	if not op.abertas.has(gen):
		return {"ok":false,"message":"Essa oportunidade já passou."}
	var c: Dictionary=state.farm.campaign
	var msg: String=""
	match gen+":"+option:
		"excedente_ovos:vender_helena":
			var q: float=floorf(maxf(0.0,Campaign.qty(c,"ovo")-4.0))
			if q<1.0:
				return {"ok":false,"message":"Sobram poucos ovos para vender."}
			var r=Campaign.sell(state,"ovo",q,"op_%d_%s" % [day,gen],month)
			if not r.ok:
				return {"ok":false,"message":str(r.message)}
			state.moradores.res.helena.rel_player.value=clampi(int(state.moradores.res.helena.rel_player.value)+1,-100,100)
			msg="Você vendeu %d ovos para a venda da Helena. %s" % [int(q),str(r.message)]
		"excedente_ovos:presente_tobias":
			var q2: float=minf(12.0,floorf(Campaign.qty(c,"ovo")))
			var lot=Campaign._take(c,"ovo",q2)
			if lot.is_empty():
				return {"ok":false,"message":"Não há ovos suficientes."}
			c.counters.soldC+=lot.C         # the matter leaves the farm as a gift (no money): same boundary as a sale
			c.counters.soldN+=lot.N
			var rt: Dictionary=state.moradores.res.tobias
			rt.rel_player.value=clampi(int(rt.rel_player.value)+3,-100,100)
			rt.know["jogador_generoso"]={"dia":day,"fonte":"jogador"}        # Tobias remembers; the fact spreads by neighbour gossip
			preload("res://scripts/sim/social.gd").bump(state.moradores,"tobias","helena",0.01,0.0,0.0)
			msg="Tobias aceitou os ovos com um aceno curto. Ele não esquece gestos assim."
		"excedente_ovos:guardar":
			msg="Você guardou os ovos."
		"leite_sobrando:queijo":
			var kg: float=minf(Campaign.qty(c,"leite"),4.0)
			var rr=Campaign.process(state,"queijo_fresco",kg)
			if not rr.ok:
				return {"ok":false,"message":str(rr.message)}
			Campaign.light_stove(state,3.0,"cozinhar")
			msg="Você coalhou o leite: %s" % str(rr.message)
		"leite_sobrando:vender_leite":
			var l: float=floorf(Campaign.qty(c,"leite"))
			var r2=Campaign.sell(state,"leite",l,"op_%d_%s" % [day,gen],month)
			if not r2.ok:
				return {"ok":false,"message":str(r2.message)}
			msg="Leite vendido. %s" % str(r2.message)
		"leite_sobrando:deixar":
			msg="Você deixou o leite onde está."
		"canteiro_encharcado:valeta":
			if float(c.needs.energy)<0.2:
				return {"ok":false,"message":"Você está cansado demais para cavar."}
			var cell: int=int(op.abertas[gen].get("cell",0))
			c.needs.energy=maxf(0.0,float(c.needs.energy)-0.07)
			state.farm.world.cells[cell].soil["dreno_ate"]=day+DRAIN_DAYS
			Solo.refresh_cell(state.farm,cell,day)
			msg="Você abriu uma valeta ao lado dos canteiros; a água vai escoar melhor nos próximos %d dias." % DRAIN_DAYS
		"canteiro_encharcado:esperar":
			msg="Você decidiu esperar o solo secar."
		_:
			return {"ok":false,"message":"Opção desconhecida."}
	op.historico.append({"dia":day,"gen":gen,"opcao":option,"texto":msg})
	if op.historico.size()>40:
		op.historico.pop_front()
	op.abertas.erase(gen)
	op.folga[gen]=day
	return {"ok":true,"message":msg}

## Contextual guidance without noise: the first unfinished beginner goal, or "" when the beginner goals are done or an opportunity is open.
static func hint(state: Dictionary) -> String:
	if not state.farm.has("campaign"):
		return ""
	var c: Dictionary=state.farm.campaign
	var op: Dictionary=ensure(state)
	if not op.abertas.is_empty():
		var k: String=str(op.abertas.keys()[0])
		return "Há uma oportunidade: %s (abra o Diário)." % str(op.abertas[k].titulo)
	var pr: Dictionary=Progress.ensure(c)
	var n: int=0
	for g in Progress.GOALS:
		if pr.goals.has(g.id):
			continue
		n+=1
		if n>1:
			break
		return "Próximo passo: %s" % str(g.desc)
	return ""
