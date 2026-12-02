extends RefCounted
## Campo 20 freshwater model, native GDScript port. Units L, g O2, kg C/N.
const KEYS=["water","oxygen","detC","detN","algaeC","algaeN","minN"]
static func saturation(t: float) -> float:
	return maxf(0,14.62-.3898*t+.006969*t*t-.00005896*t*t*t)
static func totals(a: Dictionary) -> Dictionary:
	var s={"water":0.0,"oxygen":0.0,"C":0.0,"N":0.0}
	for r in a.reaches:
		s.water+=r.water
		s.oxygen+=r.oxygen
		s.C+=r.detC+r.algaeC
		s.N+=r.detN+r.algaeN+r.minN
	return s
static func report(a: Dictionary) -> Dictionary:
	var s=totals(a)
	var l: Dictionary=a.ledger
	var b: Dictionary=a.opening
	var minimum=INF
	for r in a.reaches:
		minimum=minf(minimum,1000*r.oxygen/r.water if r.water>0 else 0.0)
	return {"stocks":s,"residual":{"water":b.water+l.waterIn-l.waterOut-l.evap-s.water,"oxygen":b.oxygen+l.oxygenIn-l.oxygenOut+l.gas+l.photoO-l.respO-s.oxygen,"C":b.C+l.carbonIn+l.fixC-l.carbonOut-l.respC-s.C,"N":b.N+l.nitrogenIn-l.nitrogenOut-s.N},"minDO":minimum}
static func validate(a: Dictionary) -> bool:
	if a.get("schema")!=1 or not a.get("reaches") is Array or a.reaches.is_empty():
		return false
	for s in a.reaches:
		for k in KEYS:
			if not s.has(k) or not is_finite(float(s[k])) or s[k]<0:
				return false
		if not is_finite(float(s.temp)) or s.temp<0 or s.temp>35 or s.shade<0 or s.shade>1:
			return false
	for v in report(a).residual.values():
		if not is_finite(float(v)) or absf(v)>0.00001:
			return false
	return true
static func step(a: Dictionary,cl: Dictionary,day: int,forcing: Dictionary={}) -> Dictionary:
	if day!=int(a.day)+1:
		return {}
	var n: Dictionary=a.duplicate(true)
	var l: Dictionary=n.ledger
	var pond: bool=a.pond
	var temp=clampf(cl.tempC,0,35)
	var rain=clampf(cl.rainMm,0,150)
	var light=clampf(cl.light,0,1)
	var input: float=forcing.get("inflowL",(750.0 if pond else 4500.0)+rain*(100.0 if pond else 400.0))
	var organic: float=forcing.get("organicC",.008+rain*.001)
	if not is_finite(input) or not is_finite(organic) or input<0 or organic<0:
		return {}
	var incoming={"water":input,"oxygen":input*saturation(temp)*.9/1000,"detC":organic,"detN":organic/20,"algaeC":0.0,"algaeN":0.0,"minN":input*.0000003}
	l.waterIn+=input
	l.oxygenIn+=incoming.oxygen
	l.carbonIn+=organic
	l.nitrogenIn+=incoming.detN+incoming.minN
	var gas_by: Array=forcing.get("gas_by_reach",[])
	var ri: int=-1
	for s in n.reaches:
		ri+=1
		var old_water: float=s.water
		for k in KEYS:
			s[k]+=incoming[k]
		var mixed: float=(s.temp*old_water+temp*incoming.water)/s.water if s.water>0 else temp
		s.temp=clampf(mixed+(temp-mixed)*(.09 if pond else .23)*(1-.55*s.shade),0,35)
		var evap=minf(s.water,s.temp*light*(18.0 if pond else 5.0))
		s.water-=evap
		l.evap+=evap
		if s.water>1e-9:
			var growth=minf(minf(s.algaeC*.065*light*(1-s.shade)*clampf(s.temp/18,0,1),s.minN*8),.04)
			s.algaeC+=growth
			s.algaeN+=growth/8
			s.minN-=growth/8
			l.fixC+=growth
			s.oxygen+=growth*2670
			l.photoO+=growth*2670
			var death: float=s.algaeC*.012
			var death_n: float=s.algaeN*.012
			s.algaeC-=death
			s.algaeN-=death_n
			s.detC+=death
			s.detN+=death_n
			var decay=minf(s.detC*.045*clampf(s.temp/18,0,1.5),s.oxygen/2670)
			var dn: float=s.detN*decay/s.detC if s.detC>0 else 0.0
			s.detC-=decay
			s.detN-=dn
			s.minN+=dn
			s.oxygen=maxf(0,s.oxygen-decay*2670)
			l.respC+=decay
			l.respO+=decay*2670
			var gm: float=float(gas_by[ri]) if ri<gas_by.size() else 1.0     # M15: gelo cobre a superfície e reduz a troca de gás com o ar
			var exchange: float=(saturation(s.temp)*s.water/1000-s.oxygen)*(.08 if pond else .42)*gm
			s.oxygen+=exchange
			l.gas+=exchange
		else:
			l.gas-=s.oxygen
			s.oxygen=0.0
		var desired=60000.0 if pond else 20000.0
		var base=.025 if pond else .23
		var out=minf(s.water,maxf(s.water-desired,0)+minf(s.water,desired)*base)
		var fraction: float=out/s.water if s.water>0 else 0.0
		incoming={"water":out,"oxygen":s.oxygen*fraction,"detC":0.0,"detN":0.0,"algaeC":0.0,"algaeN":0.0,"minN":s.minN*fraction}
		for k in KEYS:
			s[k]-=incoming[k]
	l.waterOut+=incoming.water
	l.oxygenOut+=incoming.oxygen
	l.carbonOut+=incoming.detC+incoming.algaeC
	l.nitrogenOut+=incoming.detN+incoming.algaeN+incoming.minN
	n.day=day
	return n
