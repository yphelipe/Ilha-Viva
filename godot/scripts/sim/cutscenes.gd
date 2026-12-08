extends RefCounted
## M07 cutscene data layer (pure, headless-testable). Cutscenes are DATA (design/cutscenes_m07.json): ordered steps plus activation
## conditions. Persistence is additive (state.cutscenes, created lazily; old saves migrate untouched). Rewards are idempotent: a
## cutscene pays at most once (played[id].reward flag), whether it was watched or skipped. The runner (cutscene_runner.gd) executes steps.
const PATH="res://design/cutscenes_m07.json"
const Retratos=preload("res://scripts/retratos.gd")
## step type -> required fields (validated at load; unknown types are data errors, never silently ignored)
const STEP_TYPES={
	"fade":["para","dur"],            # para: "preto" | "claro"
	"espera":["dur"],
	"camera":["para","dur"],          # para: [x,y] | "heroi" | "<ponto nomeado>"; optional zoom
	"dialogo":["quem","texto"],       # caption panel; auto-advances by reading time, tap/Space advances; optional emocao (happy|sad|angry|surprised) troca o retrato
	"mover":["ator","para"],          # ator: "heroi"; para: [x,y] | "<ponto nomeado>"; optional vel (px/s), correr
	"olhar":["ator","dir"],           # down|up|left|right
	"expressao":["ator","nome"],      # exclamacao | interrogacao | reticencias | coracao | suor
	"som":["id"],                     # res://audio/<id>.wav (loop optional); missing file is reported as pending, never an error
	"luz":["cor","dur"],              # contextual lighting overlay [r,g,b,a]
	"flag":["nome"],                  # sets a persisted story flag
	"evento":["nome"],                # emits a named game event (game hooks listen)
	"nota":["texto"],                 # one-line HUD message
	"posicionar":["ator","para"],     # instant placement hidden by a fade (hero) — never used to teleport visible residents
	"aparecer":["ator","em"],         # a resident enters the map at a road-graph node (walks from there)
}
const EXPRESSIONS={"exclamacao":"!","interrogacao":"?","reticencias":"...","coracao":"♥","suor":"~"}
const COND_TYPES=["flag","dia","hora","estacao","estrutura","cutscene_vista","habilidade","dinheiro","stat","stat_max","morador_conhece","relacao_min"]

static var _defs: Dictionary={}

static func defs() -> Dictionary:
	if _defs.is_empty() and FileAccess.file_exists(PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_defs=d
	return _defs

static func reset_cache() -> void:
	_defs={}

static func get_def(id: String) -> Dictionary:
	return defs().get("cutscenes",{}).get(id,{})

static func ids() -> Array:
	var out: Array=defs().get("cutscenes",{}).keys()
	out.sort()
	return out

## Lazy persisted state: {v, played:{id:{day, skipped, reward}}, flags:{name:true}}
static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("cutscenes") or not state.cutscenes is Dictionary or int(state.cutscenes.get("v",0))<1:
		state["cutscenes"]={"v":1,"played":{},"flags":{}}
	var c: Dictionary=state.cutscenes
	if not c.has("played"):
		c["played"]={}
	if not c.has("flags"):
		c["flags"]={}
	return c

static func status(state: Dictionary,id: String) -> String:
	var c: Dictionary=ensure(state)
	if not c.played.has(id):
		return "nao_vista"
	return "pulada" if bool(c.played[id].get("skipped",false)) else "vista"

static func has_flag(state: Dictionary,name: String) -> bool:
	return bool(ensure(state).flags.get(name,false))

static func set_flag(state: Dictionary,name: String) -> void:
	ensure(state).flags[name]=true

## ctx: {day, hour, season, structures:{id:state}} built by the caller from the live simulation (see ctx_from_state).
static func ctx_from_state(state: Dictionary) -> Dictionary:
	var farm: Dictionary=state.get("farm",{})
	var camp: Dictionary=farm.get("campaign",{})
	var st: Dictionary={}
	for k in camp.get("structures",{}):
		st[k]=str(camp.structures[k].get("state",""))
	var minute: int=int(state.get("minute",0))
	return {"day":int(farm.get("world",{}).get("day",0)),"hour":float(minute%1440)/60.0,"structures":st,"money":int(camp.get("money",0)),"season":int(state.get("season",-1))}

static func cond_ok(state: Dictionary,cond: Dictionary,ctx: Dictionary) -> bool:
	match str(cond.get("tipo","")):
		"flag":
			return has_flag(state,str(cond.nome))==bool(cond.get("valor",true))
		"dia":
			var d: int=int(ctx.get("day",0))
			return d>=int(cond.get("min",0)) and d<=int(cond.get("max",1000000))
		"hora":
			var h: float=float(ctx.get("hour",0.0))
			return h>=float(cond.get("min",0.0)) and h<=float(cond.get("max",24.0))
		"estacao":
			return int(ctx.get("season",-1)) in cond.get("em",[])
		"estrutura":
			return str(ctx.get("structures",{}).get(str(cond.id),""))==str(cond.estado)
		"cutscene_vista":
			return ensure(state).played.has(str(cond.id))==bool(cond.get("valor",true))
		"habilidade":
			var camp: Dictionary=state.get("farm",{}).get("campaign",{})
			return camp.has("progress") and camp.progress is Dictionary and int(camp.progress.get("xp",{}).get(str(cond.skill),0))>=int(cond.get("xp_min",0))
		"dinheiro":
			return int(ctx.get("money",0))>=int(cond.get("min",0))
		"stat":
			var camp2: Dictionary=state.get("farm",{}).get("campaign",{})
			var stats: Dictionary=camp2.progress.get("stats",{}) if camp2.get("progress") is Dictionary else {}
			return int(stats.get(str(cond.nome),0))>=int(cond.get("min",1))
		"stat_max":
			var camp3: Dictionary=state.get("farm",{}).get("campaign",{})
			var stats3: Dictionary=camp3.progress.get("stats",{}) if camp3.get("progress") is Dictionary else {}
			return int(stats3.get(str(cond.nome),0))<=int(cond.max)
		"morador_conhece":
			var mr: Dictionary=state.get("moradores",{}).get("res",{}).get(str(cond.id),{})
			return mr.get("know",{}).has(str(cond.fato))==bool(cond.get("valor",true))
		"relacao_min":
			var mr2: Dictionary=state.get("moradores",{}).get("res",{}).get(str(cond.id),{})
			return int(mr2.get("rel_player",{}).get("value",0))>=int(cond.get("min",1))
	return false

## True when the cutscene may start now: not yet played (unless repeatable) and every condition holds.
static func eligible(state: Dictionary,id: String,ctx: Dictionary) -> bool:
	var d: Dictionary=get_def(id)
	if d.is_empty():
		return false
	if ensure(state).played.has(id) and not bool(d.get("repetivel",false)):
		return false
	for c in d.get("condicoes",[]):
		if not cond_ok(state,c,ctx):
			return false
	return true

## Highest-priority automatic cutscene that is eligible, or "" (one at a time).
static func next_auto(state: Dictionary,ctx: Dictionary) -> String:
	var best: String=""
	var bp: int=-1
	for id in ids():
		var d: Dictionary=get_def(id)
		if bool(d.get("auto",false)) and eligible(state,id,ctx) and int(d.get("prioridade",0))>bp:
			best=id
			bp=int(d.get("prioridade",0))
	return best

## Records completion (idempotent) and pays the reward once. Returns player-facing messages.
## `replay` runs never touch state (a rewatch cannot pay or change flags).
static func complete(state: Dictionary,id: String,skipped: bool,replay: bool=false) -> Array:
	var out: Array=[]
	if replay:
		return out
	var c: Dictionary=ensure(state)
	var d: Dictionary=get_def(id)
	var rec: Dictionary=c.played.get(id,{})
	if not c.played.has(id):
		rec={"day":int(state.get("farm",{}).get("world",{}).get("day",0)),"skipped":skipped,"reward":false}
		c.played[id]=rec
	var rw: Dictionary=d.get("recompensa",{})
	if not rw.is_empty() and not bool(rec.get("reward",false)):
		rec["reward"]=true
		var camp: Dictionary=state.get("farm",{}).get("campaign",{})
		var money: int=int(rw.get("dinheiro",0))
		if money>0 and not camp.is_empty():
			camp.money=int(camp.money)+money
			camp.fin["rewards"]=int(camp.fin.get("rewards",0))+money
			out.append("+%d moedas (%s)." % [money,str(d.get("titulo",id))])
		for f in rw.get("flags",[]):
			set_flag(state,str(f))
	# story flags declared by the cutscene itself (set even when skipped: the skip means "apply the outcome")
	for s in d.get("passos",[]):
		if str(s.get("tipo",""))=="flag":
			set_flag(state,str(s.nome))
	return out

## Data validation: returns a list of error strings (empty when valid). Used by tests and CI.
static func validate_defs(dd: Dictionary,points: Array=[]) -> Array:
	var errs: Array=[]
	var cs: Dictionary=dd.get("cutscenes",{})
	if cs.is_empty():
		errs.append("sem cutscenes")
	for id in cs:
		var d: Dictionary=cs[id]
		if not d.has("titulo") or not d.has("passos") or not d.passos is Array or d.passos.is_empty():
			errs.append("%s: titulo/passos ausentes" % id)
			continue
		if not bool(d.get("pulavel",true)):
			errs.append("%s: toda cutscene precisa ser pulável" % id)
		for c in d.get("condicoes",[]):
			if not str(c.get("tipo","")) in COND_TYPES:
				errs.append("%s: condição desconhecida %s" % [id,str(c.get("tipo",""))])
		var i: int=0
		for s in d.passos:
			var t: String=str(s.get("tipo",""))
			if not STEP_TYPES.has(t):
				errs.append("%s[%d]: passo desconhecido '%s'" % [id,i,t])
			else:
				for req in STEP_TYPES[t]:
					if not s.has(req):
						errs.append("%s[%d] %s: campo '%s' ausente" % [id,i,t,req])
				if t=="dialogo" and not Retratos.humor_valido(str(s.get("emocao",""))):
					errs.append("%s[%d]: emoção de retrato desconhecida '%s'" % [id,i,str(s.get("emocao",""))])
				if t=="expressao" and not EXPRESSIONS.has(str(s.get("nome",""))):
					errs.append("%s[%d]: expressão desconhecida" % [id,i])
				if (t=="camera" or t=="mover") and s.get("para") is String and not points.is_empty() and not (str(s.para)=="heroi" or points.has(str(s.para))):
					errs.append("%s[%d]: ponto desconhecido '%s'" % [id,i,str(s.para)])
			i+=1
	return errs

## Estimated duration in seconds (sum of timed steps; dialogue by reading time) — used by tests and the demo.
static func duration_of(id: String) -> float:
	var total: float=0.0
	for s in get_def(id).get("passos",[]):
		match str(s.get("tipo","")):
			"dialogo":
				total+=reading_time(str(s.texto))
			"mover":
				total+=float(s.get("dur",3.0))
			_:
				total+=float(s.get("dur",0.0))
	return total

static func reading_time(text: String) -> float:
	return 1.4+0.045*float(text.length())
