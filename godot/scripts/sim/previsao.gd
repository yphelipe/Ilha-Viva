extends RefCounted
## M17 IV-19 previsão do tempo OFFLINE e DETERMINÍSTICA (hoje + 3 dias) + conselhos facultativos.
## PURA: lê só (semente, dia, env) e as funções-hash de climate.gd; nunca avança relógio, RNG ou semente e não escreve no estado
## (única escrita: o interruptor `state.previsao.mostrar`, aditivo). A previsão de D+n é exatamente o que a simulação vai produzir (mesmas funções), com
## confiança decrescente apenas na LINGUAGEM ("deve", "pode") — sem sorteios próprios.
## Conselhos: sugestões proporcionais ao ESTADO REAL (fatos de oportunidades.gd, sem duplicar cartões), em linguagem de possibilidade, sem prêmio, sem
## punição, sem execução automática; podem ser ocultados no HUD.
const Climate=preload("res://scripts/sim/climate.gd")
const Oport=preload("res://scripts/sim/oportunidades.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const DIAS=4
const ROTULOS=["hoje","amanhã","em 2 dias","em 3 dias"]
const CONFIANCA=[0.97,0.9,0.8,0.7]
const GAROA_MM=1.0
const CHUVA_MM=4.0
const FORTE_MM=9.0

## Clima de um dia absoluto, igual ao da simulação (inclui env e onda de frio).
static func clima_dia(state: Dictionary,day: int) -> Dictionary:
	var env: Dictionary=state.get("env",{"rain":1.0,"temp":0.0})
	var c: Dictionary=Climate.weather(day,int(state.seed))
	var snap: float=Climate.cold_snap(day,int(state.seed))
	c.rainMm*=float(env.get("rain",1.0))
	c.tempC+=float(env.get("temp",0.0))+snap
	c["cold_snap"]=snap
	return c

static func categoria(rain_mm: float,temp_c: float) -> String:
	if rain_mm<=0.0:
		return "seco"
	if temp_c<=0.5:
		return "neve"
	if rain_mm>=FORTE_MM:
		return "chuva_forte"
	if rain_mm>=CHUVA_MM:
		return "chuva"
	return "garoa" if rain_mm>=GAROA_MM else "sereno_com_pingos"

static func _verbo(cat: String,conf: float) -> String:
	var base: String={"seco":"tempo seco","sereno_com_pingos":"alguns pingos","garoa":"garoa","chuva":"chuva","chuva_forte":"chuva forte","neve":"neve"}[cat]
	if cat=="seco":
		return base+(" (deve se manter)" if conf>=0.85 else " (provável)")
	return ("deve haver "+base) if conf>=0.85 else ("pode haver "+base)

## Previsão {dias:[{offset,dia,rotulo,tempC,rainMm,cat,frio,cold_snap,confianca,texto}]} de hoje até hoje+3. Puro.
static func forecast(state: Dictionary,from_day: int=-1) -> Dictionary:
	var d0: int=from_day if from_day>=0 else int(state.farm.world.day)
	var out: Array=[]
	for i in range(DIAS):
		var c: Dictionary=clima_dia(state,d0+i)
		var cat: String=categoria(float(c.rainMm),float(c.tempC))
		var frio: bool=float(c.cold_snap)<-0.5 or float(c.tempC)<=2.0
		var conf: float=CONFIANCA[i]
		var t: String="%s: %s, cerca de %.0f °C" % [ROTULOS[i],_verbo(cat,conf),float(c.tempC)]
		if float(c.cold_snap)<-0.5:
			t+=" — onda de frio"
		out.append({"offset":i,"dia":d0+i,"rotulo":ROTULOS[i],"tempC":float(c.tempC),"rainMm":float(c.rainMm),"cat":cat,"frio":frio,"cold_snap":float(c.cold_snap),"confianca":conf,"texto":t})
	return {"v":1,"dia":d0,"dias":out}

static func _chuva_em(f: Dictionary,ate: int,mm: float) -> int:
	for e in f.dias:
		if int(e.offset)>=1 and int(e.offset)<=ate and float(e.rainMm)>=mm and float(e.tempC)>0.5:
			return int(e.offset)
	return -1

## Conselhos facultativos (lista, possivelmente vazia). Cada um cita o fato real que o motiva e a oportunidade existente (`ref`) — nunca cria cartão novo.
static func conselhos(state: Dictionary,from_day: int=-1) -> Array:
	var f: Dictionary=forecast(state,from_day)
	var out: Array=[]
	if not state.farm.has("campaign"):
		return out
	var fatos: Dictionary=Oport.facts(state,int(f.dia))
	var chuva: int=_chuva_em(f,2,CHUVA_MM)
	if fatos.has("seca_horta") and chuva>0:
		out.append({"id":"chuva_vem_horta","ref":"seca_horta","tom":"possibilidade","texto":"A horta está com sede, mas pode chover %s. Talvez valha esperar antes de gastar a água da cisterna." % ROTULOS[chuva]})
	if fatos.has("canteiro_encharcado") and chuva>0:
		out.append({"id":"mais_chuva_encharcado","ref":"canteiro_encharcado","tom":"possibilidade","texto":"O canteiro já está encharcado e pode vir mais chuva %s; uma valeta talvez ajude." % ROTULOS[chuva]})
	var frio: int=-1
	for e in f.dias:
		if int(e.offset)>=1 and float(e.cold_snap)<-0.5:
			frio=int(e.offset)
			break
	if frio>0:
		var c: Dictionary=state.farm.campaign
		if Campaign.qty(c,"madeira")<6.0 and Campaign.house_lived_in(state):
			out.append({"id":"frio_lenha","ref":"lenha_inverno","tom":"possibilidade","texto":"Uma onda de frio pode chegar %s e a lenha está pouca. Quem sabe valha juntar alguns galhos." % ROTULOS[frio]})
		elif Campaign.qty(c,"madeira")>=6.0:
			pass
	if _chuva_em(f,3,FORTE_MM)>0 and not fatos.has("canteiro_encharcado"):
		out.append({"id":"chuva_forte","ref":"","tom":"possibilidade","texto":"Pode vir chuva forte nos próximos dias; talvez seja bom recolher o que ficou ao relento."})
	return out

## Interruptor do HUD (aditivo ao save). Padrão: visível.
static func visivel(state: Dictionary) -> bool:
	return bool(state.get("previsao",{}).get("mostrar",true))

static func set_visivel(state: Dictionary,on: bool) -> void:
	if not state.has("previsao") or not state.previsao is Dictionary:
		state["previsao"]={"v":1,"mostrar":true}
	state.previsao["mostrar"]=on

## Linha curta para o HUD ("" se oculta).
static func linha_hud(state: Dictionary) -> String:
	if not visivel(state):
		return ""
	var f: Dictionary=forecast(state)
	var e: Dictionary=f.dias[1]
	var s: String="Amanhã: %s, %.0f °C" % [{"seco":"seco","sereno_com_pingos":"pingos","garoa":"garoa","chuva":"chuva","chuva_forte":"chuva forte","neve":"neve"}[e.cat],float(e.tempC)]
	return s
