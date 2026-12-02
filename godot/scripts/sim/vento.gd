extends RefCounted
## M17 vento vetorial compartilhado (IV-18): UMA fonte de direção/força para fumaça, folhas, chuva/neve e flexão da vegetação.
## Puro e determinístico (dia + semente + tempo): não altera a simulação ecológica nem os saves. Predomina o fluxo de oeste (Apalaches),
## com giro diário e rajadas lentas; tempestade (precipitação) aumenta a força e inclina a chuva.
const Climate=preload("res://scripts/sim/climate.gd")

## Direção-base do dia (vetor unitário, para onde o vento sopra). Oeste→leste predominante, desvio de até ±60° por dia, mudando suavemente entre dias.
static func base_dir(day: int,seed: int) -> Vector2:
	var a0: float=(Climate.hash01(seed,day,91)-0.5)*deg_to_rad(120.0)
	var a1: float=(Climate.hash01(seed,day+1,91)-0.5)*deg_to_rad(120.0)
	return Vector2.RIGHT.rotated(lerpf(a0,a1,0.5))

## Estado do vento no instante t (s): dir (unitário), speed [0.15,1], gust [0,1] (componente de rajada), vec (dir*speed).
static func sample(t: float,day: int,seed: int,precip: bool,rain_mm: float=0.0) -> Dictionary:
	var gust: float=clampf(0.45+0.25*sin(t*0.07)+0.12*sin(t*0.31),0.0,1.0)
	var s: float=gust
	if precip:
		s+=0.3+minf(0.2,rain_mm/60.0)
	s=clampf(s,0.15,1.0)
	var d: Vector2=base_dir(day,seed).rotated(0.18*sin(t*0.05))
	return {"dir":d,"speed":s,"gust":gust,"vec":d*s}

## Deriva horizontal (px/s) de uma partícula leve (fumaça/folha) segundo o vetor do vento. `k` = quanto a partícula se deixa levar.
static func drift(w: Dictionary,k: float) -> Vector2:
	return Vector2(w.vec.x,w.vec.y*0.45)*k

## Direção de queda de chuva/neve: vertical inclinada pela componente horizontal do vento (neve se deixa levar mais).
static func fall_dir(w: Dictionary,snow: bool) -> Vector2:
	var lean: float=float(w.vec.x)*(0.55 if snow else 0.32)
	return Vector2(lean,1.0).normalized()

## Inclinação média da vegetação (px no topo) e amplitude das rajadas para o shader: lean mantido + balanço pela rajada.
static func plant_lean(w: Dictionary) -> float:
	return float(w.vec.x)*1.1
