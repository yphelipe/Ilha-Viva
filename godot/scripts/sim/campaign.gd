extends RefCounted
## M06 campaign profile: purchased, run-down property in Vale do Amieiro. Pure simulation on top
## of world_sim/farm/ecology/fauna_eco; no second clock and no second stock system.
## Accounting rules (all enforced by tests):
##  * inventory lots carry real kg C and N; fresh mass = C / (C_FRAC * dry-matter fraction)
##  * boundary IN : purchases and starting kit (counters.boughtC); eggs come from hen reserves
##  * boundary OUT: sales and food eaten by the player (counters.soldC / eatenC)
##  * land -> inventory: harvest (foodLedger.harvest*), wood (garden.woodTaken*)
##  * inventory -> land: planted seedlings (garden.extraIn*), spoilage (mulched*/extraIn*)
##  * money is an integer; every purchase/sale is an idempotent transaction (tx id)
## Parameters are playable hypotheses, not calibrated economics (documented in the M06 report).
const Farm=preload("res://scripts/sim/farm.gd")
const Land=preload("res://scripts/sim/land.gd")
const Climate=preload("res://scripts/sim/climate.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const AREA=100.0
const C_FRAC=0.45
const START_MONEY=500
const CARRY_KG_BASE=150.0     ## cellar of the old house
const CARRY_KG_DEPOT=500.0    ## repaired depot
const MAX_HENS=4
const MAX_COWS=1
const MAX_ROOSTERS=1
## Stream fish (M09.2): a catchable population whose body matter is taken from the water's detritus (ledger carbonOut/nitrogenOut of the aquatic model) and
## returned on mortality (carbonIn/nitrogenIn): fishing can never create matter. Hypotheses, not calibrated ecology.
const FISH_CAP_C=0.9            ## kg C of catchable fish the stretch sustains
const FISH_CN=5.0
const FISH_GROWTH=0.03          ## share of the stock cap that can be built per day from detritus
const FISH_DEATH=0.012          ## daily natural mortality share (returns to detritus)
const FISH_CATCH_KG=0.3         ## fresh kg of a typical catch
const EGG_C=0.0073
const EGG_N=0.0011
const FEED_C_PER_KG=0.378
const FEED_N_PER_KG=0.024
const WOOD_PER_COLLECT=1.5         ## kg C per collection action
const DELIVERY_DAYS=1

## kind: seed (seedling tray), feed, produce, egg, material, animal
const ITEMS={
	"muda_alface":{"name":"Mudas de alface","unit":"bandeja","kind":"seed","price":24,"C":0.8,"N":0.0444,"shelf":10.0,"crop":"lettuce","fresh_kg":0.5,"stock":6},
	"muda_feijao":{"name":"Mudas de feijão","unit":"bandeja","kind":"seed","price":30,"C":0.8,"N":0.0444,"shelf":10.0,"crop":"bean","fresh_kg":0.5,"stock":5},
	"muda_cenoura":{"name":"Mudas de cenoura","unit":"bandeja","kind":"seed","price":26,"C":0.8,"N":0.0444,"shelf":10.0,"crop":"carrot","fresh_kg":0.5,"stock":4,"skill":["agricultura",1]},
	"muda_tomate":{"name":"Mudas de tomate","unit":"bandeja","kind":"seed","price":40,"C":0.8,"N":0.0444,"shelf":10.0,"crop":"tomato","fresh_kg":0.5,"stock":3,"skill":["agricultura",2]},
	"racao":{"name":"Ração de postura","unit":"kg","kind":"feed","price":2,"C":FEED_C_PER_KG,"N":FEED_N_PER_KG,"shelf":9999.0,"fresh_kg":1.0,"stock":120},
	"feno":{"name":"Feno","unit":"kg","kind":"feed","price":2,"C":0.42,"N":0.0105,"shelf":9999.0,"fresh_kg":1.0,"stock":150},
	"galinha":{"name":"Galinha poedeira adulta","unit":"animal","kind":"animal","price":38,"stock":3},
	"galo":{"name":"Galo adulto","unit":"animal","kind":"animal","price":55,"stock":1},
	"vaca":{"name":"Vaca leiteira","unit":"animal","kind":"animal","price":340,"stock":1},
	"leite":{"name":"Leite","unit":"L","kind":"produce","price":3,"shelf":2.5,"dm":0.125,"sell_cap":40},
	"queijo_fresco":{"name":"Queijo fresco","unit":"kg","kind":"produce","price":12,"shelf":40.0,"dm":0.55,"sell_cap":10},
	"peixe":{"name":"Peixe do riacho","unit":"kg","kind":"produce","price":6,"shelf":2.0,"dm":0.25,"sell_cap":15},
	"ovo":{"name":"Ovo","unit":"un","kind":"egg","price":1,"C":EGG_C,"N":EGG_N,"shelf":21.0,"fresh_kg":0.058,"sell_cap":60},
	"alface":{"name":"Alface","unit":"kg","kind":"produce","price":1,"shelf":5.0,"dm":0.05,"sell_cap":40},
	"feijao":{"name":"Feijão-vagem","unit":"kg","kind":"produce","price":2,"shelf":7.0,"dm":0.10,"sell_cap":25},
	"cenoura":{"name":"Cenoura","unit":"kg","kind":"produce","price":2,"shelf":18.0,"dm":0.12,"sell_cap":30},
	"tomate":{"name":"Tomate","unit":"kg","kind":"produce","price":3,"shelf":6.0,"dm":0.06,"sell_cap":25},
	"conserva_feijao":{"name":"Feijão em conserva","unit":"kg","kind":"produce","price":6,"shelf":120.0,"dm":0.12,"sell_cap":14},
	"tomate_seco":{"name":"Tomate seco","unit":"kg","kind":"produce","price":16,"shelf":180.0,"dm":0.55,"sell_cap":8},
	"conserva_cenoura":{"name":"Cenoura em conserva","unit":"kg","kind":"produce","price":5,"shelf":90.0,"dm":0.14,"sell_cap":14},
	"madeira":{"name":"Madeira recolhida","unit":"kg C","kind":"material","price":0,"shelf":9999.0,"fresh_kg":2.2},
}
## Food processing (M08): a recipe turns fresh produce into a long-keeping item. Carbon and nitrogen are conserved exactly (same lot C/N moves to the new
## item; the output mass follows its dry-matter fraction), so material accounting and tests stay valid. Needs the repaired depot (pantry) and some energy.
const RECIPES={
	"conserva_feijao":{"nome":"Conservar feijão-vagem","entrada":"feijao","saida":"conserva_feijao","energia":0.05,"skill":["agricultura",0]},
	"conserva_cenoura":{"nome":"Conservar cenoura","entrada":"cenoura","saida":"conserva_cenoura","energia":0.05,"skill":["agricultura",1]},
	"queijo_fresco":{"nome":"Fazer queijo fresco","entrada":"leite","saida":"queijo_fresco","energia":0.03,"skill":["pecuaria",0]},
	"tomate_seco":{"nome":"Secar tomate","entrada":"tomate","saida":"tomate_seco","energia":0.06,"skill":["agricultura",2]},
}
const CROPS={
	"lettuce":{"name":"Alface","item":"alface","seed":"muda_alface","months":[1,2,3,4,8,9],"tmin":3.0,"days":26,"frost_kill":-4.0,"dm":0.05,"regrow":14},
	"bean":{"name":"Feijão-vagem","item":"feijao","seed":"muda_feijao","months":[3,4,5,6],"tmin":11.0,"days":52,"frost_kill":-0.5,"dm":0.10,"regrow":10},
	"carrot":{"name":"Cenoura","item":"cenoura","seed":"muda_cenoura","months":[3,4,5,8,9,10],"tmin":5.0,"days":60,"frost_kill":-6.0,"dm":0.12,"regrow":45},
	"tomato":{"name":"Tomate","item":"tomate","seed":"muda_tomate","months":[4,5,6,7],"tmin":15.0,"days":75,"frost_kill":1.0,"dm":0.06,"regrow":14},
}
## Structures. from -> to state; wood in kg C, work in game minutes. `celeiro` is condemned in M06.
## M18 expansao: melhorias da propriedade (evolucao residencial/agropecuaria). Cada uma exige a estrutura no estado indicado, madeira,
## moedas e tempo (mesma obra do jogo: uma por vez, cancelavel, Tobias ajuda) e muda uma capacidade real.
const UPGRADES={
	"galinheiro_ampliado":{"name":"Galinheiro ampliado","req":["galinheiro","reparado"],"wood":8.0,"money":120,"minutes":360,"efeito":"Comporta 8 galinhas (antes 4).","node":"galinheiro"},
	"despensa_casa":{"name":"Despensa da casa","req":["casa","habitavel"],"wood":5.0,"money":80,"minutes":240,"efeito":"+150 kg de capacidade de carga e armazenamento.","node":"casa"},
}
const HENS_UPGRADE=4
const CARRY_KG_PANTRY=150.0

const STRUCTS={
	"casa":{"name":"Casa","state":"habitavel"},
	"deposito":{"name":"Depósito","state":"parcial","to":"reparado","wood":9.0,"minutes":300},
	"galinheiro":{"name":"Galinheiro","state":"ruina","to":"reparado","wood":6.0,"minutes":240},
	"cerca_horta":{"name":"Cerca da horta","state":"quebrada","to":"reparada","wood":4.0,"minutes":150},
	"celeiro":{"name":"Celeiro","state":"interditado"},
}

static func create(garden_cells: Array) -> Dictionary:
	var structs={}
	for k in STRUCTS:
		structs[k]={"state":STRUCTS[k].state}
	var inv={}
	var c: Dictionary={"schema":1,"profile":"campaign","money":START_MONEY,"inv":inv,
		"needs":{"hunger":0.15,"thirst":0.1,"energy":0.92},"structures":structs,"work":null,
		"trough":{"C":0.0,"N":0.0},"nest":{"eggs":0,"C":0.0,"N":0.0},"brood":{"eggs":0,"C":0.0,"N":0.0,"day":0,"hen":-1},"manger":{"C":0.0,"N":0.0},"fish":{"C":0.0,"N":0.0,"caught":0},"doors":{"galinheiro":false},
		"orders":[],"delivered":[],"market":{},"fin":{"income":0,"expenses":0,"log":[]},
		"counters":{"boughtC":0.0,"boughtN":0.0,"soldC":0.0,"soldN":0.0,"eatenC":0.0,"eatenN":0.0,"structC":0.0,"eggsLaid":0,"spoilC":0.0,"spoilN":0.0},
		"tx":{},"next_id":1,"plots":{},"flags":{"first_night_done":false,"fox_visits":0,"fox_blocked":0,"hens_lost":0},"day_stats":{}}
	for i in garden_cells:
		c.plots[str(i)]={"crop":null}
	for k in ITEMS:
		var it: Dictionary=ITEMS[k]
		if it.has("stock"):
			c.market[k]={"stock":float(it.stock),"cap":float(it.stock),"sat":0.0}
		elif it.has("sell_cap"):
			c.market[k]={"stock":0.0,"cap":float(it.sell_cap),"sat":0.0}
	# starting kit: one tray of each seedling (external input) + basic tools (no mass)
	_add_lot(c,"muda_alface",1.0,ITEMS.muda_alface.C,ITEMS.muda_alface.N,"external")
	_add_lot(c,"muda_feijao",1.0,ITEMS.muda_feijao.C,ITEMS.muda_feijao.N,"external")
	c.counters.boughtC+=ITEMS.muda_alface.C+ITEMS.muda_feijao.C
	c.counters.boughtN+=ITEMS.muda_alface.N+ITEMS.muda_feijao.N
	c.tools=["enxada","balde","machado","foice"]
	return c

## Saves from before a catalog addition have no market entry for the new items: create them lazily (no loss, no reset).
static func ensure_market(c: Dictionary) -> void:
	for k in ITEMS:
		if c.market.has(k):
			continue
		var it: Dictionary=ITEMS[k]
		if it.has("stock"):
			c.market[k]={"stock":float(it.stock),"cap":float(it.stock),"sat":0.0}
		elif it.has("sell_cap"):
			c.market[k]={"stock":0.0,"cap":float(it.sell_cap),"sat":0.0}

static func skill_gate(c: Dictionary,item: String) -> String:
	var it: Dictionary=ITEMS.get(item,{})
	if it.has("skill"):
		# A preview must not migrate a save merely by opening the shop.
		var p=c.get("progress",{})
		var xp: int=int(p.get("xp",{}).get(str(it.skill[0]),0)) if p is Dictionary and int(p.get("v",0))>=1 else 0
		var level: int=Progress.level_of(xp)
		if level<int(it.skill[1]):
			return "%s exige %s nível %d (você está no nível %d)." % [it.name,Progress.SKILLS[it.skill[0]].name,int(it.skill[1]),level]
	return ""

static func _r(ok: bool,msg: String,extra: Dictionary={}) -> Dictionary:
	var out={"ok":ok,"message":msg}
	out.merge(extra)
	return out

# ------------------------------------------------------------------ inventory
static func _add_lot(c: Dictionary,item: String,qty: float,cc: float,nn: float,origin: String="land") -> void:
	var inv: Dictionary=c.inv
	if not inv.has(item):
		inv[item]={"qty":0.0,"C":0.0,"N":0.0,"age":0.0,"origin":origin}
	var l: Dictionary=inv[item]
	var total: float=l.qty+qty
	l.age=(l.age*l.qty)/total if total>0 else 0.0
	l.qty=total
	l.C+=cc
	l.N+=nn
	if origin!=l.origin:
		l.origin="mixed"

## One mass convention for inventory, orders and pickup. Animals go to their habitat.
static func item_weight_kg(item: String,amount: float) -> float:
	var it: Dictionary=ITEMS[item]
	if it.kind=="animal":
		return 0.0
	if it.kind=="produce":
		return amount
	return amount*float(it.get("fresh_kg",0.5))

static func weight_kg(c: Dictionary) -> float:
	var w=0.0
	for k in c.inv:
		w+=item_weight_kg(str(k),float(c.inv[k].qty))
	return w

static func capacity_kg(c: Dictionary) -> float:
	var base: float=CARRY_KG_DEPOT if c.structures.deposito.state=="reparado" else CARRY_KG_BASE
	return base+(CARRY_KG_PANTRY if has_upgrade(c,"despensa_casa") else 0.0)

## Reservations prevent new purchases from overbooking storage. Gathering may still
## fill the inventory; pickup then transfers only the portion that fits.
static func storage_info(c: Dictionary) -> Dictionary:
	var stored: float=weight_kg(c)
	var capacity: float=capacity_kg(c)
	var transit: float=_pending_weight(c)
	var awaiting: float=0.0
	for d in c.delivered:
		awaiting+=item_weight_kg(str(d.item),float(d.qty))
	return {"capacity":capacity,"stored":stored,"in_transit":transit,"awaiting_pickup":awaiting,
		"free_for_orders":maxf(0.0,capacity-stored-transit-awaiting)}

## PF-34: previsão do próximo passo diário de deterioração, usando a mesma regra da simulação.
## Não representa prazo de segurança alimentar: os alimentos perdem massa gradualmente.
static func spoilage_fraction(c: Dictionary,item: String,age_at_step: float) -> float:
	var it: Dictionary=ITEMS[item]
	var shelf: float=float(it.get("shelf",9999.0))
	if shelf>=9000.0:
		return 0.0
	if it.kind=="seed":
		return 1.0 if age_at_step>=shelf else 0.0
	var slow: float=0.45 if c.structures.deposito.state=="reparado" else 1.0
	return clampf(slow/shelf*(1.0+maxf(age_at_step,0.0)/shelf),0.0,0.9)

static func inventory_risk(c: Dictionary,item: String) -> Dictionary:
	var lot: Dictionary=c.inv.get(item,{})
	var age: float=float(lot.get("age",0.0))
	var frac: float=spoilage_fraction(c,item,age+1.0)
	return {"fraction":frac,"loss":float(lot.get("qty",0.0))*frac}

static func has_upgrade(c: Dictionary,id: String) -> bool:
	return bool(c.get("upgrades",{}).get(id,false))

static func max_hens(c: Dictionary) -> int:
	return MAX_HENS+(HENS_UPGRADE if has_upgrade(c,"galinheiro_ampliado") else 0)

static func qty(c: Dictionary,item: String) -> float:
	return float(c.inv.get(item,{}).get("qty",0.0))

static func _take(c: Dictionary,item: String,amount: float) -> Dictionary:
	var l=c.inv.get(item)
	if l==null or l.qty<amount-1e-9:
		return {}
	var f: float=amount/l.qty
	var out={"qty":amount,"C":l.C*f,"N":l.N*f,"origin":l.origin}
	l.qty-=amount
	l.C-=out.C
	l.N-=out.N
	if l.qty<1e-9:
		c.inv.erase(item)
	return out

static func inventory_totals(c: Dictionary) -> Dictionary:
	var t={"C":0.0,"N":0.0}
	for k in c.inv:
		t.C+=c.inv[k].C
		t.N+=c.inv[k].N
	return t

# ------------------------------------------------------------------ needs
static func tick_needs(c: Dictionary,minutes: float,sleeping: bool,cold_unheated: bool=false) -> void:
	var n: Dictionary=c.needs
	if sleeping:
		n.energy=minf(1.0,n.energy+0.0036*minutes*(0.82 if cold_unheated else 1.0))     # a cold, unheated house gives worse rest
		n.hunger=minf(1.0,n.hunger+0.00018*minutes)
		n.thirst=minf(1.0,n.thirst+0.0003*minutes)
	else:
		n.energy=maxf(0.0,n.energy-0.0006*minutes)
		n.hunger=minf(1.0,n.hunger+0.00045*minutes)
		n.thirst=minf(1.0,n.thirst+0.0007*minutes)

static func condition(c: Dictionary) -> Dictionary:
	var n: Dictionary=c.needs
	var worst: float=maxf(n.hunger,maxf(n.thirst,1.0-n.energy))
	var label: String="bem"
	if worst>0.9:
		label="exausto"
	elif worst>0.7:
		label="cansado"
	return {"label":label,"worst":worst,"speed":1.0 if worst<0.7 else (0.8 if worst<0.9 else 0.55)}

## Why a recipe cannot be done now ("" when it can): pantry, skill, energy, stock.
static func recipe_block(c: Dictionary,id: String,kg: float) -> String:
	var r=RECIPES.get(id)
	if r==null:
		return "Receita desconhecida."
	if c.structures.deposito.state!="reparado":
		return "Precisa do depósito reformado (despensa)."
	var lvl: int=Progress.level(c,str(r.skill[0]))
	if lvl<int(r.skill[1]):
		return "Exige %s nível %d (você está no %d)." % [Progress.SKILLS[r.skill[0]].name,int(r.skill[1]),lvl]
	if c.needs.energy<0.2:
		return "Você está cansado demais."
	if qty(c,str(r.entrada))<kg-1e-9 or kg<=0.0:
		return "Faltam %s (%.1f kg)." % [ITEMS[r.entrada].name,kg]
	return ""

static func process(state: Dictionary,id: String,kg: float) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var why: String=recipe_block(c,id,kg)
	if why!="":
		return _r(false,why)
	var r: Dictionary=RECIPES[id]
	var lot: Dictionary=_take(c,str(r.entrada),kg)
	var out_item: String=str(r.saida)
	var out_q: float=lot.C/(C_FRAC*float(ITEMS[out_item].dm))     # fresh mass of the preserved item from the same carbon
	_add_lot(c,out_item,out_q,lot.C,lot.N,"processed")
	c.needs.energy=maxf(0.0,c.needs.energy-float(r.energia)*kg)
	_log(c,"processou %s %.1f kg -> %s %.2f kg" % [str(r.entrada),kg,out_item,out_q])
	return _r(true,"%s: %.1f kg viraram %.2f kg de %s (dura bem mais)." % [str(r.nome),kg,out_q,ITEMS[out_item].name],{"saida":out_item,"qty":out_q})

static func eat(state: Dictionary,item: String,amount: float) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var it=ITEMS.get(item)
	if it==null or not it.kind in ["produce","egg"]:
		return _r(false,"Isto não é comestível.")
	var l=_take(c,item,amount)
	if l.is_empty():
		return _r(false,"Você não tem %s." % it.name)
	c.counters.eatenC+=l.C
	c.counters.eatenN+=l.N
	var fresh: float=amount*float(it.get("fresh_kg",1.0)) if it.kind=="egg" else amount
	c.needs.hunger=maxf(0.0,c.needs.hunger-minf(0.5,fresh*(1.2 if it.kind=="egg" else 0.35)))
	return _r(true,"Você comeu %s." % it.name)

static func drink(state: Dictionary) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var st=state.farm.world.get("steward")
	if not st is Dictionary or st.tankMm<0.006:
		return _r(false,"A cisterna está vazia.")
	st.tankMm-=0.006
	state.farm.garden.drunkL=float(state.farm.garden.get("drunkL",0.0))+0.6
	c.needs.thirst=maxf(0.0,c.needs.thirst-0.5)
	return _r(true,"Você bebeu água da cisterna.")

# ------------------------------------------------------------------ wood / work
static func collect_wood(state: Dictionary,cell: int) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var s: Dictionary=state.farm.world.cells[cell].soil
	if not s.has("woodC"):
		return _r(false,"Sem madeira aqui.")
	var avail: float=s.woodC*AREA
	if avail<0.4:
		return _r(false,"Não há madeira solta suficiente neste trecho.")
	var take: float=minf(WOOD_PER_COLLECT*Progress.wood_gather_mult(c),avail*0.8)
	if weight_kg(c)+take*ITEMS.madeira.fresh_kg>capacity_kg(c):
		return _r(false,"Você não consegue carregar mais.")
	var n: float=s.woodN*take/avail
	s.woodC-=take/AREA
	s.woodN-=n/AREA
	var g: Dictionary=state.farm.garden
	g.woodTakenC=float(g.get("woodTakenC",0.0))+take
	g.woodTakenN=float(g.get("woodTakenN",0.0))+n
	_add_lot(c,"madeira",take,take,n,"land")
	return _r(true,"Madeira recolhida: %.1f kg C." % take,{"minutes":maxi(1,roundi(20.0*Progress.minutes_mult(c,"coleta")))})

static func repair_info(c: Dictionary,id: String) -> Dictionary:
	var d=STRUCTS.get(id)
	if d==null or not d.has("to"):
		return {}
	var s: Dictionary=c.structures[id]
	return {"id":id,"name":d.name,"state":s.state,"done":s.state==d.to,"wood":snappedf(d.wood*Progress.repair_wood_mult(c),0.01),"minutes":maxi(1,roundi(d.minutes*Progress.minutes_mult(c,"construcao"))),"have":qty(c,"madeira")}

static func start_repair(state: Dictionary,id: String) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var d=STRUCTS.get(id)
	if d==null:
		return _r(false,"Estrutura desconhecida.")
	if not d.has("to"):
		return _r(false,"%s: não pode ser reformado nesta fase." % d.name)
	if c.structures[id].state==d.to:
		return _r(false,"%s já está reformado." % d.name)
	if c.work!=null:
		return _r(false,"Termine ou cancele a obra atual.")
	var wood: float=snappedf(d.wood*Progress.repair_wood_mult(c),0.01)
	var minutes: int=maxi(1,roundi(d.minutes*Progress.minutes_mult(c,"construcao")))
	if qty(c,"madeira")<wood-1e-9:
		return _r(false,"Falta madeira: %.1f de %.1f kg C." % [qty(c,"madeira"),wood])
	var lot=_take(c,"madeira",wood)
	c.work={"id":id,"remaining":float(minutes),"total":float(minutes),"C":lot.C,"N":lot.N,"wood":wood}
	return _r(true,"Obra iniciada: %s (%d min)." % [d.name,minutes])

static func upgrade_info(c: Dictionary,id: String) -> Dictionary:
	var d=UPGRADES.get(id)
	if d==null:
		return {}
	var ok_req: bool=str(c.structures[str(d.req[0])].state)==str(d.req[1])
	return {"id":id,"name":d.name,"efeito":d.efeito,"done":has_upgrade(c,id),"req_ok":ok_req,"wood":snappedf(float(d.wood)*Progress.repair_wood_mult(c),0.01),"money":int(d.money),"minutes":maxi(1,roundi(float(d.minutes)*Progress.minutes_mult(c,"construcao"))),"have":qty(c,"madeira")}

static func start_upgrade(state: Dictionary,id: String) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var d=UPGRADES.get(id)
	if d==null:
		return _r(false,"Melhoria desconhecida.")
	var info: Dictionary=upgrade_info(c,id)
	if info.done:
		return _r(false,"%s já foi construída." % d.name)
	if not info.req_ok:
		return _r(false,"%s exige %s %s primeiro." % [d.name,str(STRUCTS[str(d.req[0])].name).to_lower(),"reformado" if str(d.req[1]).begins_with("repar") else str(d.req[1])])
	if c.work!=null:
		return _r(false,"Termine ou cancele a obra atual.")
	if qty(c,"madeira")<float(info.wood)-1e-9:
		return _r(false,"Falta madeira: %.1f de %.1f kg C." % [qty(c,"madeira"),float(info.wood)])
	if int(c.money)<int(info.money):
		return _r(false,"Saldo insuficiente: %d de %d moedas." % [int(c.money),int(info.money)])
	var lot=_take(c,"madeira",float(info.wood))
	c.money-=int(info.money)
	c.fin.expenses=int(c.fin.get("expenses",0))+int(info.money)
	_log(c,"Melhoria %s: -%d moedas" % [d.name,int(info.money)])
	c.work={"id":id,"kind":"upgrade","remaining":float(info.minutes),"total":float(info.minutes),"C":lot.C,"N":lot.N,"wood":float(info.wood),"money":int(info.money)}
	return _r(true,"Obra iniciada: %s (%d min, %d moedas)." % [d.name,int(info.minutes),int(info.money)])

## Advances the construction by game minutes; completes it exactly once.
static func progress_work(state: Dictionary,minutes: float) -> Array:
	var c: Dictionary=state.farm.campaign
	var ev: Array=[]
	if c.work==null:
		return ev
	c.work.remaining-=minutes
	if c.work.remaining<=0:
		var id: String=c.work.id
		if str(c.work.get("kind",""))=="upgrade":
			if not c.has("upgrades"):
				c.upgrades={}
			c.upgrades[id]=true
			ev.append("%s concluída: %s" % [UPGRADES[id].name,UPGRADES[id].efeito])
		else:
			c.structures[id].state=STRUCTS[id].to
			ev.append("%s reformado." % STRUCTS[id].name)
		c.counters.structC+=c.work.C
		state.farm.garden.structN=float(state.farm.garden.get("structN",0.0))+c.work.N
		c.work=null
		ev.append_array(Progress.award(state,"construcao",25,"repairs"))
	return ev

static func cancel_work(state: Dictionary) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	if c.work==null:
		return _r(false,"Nenhuma obra em andamento.")
	var w: Dictionary=c.work
	var spent: float=1.0-w.remaining/w.total
	var keep: float=1.0-0.1*clampf(spent*2.0,0.0,1.0)    # up to 10% of the wood is lost
	var back_c: float=w.C*keep
	var back_n: float=w.N*keep
	_add_lot(c,"madeira",w.wood*keep,back_c,back_n,"land")
	var lost_c: float=w.C-back_c
	var lost_n: float=w.N-back_n
	# lost wood returns to the yard as debris (undoes part of the withdrawal)
	var yard: Dictionary=state.farm.world.cells[int(state.farm.world.steward.home)].soil
	yard.woodC+=lost_c/AREA
	yard.woodN+=lost_n/AREA
	state.farm.garden.woodTakenC-=lost_c
	state.farm.garden.woodTakenN-=lost_n
	if str(w.get("kind",""))=="upgrade":
		var back_money: int=int(floor(float(w.money)*0.9))      # moedas: 90% de volta (10% de perda em materiais miúdos)
		c.money+=back_money
		c.fin.expenses=maxi(0,int(c.fin.get("expenses",0))-back_money)
		_log(c,"Melhoria cancelada: +%d moedas" % back_money)
	c.work=null
	return _r(true,"Obra cancelada; madeira devolvida (%.0f%%)." % (keep*100.0))

# ------------------------------------------------------------------ crops
static func crop_window(crop: String,month: int,temp: float) -> bool:
	var d: Dictionary=CROPS[crop]
	return d.months.has(month) and temp>=d.tmin

## Mesma validação usada pela ação real e pela consulta da horta.
static func plant_block(state: Dictionary,index: int,crop: String,month: int,temp: float) -> String:
	var c: Dictionary=state.farm.campaign
	var key: String=str(index)
	if not c.plots.has(key):
		return "Aproxime-se de um canteiro."
	if c.plots[key].crop!=null:
		return "Este canteiro já está plantado."
	var d: Dictionary=CROPS.get(crop,{})
	if d.is_empty():
		return "Cultura desconhecida."
	if qty(c,d.seed)<1.0:
		return "Você não tem %s." % ITEMS[d.seed].name
	if state.farm.world.cells[index].soil.snow>0:
		return "Aguarde o degelo para plantar."
	if not d.months.has(month):
		return "Fora da época de plantio de %s." % d.name
	if temp<float(d.tmin):
		return "Temperatura local baixa para %s (mín. %.0f °C)." % [d.name,float(d.tmin)]
	return ""

static func plant(state: Dictionary,index: int,crop: String,month: int,temp: float) -> Dictionary:
	var why: String=plant_block(state,index,crop,month,temp)
	if why!="":
		return _r(false,why)
	var c: Dictionary=state.farm.campaign
	var farm: Dictionary=state.farm
	var key: String=str(index)
	var d: Dictionary=CROPS[crop]
	var lot=_take(c,d.seed,1.0)
	var soil: Dictionary=farm.world.cells[index].soil
	soil.legumeCarbon+=lot.C/AREA
	soil.legumeNitrogen+=lot.N/AREA
	soil.plantC=soil.grassCarbon+soil.legumeCarbon
	soil.plantN=soil.grassNitrogen+soil.legumeNitrogen
	var g: Dictionary=farm.garden
	g.extraInC=float(g.get("extraInC",0.0))+lot.C
	g.extraInN=float(g.get("extraInN",0.0))+lot.N
	c.plots[key].crop=crop
	for p in g.plots:
		if int(p.index)==index:
			p.plantedDay=farm.world.day
			p.cutDay=null
	return _r(true,"%s plantada." % d.name)

static func crop_progress(state: Dictionary,index: int) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var key=str(index)
	if not c.plots.has(key) or c.plots[key].crop==null:
		return {"kind":"empty","progress":0.0}
	var d: Dictionary=CROPS[c.plots[key].crop]
	var plot=null
	for p in state.farm.garden.plots:
		if int(p.index)==index:
			plot=p
	var s: Dictionary=state.farm.world.cells[index].soil
	var base: int=int(plot.cutDay) if plot.cutDay!=null else int(plot.plantedDay)
	var days: int=int(state.farm.world.day)-base
	var need: float=float(d.days) if plot.cutDay==null else float(d.regrow)
	var prog=minf(1.0,minf(days/need,s.legumeCarbon*AREA/(Farm.START_C*1.5)))
	var kind="growing"
	if s.snow>0:
		kind="frozen"
	elif prog>=1.0:
		kind="ready"
	return {"kind":kind,"progress":maxf(0.0,prog),"days":days,"crop":c.plots[key].crop,"min_days_left":maxi(0,ceili(need)-days),"regrowing":plot.cutDay!=null}

static func harvest(state: Dictionary,index: int) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var info=crop_progress(state,index)
	if info.kind=="empty":
		return _r(false,"Plante o canteiro antes de colher.")
	if info.kind!="ready":
		return _r(false,"Ainda não está pronta (%d%%)." % int(info.progress*100.0))
	var d: Dictionary=CROPS[info.crop]
	var item: Dictionary=ITEMS[d.item]
	var farm: Dictionary=state.farm
	# Land.harvest is non-mutating: it returns the new farm with the withdrawal applied.
	var n=Land.harvest(farm,index,0.35)
	var cc: float=n.foodLedger.harvestC-farm.foodLedger.harvestC
	var nn: float=n.foodLedger.harvestN-farm.foodLedger.harvestN
	var fresh: float=cc/(C_FRAC*d.dm)
	if weight_kg(c)+fresh>capacity_kg(c):
		return _r(false,"Sem espaço para guardar a colheita (%.0f kg). Venda ou reforme o depósito." % fresh)
	state.farm=n
	_add_lot(c,d.item,fresh,cc,nn,"land")
	# Production history survives selling the whole lot or losing the crop.
	# Optional on old saves; resident orders must not infer every crop from one.
	if not c.counters.has("harvested_crops"):
		c.counters["harvested_crops"]={}
	c.counters.harvested_crops[d.item]=int(c.counters.harvested_crops.get(d.item,0))+1
	for p in state.farm.garden.plots:
		if int(p.index)==index:
			p.cutDay=state.farm.world.day
	return _r(true,"Colheita: %.1f kg de %s." % [fresh,item.name],{"minutes":25})

# ------------------------------------------------------------------ market
static func price_buy(c: Dictionary,item: String) -> int:
	ensure_market(c)
	var m: Dictionary=c.market[item]
	return _price_buy_from_market(item,m)

static func _price_buy_from_market(item: String,m: Dictionary) -> int:
	var scarcity: float=1.0-clampf(m.stock/maxf(m.cap,1.0),0.0,1.0)
	return maxi(1,roundi(ITEMS[item].price*(1.0+0.35*scarcity)))

static func price_sell(c: Dictionary,item: String,month: int) -> int:
	ensure_market(c)
	var it: Dictionary=ITEMS[item]
	var m: Dictionary=c.market[item]
	var season: float=1.0
	if item=="alface":
		season=1.15 if (month>=9 or month<=1) else (0.9 if month in [5,6,7] else 1.0)
	return maxi(0,roundi(it.price*season*(1.0-0.55*clampf(m.sat,0.0,1.0))))

static func _tx(c: Dictionary,tx_id: String) -> bool:
	if tx_id!="" and c.tx.has(tx_id):
		return true
	return false

## The same read-only reason drives the shop button and the transaction.
static func buy_block(state: Dictionary,item: String,amount: float,hens_alive: int=0) -> String:
	var c: Dictionary=state.farm.campaign
	var it=ITEMS.get(item)
	if it==null or not it.has("stock"):
		return "Item não está à venda."
	if not is_finite(amount) or amount<=0.0:
		return "Quantidade inválida."
	if it.kind in ["animal","seed"] and amount!=floorf(amount):
		return "Animais e bandejas de mudas são vendidos em unidades inteiras."
	var gate: String=skill_gate(c,item)
	if gate!="":
		return gate
	# Older saves can lack a catalog entry. Reading its initial stock must not
	# insert it until a purchase succeeds (price_buy keeps its legacy migration).
	var m: Dictionary=c.market.get(item,{"stock":float(it.stock),"cap":float(it.stock),"sat":0.0})
	if m.stock<amount-1e-9:
		return "O vendedor só tem %.1f %s." % [float(m.stock),str(it.unit)]
	if item=="vaca":
		if c.structures.cerca_horta.state!="reparada":
			return "A vaca precisa de pasto cercado: reforme a cerca antes."
		if c.structures.deposito.state!="reparado":
			return "Guardar leite e feno exige o depósito reformado."
		if _owned_animals(state,"cow")+_pending_animals(c,item)+amount>MAX_COWS:
			return "A propriedade comporta %d vaca leiteira por enquanto." % MAX_COWS
	if item=="galo":
		if c.structures.galinheiro.state!="reparado":
			return "O galinheiro precisa estar reformado antes de receber o galo."
		if _owned_animals(state,"rooster")+_pending_animals(c,item)+amount>MAX_ROOSTERS:
			return "O galinheiro comporta %d galo; mais de um briga pelas galinhas." % MAX_ROOSTERS
	if item=="galinha":
		if c.structures.galinheiro.state!="reparado":
			return "O galinheiro precisa estar reformado antes de receber galinhas."
		var hens: int=maxi(hens_alive,_owned_animals(state,"hen"))
		if hens+_pending_animals(c,item)+amount>max_hens(c):
			return "O galinheiro comporta no máximo %d galinhas%s." % [max_hens(c),"" if has_upgrade(c,"galinheiro_ampliado") else " (amplie o galinheiro em Obras)"]
	var unit_price: int=_price_buy_from_market(item,m)
	var total: int=unit_price*int(ceil(amount))
	if c.money<total:
		return "Saldo insuficiente: %d de %d moedas." % [c.money,total]
	if it.kind!="animal":
		var storage: Dictionary=storage_info(c)
		if item_weight_kg(item,amount)>float(storage.free_for_orders)+1e-9:
			return "Espaço para novos pedidos: %.1f kg. Use ou venda estoque, cancele um pedido em trânsito ou amplie o armazenamento." % float(storage.free_for_orders)
	return ""

static func _owned_animals(state: Dictionary,kind: String) -> int:
	var owned: int=0
	for a in state.fauna.animals:
		if a.alive and a.kind==kind and str(a.get("owner",""))!="":
			owned+=1
	return owned

static func _pending_animals(c: Dictionary,item: String) -> float:
	var pending: float=0.0
	for o in c.orders:
		if o.item==item and o.status in ["reserved","in_transit"]:
			pending+=float(o.qty)
	return pending

static func buy(state: Dictionary,item: String,amount: float,tx_id: String,hens_alive: int=0) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	if _tx(c,tx_id):
		return _r(true,"Pedido já registrado.",{"duplicate":true})
	var why: String=buy_block(state,item,amount,hens_alive)
	if why!="":
		return _r(false,why)
	ensure_market(c)
	var it: Dictionary=ITEMS[item]
	var m: Dictionary=c.market[item]
	var total: int=price_buy(c,item)*int(ceil(amount))
	c.money-=total
	c.fin.expenses+=total
	m.stock-=amount
	var order={"id":"o%d" % c.next_id,"item":item,"qty":amount,"price":total,"status":"in_transit","due_day":int(state.farm.world.day)+DELIVERY_DAYS,"tx":tx_id}
	c.next_id+=1
	c.orders.append(order)
	if tx_id!="":
		c.tx[tx_id]=order.id
	_log(c,"compra %s x%s -%d" % [item,str(amount),total])
	return _r(true,"Pedido %s: %s x%s por %d moedas (entrega amanhã)." % [order.id,it.name,str(amount),total],{"order":order.id})

static func _pending_weight(c: Dictionary) -> float:
	var pending: float=0.0
	for o in c.orders:
		if o.status in ["reserved","in_transit"]:
			pending+=item_weight_kg(str(o.item),float(o.qty))
	return pending

static func cancel_order(state: Dictionary,order_id: String) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	for o in c.orders:
		if o.id==order_id:
			if o.status!="in_transit":
				return _r(false,"Pedido já entregue ou encerrado.")
			o.status="cancelled"
			c.money+=int(o.price)
			c.fin.expenses-=int(o.price)
			c.market[o.item].stock=minf(c.market[o.item].cap,c.market[o.item].stock+o.qty)
			_log(c,"cancelado %s +%d" % [order_id,o.price])
			return _r(true,"Pedido cancelado e valor devolvido.")
	return _r(false,"Pedido inexistente.")

## M18 lote 3 (mundo vivo/economia): dia de feira no mercado comunitário — a cada 7 dias (dia 6 do ciclo) quem vende lá recebe +10%. Só vale com o herói no mercado; o preço-base e a saturação não mudam.
const FEIRA_BONUS=0.10
static func feira_dia(day: int) -> bool:
	return posmod(day,7)==6

## Preço total exibido e cobrado pela mesma fórmula, incluindo habilidades e feira.
static func sell_quote(c: Dictionary,item: String,amount: float,month: int,extra_bonus: float=0.0) -> int:
	return roundi(price_sell(c,item,month)*amount*(1.0+Progress.sell_bonus(c,item)+extra_bonus))

static func sell(state: Dictionary,item: String,amount: float,tx_id: String,month: int,extra_bonus: float=0.0) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	ensure_market(c)
	if _tx(c,tx_id):
		return _r(true,"Venda já registrada.",{"duplicate":true})
	var it=ITEMS.get(item)
	if it==null or not c.market.has(item) or not it.has("sell_cap"):
		return _r(false,"O mercado não compra isso.")
	if amount<=0 or qty(c,item)<amount-1e-9:
		return _r(false,"Você não tem essa quantidade.")
	var m: Dictionary=c.market[item]
	var total: int=sell_quote(c,item,amount,month,extra_bonus)
	var lot=_take(c,item,amount)
	c.money+=total
	c.fin.income+=total
	c.counters.soldC+=lot.C
	c.counters.soldN+=lot.N
	m.sat=minf(1.0,m.sat+amount/m.cap)
	if tx_id!="":
		c.tx[tx_id]=total
	_log(c,"venda %s x%.1f +%d" % [item,amount,total])
	return _r(true,"Vendido: %.1f %s por %d moedas." % [amount,it.unit,total],{"total":total})

static func _log(c: Dictionary,text: String) -> void:
	c.fin.log.append(text)
	if c.fin.log.size()>40:
		c.fin.log=c.fin.log.slice(c.fin.log.size()-40)

## Pickup of delivered goods (the delivery box at the gate). Animals are spawned by WorldSim.
static func collect_delivered(state: Dictionary) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var got: Array=[]
	var left: Array=[]
	var room: float=maxf(0.0,capacity_kg(c)-weight_kg(c))
	var received_kg: float=0.0
	for d in c.delivered:
		var it: Dictionary=ITEMS[d.item]
		var unit_kg: float=item_weight_kg(str(d.item),1.0)
		if unit_kg<=0.0:
			# Animals arrive through WorldSim, never as inventory cargo.
			left.append(d)
			continue
		var full: float=float(d.qty)
		var amount: float=minf(full,room/unit_kg)
		if full*unit_kg<=room+1e-9:
			# Preserve already paid fractional trays from older saves when the
			# whole remainder fits; new purchases require whole trays.
			amount=full
		elif it.kind in ["seed","egg"]:
			amount=floorf(amount+1e-9)
		if amount<=0.0:
			left.append(d)
			continue
		var share: float=amount/full
		var cc: float=float(d.C)*share
		var nn: float=float(d.N)*share
		_add_lot(c,str(d.item),amount,cc,nn,"external")
		var mass: float=amount*unit_kg
		room=maxf(0.0,room-mass)
		received_kg+=mass
		got.append("%s x%s" % [it.name,str(amount)])
		if amount<full:
			var rest: Dictionary=d.duplicate(true)
			rest.qty=full-amount
			rest.C=float(d.C)-cc
			rest.N=float(d.N)-nn
			left.append(rest)
	c.delivered=left
	if got.is_empty():
		return _r(false,"Nada para receber." if left.is_empty() else "Falta espaço para receber a entrega.")
	var remaining_kg: float=float(storage_info(c).awaiting_pickup)
	var message: String="Recebido: %s." % ", ".join(got)
	if not left.is_empty():
		message+=" Restam %.2f kg na caixa; libere espaço para retirar." % remaining_kg
	return _r(true,message,{"received_kg":received_kg,"remaining_kg":remaining_kg,"partial":not left.is_empty()})

# ------------------------------------------------------------------ trough / eggs / doors
static func fill_trough(state: Dictionary,kg: float) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	if c.structures.galinheiro.state!="reparado":
		return _r(false,"O galinheiro está em ruínas.")
	if qty(c,"racao")<kg-1e-9:
		return _r(false,"Você não tem ração suficiente.")
	if c.trough.C/FEED_C_PER_KG+kg>6.0:
		return _r(false,"O cocho está cheio.")
	var lot=_take(c,"racao",kg)
	c.trough.C+=lot.C
	c.trough.N+=lot.N
	return _r(true,"Ração colocada no cocho: %.1f kg." % kg)

## Hay into the manger (cow feed). Cap 20 kg of hay; refuses without a cow to feed or without hay.
static func fill_manger(state: Dictionary,kg: float) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	if not c.has("manger"):
		c["manger"]={"C":0.0,"N":0.0}
	if qty(c,"feno")<kg-1e-9:
		return _r(false,"Você não tem feno suficiente.")
	if c.manger.C/0.42+kg>20.0:
		return _r(false,"A manjedoura está cheia.")
	var lot=_take(c,"feno",kg)
	c.manger.C+=lot.C
	c.manger.N+=lot.N
	return _r(true,"Feno na manjedoura: %.1f kg." % kg)

static func toggle_door(state: Dictionary,id: String) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	if c.structures.galinheiro.state!="reparado":
		return _r(false,"A porta do galinheiro não funciona: reforme-o primeiro.")
	c.doors[id]=not c.doors[id]
	return _r(true,"Porta do galinheiro %s." % ("aberta" if c.doors[id] else "fechada"))

## Milking: moves the milk in the udder pool to the inventory (same C/N). Needs the player to carry it (weight) and the depot for storage.
static func milk_block(state: Dictionary) -> String:
	var c: Dictionary=state.farm.campaign
	var p: Dictionary=c.get("milk",{"L":0.0})
	if float(p.L)<0.5:
		return "Ainda não há leite para ordenhar."
	if weight_kg(c)+float(p.L)>capacity_kg(c):
		return "Você não consegue carregar mais."
	return ""

static func milk_cow(state: Dictionary) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var why: String=milk_block(state)
	if why!="":
		return _r(false,why)
	var p: Dictionary=c.milk
	var l: float=float(p.L)
	_add_lot(c,"leite",l,float(p.C),float(p.N),"external")
	p.L=0.0
	p.C=0.0
	p.N=0.0
	p.stale=0
	return _r(true,"Ordenha: %.1f L de leite." % l,{"litros":l})

## Daily fish dynamics against the aquatic model (called by WorldSim after the aquatic step). Returns nothing; mutates both sides consistently.
static func fish_daily(state: Dictionary) -> void:
	var c: Dictionary=state.farm.campaign
	if not c.has("fish"):
		c["fish"]={"C":0.0,"N":0.0,"caught":0}
	var f: Dictionary=c.fish
	var aq: Dictionary=state.aquatic
	if aq.is_empty() or not aq.has("reaches"):
		return
	var dead_c: float=float(f.C)*FISH_DEATH
	var dead_n: float=float(f.N)*FISH_DEATH
	if dead_c>0.0:
		var r0: Dictionary=aq.reaches[0]
		r0.detC+=dead_c
		r0.detN+=dead_n
		aq.ledger.carbonIn+=dead_c
		aq.ledger.nitrogenIn+=dead_n
		f.C=float(f.C)-dead_c
		f.N=float(f.N)-dead_n
	var room: float=maxf(0.0,FISH_CAP_C-float(f.C))
	var want_c: float=minf(room,FISH_GROWTH*FISH_CAP_C)
	var avail_c: float=0.0
	var avail_n: float=0.0
	for r in aq.reaches:
		avail_c+=float(r.detC)*0.2           # at most a fifth of the detritus is ever available to fish
		avail_n+=float(r.detN)*0.2
	var take_c: float=minf(want_c,avail_c)
	var take_n: float=take_c/FISH_CN
	if take_n>avail_n:
		take_n=avail_n
		take_c=take_n*FISH_CN
	if take_c<=1e-9:
		return
	var share_c: float=take_c/maxf(avail_c,1e-12)
	var share_n: float=take_n/maxf(avail_n,1e-12)
	for r in aq.reaches:
		r.detC-=float(r.detC)*0.2*share_c
		r.detN-=float(r.detN)*0.2*share_n
	aq.ledger.carbonOut+=take_c
	aq.ledger.nitrogenOut+=take_n
	f.C=float(f.C)+take_c
	f.N=float(f.N)+take_n

static func fish_block(state: Dictionary) -> String:
	var c: Dictionary=state.farm.campaign
	if c.needs.energy<0.15:
		return "Você está cansado demais para pescar."
	if weight_kg(c)+FISH_CATCH_KG>capacity_kg(c):
		return "Você não consegue carregar mais."
	return ""

## One fishing attempt: chance follows the real stock; a catch removes exactly its matter from the stock. Returns {ok, caught, message}.
static func fish_attempt(state: Dictionary,day: int) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var why: String=fish_block(state)
	if why!="":
		return _r(false,why)
	if not c.has("fish"):
		c["fish"]={"C":0.0,"N":0.0,"caught":0}
	var f: Dictionary=c.fish
	c.needs.energy=maxf(0.0,c.needs.energy-0.03)
	var attempts: int=int(c.counters.get("fishAttempts",0))
	c.counters["fishAttempts"]=attempts+1
	var per_fish_c: float=FISH_CATCH_KG*0.25*C_FRAC          # dry matter 25% of fresh mass
	var dens: float=clampf(float(f.C)/FISH_CAP_C,0.0,1.0)
	if float(f.C)<per_fish_c+1e-9:
		return _r(true,"Nenhum peixe mordeu: o riacho está quase sem peixes. Dê tempo para ele se recuperar.",{"caught":false})
	var lvl: int=Progress.level(c,"pesca")
	var chance: float=clampf(0.15+0.5*dens+0.04*float(lvl),0.0,0.85)
	var x: int=(((day+13)*0x9e3779b1)^((attempts+1)*0x85ebca6b))&0xFFFFFFFF
	x=((x^(x>>16))*0x7feb352d)&0xFFFFFFFF
	var roll: float=float((x^(x>>15))&0xFFFFFFFF)/4294967296.0
	if roll>chance:
		return _r(true,"O peixe não mordeu desta vez.",{"caught":false})
	var share: float=per_fish_c/float(f.C)
	var n_take: float=float(f.N)*share
	f.C=float(f.C)-per_fish_c
	f.N=float(f.N)-n_take
	f["caught"]=int(f.get("caught",0))+1
	_add_lot(c,"peixe",FISH_CATCH_KG,per_fish_c,n_take,"external")
	return _r(true,"Você pescou um peixe (%.1f kg)." % FISH_CATCH_KG,{"caught":true})

## Brooding: the eggs in the nest are set under a hen when the farm has a rooster (fertile eggs) and an adult, well fed, laying-age hen.
## `hen_id` (>=0) is resolved by WorldSim from the live fauna; a failure message explains the missing condition.
static func brood_block(state: Dictionary,hen_id: int,has_rooster: bool) -> String:
	var c: Dictionary=state.farm.campaign
	if not c.has("brood"):
		c["brood"]={"eggs":0,"C":0.0,"N":0.0,"day":0,"hen":-1}
	if int(c.brood.eggs)>0:
		return "Uma choca já está em andamento (%d ovos). Aguarde os pintinhos." % int(c.brood.eggs)
	if int(c.nest.eggs)<1:
		return "Não há ovos no ninho para chocar."
	if not has_rooster:
		return "Sem galo os ovos não são férteis. Compre um galo na loja."
	if hen_id<0:
		return "Nenhuma galinha adulta e bem alimentada para chocar agora."
	return ""

static func start_brood(state: Dictionary,hen_id: int,has_rooster: bool) -> Dictionary:
	var why: String=brood_block(state,hen_id,has_rooster)
	if why!="":
		return _r(false,why)
	var c: Dictionary=state.farm.campaign
	var n: int=mini(int(c.nest.eggs),4)
	var per_c: float=float(c.nest.C)/float(maxi(1,int(c.nest.eggs)))
	var per_n: float=float(c.nest.N)/float(maxi(1,int(c.nest.eggs)))
	c.nest.eggs=int(c.nest.eggs)-n
	c.nest.C=maxf(0.0,float(c.nest.C)-per_c*n)
	c.nest.N=maxf(0.0,float(c.nest.N)-per_n*n)
	c.brood={"eggs":n,"C":per_c*n,"N":per_n*n,"day":int(state.farm.world.day),"hen":hen_id}
	_log(c,"choca iniciada com %d ovos" % n)
	return _r(true,"A galinha chocou %d ovos: em 21 dias podem nascer pintinhos. Ela não bota enquanto choca." % n,{"eggs":n})

static func collect_eggs(state: Dictionary) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var n: int=int(c.nest.eggs)
	if n<=0:
		return _r(false,"Não há ovos no ninho.")
	if weight_kg(c)+n*ITEMS.ovo.fresh_kg>capacity_kg(c):
		return _r(false,"Você não consegue carregar mais.")
	_add_lot(c,"ovo",float(n),c.nest.C,c.nest.N,"external")
	c.nest.eggs=0
	c.nest.C=0.0
	c.nest.N=0.0
	return _r(true,"%d ovos coletados." % n)

## Door/fence state used by predation (both observed and LOD): secure when the coop is repaired
## and its door is closed.
static func coop_secure(c: Dictionary) -> bool:
	return c.structures.galinheiro.state=="reparado" and not c.doors.galinheiro

## Derived hen welfare (0..1, no mass): fed share of the day's target, coop repaired, door closed at night. Used for
## warnings and the status screen; it never creates or removes matter.
## Cow welfare (owned cows): fed share, pasture/fence, uncollected milk; guidance text for the vet. Never silent: n=0 says so explicitly.
static func welfare_cows(state: Dictionary) -> Dictionary:
	var Fauna=load("res://scripts/sim/fauna_eco.gd")
	var c: Dictionary=state.farm.campaign
	var cows: Array=[]
	for a in Fauna.alive_of(state.fauna,"cow"):
		if str(a.get("owner",""))!="":
			cows.append(a)
	if cows.is_empty():
		return {"n":0,"score":1.0,"fed":1.0,"label":"sem vacas","tips":[]}
	var fed=0.0
	for a in cows:
		# today's meal share OR body condition (reserve), whichever is higher: at the start of a day nobody has eaten yet
		var today: float=clampf(float(a.fedToday)/maxf(Fauna.intake_target(a),1e-9),0.0,1.0)
		var cond: float=clampf(float(a.reserve.C)/float(Fauna.SPECIES.cow.reserve),0.0,1.0)
		fed+=maxf(today,cond)
	fed/=float(cows.size())
	var tips: Array=[]
	var p: Dictionary=c.get("milk",{"L":0.0,"stale":0})
	if float(p.L)>=8.0:
		tips.append("Há %.0f L de leite sem ordenhar: ordenhe para a vaca não secar." % float(p.L))
	if fed<0.6:
		tips.append("A vaca está magra e comendo pouco: o pasto não basta, ponha feno na manjedoura.")
	var score: float=0.7*fed+0.3*(1.0 if float(p.L)<8.0 else 0.4)
	return {"n":cows.size(),"score":score,"fed":fed,"label":"bem" if score>=0.75 else ("regular" if score>=0.5 else "mal"),"tips":tips}

static func welfare(state: Dictionary) -> Dictionary:
	var Fauna=load("res://scripts/sim/fauna_eco.gd")
	var c: Dictionary=state.farm.campaign
	var hens: Array=[]
	for a in Fauna.alive_of(state.fauna,"hen"):
		if str(a.get("owner",""))!="":
			hens.append(a)
	if hens.is_empty():
		return {"n":0,"score":1.0,"fed":1.0,"label":"sem galinhas","tips":[]}
	var fed=0.0
	for a in hens:
		fed+=clampf(float(a.fedToday)/maxf(Fauna.intake_target(a),1e-9),0.0,1.0)
	fed/=float(hens.size())
	var secure: bool=coop_secure(c)
	var score: float=0.6*fed+0.25*(1.0 if c.structures.galinheiro.state=="reparado" else 0.0)+0.15*(1.0 if secure else 0.4)
	var tips: Array=[]
	if fed<0.5 and c.trough.C<0.02:
		tips.append("O cocho está vazio: ponha ração.")
	if not secure:
		tips.append("Feche a porta do galinheiro à noite: a raposa ronda.")
	return {"n":hens.size(),"score":score,"fed":fed,"label":"bem" if score>=0.75 else ("regular" if score>=0.5 else "mal"),"tips":tips}

# ------------------------------------------------------------------ daily
## Called once per simulated day by WorldSim (before the land tick). Returns events and a list of
## deliveries that need the scene/fauna (hens).
## ---- stove / fireplace (M13): the only source of chimney smoke. It burns real wood from the inventory (carbon leaves through the burned counter).
const HEAT_WOOD=0.35          ## kg C of wood burned per cold day to heat the house
static func now_min(state: Dictionary) -> float:
	return float(state.farm.world.day)*1440.0+float(state.minute)

static func stove_lit(state: Dictionary) -> bool:
	var c: Dictionary=state.farm.campaign
	return c.has("fire") and float(c.fire.get("until",-1.0))>now_min(state)

static func light_stove(state: Dictionary,hours: float,why: String) -> void:
	var c: Dictionary=state.farm.campaign
	var until: float=maxf(float(c.get("fire",{}).get("until",-1.0)),now_min(state)+hours*60.0)
	c["fire"]={"until":until,"why":why}

static func house_lived_in(state: Dictionary) -> bool:
	var c: Dictionary=state.farm.campaign
	var pr: Dictionary=Progress.ensure(c)
	return str(c.structures.casa.state) in ["habitavel","melhorada","melhorado"] and int(pr.stats.get("nights",0))>=1

## Cold day with an inhabited house and wood in the pantry: the stove heats it all day and burns HEAT_WOOD. Returns a message ("" when nothing happened).
static func heat_house(state: Dictionary,temp: float) -> String:
	if temp>=8.0 or not house_lived_in(state):
		return ""
	var c: Dictionary=state.farm.campaign
	if qty(c,"madeira")<HEAT_WOOD-1e-9:
		return "Frio e sem lenha para aquecer a casa: o descanso rende menos."
	var lot=_take(c,"madeira",HEAT_WOOD)
	if lot.is_empty():
		return ""
	c.counters["burnedC"]=float(c.counters.get("burnedC",0.0))+float(lot.C)
	c.counters["burnedN"]=float(c.counters.get("burnedN",0.0))+float(lot.N)
	light_stove(state,13.0,"aquecer")
	return "O fogão aqueceu a casa e queimou %.2f kg C de lenha." % float(lot.C)

static func daily(state: Dictionary,month: int,temp: float) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var day: int=int(state.farm.world.day)
	var events: Array=[]
	var spawn: Array=[]
	var heat_msg: String=heat_house(state,temp)
	if heat_msg!="":
		events.append(heat_msg)
	ensure_market(c)
	# market: restock vendor, relax saturation
	for k in c.market:
		var m: Dictionary=c.market[k]
		if ITEMS[k].has("stock"):
			m.stock=minf(m.cap,m.stock+maxf(1.0,m.cap*0.15))
		m.sat=maxf(0.0,m.sat*0.88-0.01)
	# WorldSim calls this before Farm.step increments the day. due_day names
	# the morning that begins now, not the day that just ended.
	var arrival_day: int=day+1
	for o in c.orders:
		if o.status=="in_transit" and arrival_day>=int(o.due_day):
			o.status="delivered"
			var it: Dictionary=ITEMS[o.item]
			if it.kind=="animal":
				spawn.append({"item":o.item,"qty":int(o.qty),"order":o.id})
				events.append("Chegou %s: %d." % [it.name,int(o.qty)])
			else:
				c.delivered.append({"item":o.item,"qty":o.qty,"C":it.C*o.qty,"N":it.N*o.qty})
				c.counters.boughtC+=it.C*o.qty
				c.counters.boughtN+=it.N*o.qty
				events.append("Entrega na caixa do portão: %s." % it.name)
	# spoilage of perishables (stored lots decay slower in a repaired depot)
	var yard: Dictionary=state.farm.world.cells[int(state.farm.world.steward.home)].soil
	var g: Dictionary=state.farm.garden
	for k in c.inv.keys():
		var l: Dictionary=c.inv[k]
		l.age+=1.0
		var f: float=spoilage_fraction(c,k,float(l.age))
		if f<=0.0:
			continue
		var lost_q: float=l.qty*f
		var lc: float=l.C*f
		var ln: float=l.N*f
		l.qty-=lost_q
		l.C-=lc
		l.N-=ln
		yard.litterC+=lc/AREA
		yard.litterN+=ln/AREA
		c.counters.spoilC+=lc
		c.counters.spoilN+=ln
		if l.origin=="land":
			g.mulchedC=float(g.get("mulchedC",0.0))+lc
			g.mulchedN=float(g.get("mulchedN",0.0))+ln
		else:
			g.extraInC=float(g.get("extraInC",0.0))+lc
			g.extraInN=float(g.get("extraInN",0.0))+ln
		if l.qty<1e-4:
			# dust returns to the yard too
			yard.litterC+=l.C/AREA
			yard.litterN+=l.N/AREA
			if l.origin=="land":
				g.mulchedC+=l.C
				g.mulchedN+=l.N
			else:
				g.extraInC+=l.C
				g.extraInN+=l.N
			c.counters.spoilC+=l.C
			c.counters.spoilN+=l.N
			c.inv.erase(k)
	# frost kills tender crops: plant carbon goes to litter (internal transfer)
	for key in c.plots:
		var crop=c.plots[key].crop
		if crop==null:
			continue
		var d: Dictionary=CROPS[crop]
		var s: Dictionary=state.farm.world.cells[int(key)].soil
		var cell_t: float=temp-(state.farm.world.cells[int(key)].z-650.0)*0.0065
		if cell_t<=d.frost_kill:
			s.litterC+=s.legumeCarbon
			s.litterN+=s.legumeNitrogen
			s.legumeCarbon=0.0
			s.legumeNitrogen=0.0
			s.plantC=s.grassCarbon
			s.plantN=s.grassNitrogen
			c.plots[key].crop=null
			for p in state.farm.garden.plots:
				if int(p.index)==int(key):
					p.plantedDay=null
					p.cutDay=null
			events.append("A geada matou a cultura do canteiro %s." % key)
	return {"events":events,"spawn":spawn}

# ------------------------------------------------------------------ validation / report
static func validate(state: Dictionary) -> String:
	var pv: String=Progress.validate(state.farm.campaign) if state.farm.has("campaign") else ""
	if pv!="":
		return pv
	var farm: Dictionary=state.farm
	var c=farm.get("campaign")
	if not c is Dictionary:
		return ""
	if not c.money is int and not (c.money is float and c.money==floor(c.money)):
		return "dinheiro não inteiro"
	if c.money<0:
		return "saldo negativo"
	for k in c.inv:
		var l: Dictionary=c.inv[k]
		if not ITEMS.has(k) or l.qty<-1e-9 or l.C<-1e-9 or l.N<-1e-9:
			return "lote inválido "+str(k)
	if c.trough.C<-1e-9 or c.nest.eggs<0:
		return "cocho/ninho"
	for k in c.needs:
		if c.needs[k]<-1e-9 or c.needs[k]>1.0+1e-9:
			return "necessidade fora de [0,1]"
	# land -> inventory identity for harvested produce
	var g: Dictionary=farm.garden
	var inv_c=0.0
	for k in c.inv:
		if ITEMS[k].kind=="produce":
			inv_c+=c.inv[k].C
	# produce C = harvested - eaten/sold(produce share) - spoiled; tracked in aggregate below
	var harvested: float=farm.foodLedger.harvestC
	var out: float=g.stock.cropC+float(g.get("mulchedC",0.0))+float(g.get("fedC",0.0))
	if harvested+1e-6<out:
		return "colheita menor que destinos"
	# Wood identity: taken = inventory + structures + reserved work + burned + sold.
	# Returned debris is already netted from woodTakenC; sales stay a boundary output.
	var wood: float=float(g.get("woodTakenC",0.0))
	var wood_inv: float=c.inv.get("madeira",{}).get("C",0.0)
	var work_c: float=c.work.C if c.work!=null else 0.0
	var burned: float=float(c.counters.get("burnedC",0.0))
	var sold_wood: float=float(c.counters.get("soldWoodC",0.0))
	var sold_wood_n: float=float(c.counters.get("soldWoodN",0.0))
	if not is_finite(sold_wood) or sold_wood<0.0 or not is_finite(sold_wood_n) or sold_wood_n<0.0:
		return "madeira: saída de venda inválida"
	if absf(wood-(wood_inv+c.counters.structC+work_c+burned+sold_wood))>1e-6:
		return "madeira: %s vs %s" % [wood,wood_inv+c.counters.structC+work_c+burned+sold_wood]
	return ""

## Physical matter bookkeeping across land, inventory and the outside world (kg C / N).
static func material_report(state: Dictionary) -> Dictionary:
	var c: Dictionary=state.farm.campaign
	var inv: Dictionary=inventory_totals(c)
	var cnt: Dictionary=c.counters
	return {"inv_C":inv.C,"inv_N":inv.N,"trough_C":c.trough.C,"nest_C":c.nest.C,"burnedC":float(c.counters.get("burnedC",0.0)),"brood_C":float(c.get("brood",{}).get("C",0.0)),"boughtC":cnt.boughtC,"soldC":cnt.soldC,
		"eatenC":cnt.eatenC,"spoilC":cnt.spoilC,"structC":cnt.structC,"money":c.money}
