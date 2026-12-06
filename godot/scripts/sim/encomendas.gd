extends RefCounted
## M11 economia regional: encomendas dos moradores (pura, determinística, aditiva ao save em state.moradores.enc).
## Cada morador abre no máximo UMA encomenda por vez, só de bens que o jogador comprovadamente PRODUZ (nada que a loja revenda: sem arbitragem),
## com prazo, quantidade pequena e prêmio de 30% sobre o preço de mercado (venda direta). Entrega retira a matéria pela fronteira do mercado
## (soldC/N), não cria moeda sem matéria, e expira sem punição (sem grind nem pressão). Motivos vêm do ofício de cada morador.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const PROFILE={
	"helena":{"itens":["ovo","leite","queijo_fresco","peixe","alface","feijao","cenoura","tomate"],"motivo":"Os fregueses da venda pediram %s e a prateleira está vazia."},
	"tobias":{"itens":["madeira","peixe","ovo"],"motivo":"Preciso de %s para as obras e para o almoço da oficina."},
	"clara":{"itens":["leite","queijo_fresco","ovo"],"motivo":"Para os animais que atendo na rota: %s ajuda na recuperação."}}
const QTY={"ovo":[4,6,8],"leite":[3,5],"queijo_fresco":[1,2],"peixe":[1,2,3],"madeira":[2,4],"alface":[2,3],"feijao":[1,2],"cenoura":[1,2],"tomate":[1,2]}
const MADEIRA_UNIT=2          ## wood has no market price; the carpenter pays this per kg C
const PREMIO=1.3
const PRAZO=6
const FOLGA=3                 ## quiet days after a delivery

static func _noise(day: int,k: int) -> float:
	return float(((day*2654435761) ^ (k*40503)) & 0xFFFF)/65535.0

static func ensure(st: Dictionary) -> Dictionary:
	if not st.has("enc") or not st.enc is Dictionary:
		st["enc"]={"abertas":{},"folga":{},"entregues":0,"expiradas":0,"ultimo":{}}
	return st.enc

## True when the player has shown the capacity to produce `item` (never offered otherwise).
static func can_supply(state: Dictionary,item: String) -> bool:
	if not state.farm.has("campaign"):
		return false
	var c: Dictionary=state.farm.campaign
	if not c.has("counters"):
		return false          # synthetic campaigns in tests have no production history: nothing can be supplied
	var cnt: Dictionary=c.counters
	var pr: Dictionary=Progress.ensure(c)
	match item:
		"ovo":
			return int(cnt.get("eggsLaid",0))>0
		"leite","queijo_fresco":
			return float(cnt.get("milkL",0.0))>0.0
		"peixe":
			return int(pr.stats.get("fished",0))>0
		"madeira":
			return float(state.farm.garden.get("woodTakenC",0.0))>0.0
		"alface","feijao","cenoura","tomate":
			if int(cnt.get("harvested_crops",{}).get(item,0))>0:
				return true
			# Old saves have no item history. Only use specific evidence still
			# present in that save, without changing its fields or open orders.
			var lot: Dictionary=c.inv.get(item,{})
			if str(lot.get("origin",""))=="land" and float(lot.get("qty",0.0))>0.0:
				return true
			for plot in state.farm.garden.get("plots",[]):
				var crop: String=str(c.plots.get(str(plot.index),{}).get("crop",""))
				if plot.get("cutDay")!=null and str(Campaign.CROPS.get(crop,{}).get("item",""))==item:
					return true
			return false
	return false

static func price(c: Dictionary,item: String,month: int) -> int:
	if item=="madeira":
		return MADEIRA_UNIT
	return maxi(1,roundi(float(Campaign.ITEMS[item].price)*PREMIO))

## Total shown to the player and paid on delivery. Reading a quote never creates save fields.
static func quote(state: Dictionary,rid: String,month: int) -> int:
	var residents: Dictionary=state.get("moradores",{})
	var opened: Dictionary=residents.get("enc",{}).get("abertas",{})
	if not opened.has(rid):
		return 0
	var o: Dictionary=opened[rid]
	var r: Dictionary=residents.get("res",{}).get(rid,{})
	var rel: int=clampi(int(r.get("rel_player",{}).get("value",0)),0,10)
	return roundi(float(price(state.farm.campaign,str(o.item),month))*float(o.qtd)*(1.0+0.01*float(rel)))

static func daily(state: Dictionary,day: int,month: int) -> void:
	var enc: Dictionary=ensure(state.moradores)
	# expire without penalty
	for rid in enc.abertas.keys():
		if day>int(enc.abertas[rid].limite):
			enc.abertas.erase(rid)
			enc.expiradas=int(enc.expiradas)+1
			enc.folga[rid]=day
	for rid in PROFILE:
		if enc.abertas.has(rid) or day-int(enc.folga.get(rid,-99))<FOLGA:
			continue
		if _noise(day,hash(rid))>0.45:
			continue
		var options: Array=[]
		for it in PROFILE[rid].itens:
			if it!=str(enc.ultimo.get(rid,"")) and can_supply(state,it):
				options.append(it)
		if options.is_empty():
			continue
		var item: String=str(options[int(_noise(day,hash(rid)+5)*options.size())%options.size()])
		var qs: Array=QTY[item]
		var q: float=float(qs[int(_noise(day,hash(rid)+9)*qs.size())%qs.size()])
		var name: String=str(Campaign.ITEMS[item].name).to_lower()
		enc.abertas[rid]={"item":item,"qtd":q,"limite":day+PRAZO,"aberta":day,"motivo":str(PROFILE[rid].motivo) % name}
		enc.ultimo[rid]=item

## Why the order cannot be delivered now ("" when it can).
static func block(state: Dictionary,rid: String,day: int=-1) -> String:
	var opened: Dictionary=state.get("moradores",{}).get("enc",{}).get("abertas",{})
	if not opened.has(rid):
		return "Sem encomenda aberta."
	var o: Dictionary=opened[rid]
	var today: int=int(state.farm.world.day) if day<0 else day
	if today>int(o.limite):
		return "O prazo desta encomenda expirou."
	var have: float=Campaign.qty(state.farm.campaign,str(o.item))
	if have<float(o.qtd)-1e-9:
		return "Faltam %.1f de %s (você tem %.1f)." % [float(o.qtd)-have,str(Campaign.ITEMS[o.item].name).to_lower(),have]
	return ""

static func deliver(state: Dictionary,rid: String,day: int,month: int) -> Dictionary:
	var why: String=block(state,rid,day)
	if why!="":
		return {"ok":false,"message":why}
	var enc: Dictionary=ensure(state.moradores)
	var o: Dictionary=enc.abertas[rid]
	var c: Dictionary=state.farm.campaign
	var item: String=str(o.item)
	var total: int=quote(state,rid,month)
	var lot=Campaign._take(c,item,float(o.qtd))
	if lot.is_empty():
		return {"ok":false,"message":"Não foi possível separar a quantidade."}
	var r: Dictionary=state.moradores.res[rid]
	var resident_name: String=str(r.get("nome",rid)).capitalize()
	c.money=int(c.money)+total
	c.fin.income=int(c.fin.income)+total
	c.fin["local"]=int(c.fin.get("local",0))+total
	c.counters.soldC+=lot.C
	c.counters.soldN+=lot.N
	if item=="madeira":
		c.counters["soldWoodC"]=float(c.counters.get("soldWoodC",0.0))+float(lot.C)
		c.counters["soldWoodN"]=float(c.counters.get("soldWoodN",0.0))+float(lot.N)
	r.rel_player.value=clampi(int(r.rel_player.value)+2,-100,100)
	r.rel_player.last_gain_day=day
	enc.abertas.erase(rid)
	enc.folga[rid]=day
	enc.entregues=int(enc.entregues)+1
	var pr: Dictionary=Progress.ensure(c)
	pr.stats["encomendas"]=int(pr.stats.get("encomendas",0))+1
	Campaign._log(c,"encomenda %s: %s x%.1f +%d" % [resident_name,str(Campaign.ITEMS[item].name),float(o.qtd),total])
	return {"ok":true,"message":"%s agradeceu: %d moedas pela encomenda." % [resident_name,total],"total":total}
