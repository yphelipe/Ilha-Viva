extends RefCounted
## M15 gelo de rios e lagos (aproximação por graus-dia, não hidrodinâmica completa). O congelamento depende da TEMPERATURA e da DURAÇÃO do frio (graus-dia de gelo acumulados),
## da PROFUNDIDADE e da VELOCIDADE da água (remansos e lagoas congelam primeiro; corredeiras ficam abertas ou só com gelo de margem), da neve (isola) e da chuva/degelo.
## Nunca congela "o rio inteiro no inverno": um dia abaixo de 0 °C não forma gelo. O gelo reduz a troca de gás da água (oxigênio), a pesca e o habitat de aves aquáticas.
## Estado aditivo e lazy em state.gelo (saves antigos migram sem alteração). Determinístico.
const FLOW={"remanso":0.15,"corrente":0.5,"corredeira":0.9}
const DEPTH={"remanso":1.2,"corrente":0.6,"corredeira":0.3}
const PATTERN=["remanso","corrente","corredeira","corrente","remanso","corredeira","corrente"]
const COVER_FULL_CM=6.0
const GROW=2.4          # cm / sqrt(°C·dia) em água parada sem neve (ordem de grandeza de lagos temperados)
const MELT=0.9          # cm por °C·dia acima de 0
const FDD_DECAY=0.93    # o frio acumulado "esquece" nos dias de ar acima de 0 °C

static func klass(i: int) -> String:
	return str(PATTERN[posmod(i,PATTERN.size())])

static func ensure(state: Dictionary) -> Dictionary:
	var n: int=state.aquatic.reaches.size() if state.has("aquatic") else 7
	if not state.has("gelo") or not state.gelo is Dictionary:
		var rs: Array=[]
		for i in range(n):
			rs.append({"fdd":0.0,"cm":0.0,"cover":0.0,"klass":klass(i)})
		state["gelo"]={"v":1,"reaches":rs,"max_cover":0.0,"days_frozen":0}
	return state.gelo

## Fração máxima de superfície que pode cobrir (corredeira só forma gelo de margem).
static func cover_max(klass_name: String) -> float:
	var f: float=float(FLOW[klass_name])
	return clampf(1.0-0.85*pow(f,1.3),0.15,1.0)

## Limiar de frio acumulado para começar a formar gelo: cresce com a velocidade e diminui com a profundidade rasa.
static func threshold(klass_name: String) -> float:
	var f: float=float(FLOW[klass_name])
	return 22.0+120.0*f*f-6.0*(float(DEPTH[klass_name])-0.6)

## Passo diário. air: temperatura média do ar (°C), water_temp: temperatura do trecho (°C), snow_cm: neve no chão, rain_mm. Retorna cobertura por trecho.
static func daily(state: Dictionary,air: float,water_temps: Array,snow_cm: float,rain_mm: float) -> Array:
	var g: Dictionary=ensure(state)
	var out: Array=[]
	var any: float=0.0
	for i in range(g.reaches.size()):
		var r: Dictionary=g.reaches[i]
		var k: String=str(r.klass)
		var wt: float=float(water_temps[i]) if i<water_temps.size() else 4.0
		if air<0.0:
			r.fdd=float(r.fdd)+(-air)
		else:
			r.fdd=maxf(0.0,float(r.fdd)*FDD_DECAY-0.5*air)
		var thr: float=threshold(k)
		# a água precisa estar fria (perto de 0 °C) para o gelo começar; com gelo já formado ele continua crescendo enquanto o ar está abaixo de 0
		var can_start: bool=wt<=2.5 or float(r.cm)>0.0
		if air<0.0 and can_start and float(r.fdd)>thr:
			var alpha: float=GROW*(1.0-0.5*float(FLOW[k]))/(1.0+snow_cm/25.0)
			var target: float=alpha*sqrt(float(r.fdd)-thr)
			r.cm=maxf(float(r.cm),minf(target,float(r.cm)+3.0))     # no máximo 3 cm/dia
		elif air>0.0 and float(r.cm)>0.0:
			r.cm=maxf(0.0,float(r.cm)-MELT*air-rain_mm*0.25)       # degelo gradual
		r.cover=clampf(float(r.cm)/COVER_FULL_CM,0.0,1.0)*cover_max(k)
		any=maxf(any,float(r.cover))
		out.append(float(r.cover))
	g.max_cover=maxf(float(g.max_cover),any)
	if any>0.5:
		g.days_frozen=int(g.days_frozen)+1
	return out

## Multiplicador de troca de gás por trecho (gelo cobre a superfície: 92% menos troca sob cobertura total).
static func gas_mults(state: Dictionary) -> Array:
	var g: Dictionary=ensure(state)
	var out: Array=[]
	for r in g.reaches:
		out.append(1.0-0.92*float(r.cover))
	return out

static func cover_at(state: Dictionary,y: float) -> float:
	var g: Dictionary=ensure(state)
	return float(g.reaches[mini(g.reaches.size()-1,maxi(0,int(floor(y/112.0))))].cover)

static func mean_cover(state: Dictionary) -> float:
	var g: Dictionary=ensure(state)
	var s: float=0.0
	for r in g.reaches:
		s+=float(r.cover)
	return s/maxf(1.0,float(g.reaches.size()))

## Espessura em cm do trecho (informação; não há caminhada sobre o gelo até haver regras de segurança verificadas).
static func thickness_cm(state: Dictionary,i: int) -> float:
	return float(ensure(state).reaches[i].cm)
