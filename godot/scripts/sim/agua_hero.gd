extends RefCounted
## M10 água para o protagonista (pura): profundidade pela distância à margem do polígono do córrego, estados terra/vau/nado,
## custo de energia (maior no frio), recusa de nado quando exausto e passagem pela contabilidade da campanha. Sem arte nova:
## o corpo é recortado na linha d'água (player.gd) e as marolas são desenhadas por código.
const SHALLOW=0.5          ## depth below this = wading (vau)
const BANK_PX=16.0         ## M17: rampa de margem (px, ~0,8 m): a profundidade sobe em S (smoothstep) da margem (0) até aqui (1,0) — entrada progressiva, sem degrau
const NADO_IN=0.62         ## histerese: entra em nado acima disto e só volta a vadear abaixo de NADO_OUT (sem tremer na fronteira)
const NADO_OUT=0.46
const MIN_ENERGY_DEEP=0.15
const EXHAUSTED=0.02        ## at or below this in deep water the swimmer is dragged ashore with a penalty ## below this the player cannot start swimming (refused with a reason)
const SUBMERGE={"terra":0.0,"vau":0.22,"nado":0.40}
const SPEED={"terra":1.0,"vau":0.72,"nado":0.48}

static func depth(p: Vector2,polys: Array) -> float:
	for pts in polys:
		if Geometry2D.is_point_in_polygon(p,pts):
			var best: float=1e9
			for i in range(pts.size()):
				best=minf(best,Geometry2D.get_closest_point_to_segment(p,pts[i],pts[(i+1)%pts.size()]).distance_to(p))
			return clampf(smoothstep(0.0,1.0,best/BANK_PX),0.08,1.0)
	return 0.0

## A travessia mantém água e correnteza, mas a profundidade de caminhada
## fica limitada pelo leito raso projetado. Fora da faixa, nada muda.
static func travel_depth(p: Vector2,polys: Array,fords: Array) -> float:
	var d: float=depth(p,polys)
	if d<=0.0:
		return d
	for poly in fords:
		if Geometry2D.is_point_in_polygon(p,poly):
			return minf(d,0.32)
	return d

static func state_of(d: float) -> String:
	if d<=0.0:
		return "terra"
	return "vau" if d<SHALLOW else "nado"

## Estado com histerese: terra→vau ao tocar a água; vau→nado só acima de NADO_IN; nado→vau só abaixo de NADO_OUT.
static func state_hyst(d: float,prev: String) -> String:
	if d<=0.0:
		return "terra"
	if prev=="nado":
		return "nado" if d>=NADO_OUT else "vau"
	return "nado" if d>=NADO_IN else "vau"

## Submersão visual e velocidade contínuas na profundidade (a linha d'água sobe com o corpo, não por estados).
static func submerge_of(d: float) -> float:
	if d<=0.0:
		return 0.0
	if d<SHALLOW:
		return lerpf(0.0,SUBMERGE.vau,d/SHALLOW)
	return lerpf(SUBMERGE.vau,SUBMERGE.nado,clampf((d-SHALLOW)/(1.0-SHALLOW),0.0,1.0))

static func speed_of(d: float) -> float:
	if d<=0.0:
		return 1.0
	if d<SHALLOW:
		return lerpf(1.0,SPEED.vau,d/SHALLOW)
	return lerpf(SPEED.vau,SPEED.nado,clampf((d-SHALLOW)/(1.0-SHALLOW),0.0,1.0))

## Deriva da correnteza (px/s) pela tangente local do canal do atlas (IV-08): zero fora de canal, proporcional à profundidade (a lagoa não arrasta).
static func current_drift(p: Vector2,d: float) -> Vector2:
	if d<=0.0:
		return Vector2.ZERO
	var Atlas=preload("res://scripts/sim/atlas.gd")
	var dir: Vector2=Atlas.flow_dir(p,40.0)
	return dir*(6.0*d if d>=SHALLOW else 1.5*d)

static func energy_per_min(st: String,temp_c: float) -> float:
	match st:
		"vau":
			return 0.0012+maxf(0.0,(10.0-temp_c))*0.00015
		"nado":
			return 0.0075+maxf(0.0,(14.0-temp_c))*0.0007
	return 0.0

static func can_start_deep(energy: float) -> bool:
	return energy>=MIN_ENERGY_DEEP

static func hint(st: String,energy: float,temp_c: float) -> String:
	if st=="nado" and energy<0.2:
		return "Você está ficando exausto: volte para a margem."
	if st=="nado" and temp_c<8.0:
		return "A água está gelada; nadar agora cansa muito."
	return ""

## Safety: nearest point on the bank, pushed 7 px outside the water polygon, where the exhausted swimmer is dragged ashore.
static func rescue_point(p: Vector2,polys: Array) -> Vector2:
	var best: Vector2=p
	var bd: float=1e9
	for pts in polys:
		for i in range(pts.size()):
			var q: Vector2=Geometry2D.get_closest_point_to_segment(p,pts[i],pts[(i+1)%pts.size()])
			var dd: float=q.distance_to(p)
			if dd<bd:
				bd=dd
				best=q
	# step outward along the direction from the water centre of the nearest edge
	var out: Vector2=(best-p).normalized() if bd>0.01 else Vector2(0,-1)
	var cand: Vector2=best+out*7.0
	for pts in polys:
		if Geometry2D.is_point_in_polygon(cand,pts):
			cand=best-out*7.0
	return cand

## Applies the cost to the campaign: energy drops, thirst eases slightly, stats count minutes swum. Returns the hint (may be "").
static func tick(state: Dictionary,minutes: float,st: String,temp_c: float) -> String:
	if st=="terra" or not state.farm.has("campaign"):
		return ""
	var c: Dictionary=state.farm.campaign
	c.needs.energy=maxf(0.0,float(c.needs.energy)-energy_per_min(st,temp_c)*minutes)
	# swimming never hydrates (creek water is not drunk by being in it); the effort makes the player thirstier instead
	c.needs.thirst=minf(1.0,float(c.needs.thirst)+(0.0012 if st=="nado" else 0.0004)*minutes)
	var pr: Dictionary=preload("res://scripts/sim/progress.gd").ensure(c)
	if true:
		var s: Dictionary=pr.stats
		var key: String="swum" if st=="nado" else "waded"
		s[key]=float(s.get(key,0.0))+minutes
	return hint(st,float(c.needs.energy),temp_c)
