extends RefCounted
## M14: paleta de cenário e iluminação POR ESTAÇÃO, lidas dos tokens (design/linguagem_artistica_m13.json -> cenario.estacoes).
## O mesmo arquivo alimenta as ferramentas de build (tools/paisagem_ground.py, paisagem_props.py): uma única fonte da verdade.
const PATH="res://design/linguagem_artistica_m13.json"
static var _cache: Dictionary={}

static func tokens() -> Dictionary:
	if _cache.is_empty():
		if FileAccess.file_exists(PATH):
			var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
			if d is Dictionary and d.has("cenario"):
				_cache=d.cenario.estacoes
	return _cache

static func season(s: int) -> Dictionary:
	return tokens().get(str(clampi(s,0,3)),{})

static func _col(a,fb: Color) -> Color:
	if a is Array and a.size()>=3:
		return Color(float(a[0]),float(a[1]),float(a[2]))
	return fb

## Cor de iluminação (multiplicador do canvas) dado o sol (-1..1) e a estação. Dia, crepúsculo e noite vêm dos tokens.
static func light(s: int,sun: float) -> Color:
	var t: Dictionary=season(s)
	var day_c: Color=_col(t.get("luz"),Color(1,1,1))
	var dusk_c: Color=_col(t.get("crepusculo"),Color(1.0,0.80,0.66))
	var night_c: Color=_col(t.get("noite"),Color(0.30,0.35,0.55))
	if sun>0.25:
		return day_c
	if sun>0.0:
		return dusk_c.lerp(day_c,sun/0.25)
	if sun>-0.25:
		return night_c.lerp(dusk_c,(sun+0.25)/0.25)
	return night_c

## Diversidade cromática de uma estação: nº de matizes distintos (12 faixas) entre grama/terra/água/acentos, ponderado por saturação.
static func hue_diversity(s: int) -> int:
	var t: Dictionary=season(s)
	var bins: Dictionary={}
	var cols: Array=[]
	for k in ["grama","terra","agua","acentos"]:
		for h in t.get(k,[]):
			cols.append(Color(str(h)))
	for c in cols:
		if c.s>0.18 and c.v>0.2:
			bins[int(c.h*12.0)%12]=true
	return bins.size()

static func max_saturation(s: int) -> float:
	var t: Dictionary=season(s)
	var m: float=0.0
	for k in ["grama","terra","agua","acentos"]:
		for h in t.get(k,[]):
			m=maxf(m,Color(str(h)).s)
	return m
