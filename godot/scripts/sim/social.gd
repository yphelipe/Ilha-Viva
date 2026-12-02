extends RefCounted
## M10 vida social multidimensional dos moradores (pura, determinística, aditiva ao save em state.moradores.soc).
## Cada par DIRECIONAL "a>b" guarda a visão de a sobre b em dimensões separadas: afinidade, confiança e conflito (0..1), mais cooperações.
## Eventos nascem do mundo (obras, feira, aniversários, atrito de temperamentos) e viram FATOS conhecidos (fofoca e diálogos).
const Cat=preload("res://scripts/sim/catalogo.gd")
const DIMS=["afin","conf","conflito"]

static func _noise(day: int,k: int) -> float:
	return float(((day*73856093) ^ (k*19349663)) & 0xFFFF)/65535.0

static func ensure(st: Dictionary) -> Dictionary:
	if not st.has("soc") or not st.soc is Dictionary:
		st["soc"]={"v":1,"pairs":{},"coop":{},"ultimo":{}}
		for a in Cat.ids():
			for b in Cat.data().moradores[a].relacoes_iniciais:
				var r: Dictionary=Cat.data().moradores[a].relacoes_iniciais[b]
				st.soc.pairs["%s>%s" % [a,b]]={"afin":float(r.afinidade),"conf":float(r.confianca),"conflito":float(r.conflito),"b_afin":float(r.afinidade),"b_conf":float(r.confianca)}
	return st.soc

static func get_pair(st: Dictionary,a: String,b: String) -> Dictionary:
	var soc: Dictionary=ensure(st)
	var k: String="%s>%s" % [a,b]
	if not soc.pairs.has(k):
		soc.pairs[k]={"afin":0.2,"conf":0.3,"conflito":0.0,"b_afin":0.2,"b_conf":0.3}
	return soc.pairs[k]

static func bump(st: Dictionary,a: String,b: String,dafin: float,dconf: float,dconf2: float) -> void:
	var p: Dictionary=get_pair(st,a,b)
	# diminishing returns: gains shrink near 1, losses shrink near 0 (relationships never saturate or snap to zero)
	p.afin=clampf(float(p.afin)+(dafin*(1.0-float(p.afin)) if dafin>0.0 else dafin*float(p.afin)),0.0,1.0)
	p.conf=clampf(float(p.conf)+(dconf*(1.0-float(p.conf)) if dconf>0.0 else dconf*float(p.conf)),0.0,1.0)
	p.conflito=clampf(float(p.conflito)+dconf2,0.0,1.0)

## Optional romance dimension (architecture only): refused while the policy is "desligado" (default); no pair ever gets it otherwise.
static func bump_romance(st: Dictionary,a: String,b: String,delta: float) -> bool:
	if Cat.policy("romance")=="desligado":
		return false
	var p: Dictionary=get_pair(st,a,b)
	p["romance"]=clampf(float(p.get("romance",0.0))+delta,0.0,1.0)
	return true

static func _key(a: String,b: String) -> String:
	return "%s_%s" % [a,b] if a<b else "%s_%s" % [b,a]

static func _know(st: Dictionary,id: String,fact: String,day: int,fonte: String) -> void:
	if st.res.has(id) and not st.res[id].know.has(fact):
		st.res[id].know[fact]={"dia":day,"fonte":fonte}

## Cooperation (a real shared task happened): both see the other as more trustworthy and likeable.
static func cooperated(st: Dictionary,who: Array,day: int) -> void:
	var soc: Dictionary=ensure(st)
	for a in who:
		for b in who:
			if a!=b:
				var warm: float=0.6+0.8*float(_traits(str(a)).sociabilidade)     # sociable residents warm up faster: each one's view is their own
				bump(st,a,b,0.03*warm,0.04*warm,-0.02)
	var k: String=_key(str(who[0]),str(who[1])) if who.size()>1 else str(who[0])
	soc.coop[k]=int(soc.coop.get(k,0))+1

## Daily social life: birthdays, temperament friction and reconciliation. Returns log entries (also appended by the caller).
static func daily(st: Dictionary,day: int) -> Array:
	var soc: Dictionary=ensure(st)
	var out: Array=[]
	# birthdays: those who are fond of the person remember it; the fact spreads by gossip
	for id in Cat.birthdays(day):
		var fact: String="aniversario_%s" % id
		_know(st,id,fact,day,"obs")
		for other in Cat.ids():
			if other==id:
				continue
			var p: Dictionary=get_pair(st,other,id)
			if float(p.afin)>=0.4:
				_know(st,other,fact,day,"obs")
				bump(st,other,id,0.03,0.01,-0.01)
				bump(st,id,other,0.02,0.01,0.0)
		out.append({"dia":day,"hora":0.0,"tipo":"aniversario","quem":id,"idade":Cat.age(id,day)})
	# friction and reconciliation per unordered pair (traits from the model definitions)
	var ids: Array=Cat.ids()
	for i in range(ids.size()):
		for j in range(i+1,ids.size()):
			var a: String=ids[i]
			var b: String=ids[j]
			var pk: String=_key(a,b)
			var pab: Dictionary=get_pair(st,a,b)
			var pba: Dictionary=get_pair(st,b,a)
			var conf_avg: float=(float(pab.conf)+float(pba.conf))*0.5
			var conflito: float=maxf(float(pab.conflito),float(pba.conflito))
			var last: int=int(soc.ultimo.get(pk,-99))
			var ta: Dictionary=Cat.data().moradores[a]
			var da: Dictionary=_traits(a)
			var db: Dictionary=_traits(b)
			if conflito<0.15:
				# misunderstanding risk grows with low trust and with opposite temperaments (never forced: also needs a quiet gap since the last one)
				var p_f: float=0.05*(1.0-conf_avg)*(absf(float(da.sociabilidade)-float(db.sociabilidade))+absf(float(da.cautela)-float(db.cautela))+0.2)
				if day-last>=12 and _noise(day,hash(pk))<p_f:
					bump(st,a,b,-0.05,-0.05,0.3)
					bump(st,b,a,-0.05,-0.05,0.3)
					soc.ultimo[pk]=day
					var f: String="desentendimento_%s" % pk
					_know(st,a,f,day,"obs")
					_know(st,b,f,day,"obs")
					out.append({"dia":day,"hora":0.0,"tipo":"desentendimento","quem":[a,b]})
			elif day-last>=3:
				var p_r: float=0.25+0.5*(float(da.bom_humor)+float(db.bom_humor))*0.5
				if _noise(day,hash(pk)+7)<p_r:
					bump(st,a,b,0.03,0.06,-0.25)
					bump(st,b,a,0.03,0.06,-0.25)
					soc.ultimo[pk]=day
					var f2: String="reconciliacao_%s" % pk
					_know(st,a,f2,day,"obs")
					_know(st,b,f2,day,"obs")
					out.append({"dia":day,"hora":0.0,"tipo":"reconciliacao","quem":[a,b]})
	# slow drift toward calm: unspoken grudges fade, trust is only built by cooperation
	for k in soc.pairs:
		var p2: Dictionary=soc.pairs[k]
		p2.conflito=maxf(0.0,float(p2.conflito)-0.005)
		# without shared events, feelings regress slowly toward the pair's own baseline (neglect cools, it does not erase)
		p2.afin=float(p2.afin)+(float(p2.get("b_afin",0.2))-float(p2.afin))*0.01
		p2.conf=float(p2.conf)+(float(p2.get("b_conf",0.3))-float(p2.conf))*0.005
	return out

static func _traits(id: String) -> Dictionary:
	var m=load("res://scripts/sim/moradores.gd")
	return m.defs().moradores[id].tracos

static func summary(st: Dictionary,a: String,b: String) -> Dictionary:
	var p: Dictionary=get_pair(st,a,b)
	return {"afinidade":snappedf(float(p.afin),0.01),"confianca":snappedf(float(p.conf),0.01),"conflito":snappedf(float(p.conflito),0.01)}

static func validate(st: Dictionary) -> String:
	if not st.has("soc"):
		return ""
	for k in st.soc.pairs:
		for dim in DIMS:
			var v: float=float(st.soc.pairs[k][dim])
			if v<-1e-9 or v>1.0+1e-9:
				return "dimensão social fora de [0,1]: %s %s" % [k,dim]
	return ""
