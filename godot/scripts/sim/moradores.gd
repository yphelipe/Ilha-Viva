extends RefCounted
## M08 residents (pure model, headless-testable). Agents with limited perception, needs, routine, Utility-AI leisure choices, episodic memory,
## situated knowledge (observed, heard from another resident, or told by the player), relations, independent resident-to-resident talks and
## contextual dialogue. Positions are authoritative here (px, walking along the road graph at `velocidade_px_min`): no teleporting,
## no omniscience. State is additive (state.moradores, created lazily; old saves migrate untouched).
const Social=preload("res://scripts/sim/social.gd")
const AgentAI=preload("res://scripts/sim/agent_ai.gd")
const Encomendas=preload("res://scripts/sim/encomendas.gd")
const PATH="res://design/moradores_m07.json"
const DIALOGOS="res://design/dialogos_m07.json"
const GRAFO_M17="res://design/grafo_m17.json"
const NEAR_MIN=5.0     # simulation sub-step (game minutes) near the player
const FAR_MIN=30.0     # coarse sub-step far from the player (LOD)
static var _d: Dictionary={}
static var _dl: Dictionary={}

static func defs() -> Dictionary:
	if _d.is_empty() and FileAccess.file_exists(PATH):
		var j=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary:
			_d=j
			# M17: o grafo de caminhada vem do atlas (design/grafo_m17.json): nós antigos da região 1 preservados + rede orgânica das regiões 2-4
			if FileAccess.file_exists(GRAFO_M17):
				var g=JSON.parse_string(FileAccess.get_file_as_string(GRAFO_M17))
				if g is Dictionary and g.has("nos") and g.has("arestas"):
					_d["grafo"]={"nos":g.nos,"arestas":g.arestas}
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
		state["moradores"]={"v":GRAPH_V,"day":-1,"res":res,"log":[],"pairs":{}}
	elif int(state.moradores.get("v",1))<GRAPH_V:
		_migrate_graph(state.moradores)
	return state.moradores

## M16: versão do grafo. v2 = povoado na região 2 (casas/trabalhos movidos). Migração de saves antigos: quem estava em casa reaparece na nova casa; quem estava na rua
## segue de onde estava (o grafo antigo é subconjunto do novo); rotas e destinos são recalculados; nada de memória, relações ou conhecimento é tocado.
const GRAPH_V=5
const SAFE_PX=70.0      # M17: quem está na rua e longe de qualquer nó do novo grafo (bairro reorganizado) é reposto no nó mais próximo (posição segura)
static func _migrate_graph(st: Dictionary) -> void:
	var legacy_version: int=int(st.get("v",1))
	for id in st.res:
		if not defs().moradores.has(id):
			continue
		var r: Dictionary=st.res[id]
		if not bool(r.get("on_map",false)):
			r.pos=node_pos(str(defs().moradores[id].casa))
		else:
			var nn: String=nearest_node(r.pos)
			var old_route_inside: bool=not r.path.is_empty() and not bool(r.get("controlled",false)) and _inside_village_building(r.pos)
			if (legacy_version<4 and node_pos(nn).distance_to(r.pos)>SAFE_PX) or old_route_inside:
				r.pos=node_pos(nn)
			if legacy_version==4 and not bool(r.get("controlled",false)):
				# v4 placed its well destination inside the existing 16 x 6 base.
				# Repair its footprint, including saves just before arrival. Other
				# outdoor positions and legitimate indoor service points stay exact.
				var well: Vector2=node_pos("v_poco")
				if _foot_overlaps_rect(r.pos,Rect2(well+Vector2(-8,-18),Vector2(16,6))):
					r.pos=well
				elif _foot_overlaps_rect(r.pos,Rect2(Vector2(837,399),Vector2(26,6))):
					# The old cruz/r3 diagonal intersected this fixed bench.
					r.pos=node_pos("r3_banco_sul")
		r.dest=""
		r.path=[]
		if legacy_version<4 and r.has("servico") and r.servico is Dictionary and not defs().grafo.nos.has(str(r.servico.get("alvo",""))):
			r.erase("servico")
	st["v"]=GRAPH_V

static func _foot_overlaps_rect(point: Vector2,bounds: Rect2) -> bool:
	var closest: Vector2=Vector2(clampf(point.x,bounds.position.x,bounds.end.x),clampf(point.y,bounds.position.y,bounds.end.y))
	return point.distance_squared_to(closest)<=2.5*2.5

## PF41 only repairs legacy graph positions embedded in a village building.
## Daily runtime movement never uses this relocation. Need/relationship/save
## data remain unchanged, and a valid outdoor position is retained exactly.
static func _inside_village_building(point: Vector2) -> bool:
	const ROOM_PATH="res://data/interior_layout.json"
	if not FileAccess.file_exists(ROOM_PATH):
		return false
	var layout=JSON.parse_string(FileAccess.get_file_as_string(ROOM_PATH))
	if not layout is Dictionary:
		return false
	for room in layout.get("rooms",{}).values():
		if not bool(room.get("povoado",false)):
			continue
		var polygon: PackedVector2Array=PackedVector2Array()
		for p in room.get("floor",[]):
			polygon.append(Vector2(float(p[0]),float(p[1])))
		if polygon.size()>=3 and Geometry2D.is_point_in_polygon(point,polygon):
			return true
	return false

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
static func _move(r: Dictionary,dt_min: float,trail: Array=[]) -> bool:
	var left: float=float(defs().velocidade_px_min)*dt_min
	while left>0.0 and not r.path.is_empty():
		var tgt: Vector2=r.path[0]
		var d: float=r.pos.distance_to(tgt)
		if d<=left:
			r.pos=tgt
			if not trail.is_empty() and trail[-1]!=r.pos:
				trail.append(r.pos)
			left-=d
			r.path.pop_front()
		else:
			r.pos+=(tgt-r.pos)/d*left
			if not trail.is_empty() and trail[-1]!=r.pos:
				trail.append(r.pos)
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
	var truths: Array=world.get("fatos",[])
	for f in r.know.keys():
		# a fact the resident believes but that is no longer true is revised only when they SEE the place again (no omniscience either way)
		if not f in truths and defs().fatos.has(f) and not bool(defs().fatos[f].get("aldeia",false)) and node_pos(str(defs().fatos[f].ancora)).distance_to(r.pos)<=radius:
			r.know.erase(f)
			_trace(r,world,"revisou","viu que já não é verdade: %s" % str(defs().fatos[f].obs))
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
			if keys[i] in world.get("paused_residents",[]) or keys[j] in world.get("paused_residents",[]):
				continue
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
			state["n_conversas"]=int(state.get("n_conversas",0))+1
			state.log.append({"dia":int(world.get("day",0)),"hora":snappedf(float(world.get("hour",0.0)),0.1),"tipo":"conversa_independente","a":keys[i],"b":keys[j],"fatos":told})
			if state.log.size()>60:
				state.log.pop_front()

# ------------------------------------------------------------------ simulation
## Advances every resident by dt_min game minutes. `world`: {day, hour, rain(mm), fatos:[true facts], player:Vector2 (optional, for LOD)}.
static func step(state: Dictionary,dt_min: float,world: Dictionary) -> void:
	var st: Dictionary=ensure(state)
	var left: float=dt_min
	var w: Dictionary=world.duplicate()
	w["_root"]=state
	if int(world.get("day",0))>int(st.get("day",-1)):
		daily(state,int(world.day))     # day change detected from the world clock (also when steps are short and never cross midnight themselves)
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
		w["abs"]=float(w.day)*1440.0+hour*60.0
		for id in st.res:
			var r: Dictionary=st.res[id]
			if not bool(r.controlled) and not id in world.get("paused_residents",[]):
				_tick(st,id,r,sub,w)
		_gossip(st,w)
		hour+=sub/60.0
		if hour>=24.0:
			hour-=24.0
			w.day=int(w.day)+1
			daily(state,int(w.day))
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
	var sv=r.get("servico")
	if sv is Dictionary:
		if sched in ["em_casa","abrigar"] or act=="abrigar" or float(w.get("abs",0.0))>float(sv.ate) or bool(sv.get("feito",false)):
			_trace(r,w,"servico_fim","%s encerrado (%s)" % [str(sv.tipo),"concluído" if bool(sv.get("feito",false)) else "fim do expediente"])
			r.erase("servico")
		else:
			act=str(sv.tipo)
	if act!=str(r.act):
		_trace(r,w,act,"agenda: %s%s" % [sched," (chuva forte)" if act=="abrigar" else ""])
		r.act=act
	var dest: String=""
	match act:
		"em_casa":
			dest=str(d.casa)
		"ir_trabalhar","trabalhar":
			dest=str(d.rota[int(w.day)%d.rota.size()]) if d.has("rota") else str(d.trabalho)
		"almoco":
			dest=str(d.almoco)
		"abrigar":
			dest=str(d.casa)
		"visitar_propriedade","passear","descansar":
			dest=_leisure_dest(r,d,act,int(w.day))
		"obra","consulta":
			dest=str(r.servico.alvo)
	if dest!="":
		if act!="em_casa" and not r.on_map:
			r.on_map=true
			r.pos=node_pos(str(d.casa))
			r.dest=""
		_go(r,dest)
		# The presentation follows these same corners. This runtime callback is
		# never persisted in state and does not change model time or movement.
		var sink: Callable=w.get("resident_motion",Callable())
		var trail: Array=[r.pos] if sink.is_valid() else []
		var arrived: bool=_move(r,dt,trail)
		if arrived and (act=="em_casa" or act=="abrigar") and dest==str(d.casa):
			r.on_map=false
		if arrived and act in ["obra","consulta"]:
			_service_tick(st,id,r,dt,w)
		if sink.is_valid():
			sink.call(id,PackedVector2Array(trail),dt)
	r.needs.energia=clampf(float(r.needs.energia)+(-0.0008 if act in ["trabalhar","ir_trabalhar"] else (0.0012 if act in ["em_casa","descansar","abrigar"] else -0.0002))*dt,0.0,1.0)
	r.needs.social=clampf(float(r.needs.social)-0.0004*dt*(0.5+float(d.tracos.sociabilidade)),0.0,1.0)
	_perceive(r,w)

## Village life that happens WITHOUT the player: scheduled shared events (deterministic by day) and evening talks between neighbours (same home).
const NEIGHBOR_PX=700.0

static func _village_day(st: Dictionary,day: int) -> void:
	var evs: Array=[]
	if day%9==0:
		evs.append(["tobias_conserta_venda",["tobias","helena"]])
	if day%11==0:
		evs.append(["clara_atendeu_vizinho",["clara"]])
	if day%14==0:
		evs.append(["feira_do_cruzamento",["helena","tobias","clara"]])
	for e in evs:
		for id in e[1]:
			if st.res.has(id) and not st.res[id].know.has(e[0]):
				st.res[id].know[e[0]]={"dia":day,"fonte":"obs"}
		for a in e[1]:
			for b in e[1]:
				if a!=b:
					st.res[a].rel[b]=clampi(int(st.res[a].rel.get(b,0))+1,-100,100)
		st.log.append({"dia":day,"hora":0.0,"tipo":"evento_aldeia","fato":e[0],"quem":e[1]})
		if e[1].size()>1:
			Social.cooperated(st,e[1],day)       # a shared task builds trust (separate from affinity and conflict)
	for ev in Social.daily(st,day):
		st.log.append(ev)
		st["n_social"]=int(st.get("n_social",0))+1
	# neighbours (homes within NEIGHBOR_PX) talk at night and share what they know
	var keys: Array=st.res.keys()
	keys.sort()
	for i in range(keys.size()):
		for j in range(i+1,keys.size()):
			var a: Dictionary=st.res[keys[i]]
			var b: Dictionary=st.res[keys[j]]
			if node_pos(str(defs().moradores[keys[i]].casa)).distance_to(node_pos(str(defs().moradores[keys[j]].casa)))>NEIGHBOR_PX:
				continue                    # M16: vizinhos = casas a até 700 px (todas as do povoado)
			var told: Array=[]
			for pair in [[keys[i],a,keys[j],b],[keys[j],b,keys[i],a]]:
				for f in pair[1].know:
					if not pair[3].know.has(f):
						pair[3].know[f]={"dia":day,"fonte":str(pair[0])}
						told.append("%s→%s:%s" % [pair[0],pair[2],f])
						break
			if not told.is_empty():
				st["n_conversas"]=int(st.get("n_conversas",0))+1
				st.log.append({"dia":day,"hora":21.0,"tipo":"conversa_independente","a":keys[i],"b":keys[j],"fatos":told})
	while st.log.size()>60:
		st.log.pop_front()

## Daily bookkeeping: relations drift toward 0 when neglected, memory pruning, needs rest.
static func _month_of(day: int) -> int:
	return int(load("res://scripts/sim/catalogo.gd").date_of(day).mes)

static func daily(state: Dictionary,day: int) -> void:
	var st: Dictionary=ensure(state)
	st.day=day
	_village_day(st,day)
	if state.has("farm"):
		Encomendas.daily(state,day,int(_month_of(day)))
	for id in st.res:
		var r: Dictionary=st.res[id]
		r.mem=r.mem.filter(func(m): return AgentAI.strength(m,float(day))>=0.05)
		var rp: Dictionary=r.rel_player
		if int(rp.value)>0 and day-int(rp.last_talk_day)>7 and int(rp.talks)>0:
			rp.value=int(rp.value)-1       # a neglected friendship cools slowly (consequence, never below 0 by neglect alone)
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
	var w: Dictionary={"day":int(farm.get("world",{}).get("day",0)),"month":int(state.get("_month",4)),"hour":hour,"rain":rain_mm,"temp":temp_c,"fatos":facts,"clima":"neve" if snow else ("chuva" if rain_mm>0.3 else "seco")}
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
	if c.has("memoria") and AgentAI.recall(r.mem,str(c.memoria),float(world.day)).is_empty():
		return false
	if c.has("sumido_min") and (int(rp.talks)==0 or int(world.day)-int(rp.last_talk_day)<int(c.sumido_min)):
		return false
	if c.has("diagnostico") and not r.has("diagnostico"):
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
	var emocao: String=""
	if not pick.is_empty():
		emocao=str(pick.get("emocao",""))
		line_id=str(pick.id)
		text=str(pick.texto)
		if text.contains("{diagnostico}"):
			text=text.replace("{diagnostico}",str(r.get("diagnostico",{}).get("texto","")))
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
	return {"id":line_id,"nome":str(d.nome),"profissao":str(d.profissao),"texto":text,"relacao":int(rp.value),"emocao":emocao}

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
		var sv: String=Social.validate(state.moradores)
		if sv!="":
			return sv
		if absi(int(r.rel_player.value))>100:
			return "relação fora da faixa"
	return ""

# ------------------------------------------------------------------ professions as services (M08 Opus): real effects on economy and world
const Campaign=preload("res://scripts/sim/campaign.gd")
const Progress=preload("res://scripts/sim/progress.gd")
## tobias: paid help on the current repair (he walks there and works while present: progress happens even when the player is away);
## clara: paid check-up of the hens (walks to the coop, inspects the real welfare, diagnosis from what she saw); helena: buys produce at her
## shop with a relationship bonus, within her daily demand (sale goes through the market boundary: C/N accounting intact).
const SERV={"tobias":{"tipo":"obra","preco":20,"horas":6.5,"ritmo":0.8},"clara":{"tipo":"consulta","preco":8,"horas":3.0}}
const STRUCT_NODE={"galinheiro":"galinheiro","deposito":"deposito","cerca_horta":"cerca","galinheiro_ampliado":"galinheiro","despensa_casa":"casa_porta"}
const HELENA_BUYS=["ovo","queijo_fresco","leite","peixe","conserva_feijao","conserva_cenoura","tomate_seco","feijao","cenoura","tomate","alface"]

static func _at_work(id: String,r: Dictionary,hour: float) -> bool:
	return r.on_map and scheduled(defs().moradores[id],hour) in ["trabalhar","almoco"] and not r.has("servico")

static func _owned_hens(state: Dictionary) -> int:
	var n=0
	for a in state.get("fauna",{}).get("animals",[]):
		if a.get("kind","") in ["hen","cow"] and bool(a.get("alive",false)) and str(a.get("owner",""))!="":
			n+=1
	return n

## Why the service cannot be done now ("" when it can). Grounded in the real state, never invented.
static func service_block(state: Dictionary,id: String,world: Dictionary) -> String:
	var st: Dictionary=ensure(state)
	var r: Dictionary=st.res[id]
	var nome: String=str(defs().moradores[id].nome).split(" ")[0]
	var c: Dictionary=state.farm.campaign
	if r.has("servico"):
		return "%s já está cuidando do seu pedido." % nome
	if not _at_work(id,r,float(world.hour)):
		return "%s não está trabalhando agora." % nome
	if id=="tobias":
		if c.work==null:
			return "Não há obra em andamento para o Tobias ajudar."
		if int(c.money)<int(SERV.tobias.preco):
			return "Faltam moedas (%d)." % int(SERV.tobias.preco)
	elif id=="clara":
		if _owned_hens(state)==0:
			return "Não há animais para a Clara examinar."
		if int(c.money)<int(SERV.clara.preco):
			return "Faltam moedas (%d)." % int(SERV.clara.preco)
	elif id=="helena":
		if r.pos.distance_to(node_pos("venda"))>70.0:
			return "Helena não está na venda."
	return ""

static func request_service(state: Dictionary,id: String,world: Dictionary) -> Dictionary:
	var why: String=service_block(state,id,world)
	if why!="" or not SERV.has(id):
		return {"ok":false,"message":why if why!="" else "Serviço indisponível."}
	var st: Dictionary=ensure(state)
	var r: Dictionary=st.res[id]
	var c: Dictionary=state.farm.campaign
	var s: Dictionary=SERV[id]
	c.money=int(c.money)-int(s.preco)
	c.fin["services"]=int(c.fin.get("services",0))+int(s.preco)
	var alvo: String=STRUCT_NODE.get(str(c.work.id),"galinheiro") if id=="tobias" else "galinheiro"
	var abs_now: float=float(world.day)*1440.0+float(world.hour)*60.0
	r["servico"]={"tipo":str(s.tipo),"alvo":alvo,"ate":abs_now+float(s.horas)*60.0,"feito":false,"pago":int(s.preco),"minutos":0.0}
	AgentAI.remember(r.mem,"contratado",r.pos,float(world.day),1.0)
	_trace(r,world,"aceitou","%s pago (%d moedas): vai até %s" % [str(s.tipo),int(s.preco),alvo])
	return {"ok":true,"message":"%s aceitou (%d moedas) e vai até %s." % [str(defs().moradores[id].nome).split(" ")[0],int(s.preco),alvo]}

static func _service_tick(st: Dictionary,id: String,r: Dictionary,dt: float,w: Dictionary) -> void:
	var state: Dictionary=w.get("_root",{})
	if state.is_empty():
		return
	var sv: Dictionary=r.servico
	var c: Dictionary=state.farm.campaign
	if not st.has("eventos"):
		st["eventos"]=[]
	if str(sv.tipo)=="obra":
		if c.work==null:
			sv.feito=true
			return
		var mins: float=dt*float(SERV.tobias.ritmo)
		sv.minutos=float(sv.minutos)+mins
		var ev: Array=Campaign.progress_work(state,mins)
		if c.work==null:
			sv.feito=true
			st.eventos.append("Tobias terminou a obra com você.")
			r.rel_player.value=clampi(int(r.rel_player.value)+1,-100,100)
			AgentAI.remember(r.mem,"obra_concluida",r.pos,float(w.day),1.5)
		st.eventos.append_array(ev)
	elif str(sv.tipo)=="consulta" and not bool(sv.feito):
		var wf: Dictionary=Campaign.welfare(state)
		var txt: String
		var wc: Dictionary=Campaign.welfare_cows(state)
		if int(wf.n)==0 and int(wc.n)==0:
			txt="Não encontrei galinhas no galinheiro. Se foram soltas, recolha-as antes da noite."
		elif int(wf.n)==0:
			txt="Examinei a vaca: está %s (condição %d%%)." % [str(wc.label),roundi(float(wc.fed)*100.0)]
			txt+=(" "+" ".join(wc.tips)) if not wc.tips.is_empty() else " Continue com pasto, feno quando faltar e ordenha todo dia."
		else:
			txt="Examinei %d galinha(s): estão %s (alimentação %d%%)." % [int(wf.n),str(wf.label),roundi(float(wf.fed)*100.0)]
			if not wf.tips.is_empty():
				txt+=" "+" ".join(wf.tips)
			else:
				txt+=" Continue assim: água, grão e porta fechada à noite."
			if int(wc.n)>0:
				txt+=" A vaca está %s (condição %d%%)." % [str(wc.label),roundi(float(wc.fed)*100.0)]
				if not wc.tips.is_empty():
					txt+=" "+" ".join(wc.tips)
		if bool(c.flags.get("fox_visits",0)) or int(c.flags.get("fox_visits",0))>0:
			txt+=" Vi rastros de raposa por perto."
			r.know["raposa_rondando"]={"dia":int(w.day),"fonte":"obs"}
		r["diagnostico"]={"dia":int(w.day),"texto":txt}
		sv.feito=true
		st.eventos.append("Clara: "+txt)
		st.eventos.append_array(Progress.award(state,"pecuaria",4,""))
		r.rel_player.value=clampi(int(r.rel_player.value)+1,-100,100)

## Helena buys at the shop: daily demand per item class, price bonus by relationship, she learns about the farm from the goods themselves.
static func sell_to_helena(state: Dictionary,world: Dictionary) -> Dictionary:
	var why: String=service_block(state,"helena",world)
	if why!="":
		return {"ok":false,"message":why}
	var st: Dictionary=ensure(state)
	var r: Dictionary=st.res.helena
	var c: Dictionary=state.farm.campaign
	var day: int=int(world.day)
	if int(r.get("demanda",{}).get("dia",-1))!=day:
		r["demanda"]={"dia":day,"ovo":12.0,"kg":6.0}
	for item in HELENA_BUYS:
		var have: float=Campaign.qty(c,item)
		if have<=0.0:
			continue
		var key: String="ovo" if item=="ovo" else "kg"
		var amt: float=minf(have,float(r.demanda[key]))
		if item=="ovo":
			amt=floorf(amt)
		if amt<=0.0:
			continue
		var n_tx: int=int(r.get("vendas",0))
		var res: Dictionary=Campaign.sell(state,item,amt,"helena_%d_%s_%d" % [day,item,n_tx],int(world.get("month",4)))
		if not res.ok:
			continue
		r["vendas"]=n_tx+1
		r.demanda[key]=float(r.demanda[key])-amt
		var bonus: int=roundi(float(res.total)*(0.05+0.01*float(clampi(int(r.rel_player.value),0,10))))
		c.money=int(c.money)+bonus
		c.fin.income=int(c.fin.income)+bonus
		c.fin["local"]=int(c.fin.get("local",0))+int(res.total)+bonus
		var learned: String={"ovo":"tem_galinhas","conserva_feijao":"horta_plantada","conserva_cenoura":"horta_plantada","tomate_seco":"horta_plantada"}.get(item,"primeira_colheita")
		if not r.know.has(learned):
			r.know[learned]={"dia":day,"fonte":"jogador"}
		AgentAI.remember(r.mem,"comprou_do_jogador",r.pos,float(day),1.0)
		Progress.award(state,"comercio",1+int(res.total)/8,"sold_value",int(res.total))
		_trace(r,world,"comprou","%.1f %s por %d (+%d pela amizade)" % [amt,item,int(res.total),bonus])
		return {"ok":true,"message":"Helena comprou %.1f %s: %d moedas (+%d pela amizade)." % [amt,str(Campaign.ITEMS[item].name),int(res.total),bonus],"total":int(res.total)+bonus}
	return {"ok":false,"message":"Hoje a Helena já comprou o que precisava, ou você não tem nada que ela compre."}

## Commission a repair from the carpenter: starts the real repair (the player supplies the wood) and hires him for it in one step; refused with a reason otherwise.
static func commission_block(state: Dictionary,struct_id: String,world: Dictionary) -> String:
	var c: Dictionary=state.farm.campaign
	var info: Dictionary=Campaign.repair_info(c,struct_id)
	if info.is_empty():
		return "Isto não pode ser reformado nesta fase."
	if info.done:
		return "Já está reformado."
	if c.work!=null:
		return "Já há uma obra em andamento."
	if float(info.have)<float(info.wood)-1e-9:
		return "Falta madeira: %.1f de %.1f kg C (o carpinteiro usa a sua madeira)." % [float(info.have),float(info.wood)]
	var r: Dictionary=ensure(state).res.tobias
	if r.has("servico"):
		return "Tobias já está ocupado."
	if not _at_work("tobias",r,float(world.hour)):
		return "Tobias não está trabalhando agora."
	if int(c.money)<int(SERV.tobias.preco):
		return "Faltam moedas (%d)." % int(SERV.tobias.preco)
	return ""

static func commission(state: Dictionary,struct_id: String,world: Dictionary) -> Dictionary:
	var why: String=commission_block(state,struct_id,world)
	if why!="":
		return {"ok":false,"message":why}
	var sr: Dictionary=Campaign.start_repair(state,struct_id)
	if not sr.ok:
		return sr
	var hr: Dictionary=request_service(state,"tobias",world)
	if not hr.ok:      # never leave a half-done commission: give the wood back by cancelling the work
		Campaign.cancel_work(state)
		return hr
	return {"ok":true,"message":"Encomenda feita: %s Tobias vai até a obra." % str(sr.message)}

static func pop_events(state: Dictionary) -> Array:
	var st: Dictionary=ensure(state)
	var ev: Array=st.get("eventos",[])
	st["eventos"]=[]
	return ev
