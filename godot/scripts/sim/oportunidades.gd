extends RefCounted
## M13 oportunidades emergentes (pura, determinística, aditiva ao save em state.oportunidades):
## FATO REAL da simulação -> OPORTUNIDADE contextual -> ALTERNATIVAS (todas válidas, com custo e consequência) -> DECISÃO do jogador -> CONSEQUÊNCIA aplicada
## nos sistemas existentes -> MEMÓRIA (histórico que alimenta o diário e os moradores). Sem missões obrigatórias, sem prazo punitivo, sem número que só cresce:
## uma oportunidade expira sozinha quando o fato que a criou desaparece. Três geradores: excedente de ovos, canteiro encharcado, leite sobrando.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Solo=preload("res://scripts/sim/solo_vivo.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const Farm=preload("res://scripts/sim/farm.gd")
const Social=preload("res://scripts/sim/social.gd")
const Cat=preload("res://scripts/sim/catalogo.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
## M14: nove geradores (agricultura, pecuária, clima, social, estação); no máximo MAX_OPEN abertas ao mesmo tempo, em rotação diária para não haver "a mesma de sempre".
const MAX_OPEN=2
const HARVEST_KG=6.0
const DRY_MM=24.0
const FEUD=0.3
const WOOD_LOW=3.0
const HAY_LOW=4.0
const GENS=["canteiro_encharcado","seca_horta","leite_sobrando","excedente_ovos","colheita_farta","desentendimento","aniversario","lenha_inverno","feno_baixo","rastros_noturnos","primeiro_avistamento"]
const NOCTURNAL=["raccoon","opossum"]
const PRODUCE=["cenoura","feijao","tomate","alface"]
const CONSERVA={"cenoura":"conserva_cenoura","feijao":"conserva_feijao","tomate":"tomate_seco"}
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

## Scans the real state once a day; closes the opportunities whose fact is gone and opens new ones (rotating order, at most MAX_OPEN at once).
static func daily(state: Dictionary,day: int) -> void:
	if not state.farm.has("campaign"):
		return
	var op: Dictionary=ensure(state)
	var c: Dictionary=state.farm.campaign
	var f: Dictionary=facts(state,day)
	for gen in op.abertas.keys():
		var gone: bool=not f.has(gen)
		if gen=="excedente_ovos":
			gone=Campaign.qty(c,"ovo")<EGGS_SURPLUS*0.6
		elif gen=="leite_sobrando":
			gone=Campaign.qty(c,"leite")<MILK_SURPLUS*0.5
		if gone:
			op.abertas.erase(gen)
			op.folga[gen]=day
	var order: Array=GENS.duplicate()
	var rot: int=posmod(day,order.size())
	for k in range(order.size()):
		if op.abertas.size()>=MAX_OPEN:
			break
		var gen2: String=str(order[(k+rot)%order.size()])
		if f.has(gen2) and _can(op,gen2,day):
			op.abertas[gen2]=f[gen2].merged({"dia":day})

## Real facts of the farm today -> {generator: opportunity (without the day)}. Pure read.
static func facts(state: Dictionary,day: int) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var out: Dictionary={}
	var eggs: float=Campaign.qty(c,"ovo")
	var milk: float=Campaign.qty(c,"leite")
	if eggs>=EGGS_SURPLUS:
		out["excedente_ovos"]={"titulo":"Ovos de sobra","fato":"%d ovos na despensa e o ninho continua enchendo." % int(eggs),
			"opcoes":[{"id":"vender_helena","rotulo":"Vender uma boa parte à Helena","efeito":"dinheiro, a venda ganha prateleira"},
				{"id":"presente_tobias","rotulo":"Levar uma dúzia ao Tobias","efeito":"sem dinheiro; ele lembra do gesto e a confiança sobe"},
				{"id":"guardar","rotulo":"Guardar para comer e esperar o preço","efeito":"nada muda agora"}]}
	if milk>=MILK_SURPLUS:
		out["leite_sobrando"]={"titulo":"Leite sobrando","fato":"%.0f L de leite cru, que estraga em poucos dias." % milk,
			"opcoes":[{"id":"queijo","rotulo":"Fazer queijo fresco agora","efeito":"dura 40 dias e vale mais; gasta energia"},
				{"id":"vender_leite","rotulo":"Vender o leite no mercado","efeito":"dinheiro hoje, preço cai com a saturação"},
				{"id":"deixar","rotulo":"Deixar como está","efeito":"o leite cru estraga"}]}
	var wet: int=_wet_bed_cell(state)
	if wet>=0:
		out["canteiro_encharcado"]={"titulo":"Canteiro encharcado","fato":"A horta acumulou água na superfície depois da chuva (%.0f mm)." % float(state.farm.world.cells[wet].surface),"cell":wet,
			"opcoes":[{"id":"valeta","rotulo":"Abrir uma valeta de drenagem","efeito":"a água escoa melhor por %d dias; gasta energia" % DRAIN_DAYS},
				{"id":"esperar","rotulo":"Esperar o sol e o solo drenarem","efeito":"nada muda; a água evapora e infiltra no ritmo do solo"}]}
	var dry: int=_dry_bed_cell(state)
	if dry>=0:
		out["seca_horta"]={"titulo":"Horta com sede","fato":"Um canteiro plantado está com só %.0f mm de água no solo." % float(state.farm.world.cells[dry].soil.water),"cell":dry,
			"opcoes":[{"id":"regar","rotulo":"Regar com a água da cisterna","efeito":"usa a água guardada e energia; a cisterna esvazia"},
				{"id":"esperar_chuva","rotulo":"Apostar na chuva","efeito":"nada muda; a planta cresce menos enquanto o solo estiver seco"}]}
	var best: String=_best_produce(c)
	if best!="" and _produce_kg(c)>=HARVEST_KG:
		var ops: Array=[]
		if CONSERVA.has(best):
			ops.append({"id":"conservar","rotulo":"Conservar a colheita (%s)" % str(Campaign.ITEMS[CONSERVA[best]].name),"efeito":"dura meses; gasta energia e precisa do depósito"})
		ops.append({"id":"vender_mercado","rotulo":"Vender no mercado","efeito":"dinheiro agora; o preço cai se o mercado saturar"})
		ops.append({"id":"repartir","rotulo":"Repartir com os vizinhos","efeito":"sem dinheiro; Clara e Helena lembram do gesto"})
		out["colheita_farta"]={"titulo":"Colheita farta","fato":"%.1f kg de produtos frescos, e eles não duram." % _produce_kg(c),"item":best,"opcoes":ops}
	var feud: Array=_feud_pair(state)
	if not feud.is_empty():
		var na: String=str(Mor.defs().moradores[feud[0]].nome)
		var nb: String=str(Mor.defs().moradores[feud[1]].nome)
		out["desentendimento"]={"titulo":"Desentendimento: %s e %s" % [na,nb],"fato":"%s e %s andam sem se falar desde um mal-entendido." % [na,nb],"par":feud,
			"opcoes":[{"id":"mediar","rotulo":"Conversar com os dois e mediar","efeito":"gasta energia; a tensão cai e os dois confiam mais em você"},
				{"id":"apoiar","rotulo":"Ficar do lado de %s" % na,"efeito":"%s se aproxima de você; %s esfria" % [na,nb]},
				{"id":"deixar","rotulo":"Não se meter","efeito":"o tempo e o humor deles decidem"}]}
	var bd: String=_birthday(state,day)
	if bd!="":
		var nm: String=str(Mor.defs().moradores[bd].nome)
		out["aniversario"]={"titulo":"Aniversário de %s" % nm,"fato":"%s faz %d anos." % [nm,Cat.age(bd,day)],"quem":bd,
			"opcoes":[{"id":"presente_ovos","rotulo":"Levar meia dúzia de ovos","efeito":"gasta 6 ovos; %s nunca esquece" % nm},
				{"id":"visita","rotulo":"Fazer uma visita","efeito":"gasta um pouco de energia; a amizade sobe devagar"},
				{"id":"ignorar","rotulo":"Deixar passar","efeito":"nada acontece, mas %s percebe" % nm}]}
	var cold: bool=_cold_now(state)
	if cold and Campaign.qty(c,"madeira")<WOOD_LOW and Campaign.house_lived_in(state):
		out["lenha_inverno"]={"titulo":"Lenha acabando","fato":"Só restam %.1f kg C de lenha e a noite está fria." % Campaign.qty(c,"madeira"),
			"opcoes":[{"id":"recolher","rotulo":"Recolher galhos pelo terreno","efeito":"usa energia; a madeira vem do chão do próprio terreno"},
				{"id":"esperar","rotulo":"Passar com o que tem","efeito":"a casa esfria quando a lenha acaba"}]}
	if int(Campaign.welfare_cows(state).n)>0 and Campaign.qty(c,"feno")<HAY_LOW:
		out["feno_baixo"]={"titulo":"Feno acabando","fato":"Só %.0f kg de feno para a vaca." % Campaign.qty(c,"feno"),
			"opcoes":[{"id":"comprar_feno","rotulo":"Encomendar 20 kg de feno","efeito":"%d moedas; chega amanhã" % (Campaign.price_buy(c,"feno")*20)},
				{"id":"so_pasto","rotulo":"Contar só com o pasto","efeito":"a vaca come menos no frio; o leite cai"}]}
	# M15 fauna regional: visitantes REAIS do dia (população persistente) viram oportunidades
	var fr: Dictionary=state.get("fauna_regional",{})
	if fr is Dictionary and not fr.is_empty():
		for v in fr.get("visit_today",[]):
			if str(v.sp) in NOCTURNAL and state.farm.campaign.structures.galinheiro.state=="reparado" and not Campaign.coop_secure(c) and Campaign.qty(c,"ovo")>=0.0:
				var nm: String=str(preload("res://scripts/sim/fauna_regional.gd").fichas()[v.sp].nome)
				out["rastros_noturnos"]={"titulo":"Rastros perto do galinheiro","fato":"%s rondou o quintal e a porta do galinheiro está aberta." % nm,"sp":str(v.sp),
					"opcoes":[{"id":"fechar_porta","rotulo":"Fechar a porta do galinheiro","efeito":"as aves ficam protegidas; custa um pouco de energia"},
						{"id":"vigiar","rotulo":"Vigiar um pouco à noite","efeito":"gasta mais energia; o visitante vai embora sem levar nada"},
						{"id":"deixar","rotulo":"Deixar como está","efeito":"o visitante pode levar alguns ovos da despensa do galinheiro"}]}
				break
		for sp in fr.get("avist",{}):
			var av: Dictionary=fr.avist[sp]
			if int(av.n)>=1 and day-int(av.primeiro_dia)<=2 and not bool(av.get("anotado",false)):
				var fich: Dictionary=preload("res://scripts/sim/fauna_regional.gd").fichas()[sp]
				out["primeiro_avistamento"]={"titulo":"Você avistou: %s" % str(fich.nome),"fato":"Primeiro registro de %s na propriedade (%s)." % [str(fich.nome),str(fich.cientifico)],"sp":sp,
					"opcoes":[{"id":"anotar","rotulo":"Anotar no diário naturalista","efeito":"registra hábitos e horários; não gasta nada"},
						{"id":"seguir_rastros","rotulo":"Seguir os rastros e observar","efeito":"gasta energia; aprende onde e quando ela costuma aparecer"},
						{"id":"ignorar","rotulo":"Deixar para lá","efeito":"nada muda"}]}
				break
	return out

static func _produce_kg(c: Dictionary) -> float:
	var t: float=0.0
	for it in PRODUCE:
		t+=Campaign.qty(c,it)
	return t

static func _best_produce(c: Dictionary) -> String:
	var best: String=""
	var q: float=0.0
	for it in PRODUCE:
		var v: float=Campaign.qty(c,it)
		if v>q:
			q=v
			best=it
	return best

static func _dry_bed_cell(state: Dictionary) -> int:
	var cp: Dictionary=state.farm.campaign.get("plots",{})
	for p in state.farm.garden.plots:
		var i: int=int(p.index)
		if cp.has(str(i)) and cp[str(i)].crop!=null:
			var sl: Dictionary=state.farm.world.cells[i].soil
			if float(sl.water)<DRY_MM and float(sl.snow)<=0.0:
				return i
	return -1

static func _feud_pair(state: Dictionary) -> Array:
	if not state.has("moradores"):
		return []
	var ids: Array=Cat.ids()
	var best: Array=[]
	var worst: float=FEUD
	for i in range(ids.size()):
		for j in range(i+1,ids.size()):
			if not (state.moradores.res.has(ids[i]) and state.moradores.res.has(ids[j])):
				continue
			var cf: float=maxf(float(Social.get_pair(state.moradores,ids[i],ids[j]).conflito),float(Social.get_pair(state.moradores,ids[j],ids[i]).conflito))
			if cf>=worst:
				worst=cf
				best=[ids[i],ids[j]]
	return best

static func _birthday(state: Dictionary,day: int) -> String:
	if not state.has("moradores"):
		return ""
	for d in [day,day-1]:
		for id in Cat.birthdays(d):
			if state.moradores.res.has(id):
				return str(id)
	return ""

static func _cold_now(state: Dictionary) -> bool:
	var last=state.farm.world.get("last")
	if last is Dictionary and last.has("climate"):
		return float(last.climate.get("tempC",15.0))<=8.0
	return false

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
		"seca_horta:regar":
			if float(c.needs.energy)<0.1:
				return {"ok":false,"message":"Você está cansado demais para carregar água."}
			var done: int=0
			var litres: int=0
			var cp: Dictionary=c.get("plots",{})
			for p in state.farm.garden.plots:
				var i: int=int(p.index)
				if cp.has(str(i)) and cp[str(i)].crop!=null and float(state.farm.world.cells[i].soil.water)<45.0:
					var rw=Farm.water(state.farm,i)
					if rw.ok:
						state.farm=rw.farm
						c=state.farm.campaign
						done+=1
					if done>=3:
						break
			if done==0:
				return {"ok":false,"message":"A cisterna está vazia: só a chuva resolve."}
			c.needs.energy=maxf(0.0,float(c.needs.energy)-0.02*done)
			msg="Você regou %d canteiro(s) com a água da cisterna." % done
		"seca_horta:esperar_chuva":
			msg="Você apostou na chuva."
		"colheita_farta:conservar":
			var it: String=str(op.abertas[gen].get("item",""))
			var rec: String=str(CONSERVA.get(it,""))
			if rec=="":
				return {"ok":false,"message":"Esse produto não se conserva."}
			var rp=Campaign.process(state,rec,minf(Campaign.qty(c,it),4.0))
			if not rp.ok:
				return {"ok":false,"message":str(rp.message)}
			msg="Você guardou a colheita: %s" % str(rp.message)
		"colheita_farta:vender_mercado":
			var it2: String=str(op.abertas[gen].get("item",""))
			var qv: float=floorf(Campaign.qty(c,it2))
			var rs=Campaign.sell(state,it2,qv,"op_%d_%s" % [day,gen],month)
			if not rs.ok:
				return {"ok":false,"message":str(rs.message)}
			msg="Colheita vendida. %s" % str(rs.message)
		"colheita_farta:repartir":
			var it3: String=str(op.abertas[gen].get("item",""))
			var lot3=Campaign._take(c,it3,minf(3.0,Campaign.qty(c,it3)))
			if lot3.is_empty():
				return {"ok":false,"message":"Não há o que repartir."}
			c.counters.soldC+=lot3.C
			c.counters.soldN+=lot3.N
			for who in ["clara","helena"]:
				if state.moradores.res.has(who):
					var rr3: Dictionary=state.moradores.res[who]
					rr3.rel_player.value=clampi(int(rr3.rel_player.value)+2,-100,100)
					rr3.know["jogador_generoso"]={"dia":day,"fonte":"jogador"}
			Social.bump(state.moradores,"clara","helena",0.02,0.0,0.0)
			msg="Você repartiu a colheita; Clara e Helena sorriram e comentaram entre si."
		"desentendimento:mediar":
			if float(c.needs.energy)<0.1:
				return {"ok":false,"message":"Você está cansado demais para uma conversa difícil."}
			var pr: Array=op.abertas[gen].par
			c.needs.energy=maxf(0.0,float(c.needs.energy)-0.04)
			Social.bump(state.moradores,pr[0],pr[1],0.05,0.06,-0.35)
			Social.bump(state.moradores,pr[1],pr[0],0.05,0.06,-0.35)
			for who2 in pr:
				state.moradores.res[who2].rel_player.value=clampi(int(state.moradores.res[who2].rel_player.value)+1,-100,100)
				state.moradores.res[who2].know["jogador_mediou"]={"dia":day,"fonte":"jogador"}
			msg="Você ouviu os dois sem tomar partido. A tensão baixou e os dois lembraram quem ajudou."
		"desentendimento:apoiar":
			var pr2: Array=op.abertas[gen].par
			state.moradores.res[pr2[0]].rel_player.value=clampi(int(state.moradores.res[pr2[0]].rel_player.value)+2,-100,100)
			state.moradores.res[pr2[1]].rel_player.value=clampi(int(state.moradores.res[pr2[1]].rel_player.value)-2,-100,100)
			Social.bump(state.moradores,pr2[1],pr2[0],-0.02,-0.02,0.05)
			state.moradores.res[pr2[1]].know["jogador_tomou_partido"]={"dia":day,"fonte":"jogador"}
			msg="Você ficou do lado de %s. %s ficou calado, mas não esqueceu." % [str(Mor.defs().moradores[pr2[0]].nome),str(Mor.defs().moradores[pr2[1]].nome)]
		"desentendimento:deixar":
			msg="Você não se meteu."
		"aniversario:presente_ovos":
			var who3: String=str(op.abertas[gen].quem)
			var lot4=Campaign._take(c,"ovo",minf(6.0,floorf(Campaign.qty(c,"ovo"))))
			if lot4.is_empty():
				return {"ok":false,"message":"Você não tem ovos para levar."}
			c.counters.soldC+=lot4.C
			c.counters.soldN+=lot4.N
			state.moradores.res[who3].rel_player.value=clampi(int(state.moradores.res[who3].rel_player.value)+3,-100,100)
			state.moradores.res[who3].know["jogador_lembrou_aniversario"]={"dia":day,"fonte":"jogador"}
			msg="%s ficou comovido por você ter lembrado." % str(Mor.defs().moradores[who3].nome)
		"aniversario:visita":
			var who4: String=str(op.abertas[gen].quem)
			c.needs.energy=maxf(0.0,float(c.needs.energy)-0.03)
			state.moradores.res[who4].rel_player.value=clampi(int(state.moradores.res[who4].rel_player.value)+1,-100,100)
			state.moradores.res[who4].know["jogador_visitou_aniversario"]={"dia":day,"fonte":"jogador"}
			msg="Você passou um tempo com %s. Foi simples e bom." % str(Mor.defs().moradores[who4].nome)
		"aniversario:ignorar":
			var who5: String=str(op.abertas[gen].quem)
			state.moradores.res[who5].know["jogador_esqueceu_aniversario"]={"dia":day,"fonte":"jogador"}
			msg="O dia passou sem nada de especial."
		"lenha_inverno:recolher":
			if float(c.needs.energy)<0.12:
				return {"ok":false,"message":"Você está cansado demais para sair no frio."}
			var cells: Array=[]
			for ci in range(state.farm.world.cells.size()):
				if state.farm.world.cells[ci].soil.has("woodC"):
					cells.append([float(state.farm.world.cells[ci].soil.woodC),ci])
			cells.sort_custom(func(x,y): return x[0]>y[0])
			var got: int=0
			for e in cells:
				if got>=3:
					break
				var rc=Campaign.collect_wood(state,int(e[1]))
				if rc.ok:
					got+=1
			if got==0:
				return {"ok":false,"message":"Não há madeira solta no terreno por enquanto."}
			c.needs.energy=maxf(0.0,float(c.needs.energy)-0.04*got)
			msg="Você juntou lenha em %d pontos do terreno." % got
		"lenha_inverno:esperar":
			msg="Você decidiu passar com a lenha que tem."
		"feno_baixo:comprar_feno":
			var rb=Campaign.buy(state,"feno",20.0,"op_%d_%s" % [day,gen])
			if not rb.ok:
				return {"ok":false,"message":str(rb.message)}
			msg="Feno encomendado: %s" % str(rb.message)
		"feno_baixo:so_pasto":
			msg="Você decidiu contar só com o pasto."
		"rastros_noturnos:fechar_porta":
			if c.doors.galinheiro:
				c.doors.galinheiro=false
			c.needs.energy=maxf(0.0,float(c.needs.energy)-0.01)
			msg="Você fechou a porta do galinheiro. As aves dormem em segurança."
		"rastros_noturnos:vigiar":
			if float(c.needs.energy)<0.15:
				return {"ok":false,"message":"Você está cansado demais para vigiar."}
			c.needs.energy=maxf(0.0,float(c.needs.energy)-0.06)
			msg="Você ficou de vigia com uma lamparina. O visitante farejou e foi embora."
		"rastros_noturnos:deixar":
			var lost=Campaign._take(c,"ovo",minf(2.0,floorf(Campaign.qty(c,"ovo"))))
			if lost.is_empty():
				msg="Nada foi levado: não havia ovos guardados."
			else:
				c.counters.soldC+=lost.C       # predação: a matéria sai da fazenda (mesma fronteira de uma venda sem dinheiro)
				c.counters.soldN+=lost.N
				msg="De manhã faltavam ovos: o visitante da noite levou o que achou."
		"primeiro_avistamento:anotar","primeiro_avistamento:seguir_rastros":
			var spx: String=str(op.abertas[gen].sp)
			if option=="seguir_rastros":
				if float(c.needs.energy)<0.1:
					return {"ok":false,"message":"Você está cansado demais para seguir rastros."}
				c.needs.energy=maxf(0.0,float(c.needs.energy)-0.04)
			var frs: Dictionary=state.fauna_regional
			frs.avist[spx]["anotado"]=true
			var pst: Dictionary=Progress.ensure(c)
			pst.stats["avistamentos"]=int(pst.stats.get("avistamentos",0))+1
			var fi: Dictionary=preload("res://scripts/sim/fauna_regional.gd").fichas()[spx]
			msg="Anotado: %s. Hábitos: %s." % [str(fi.nome),str(fi.atividade.perfil).replace("_"," ")]
		"primeiro_avistamento:ignorar":
			state.fauna_regional.avist[str(op.abertas[gen].sp)]["anotado"]=true
			msg="Você deixou o registro para outra hora."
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
