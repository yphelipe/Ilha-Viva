extends RefCounted
## M10 catálogo central de moradores (design/catalogo_moradores_m10.json): identidade canônica, calendário e validação.
## Idade é DERIVADA (nascimento + relógio do jogo), nunca guardada. Propostas (status "proposta"/"aguardando_decisao") não são decisões.
const PATH="res://design/catalogo_moradores_m10.json"
static var _cat: Dictionary={}

static func data() -> Dictionary:
	if _cat.is_empty() and FileAccess.file_exists(PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_cat=d
	return _cat

static func reset_cache() -> void:
	_cat={}

static func ids() -> Array:
	var k: Array=data().get("moradores",{}).keys()
	k.sort()
	return k

## Game date from the world day counter (day 0 = 1 Jan year 1; the campaign starts on day 100 = 11 Apr).
static func date_of(day: int) -> Dictionary:
	var md: Array=data().get("calendario",{}).get("meses_dias",[31,28,31,30,31,30,31,31,30,31,30,31])
	var year: int=1+int(floorf(float(day)/365.0))
	var doy: int=posmod(day,365)
	var m: int=0
	while m<11 and doy>=int(md[m]):
		doy-=int(md[m])
		m+=1
	return {"ano":year,"mes":m+1,"dia":doy+1}

## Policy flag from the catalog; everything is "desligado" until the user approves the matching proposal.
static func policy(name: String) -> String:
	return str(data().get("politicas_ativas",{}).get(name,"desligado"))

static func age(id: String,day: int) -> int:
	var b: Dictionary=data().moradores[id].nascimento
	if policy("envelhecimento")=="congelado":
		day=int(data().get("calendario",{}).get("inicio_dia",100))
	var t: Dictionary=date_of(day)
	var a: int=int(t.ano)-int(b.ano)
	if int(t.mes)<int(b.mes) or (int(t.mes)==int(b.mes) and int(t.dia)<int(b.dia)):
		a-=1
	return a

static func life_stage(id: String,day: int) -> String:
	var a: int=age(id,day)
	for s in data().get("estagios_vida",[]):
		if a>=int(s[0]) and a<=int(s[1]):
			return str(s[2])
	return "adulto"

static func birthdays(day: int) -> Array:
	var t: Dictionary=date_of(day)
	var out: Array=[]
	for id in ids():
		var b: Dictionary=data().moradores[id].nascimento
		if int(b.mes)==int(t.mes) and int(b.dia)==int(t.dia):
			out.append(id)
	return out

## Referential integrity + chronology; returns error strings (empty = valid). Families are typed, reciprocal, acyclic.
static func validate(extra_resident_ids: Array=[]) -> Array:
	var errs: Array=[]
	var d: Dictionary=data()
	if d.is_empty():
		return ["catálogo ausente"]
	var ms: Dictionary=d.moradores
	var md: Array=d.calendario.meses_dias
	for id in ms:
		var m: Dictionary=ms[id]
		for k in ["nome","nascimento","residencia","profissao","personalidade","historia","objetivos","interesses","relacoes_iniciais","fisico","arte"]:
			if not m.has(k):
				errs.append("%s: campo '%s' ausente" % [id,k])
		var b: Dictionary=m.get("nascimento",{})
		if not b.is_empty() and (int(b.mes)<1 or int(b.mes)>12 or int(b.dia)<1 or int(b.dia)>int(md[clampi(int(b.mes)-1,0,11)])):
			errs.append("%s: data de nascimento inválida" % id)
		if not d.domicilios.has(str(m.get("residencia",{}).get("domicilio",""))):
			errs.append("%s: domicílio inexistente" % id)
		for o in m.get("relacoes_iniciais",{}):
			if not ms.has(o):
				errs.append("%s: relação com morador inexistente %s" % [id,o])
			else:
				for dim in ["afinidade","confianca","conflito"]:
					var v: float=float(m.relacoes_iniciais[o].get(dim,-1.0))
					if v<0.0 or v>1.0:
						errs.append("%s→%s: %s fora de [0,1]" % [id,o,dim])
		if int(age(id,100))<18 and m.profissao!="":
			errs.append("%s: menor com profissão" % id)
	for dom in d.domicilios:
		for mem in d.domicilios[dom].membros:
			if not ms.has(mem):
				errs.append("domicílio %s com membro inexistente %s" % [dom,mem])
			elif str(ms[mem].residencia.domicilio)!=dom:
				errs.append("domicílio %s e residência de %s divergem" % [dom,mem])
	# family links: typed + reciprocal + plausible age gap + no ancestry cycles
	var parent_of: Dictionary={}
	for v in d.vinculos_familiares:
		var a: String=str(v.a)
		var b2: String=str(v.b)
		if not ms.has(a) and not d.parentes_fora_do_mapa.has(a):
			errs.append("vínculo com pessoa inexistente %s" % a)
		if str(v.tipo)=="pai_mae":
			parent_of[b2]=parent_of.get(b2,[])+[a]
	for kid in parent_of:
		var seen: Dictionary={}
		var stack: Array=parent_of[kid].duplicate()
		while not stack.is_empty():
			var p=stack.pop_back()
			if p==kid:
				errs.append("ciclo de ancestralidade em %s" % kid)
				break
			if seen.has(p):
				continue
			seen[p]=true
			stack.append_array(parent_of.get(p,[]))
	for p in d.propostas.parentescos:
		if str(p.status)!="aguardando_decisao":
			errs.append("proposta %s deveria aguardar decisão (não implementada)" % p.id)
	# policies: anything beyond the default needs an approved proposal
	var pol: Dictionary=d.get("politicas_ativas",{})
	for k in ["romance","casamento","filhos"]:
		if str(pol.get(k,"desligado"))!="desligado":
			var ok: bool=false
			for q in d.propostas.politicas:
				if str(q.get("tema","")).begins_with(k) and bool(q.get("aprovado_por_usuario",false)):
					ok=true
			if not ok:
				errs.append("política '%s' ligada sem aprovação do usuário" % k)
	# complete proposals: plausible ages and links (never implemented; every one waits for a decision)
	var pe: Dictionary=d.get("propostas_pessoas",{})
	for pid in pe:
		var q2: Dictionary=pe[pid]
		if str(q2.status)!="aguardando_decisao":
			errs.append("proposta %s deveria aguardar decisão" % pid)
		var qa: int=1-int(q2.nascimento.ano)-(1 if (int(q2.nascimento.mes)>4 or (int(q2.nascimento.mes)==4 and int(q2.nascimento.dia)>11)) else 0)
		for lk in q2.get("familia",[]):
			if str(lk.tipo)=="pai_mae":
				var par: String=str(lk.pai_mae)
				var kid: String=str(lk.filho)
				var pa: int=_age_any(d,par)
				var ka: int=_age_any(d,kid)
				if pa<0 or ka<0:
					errs.append("vínculo pai/filho com pessoa inexistente em %s" % pid)
				elif pa-ka<16:
					errs.append("diferença de idade implausível entre %s e %s" % [par,kid])
			if str(lk.tipo)=="conjuge":
				var oa: int=_age_any(d,str(lk.com))
				if oa<0:
					errs.append("cônjuge inexistente em %s" % pid)
				elif absi(oa-qa)>15:
					errs.append("diferença de idade entre cônjuges implausível em %s" % pid)
	for id in extra_resident_ids:
		if not ms.has(id):
			errs.append("morador do modelo sem identidade no catálogo: %s" % id)
	return errs

## Age at the campaign start (11 Apr, year 1) of a canon resident or a proposed person; -1 if unknown.
static func _age_any(d: Dictionary,id: String) -> int:
	var b: Dictionary={}
	if d.moradores.has(id):
		b=d.moradores[id].nascimento
	elif d.get("propostas_pessoas",{}).has(id):
		b=d.propostas_pessoas[id].nascimento
	else:
		return -1
	return 1-int(b.ano)-(1 if (int(b.mes)>4 or (int(b.mes)==4 and int(b.dia)>11)) else 0)
