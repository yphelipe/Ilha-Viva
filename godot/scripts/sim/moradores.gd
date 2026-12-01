extends RefCounted
## M08 residents (pure model, headless-testable). Agents with limited perception, needs, routine, Utility-AI leisure choices, episodic memory,
## situated knowledge (observed, heard from another resident, or told by the player), relations, independent resident-to-resident talks and
## contextual dialogue. Positions are authoritative here (px, walking along the road graph at `velocidade_px_min`): no teleporting,
## no omniscience. State is additive (state.moradores, created lazily; old saves migrate untouched).
const AgentAI=preload("res://scripts/sim/agent_ai.gd")
const PATH="res://design/moradores_m07.json"
const DIALOGOS="res://design/dialogos_m07.json"
const NEAR_MIN=5.0     # simulation sub-step (game minutes) near the player
const FAR_MIN=30.0     # coarse sub-step far from the player (LOD)
static var _d: Dictionary={}
static var _dl: Dictionary={}

static func defs() -> Dictionary:
	if _d.is_empty() and FileAccess.file_exists(PATH):
		var j=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary:
			_d=j
	return _d

static func dialogs() -> Dictionary:
	if _dl.is_empty() and FileAccess.file_exists(DIALOGOS):
		var j=JSON.parse_string(FileAccess.get_file_as_string(DIALOGOS))
		if j is Dictionary:
			_dl=j
	return _dl

static func reset_cache() -> void:
	_d={}
	_dl={}

static func node_pos(id: String) -> Vector2:
	var n: Array=defs().grafo.nos[id]
	return Vector2(float(n[0]),float(n[1]))

static func ids() -> Array:
	var out: Array=defs().get("moradores",{}).keys()
	out.sort()
	return out

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("moradores") or not state.moradores is Dictionary or int(state.moradores.get("v",0))<1:
		var res: Dictionary={}
		for id in ids():
			var d: Dictionary=defs().moradores[id]
			res[id]={"pos":node_pos(str(d.casa)),"act":"em_casa","dest":"","path":[],"on_map":false,"needs":{"energia":0.85,"social":0.5},
				"know":{},"mem":[],"rel_player":{"value":0,"talks":0,"last_talk_day":-99,"last_gain_day":-99,"hist":[],"used":{}},"rel":{},
				"trace":[],"lazer_until":-1.0,"lazer_act":"","controlled":false}
		state["moradores"]={"v":1,"day":-1,"res":res,"log":[],"pairs":{}}
	return state.moradores

# ------------------------------------------------------------------ road graph
static func _neighbors(id: String) -> Array:
	var out: Array=[]
	for e in defs().grafo.arestas:
		if e[0]==id:
			out.append(e[1])
		elif e[1]==id:
			out.append(e[0])
	return out

static func nearest_node(p: Vector2) -> String:
	var best: String=""
	var bd: float=1e12
	for k in defs().grafo.nos:
		var d: float=node_pos(k).distance_to(p)
		if d<bd:
			bd=d
			best=k
	return best

## Shortest route (BFS by hops, ties broken by edge order) from a node to a node: list of node ids including both.
static func route(a: String,b: String) -> Array:
	if a==b:
		return [a]
	var prev: Dictionary={a:""}
	var q: Array=[a]
	while not q.is_empty():
		var cur: String=q.pop_front()
		for n in _neighbors(cur):
			if not prev.has(n):
				prev[n]=cur
				if n==b:
					var out: Array=[b]
					var c: String=cur
					while c!="":
						out.push_front(c)
						c=prev[c]
					return out
				q.append(n)
	return [a]

static func _go(r: Dictionary,dest: String) -> void:
	if str(r.dest)==dest:
		return
	r.dest=dest
	var start: String=nearest_node(r.pos)
	var nodes: Array=route(start,dest)
	r.path=[]
	for n in nodes:
		r.path.append(node_pos(str(n)))

## Moves along the path at the walking speed; returns true when the destination was reached.
static func _move(r: Dictionary,dt_min: float) -> bool:
	var left: float=float(defs().velocidade_px_min)*dt_min
	while left>0.0 and not r.path.is_empty():
		var tgt: Vector2=r.path[0]
		var d: float=r.pos.distance_to(tgt)
		if d<=left:
			r.pos=tgt
			left-=d
			r.path.pop_front()
		else:
			r.pos+=(tgt-r.pos)/d*left
			left=0.0
	return r.path.is_empty()

# ------------------------------------------------------------------ schedule + utility
static func scheduled(d: Dictionary,hour: float) -> String:
	for b in d.rotina:
		var a: float=float(b[0])
		var e: float=float(b[1])
		if e>24.0:
			if hour>=a or hour<e-24.0:
				return str(b[2])
		elif hour>=a and hour<e:
			return str(b[2])
	return "em_casa"

static func _rain01(world: Dictionary) -> float:
	return clampf(float(world.get("rain",0.0))/6.0,0.0,1.0)

static func _novelty(r: Dictionary,d: Dictionary) -> float:
	var interesting: int=0
	var unknown: int=0
	for f in d.interesses:
		if defs().fatos.has(f):
			interesting+=1
			if not r.know.has(f):
				unknown+=1
	return 0.0 if interesting==0 else float(unknown)/float(interesting)

## Leisure choice by Utility AI. Personality traits scale the matching considerations; heavy rain vetoes outdoor options for cautious people.
static func choose_leisure(r: Dictionary,d: Dictionary,world: Dictionary,roll: float) -> Dictionary:
	var t: Dictionary=d.tracos
	var rain: float=_rain01(world)
	var ctx: Dictionary={"curiosidade":float(t.curiosidade),"sociabilidade":float(t.sociabilidade),"energia":float(r.needs.energia),"social_need":1.0-float(r.needs.social),
		"novidade":_novelty(r,d),"chuva":rain,"bom_humor":float(t.bom_humor),"cautela":float(t.cautela)}
	var outdoor_veto: bool=rain>0.5 and float(t.cautela)>0.4
	var options: Array=[
		{"id":"visitar_propriedade","veto":outdoor_veto,"considerations":[{"key":"novidade","weight":1.6},{"key":"curiosidade","weight":1.0},{"key":"chuva","invert":true,"weight":0.8},{"key":"energia","weight":0.4}]},
		{"id":"passear","veto":outdoor_veto,"considerations":[{"key":"bom_humor","weight":0.8},{"key":"energia","weight":0.9},{"key":"chuva","invert":true,"weight":1.0},{"key":"curiosidade","curve":"sqrt","weight":0.3}]},
		{"id":"descansar","considerations":[{"key":"energia","invert":true,"weight":1.4},{"key":"chuva","weight":0.8},{"key":"cautela","weight":0.5},{"key":"novidade","invert":true,"weight":0.6}]}]
	var person: Dictionary={"curiosidade":0.5+float(t.curiosidade),"sociabilidade":0.5+float(t.sociabilidade),"cautela":0.5+float(t.cautela)}
	return AgentAI.choose(options,ctx,person,roll)

static func _leisure_dest(r: Dictionary,d: Dictionary,act: String,day: int) -> String:
	if act=="visitar_propriedade":
		var best: String=""
		for f in d.interesses:
			if defs().fatos.has(f) and not r.know.has(f):
				best=str(defs().fatos[f].ancora)
				break
		if best=="":
			best="horta"
		return best
	if act=="passear":
		var spots: Array=["horta","galinheiro","venda","celeiro","casa_porta"]
		return spots[(day+int(str(r.pos.x).hash())%7+d.nome.length())%spots.size()]
	return str(d.trabalho)

static func _trace(r: Dictionary,world: Dictionary,act: String,why: String) -> void:
	AgentAI.trace(r.trace,{"dia":int(world.get("day",0)),"hora":snappedf(float(world.get("hour",0.0)),0.1),"acao":act,"porque":why},14)

# ------------------------------------------------------------------ perception + knowledge + gossip
static func _perceive(r: Dictionary,world: Dictionary) -> void:
	if not r.on_map:
		return
	var radius: float=float(defs().percepcao_px)
	for f in world.get("fatos",[]):
		if r.know.has(f) or not defs().fatos.has(f):
			continue
		if node_pos(str(defs().fatos[f].ancora)).distance_to(r.pos)<=radius:
			r.know[f]={"dia":int(world.get("day",0)),"fonte":"obs"}
			_trace(r,world,"percebeu","viu que %s" % str(defs().fatos[f].obs))

static func _gossip(state: Dictionary,world: Dictionary) -> void:
	var res: Dictionary=state.res
	var keys: Array=res.keys()
	keys.sort()
	for i in range(keys.size()):
		for j in range(i+1,keys.size()):
			var a: Dictionary=res[keys[i]]
			var b: Dictionary=res[keys[j]]
			if not (a.on_map and b.on_map) or a.pos.distance_to(b.pos)>40.0:
				continue
			var pk: String="%s|%s" % [keys[i],keys[j]]
			if int(state.pairs.get(pk,-99))==int(world.get("day",0)):
				continue
			state.pairs[pk]=int(world.get("day",0))
			var told: Array=[]
			for pair in [[keys[i],a,keys[j],b],[keys[j],b,keys[i],a]]:
				for f in pair[1].know:
					if not pair[3].know.has(f):
						pair[3].know[f]={"dia":int(world.get("day",0)),"fonte":str(pair[0])}
						told.append("%s→%s:%s" % [pair[0],pair[2],f])
						break
			a.needs.social=minf(1.0,float(a.needs.social)+0.4)
			b.needs.social=minf(1.0,float(b.needs.social)+0.4)
			a.rel[keys[j]]=clampi(int(a.rel.get(keys[j],0))+1,-100,100)
			b.rel[keys[i]]=clampi(int(b.rel.get(keys[i],0))+1,-100,100)
			state.log.append({"dia":int(world.get("day",0)),"hora":snappedf(float(world.get("hour",0.0)),0.1),"tipo":"conversa_independente","a":keys[i],"b":keys[j],"fatos":told})
			if state.log.size()>60:
				state.log.pop_front()

# ------------------------------------------------------------------ simulation
## Advances every resident by dt_min game minutes. `world`: {day, hour, rain(mm), fatos:[true facts], player:Vector2 (optional, for LOD)}.
static func step(state: Dictionary,dt_min: float,world: Dictionary) -> void:
	var st: Dictionary=ensure(state)
	var left: float=dt_min
	var w: Dictionary=world.duplicate()
	var hour: float=float(world.hour)
	while left>0.0:
		# LOD: residents far from the player (and on the map) are integrated in coarse steps; anyone near, or no player given, in fine steps
		var any_near: bool=not world.has("player")
		for id in st.res:
			var r0: Dictionary=st.res[id]
			if r0.on_map and r0.pos.distance_to(world.get("player",r0.pos))<650.0:
				any_near=true
		var sub: float=minf(left,NEAR_MIN if any_near else FAR_MIN)
		w.hour=hour
		for id in st.res:
			var r: Dictionary=st.res[id]
			if not bool(r.controlled):
				_tick(st,id,r,sub,w)
		_gossip(st,w)
		hour+=sub/60.0
		if hour>=24.0:
			hour-=24.0
			w.day=int(w.day)+1
			daily(st,int(w.day))
		left-=sub

static func _tick(st: Dictionary,id: String,r: Dictionary,dt: float,w: Dictionary) -> void:
	var d: Dictionary=defs().moradores[id]
	var hour: float=float(w.hour)
	var sched: String=scheduled(d,hour)
	var act: String=sched
	var rain: float=_rain01(w)
	if sched=="lazer":
		if hour*60.0>=float(r.lazer_until) or str(r.lazer_act)=="":
			var roll: float=fposmod(float(id.hash()%1000)/1000.0+float(w.day)*0.37+hour*0.11,1.0)
			var ch: Dictionary=choose_leisure(r,d,w,roll)
			r.lazer_act=str(ch.id)
			r.lazer_until=hour*60.0+60.0
			_trace(r,w,str(ch.id),AgentAI.explain(ch,{"novidade":"novidade","curiosidade":"curiosidade","energia":"energia","chuva":"tempo seco","bom_humor":"bom humor","cautela":"cautela"}))
		act=str(r.lazer_act)
	elif sched in ["ir_trabalhar","trabalhar","almoco"] and rain>0.85 and float(d.tracos.cautela)>0.6 and sched!="almoco":
		act="abrigar"    # very cautious people wait out heavy rain indoors (loses a work block, visible in the trace)
	if act!=str(r.act):
		_trace(r,w,act,"agenda: %s%s" % [sched," (chuva forte)" if act=="abrigar" else ""])
		r.act=act
	var dest: String=""
	match act:
		"em_casa":
			dest=str(d.casa)
		"ir_trabalhar","trabalhar":
			dest=str(d.trabalho)
		"almoco":
			dest=str(d.almoco)
		"abrigar":
			dest=str(d.casa)
		"visitar_propriedade","passear","descansar":
			dest=_leisure_dest(r,d,act,int(w.day))
	if dest!="":
		if act!="em_casa" and not r.on_map:
			r.on_map=true
			r.pos=node_pos(str(d.casa))
			r.dest=""
		_go(r,dest)
		var arrived: bool=_move(r,dt)
		if arrived and (act=="em_casa" or act=="abrigar") and dest==str(d.casa):
			r.on_map=false
	r.needs.energia=clampf(float(r.needs.energia)+(-0.0008 if act in ["trabalhar","ir_trabalhar"] else (0.0012 if act in ["em_casa","descansar","abrigar"] else -0.0002))*dt,0.0,1.0)
	r.needs.social=clampf(float(r.needs.social)-0.0004*dt*(0.5+float(d.tracos.sociabilidade)),0.0,1.0)
	_perceive(r,w)

## Daily bookkeeping: relations drift toward 0 when neglected, memory pruning, needs rest.
static func daily(state: Dictionary,day: int) -> void:
	var st: Dictionary=ensure(state)
	st.day=day
	for id in st.res:
		var r: Dictionary=st.res[id]
		r.mem=r.mem.filter(func(m): return AgentAI.strength(m,float(day))>=0.05)
		r.needs.energia=maxf(float(r.needs.energia),0.6)

# ------------------------------------------------------------------ world facts from the live state
static func world_from_state(state: Dictionary,hour: float,rain_mm: float,temp_c: float,player=null) -> Dictionary:
	var farm: Dictionary=state.get("farm",{})
	var camp: Dictionary=farm.get("campaign",{})
	var facts: Array=[]
	var s: Dictionary=camp.get("structures",{})
	var stats: Dictionary=camp.get("progress",{}).get("stats",{}) if camp.get("progress") is Dictionary else {}
	if s.has("galinheiro") and s.galinheiro.state=="reparado":
		facts.append("galinheiro_reformado")
	if s.has("deposito") and s.deposito.state=="reparado":
		facts.append("deposito_reformado")
	if s.has("cerca_horta") and s.cerca_horta.state=="reparada":
		facts.append("cerca_reformada")
	if int(stats.get("planted",0))>=1:
		facts.append("horta_plantada")
	if int(stats.get("hens_bought",0))>=1:
		facts.append("tem_galinhas")
	if int(stats.get("harvested",0))>=1:
		facts.append("primeira_colheita")
	if int(stats.get("nights",0))>=1:
		facts.append("casa_habitada")
	if int(camp.get("flags",{}).get("fox_visits",0))>=1:
		facts.append("raposa_rondando")
	var snow: bool=rain_mm>0.0 and temp_c<=0.5
	var w: Dictionary={"day":int(farm.get("world",{}).get("day",0)),"hour":hour,"rain":rain_mm,"temp":temp_c,"fatos":facts,"clima":"neve" if snow else ("chuva" if rain_mm>0.3 else "seco")}
	if player is Vector2:
		w["player"]=player
	return w

# ------------------------------------------------------------------ dialogue
static func _eligible(line: Dictionary,r: Dictionary,world: Dictionary) -> bool:
	var c: Dictionary=line.get("cond",{})
	var rp: Dictionary=r.rel_player
	if c.has("clima") and not str(world.get("clima","seco")) in c.clima:
		return false
	if c.has("estacao") and not int(world.get("season",-1)) in c.estacao:
		return false
	if c.has("hora") and (float(world.hour)<float(c.hora[0]) or float(world.hour)>=float(c.hora[1])):
		return false
	if c.has("rel_min") and int(rp.value)<int(c.rel_min):
		return false
	if c.has("talks_min") and int(rp.talks)<int(c.talks_min):
		return false
	if c.has("talks_max") and int(rp.talks)>int(c.talks_max):
		return false
	for f in c.get("sabe",[]):
		if not r.know.has(f):
			return false
	if c.has("nao_sabe_algum"):
		var any: bool=false
		for f in c.nao_sabe_algum:
			if not r.know.has(f):
				any=true
		if not any:
			return false
	var used: int=int(rp.used.get(str(line.id),-99))
	if used>-99 and int(world.day)-used<int(c.get("cooldown",3)):
		return false
	if str(line.id) in rp.hist:
		return false
	return true

static func source_text(r: Dictionary,fact: String) -> String:
	var k: Dictionary=r.know.get(fact,{})
	var src: String=str(k.get("fonte","obs"))
	if src=="obs":
		return "Eu vi que"
	if src=="jogador":
		return "Você me contou que"
	return "Ouvi de %s que" % str(defs().moradores.get(src,{}).get("nome",src))

## Picks a line using only what this resident knows; updates memory/relationship. Deterministic for a given `roll` (0..1).
static func talk(state: Dictionary,id: String,world: Dictionary,roll: float) -> Dictionary:
	var st: Dictionary=ensure(state)
	var r: Dictionary=st.res[id]
	var d: Dictionary=defs().moradores[id]
	var cands: Array=[]
	var total: float=0.0
	for l in dialogs().linhas:
		if (str(l.res)==id or str(l.res)=="*") and _eligible(l,r,world):
			var w: float=float(l.peso)
			for f in l.get("cond",{}).get("sabe",[]):
				if r.know.has(f) and int(world.day)-int(r.know[f].dia)<=2:
					w*=2.0     # fresh news is on their mind
			if str(l.res)=="*":
				w*=0.5
			cands.append([l,w])
			total+=w
	var pick: Dictionary={}
	if total>0.0:
		var acc: float=0.0
		var target: float=clampf(roll,0.0,0.9999)*total
		for c in cands:
			acc+=float(c[1])
			if acc>=target:
				pick=c[0]
				break
	var text: String="Bom te ver por aqui."
	var line_id: String="fallback"
	if not pick.is_empty():
		line_id=str(pick.id)
		text=str(pick.texto)
		if text.contains("{fonte}"):
			var fact: String=str(pick.cond.sabe[0]) if pick.cond.has("sabe") and not pick.cond.sabe.is_empty() else ""
			text=text.replace("{fonte}",source_text(r,fact) if fact!="" else "Soube que")
			# keep the sentence natural: "Eu vi que o galinheiro..." (line text already continues in lower case)
	var rp: Dictionary=r.rel_player
	rp.talks=int(rp.talks)+1
	rp.used[line_id]=int(world.day)
	rp.hist.push_front(line_id)
	while rp.hist.size()>6:
		rp.hist.pop_back()
	if int(rp.last_gain_day)!=int(world.day):
		rp.value=clampi(int(rp.value)+1,-100,100)
		rp.last_gain_day=int(world.day)
	rp.last_talk_day=int(world.day)
	AgentAI.remember(r.mem,"conversou_com_jogador",r.pos,float(world.day),1.0)
	r.needs.social=minf(1.0,float(r.needs.social)+0.15)
	_trace(r,world,"conversou","falou com o jogador (%s)" % line_id)
	return {"id":line_id,"nome":str(d.nome),"profissao":str(d.profissao),"texto":text,"relacao":int(rp.value)}

static func validate(state: Dictionary) -> String:
	if not state.has("moradores"):
		return ""
	var st: Dictionary=state.moradores
	for id in st.res:
		if not defs().moradores.has(id):
			return "morador desconhecido "+id
		var r: Dictionary=st.res[id]
		if not (r.pos is Vector2) or not is_finite(r.pos.x) or not is_finite(r.pos.y):
			return "posição inválida de "+id
		for f in r.know:
			if not defs().fatos.has(f):
				return "fato desconhecido %s em %s" % [f,id]
		if absi(int(r.rel_player.value))>100:
			return "relação fora da faixa"
	return ""
