extends RefCounted
## M08 behavioural AI toolkit (pure, deterministic, headless-testable): Utility AI with response curves and personality weights,
## decaying episodic memory, limited habituation learning, and decision explanations ("why"). Used by residents and by the animals'
## decision inspector. No agent is omniscient: callers pass only what the agent perceives or remembers.

## ---------------------------------------------------------------- Utility AI
## option: {id, considerations:[{key, curve, weight, [invert], [k]}], [bias], [veto]}  ctx[key] in 0..1 (perceived/remembered values).
## personality: {key: multiplier} scales the weight of the same-named consideration (traits change what matters, not the data).
static func curve(kind: String,x: float,k: float=2.0) -> float:
	x=clampf(x,0.0,1.0)
	match kind:
		"linear":
			return x
		"inverse":
			return 1.0-x
		"quad":
			return x*x
		"sqrt":
			return sqrt(x)
		"step":
			return 1.0 if x>=k else 0.0
		"bell":
			return maxf(0.0,1.0-absf(x-k)*2.0)   # k = preferred value in 0..1
	return x

## Returns {id, score, why:[{key, contrib}], ranking:[{id,score}]} — `why` lists the strongest contributions of the winner.
static func evaluate(options: Array,ctx: Dictionary,personality: Dictionary={}) -> Dictionary:
	var ranking: Array=[]
	var best: Dictionary={"id":"","score":-1.0,"why":[]}
	for o in options:
		if bool(o.get("veto",false)):
			continue
		var total: float=float(o.get("bias",0.0))
		var wsum: float=0.0
		var contribs: Array=[]
		for c in o.get("considerations",[]):
			var w: float=float(c.get("weight",1.0))*float(personality.get(c.key,1.0))
			var v: float=curve(str(c.get("curve","linear")),float(ctx.get(c.key,0.0)),float(c.get("k",2.0)))
			if bool(c.get("invert",false)):
				v=1.0-v
			total+=w*v
			wsum+=w
			contribs.append({"key":str(c.key),"contrib":snappedf(w*v,0.001)})
		var score: float=total/maxf(wsum,0.0001)+float(o.get("bias",0.0))*0.0
		ranking.append({"id":str(o.id),"score":snappedf(score,0.001)})
		if score>float(best.score):
			contribs.sort_custom(func(a,b): return a.contrib>b.contrib)
			best={"id":str(o.id),"score":score,"why":contribs.slice(0,3)}
	ranking.sort_custom(func(a,b): return a.score>b.score)
	best["ranking"]=ranking
	return best

## Deterministic choice among near-ties (humans are not perfectly consistent) with an explicit seed value in 0..1.
static func choose(options: Array,ctx: Dictionary,personality: Dictionary,roll: float,margin: float=0.04) -> Dictionary:
	var r: Dictionary=evaluate(options,ctx,personality)
	var rank: Array=r.ranking
	if rank.size()>1 and float(rank[0].score)-float(rank[1].score)<margin:
		var pick: int=int(floor(clampf(roll,0.0,0.9999)*2.0))
		if pick==1:
			r["id"]=rank[1].id
			r["score"]=rank[1].score
			r["why"]=[{"key":"quase empate","contrib":0.0}]
	return r

static func explain(decision: Dictionary,labels: Dictionary={}) -> String:
	var parts: Array=[]
	for w in decision.get("why",[]):
		parts.append("%s %.2f" % [str(labels.get(w.key,w.key)),float(w.contrib)])
	return "%s (%.2f): %s" % [str(decision.get("id","?")),float(decision.get("score",0.0)),", ".join(parts)]

## ---------------------------------------------------------------- episodic memory (decays; limited capacity)
static func remember(mem: Array,kind: String,pos: Vector2,day: float,weight: float=1.0,cap: int=12) -> void:
	for m in mem:
		if m.kind==kind and Vector2(m.x,m.y).distance_to(pos)<24.0:
			m.day=day
			m.w=minf(2.0,float(m.w)+weight*0.5)
			return
	mem.push_front({"kind":kind,"x":pos.x,"y":pos.y,"day":day,"w":weight})
	while mem.size()>cap:
		mem.pop_back()

## Current strength of a memory (exponential forgetting, half-life in days).
static func strength(m: Dictionary,today: float,half_life: float=6.0) -> float:
	return float(m.w)*pow(0.5,maxf(0.0,today-float(m.day))/half_life)

static func recall(mem: Array,kind: String,today: float,min_strength: float=0.1,half_life: float=6.0) -> Array:
	var out: Array=[]
	for m in mem:
		if m.kind==kind and strength(m,today,half_life)>=min_strength:
			out.append(m)
	return out

## ---------------------------------------------------------------- limited, verifiable behavioural learning: habituation
## h in 0..1 grows with harmless encounters, collapses with a scare, decays slowly; it scales how far an animal flees from a stimulus.
static func habituate(h: float,harmless: bool) -> float:
	return clampf(h+0.06*(1.0-h),0.0,0.8) if harmless else maxf(0.0,h-0.5)

static func daily_decay(h: float) -> float:
	return maxf(0.0,h-0.03)

static func flee_distance_scale(h: float) -> float:
	return 1.0-0.45*clampf(h,0.0,0.8)

## ---------------------------------------------------------------- decision trace (ring buffer) shared by animals and residents
static func trace(buf: Array,entry: Dictionary,cap: int=10) -> void:
	buf.push_front(entry)
	while buf.size()>cap:
		buf.pop_back()
