extends RefCounted
## M06 player progression (Stardew/Harvest Moon style, additive and save-compatible): six skills with XP and
## level 0..10 whose perks only change TIME, WOOD per action, WOOD needed for repairs and SALE PRICE (integer money).
## Mass accounting is untouched: no perk creates or destroys carbon/nitrogen. Goals ("metas") pay one-time integer money,
## idempotent (flag per goal). State lives in campaign.progress and is created lazily (old saves migrate untouched).
const Atlas=preload("res://scripts/sim/atlas.gd")
const MAX_LEVEL=10
const DISCOVERY_RADIUS=26.0
# Pontos existentes no atlas; não criar marcos ou serviços que ainda não existem.
const LANDMARKS={
	"v_praca":{"name":"Praça do povoado","region":2},
	"v_lagoa_margem":{"name":"Margem da lagoa","region":2},
	"r3_sede_pasto":{"name":"Sede do pasto","region":3},
	"r3_pedregal":{"name":"Pedregal","region":3},
	"r4_cabana":{"name":"Clareira da cabana","region":4},
	"r4_mirante":{"name":"Mirante da mata alta","region":4},
}
const SKILLS={
	"agricultura":{"name":"Agricultura","perk":"ações da horta 4% mais rápidas por nível"},
	"pecuaria":{"name":"Pecuária","perk":"ovos vendidos por +2% por nível"},
	"coleta":{"name":"Coleta","perk":"+5% de madeira e 3% menos tempo por nível"},
	"construcao":{"name":"Construção","perk":"obras 5% mais rápidas e 3% menos madeira por nível"},
	"comercio":{"name":"Comércio","perk":"preços de venda +1,5% por nível"},
	"pesca":{"name":"Pesca","perk":"+4% de chance de fisgar por nível"},
}
## type: stat (progress.stats[stat]>=min) | struct (structure state) | money_income | skill_level | days | structs_all | plots
const GOALS=[
	{"id":"primeiro_plantio","titulo":"Primeiro plantio","desc":"Plante qualquer cultura na horta.","tipo":"stat","stat":"planted","min":1,"premio":10},
	{"id":"primeira_colheita","titulo":"Primeira colheita","desc":"Colha uma cultura madura.","tipo":"stat","stat":"harvested","min":1,"premio":15},
	{"id":"primeira_galinha","titulo":"Primeira galinha","desc":"Compre uma galinha poedeira.","tipo":"stat","stat":"hens_bought","min":1,"premio":10},
	{"id":"galinheiro_reformado","titulo":"Galinheiro reformado","desc":"Reforme o galinheiro com a madeira que recolheu.","tipo":"struct","id_struct":"galinheiro","estado":"reparado","premio":25},
	{"id":"primeiros_ovos","titulo":"Cesta de ovos","desc":"Colete 6 ovos.","tipo":"stat","stat":"eggs","min":6,"premio":12},
	{"id":"cerca_reformada","titulo":"Horta cercada","desc":"Reforme a cerca da horta.","tipo":"struct","id_struct":"cerca_horta","estado":"reparada","premio":20},
	{"id":"deposito_reformado","titulo":"Depósito em ordem","desc":"Reforme o depósito (guarda mais e estraga menos).","tipo":"struct","id_struct":"deposito","estado":"reparado","premio":30},
	{"id":"primeira_venda","titulo":"Primeira venda","desc":"Venda algo no mercado regional.","tipo":"stat","stat":"sold_value","min":1,"premio":5},
	{"id":"caixa_150","titulo":"Caixa em dia","desc":"Acumule 150 moedas em vendas.","tipo":"income","min":150,"premio":20},
	{"id":"horta_cheia","titulo":"Horta cheia","desc":"Mantenha os 3 canteiros plantados ao mesmo tempo.","tipo":"plots","min":3,"premio":15},
	{"id":"sete_noites","titulo":"Uma semana na propriedade","desc":"Durma 7 noites.","tipo":"stat","stat":"nights","min":7,"premio":10},
	{"id":"trinta_noites","titulo":"Um mês de vida nova","desc":"Durma 30 noites.","tipo":"stat","stat":"nights","min":30,"premio":30},
	{"id":"mao_boa","titulo":"Mão boa","desc":"Chegue ao nível 3 em qualquer habilidade.","tipo":"skill_level","min":3,"premio":25},
	{"id":"dono_da_propriedade","titulo":"Dono da propriedade","desc":"Reforme o galinheiro, o depósito e a cerca.","tipo":"structs_all","premio":50},
	{"id":"despensa_cheia","titulo":"Despensa cheia","desc":"Conserve alimentos 3 vezes (a comida dura mais e rende mais).","tipo":"stat","stat":"processed","min":3,"premio":20},
	{"id":"ciclo_completo","titulo":"Ciclo completo","desc":"Colha 10 vezes.","tipo":"stat","stat":"harvested","min":10,"premio":25},
	{"id":"primeiros_caminhos","titulo":"Primeiros caminhos","desc":"Descubra 3 marcos do vale.","tipo":"landmarks","min":3,"premio":15},
	{"id":"vale_conhecido","titulo":"De ponta a ponta","desc":"Descubra os 6 marcos do vale.","tipo":"landmarks","min":6,"premio":35},
	{"id":"despensa_ampliada","titulo":"Casa mais confortável","desc":"Conclua a ampliação da despensa.","tipo":"upgrade","upgrade":"despensa_casa","premio":20},
	{"id":"criacao_ampliada","titulo":"Espaço para a criação","desc":"Conclua a ampliação do galinheiro.","tipo":"upgrade","upgrade":"galinheiro_ampliado","premio":25},
]

static func fresh() -> Dictionary:
	var xp={}
	for k in SKILLS:
		xp[k]=0
	return {"v":1,"xp":xp,"goals":{},"stats":{"planted":0,"watered":0,"harvested":0,"eggs":0,"wood_actions":0,"repairs":0,"sold_value":0,"nights":0,"hens_bought":0,"fed":0,"processed":0,"milked":0,"fished":0}}

## Lazy creation: saves from M05/M06 (no key) migrate by receiving a fresh progress block.
static func ensure(c: Dictionary) -> Dictionary:
	if not c.has("progress") or not c.progress is Dictionary or int(c.progress.get("v",0))<1:
		c["progress"]=fresh()
	var p: Dictionary=c.progress
	for k in SKILLS:
		if not p.xp.has(k):
			p.xp[k]=0
	for k in fresh().stats:
		if not p.stats.has(k):
			p.stats[k]=0
	if not p.has("landmarks"):
		p["landmarks"]={}
	return p

## Descobertas só acontecem próximas ao ponto real, na região correta.
## O registro armazena o primeiro dia; visitar novamente não paga nem duplica.
static func discover(state: Dictionary,pos: Vector2,outside: bool) -> Array:
	if not outside or not bool(state.get("regional_atlas",false)) or not Atlas.available() or not state.farm.has("campaign"):
		return []
	if not Rect2(Vector2.ZERO,Atlas.world_size()).has_point(pos):
		return []
	var c: Dictionary=state.farm.campaign
	var p: Dictionary=ensure(c)
	var ns: Dictionary=Atlas.nodes()
	var out: Array=[]
	for id in LANDMARKS:
		if p.landmarks.has(id) or not ns.has(id) or Atlas.region_of(pos)!=int(LANDMARKS[id].region):
			continue
		if pos.distance_to(ns[id])>DISCOVERY_RADIUS:
			continue
		p.landmarks[id]=int(state.farm.world.day)
		out.append("Descoberta: "+str(LANDMARKS[id].name))
	if not out.is_empty():
		out.append_array(evaluate(state))
	return out

static func level_of(xp: int) -> int:
	return mini(MAX_LEVEL,int(floor(sqrt(float(maxi(xp,0))/16.0))))

static func xp_for_level(l: int) -> int:
	return 16*l*l

static func level(c: Dictionary,skill: String) -> int:
	return level_of(int(ensure(c).xp.get(skill,0)))

## Multipliers (all clamped; level 0 => exactly 1.0 so legacy behavior is unchanged).
static func minutes_mult(c: Dictionary,skill: String) -> float:
	var per: float={"agricultura":0.04,"coleta":0.03,"construcao":0.05}.get(skill,0.0)
	return maxf(0.5,1.0-per*float(level(c,skill)))

static func wood_gather_mult(c: Dictionary) -> float:
	return 1.0+0.05*float(level(c,"coleta"))

static func repair_wood_mult(c: Dictionary) -> float:
	return maxf(0.7,1.0-0.03*float(level(c,"construcao")))

static func sell_bonus(c: Dictionary,item: String) -> float:
	var b: float=0.015*float(level(c,"comercio"))
	if item=="ovo":
		b+=0.02*float(level(c,"pecuaria"))
	return b

## Anti-exploit: repeating the same skill's actions many times in one game day pays less (first 12 awards full,
## next 12 half, the rest a fifth, never below 1 XP). Resets every day; stats and goals are unaffected.
const DAILY_FULL=12
const DAILY_HALF=24

static func _diminished(state: Dictionary,p: Dictionary,skill: String,xp: int) -> int:
	var day: int=int(state.farm.world.day)
	if not p.has("day_xp") or int(p.day_xp.get("day",-1))!=day:
		p["day_xp"]={"day":day,"n":{}}
	var n: int=int(p.day_xp.n.get(skill,0))+1
	p.day_xp.n[skill]=n
	var mult: float=1.0 if n<=DAILY_FULL else (0.5 if n<=DAILY_HALF else 0.2)
	return maxi(1,roundi(float(xp)*mult))

## Adds XP and bumps a stat; returns player-facing messages (level-ups, completed goals).
static func award(state: Dictionary,skill: String,xp: int,stat: String="",stat_amount: int=1) -> Array:
	var c: Dictionary=state.farm.campaign
	var p: Dictionary=ensure(c)
	var out: Array=[]
	if stat!="":
		p.stats[stat]=int(p.stats.get(stat,0))+stat_amount
	if skill!="" and xp>0:
		xp=_diminished(state,p,skill,xp)
		var before: int=level_of(int(p.xp[skill]))
		p.xp[skill]=int(p.xp[skill])+xp
		var after: int=level_of(int(p.xp[skill]))
		if after>before:
			out.append("%s subiu para o nível %d (%s)." % [SKILLS[skill].name,after,SKILLS[skill].perk])
	out.append_array(evaluate(state))
	return out

static func _done(state: Dictionary,g: Dictionary) -> bool:
	var c: Dictionary=state.farm.campaign
	var p: Dictionary=c.progress
	match g.tipo:
		"stat":
			return int(p.stats.get(g.stat,0))>=int(g.min)
		"struct":
			return c.structures[g.id_struct].state==g.estado
		"income":
			return int(c.fin.income)>=int(g.min)
		"plots":
			var n=0
			for k in c.plots:
				if c.plots[k].crop!=null:
					n+=1
			return n>=int(g.min)
		"skill_level":
			for k in SKILLS:
				if level_of(int(p.xp[k]))>=int(g.min):
					return true
			return false
		"structs_all":
			return c.structures.galinheiro.state=="reparado" and c.structures.deposito.state=="reparado" and c.structures.cerca_horta.state=="reparada"
		"landmarks":
			return p.get("landmarks",{}).size()>=int(g.min)
		"upgrade":
			return bool(c.get("upgrades",{}).get(str(g.upgrade),false))
	return false

## Idempotent: each goal pays once (flag), money is integer; rewards are not market income.
static func evaluate(state: Dictionary) -> Array:
	var c: Dictionary=state.farm.campaign
	var p: Dictionary=ensure(c)
	var out: Array=[]
	for g in GOALS:
		if p.goals.has(g.id):
			continue
		if _done(state,g):
			p.goals[g.id]=int(state.farm.world.day)
			c.money+=int(g.premio)
			c.fin["rewards"]=int(c.fin.get("rewards",0))+int(g.premio)
			out.append("Meta cumprida: %s (+%d moedas)." % [g.titulo,int(g.premio)])
	return out

static func goals_done(c: Dictionary) -> int:
	return ensure(c).goals.size()

static func summary_lines(c: Dictionary) -> Array:
	var p: Dictionary=ensure(c)
	var out: Array=[]
	for k in SKILLS:
		var xp: int=int(p.xp[k])
		var l: int=level_of(xp)
		var nxt: String="nível máximo" if l>=MAX_LEVEL else "próximo nível em %d XP" % (xp_for_level(l+1)-xp)
		out.append("%s — nível %d (%d XP, %s). Bônus: %s." % [SKILLS[k].name,l,xp,nxt,SKILLS[k].perk])
	return out

static func validate(c: Dictionary) -> String:
	if not c.has("progress"):
		return ""
	var p: Dictionary=c.progress
	for k in p.xp:
		if not SKILLS.has(k) or int(p.xp[k])<0:
			return "progresso: XP inválido %s" % k
	var lm=p.get("landmarks",{})
	if not lm is Dictionary:
		return "progresso: registro de exploração inválido"
	for id in lm:
		if not LANDMARKS.has(id) or not (lm[id] is int or lm[id] is float) or int(lm[id])<0:
			return "progresso: descoberta inválida "+str(id)
	var ids={}
	for g in GOALS:
		ids[g.id]=true
	for k in p.goals:
		if not ids.has(k):
			return "progresso: meta desconhecida %s" % k
	return ""
