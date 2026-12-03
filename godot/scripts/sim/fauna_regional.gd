extends RefCounted
## M15 fauna regional: fichas ecológicas (design/fauna_regional_m15.json), população persistente e visitas condicionadas.
## Regras: nada some sem causa registrada (migração = população "away" contabilizada; morte/nascimento = ledger); presença depende de estação, temperatura, chuva, horário,
## alimento, abrigo e habitat; animais grandes não povoam o terreno inicial (visitam pela borda da mata). Determinístico (ruído por dia/espécie/indivíduo), compatível com saves
## (state.fauna_regional é criado sob demanda; saves antigos migram sem alteração).
const PATH="res://design/fauna_regional_m15.json"
const Eco=preload("res://scripts/sim/fauna_eco.gd")
static var _f: Dictionary={}
static func fichas() -> Dictionary:
	if _f.is_empty() and FileAccess.file_exists(PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_f=d.especies
	return _f

static func ativos() -> Array:
	var out: Array=[]
	for k in fichas():
		if str(fichas()[k].categoria)!="planejada":
			out.append(k)
	out.sort()
	return out

## Região inicial (a propriedade): qualidade de cada habitat 0..1 (a lagoa só existe quando a água tem trecho de lago).
static func habitats(ctx: Dictionary) -> Dictionary:
	return ctx.get("habitats",{"mata_borda":0.55,"clareira":0.4,"pasto":0.6,"riacho":1.0,"quintal":0.8,"lagoa":0.0,"margem_umida":0.5})

## JSON traz números como float: compara por valor inteiro (7 in [7.0] é falso em GDScript)
static func has_month(arr: Array,month: int) -> bool:
	for m in arr:
		if int(m)==month:
			return true
	return false

static func trapezoid(x: float,mn: float,lo: float,hi: float,mx: float) -> float:
	if x<=mn or x>=mx:
		return 0.0
	if x<lo:
		return (x-mn)/maxf(lo-mn,0.001)
	if x>hi:
		return (mx-x)/maxf(mx-hi,0.001)
	return 1.0

static func activity(sp: String,hour: float) -> float:
	var f: Dictionary=fichas().get(sp,{})
	if f.is_empty():
		return 0.0
	for r in f.atividade.horas:
		var a: float=float(r[0])
		var b: float=float(r[1])
		var inside: bool=(hour>=a and hour<b) if a<b else (hour>=a or hour<b)
		if inside:
			return float(r[2])
	return 0.0

static func temp_factor(sp: String,t: float) -> float:
	var f: Dictionary=fichas()[sp]
	var tc: Dictionary=f.temperatura_c
	return trapezoid(t,float(tc.min),float(tc.otima[0]),float(tc.otima[1]),float(tc.max))

static func in_season(sp: String,month: int) -> bool:
	var m: Dictionary=fichas()[sp].migracao
	if str(m.tipo)=="residente":
		return true
	return has_month(m.meses_presenca,month)

## Qualidade do habitat da região para a espécie (maior entre os habitats que ela usa).
static func habitat_q(sp: String,ctx: Dictionary) -> float:
	var h: Dictionary=habitats(ctx)
	var q: float=0.0
	for k in fichas()[sp].habitats:
		q=maxf(q,float(h.get(k,0.0)))
	# água aberta é requisito de aves/anfíbios aquáticos (gelo contínuo expulsa/encerra a atividade)
	if "lagoa" in fichas()[sp].habitats and not ("pasto" in fichas()[sp].habitats):
		q*=1.0-clampf(float(ctx.get("gelo",0.0)),0.0,1.0)
	return q

## Probabilidade relativa de um indivíduo estar ATIVO/observável agora (0..1): estação (migração), temperatura, chuva, horário, alimento, abrigo.
static func presence(sp: String,ctx: Dictionary) -> float:
	if not in_season(sp,int(ctx.month)):
		return 0.0
	var f: Dictionary=fichas()[sp]
	var act: float=activity(sp,float(ctx.hour))
	var tf: float=temp_factor(sp,float(ctx.tempC))
	var rain: float=clampf(float(ctx.get("rain",0.0))/20.0,0.0,1.0)
	var rf: float=1.0-rain*(1.0-float(f.chuva_tolerancia))
	if str(f.categoria)!="ambiental" and "margem_umida" in f.habitats:
		rf=1.0-rain*0.2+rain*0.3                    # anfíbios gostam de chuva
	var food: float=clampf(float(ctx.get("food",0.7)),0.0,1.0)
	var shelter: float=clampf(float(ctx.get("shelter",0.7)),0.0,1.0)
	var snow: float=0.5 if bool(ctx.get("snow",false)) and not (str(f.nome).begins_with("Veado") or str(f.nome).begins_with("Peru")) else 1.0
	return clampf(act*tf*rf*(0.4+0.6*food)*(0.6+0.4*shelter)*snow,0.0,1.0)

# ---------------------------------------------------------------- população persistente
static func noise(day: int,sp: String,i: int) -> float:
	return Eco.noise(day,int(hash(sp))%100000+i*131)

static func ensure(state: Dictionary,ctx: Dictionary={}) -> Dictionary:
	if not state.has("fauna_regional") or not state.fauna_regional is Dictionary:
		var pop: Dictionary={}
		for sp in ativos():
			var f: Dictionary=fichas()[sp]
			var q: float=habitat_q(sp,ctx)
			var cap: int=capacity(sp,ctx)
			pop[sp]={"n":int(round(float(cap)*0.7)) if q>0.0 else 0,"away":0,"births":0,"deaths":0,"immig":0,"seen":0}
		state["fauna_regional"]={"v":1,"pop":pop,"avist":{},"last_day":-1,"log":[]}
	return state.fauna_regional

## Capacidade de suporte local (indivíduos) — pequena na propriedade; grandes mamíferos só visitam. Agregadas: índice de abundância.
static func capacity(sp: String,ctx: Dictionary) -> int:
	var f: Dictionary=fichas()[sp]
	var q: float=habitat_q(sp,ctx)
	var base: float=3.0
	match str(f.categoria):
		"agregada":
			base=24.0
		"ambiental":
			base=0.0
		_:
			base=clampf(4.0*(1.0/maxf(float(f.comprimento_m),0.3)),2.0,8.0)
	return int(floor(base*q))

## Passo diário (idempotente por dia): nascimentos na estação, mortes pela vida média, migração com contagem total conservada. Retorna eventos para o diário.
static func daily(state: Dictionary,ctx: Dictionary,day: int) -> Array:
	var st: Dictionary=ensure(state,ctx)
	if int(st.last_day)>=day:
		return []
	st.last_day=day
	var ev: Array=[]
	var month: int=int(ctx.month)
	for sp in ativos():
		var f: Dictionary=fichas()[sp]
		var p: Dictionary=st.pop[sp]
		if str(f.categoria)=="ambiental":
			continue
		# migração: sai/volta inteira ou parcialmente; o total n+away só muda por nascimento/morte
		var mg: Dictionary=f.migracao
		if str(mg.tipo)!="residente":
			var away_now: bool=not has_month(mg.meses_presenca,month)
			if away_now and int(p.n)>0:
				var go: int=int(p.n) if str(mg.tipo)=="migrante" else int(floor(float(p.n)*0.6))
				p.n=int(p.n)-go
				p.away=int(p.away)+go
				ev.append({"dia":day,"tipo":"migracao_saida","sp":sp,"n":go})
			elif (not away_now) and int(p.away)>0:
				p.n=int(p.n)+int(p.away)
				ev.append({"dia":day,"tipo":"migracao_volta","sp":sp,"n":int(p.away)})
				p.away=0
		# mortes: risco diário = 1/vida média (com estresse de frio/calor e fome)
		var media: float=float(f.vida_dias.media)
		var stress: float=1.0+(1.0-temp_factor_season(sp,float(ctx.tempC)))*0.6+(1.0-clampf(float(ctx.get("food",0.7)),0.0,1.0))*0.5
		var dead: int=0
		for i in range(int(p.n)):
			if noise(day,sp,i)<stress/media:
				dead+=1
		if dead>0:
			p.n=maxi(0,int(p.n)-dead)
			p.deaths=int(p.deaths)+dead
			ev.append({"dia":day,"tipo":"morte","sp":sp,"n":dead,"causa":"velhice/predação/estresse"})
		# nascimentos na janela da espécie: recrutas por fêmea/ano calibrados para o equilíbrio (2,4 x mortalidade anual), limitados pela capacidade (logística) e pelo alimento
		var cap: int=capacity(sp,ctx)
		if has_month(f.reproducao.nascimentos_meses,month) and int(p.n)>=2:
			var window: float=30.0*float(f.reproducao.nascimentos_meses.size())
			var rec_year: float=2.4*365.0/media
			var g: float=maxf(0.0,1.0-float(int(p.n)+int(p.away))/maxf(1.25*float(cap),1.0))
			var expected: float=float(p.n)*0.5*rec_year/window*g*(0.5+0.5*clampf(float(ctx.get("food",0.7)),0.0,1.0))
			var b: int=int(floor(expected))
			if noise(day,sp,999)<expected-float(b):
				b+=1
			if b>0 and int(p.n)+int(p.away)+b<=cap+1:
				p.n=int(p.n)+b
				p.births=int(p.births)+b
				ev.append({"dia":day,"tipo":"nascimento","sp":sp,"n":b})
		# metapopulação: com habitat e na estação, um indivíduo da região ao redor pode chegar (taxa baixa e independente do estado local; contabilizado)
		if cap>0 and int(p.n)+int(p.away)<cap and in_season(sp,month) and noise(day,sp,777)<0.004*habitat_q(sp,ctx):
			p.n=int(p.n)+1
			p.immig=int(p.get("immig",0))+1
			ev.append({"dia":day,"tipo":"imigracao","sp":sp,"n":1})
	for e in ev:
		st.log.append(e)
	if st.log.size()>200:
		st.log=st.log.slice(st.log.size()-200)
	return ev

static func temp_factor_season(sp: String,t: float) -> float:
	# fora da faixa ótima o estresse sobe, mas a espécie tolera até os limites (letargia é presença menor, não morte)
	var f: Dictionary=fichas()[sp]
	var tc: Dictionary=f.temperatura_c
	if t>=float(tc.otima[0]) and t<=float(tc.otima[1]):
		return 1.0
	var span: float=maxf(float(tc.otima[0])-float(tc.min),float(tc.max)-float(tc.otima[1]))
	var d: float=float(tc.otima[0])-t if t<float(tc.otima[0]) else t-float(tc.otima[1])
	return clampf(1.0-d/maxf(span*1.5,1.0),0.2,1.0)

## Visitas do dia: para cada indivíduo local, chance de aparecer (presença diária média) e hora sorteada ponderada pela atividade. Só espécies individuais.
static func visits(state: Dictionary,ctx: Dictionary,day: int) -> Array:
	var st: Dictionary=ensure(state,ctx)
	var out: Array=[]
	for sp in ativos():
		var f: Dictionary=fichas()[sp]
		if str(f.categoria)!="individual":
			continue
		var p: Dictionary=st.pop[sp]
		for i in range(int(p.n)):
			# hora mais provável: varre as 24 horas e sorteia pelo peso de presença
			var weights: Array=[]
			var tot: float=0.0
			for h in range(24):
				var c2: Dictionary=ctx.duplicate()
				c2["hour"]=float(h)
				var w: float=presence(sp,c2)
				weights.append(w)
				tot+=w
			if tot<=0.05:
				continue
			var pday: float=clampf(tot/24.0*2.2,0.0,0.95)
			if noise(day,sp,i+500)>pday:
				continue
			var r: float=noise(day,sp,i+700)*tot
			var hh: int=0
			var acc: float=0.0
			for h in range(24):
				acc+=float(weights[h])
				if acc>=r:
					hh=h
					break
			out.append({"sp":sp,"idx":i,"hora":float(hh)+noise(day,sp,i+900),"dur_h":0.5+noise(day,sp,i+1100)*1.5})
	out.sort_custom(func(a,b): return a.hora<b.hora)
	return out

## PF-28: contextos territoriais fixos. A posição do herói nunca participa
## da capacidade de suporte ou do sorteio de região. População continua
## sendo um total do vale (não duplicar indivíduos por região).
const Atlas=preload("res://scripts/sim/atlas.gd")

static func territory_contexts(ctx: Dictionary,expanded: bool) -> Dictionary:
	var base: Dictionary=ctx.duplicate(true)
	base["habitats"]={"mata_borda":0.55,"clareira":0.4,"pasto":0.6,"riacho":1.0,"quintal":0.8,"lagoa":0.0,"margem_umida":0.6}
	var regions: Dictionary={1:base}
	if expanded and Atlas.available():
		for rid in [2,3,4]:
			var h: Dictionary=Atlas.region_habitats(rid)
			if h.is_empty():
				continue
			var rc: Dictionary=ctx.duplicate(true)
			rc["habitats"]=h
			regions[rid]=rc
	return regions

static func valley_context(ctx: Dictionary,regions: Dictionary) -> Dictionary:
	var out: Dictionary=ctx.duplicate(true)
	var h: Dictionary={}
	for rid in regions:
		for k in habitats(regions[rid]):
			h[k]=maxf(float(h.get(k,0.0)),float(habitats(regions[rid])[k]))
	out["habitats"]=h
	return out

## Sorteio ponderado pela qualidade do habitat; cada visita recebe UMA região.
static func region_for_visit(sp: String,regions: Dictionary,day: int,idx: int) -> int:
	var ids: Array=regions.keys()
	ids.sort()
	var total_q: float=0.0
	for rid in ids:
		total_q+=habitat_q(sp,regions[rid])
	if total_q<=0.0:
		return 0
	var roll: float=noise(day,sp,idx+7100)*total_q
	var last: int=0
	for rid in ids:
		var q: float=habitat_q(sp,regions[rid])
		if q<=0.0:
			continue
		last=int(rid)
		roll-=q
		if roll<=0.0:
			return last
	return last

static func territorial_visits(state: Dictionary,ctx: Dictionary,day: int,expanded: bool) -> Array:
	var regions: Dictionary=territory_contexts(ctx,expanded)
	var out: Array=[]
	for v in visits(state,valley_context(ctx,regions),day):
		var rid: int=region_for_visit(str(v.sp),regions,day,int(v.idx))
		if rid>0:
			v["region"]=rid
			v["done"]=false
			out.append(v)
	return out

## Diário naturalista: registra o avistamento (primeira data e contagem).
static func avistar(state: Dictionary,sp: String,day: int) -> bool:
	var st: Dictionary=ensure(state)
	var first: bool=not st.avist.has(sp)
	if first:
		st.avist[sp]={"primeiro_dia":day,"n":0}
	st.avist[sp].n=int(st.avist[sp].n)+1
	st.pop[sp].seen=int(st.pop[sp].seen)+1
	return first

static func total(state: Dictionary,sp: String) -> int:
	var p: Dictionary=ensure(state).pop[sp]
	return int(p.n)+int(p.away)
