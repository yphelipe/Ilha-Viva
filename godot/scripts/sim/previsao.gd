extends RefCounted
## M17 IV-19 previsão do tempo OFFLINE e DETERMINÍSTICA (hoje + 3 dias) + conselhos facultativos.
## PURA: lê só (semente, dia, env) e as funções-hash de climate.gd; nunca avança relógio, RNG ou semente e não escreve no estado.
## INCERTEZA DETERMINÍSTICA (não revela futuro perfeito, sem percentuais inventados): hoje (D+0) é o clima real; D+1..D+3 = clima real + ruído-hash que depende só do
## dia ALVO (semente, dia) e cresce com o horizonte (temperatura ±1/±2/±3 °C, volume de chuva até ±50%, e em D+2/D+3 pode "falhar" um aguaceiro ou "inventar" pingos).
## O ruído do dia alvo é o mesmo em toda emissão, só a amplitude encolhe: a previsão converge ao real à medida que o evento se aproxima. Mesma previsão no mesmo save/dia.
## Escritas no estado (aditivas, só pela UI): interruptores `state.previsao.{mostrar,conselhos}` e o registro de avisos já exibidos (para não repetir).
## Conselhos: sugestões proporcionais ao ESTADO REAL (fatos de oportunidades.gd, sem duplicar cartões), em linguagem de possibilidade, sem prêmio, sem
## punição, sem execução automática; podem ser ocultados no HUD.
const Climate=preload("res://scripts/sim/climate.gd")
const Oport=preload("res://scripts/sim/oportunidades.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const DIAS=4
const ROTULOS=["hoje","amanhã","em 2 dias","em 3 dias"]
const SIGMA_T=[0.0,1.0,2.0,3.0]      ## incerteza declarada da temperatura (°C) por horizonte
const SIGMA_R=[0.0,0.2,0.4,0.5]      ## incerteza relativa do volume de chuva
const FALHA=[0.0,0.0,0.08,0.16]      ## chance determinística de falhar/inventar um aguaceiro (D+2, D+3)
const COOLDOWN_AVISO=6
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

static func _verbo(cat: String,conf: float,off: int=0) -> String:
	var base: String={"seco":"tempo seco","sereno_com_pingos":"alguns pingos","garoa":"garoa","chuva":"chuva","chuva_forte":"chuva forte","neve":"neve"}[cat]
	if off==0:
		return base
	if cat=="seco":
		return base+(" (deve se manter)" if off==1 else " (provável)")
	return ("deve haver "+base) if off==1 else ("pode haver "+base)

static func _ruido(seed: int,alvo: int,k: int) -> float:
	return Climate.hash01(seed,alvo,9000+k)*2.0-1.0

## Clima PREVISTO para o dia `alvo` visto de `hoje` (offset 0..3): real + ruído do dia alvo × amplitude do horizonte.
static func clima_previsto(state: Dictionary,alvo: int,off: int) -> Dictionary:
	var real: Dictionary=clima_dia(state,alvo)
	var seed: int=int(state.seed)
	var o: float=float(off)
	var t: float=float(real.tempC)+_ruido(seed,alvo,1)*SIGMA_T[off]
	var r: float=float(real.rainMm)*(1.0+_ruido(seed,alvo,2)*SIGMA_R[off])
	var h: float=Climate.hash01(seed,alvo,9003)
	if float(real.rainMm)>0.0 and h<FALHA[off]*0.5:
		r=0.0
	elif float(real.rainMm)<=0.0 and h>1.0-FALHA[off]*0.5:
		r=1.5
	var snap: float=float(real.cold_snap)*(1.0+_ruido(seed,alvo,4)*0.25*o/3.0)
	return {"tempC":t,"rainMm":maxf(0.0,r),"cold_snap":snap}

## Previsão {dias:[{offset,dia,rotulo,tempC,rainMm,cat,frio,cold_snap,horizonte,texto}]} de hoje até hoje+3. Puro.
static func forecast(state: Dictionary,from_day: int=-1) -> Dictionary:
	var d0: int=from_day if from_day>=0 else int(state.farm.world.day)
	var out: Array=[]
	for i in range(DIAS):
		var c: Dictionary=clima_previsto(state,d0+i,i)
		var cat: String=categoria(float(c.rainMm),float(c.tempC))
		var frio: bool=float(c.cold_snap)<-0.5 or float(c.tempC)<=2.0
		var conf: float=1.0-float(i)*0.1                       # só decide a linguagem ("está/deve/pode"); NÃO é exibida como percentual
		var t: String="%s: %s, cerca de %.0f °C" % [ROTULOS[i],_verbo(cat,conf,i),float(c.tempC)]
		if float(c.cold_snap)<-0.5:
			t+=" — pode ser uma onda de frio" if i>=2 else " — onda de frio"
		out.append({"offset":i,"dia":d0+i,"rotulo":ROTULOS[i],"tempC":float(c.tempC),"rainMm":float(c.rainMm),"cat":cat,"frio":frio,"cold_snap":float(c.cold_snap),"horizonte":i,"texto":t})
	return {"v":2,"dia":d0,"dias":out}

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

## Interruptores do HUD (aditivos ao save, padrão: visíveis). Ocultar conselhos NÃO desliga a previsão nem a simulação.
static func _st(state: Dictionary) -> Dictionary:
	if not state.has("previsao") or not state.previsao is Dictionary:
		state["previsao"]={"v":2,"mostrar":true,"conselhos":true,"avisados":{}}
	var p: Dictionary=state.previsao
	if not p.has("conselhos"):
		p["conselhos"]=true
	if not p.has("avisados"):
		p["avisados"]={}
	return p

static func visivel(state: Dictionary) -> bool:
	return bool(state.get("previsao",{}).get("mostrar",true))

static func conselhos_ativos(state: Dictionary) -> bool:
	return bool(state.get("previsao",{}).get("conselhos",true))

static func set_visivel(state: Dictionary,on: bool) -> void:
	_st(state)["mostrar"]=on

static func set_conselhos(state: Dictionary,on: bool) -> void:
	_st(state)["conselhos"]=on

## Conselho para exibir AGORA: só se ativos, um por vez, nunca o mesmo id dentro de COOLDOWN_AVISO dias; registra que foi exibido (efeito da UI, não da leitura da previsão).
static func conselho_para_hud(state: Dictionary) -> String:
	if not conselhos_ativos(state):
		return ""
	var hoje: int=int(state.farm.world.day)
	var p: Dictionary=_st(state)
	for k in conselhos(state):
		var last: int=int(p.avisados.get(str(k.id),-99))
		if hoje-last>=COOLDOWN_AVISO or hoje==last:
			p.avisados[str(k.id)]=last if hoje==last else hoje
			return str(k.texto)
	return ""

## Linha curta para o HUD ("" se oculta).
static func linha_hud(state: Dictionary) -> String:
	if not visivel(state):
		return ""
	var f: Dictionary=forecast(state)
	var e: Dictionary=f.dias[1]
	return "Amanhã: %s, %.0f °C" % [{"seco":"seco","sereno_com_pingos":"pingos","garoa":"garoa","chuva":"chuva","chuva_forte":"chuva forte","neve":"neve"}[e.cat],float(e.tempC)]
