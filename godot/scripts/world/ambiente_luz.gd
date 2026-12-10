extends RefCounted
## Iluminação autoral por localização. Não altera a simulação, arte ou saves.
## Cores em RGB normalizado: um CanvasModulate por cena, sem luz por tile.
const Defs = preload("res://scripts/sim/defs.gd")
const ARQUIVO := "res://data/ambiente_luz.json"
const LOCAIS := ["padrao", "casa", "teo", "mercearia", "oficina", "estufa", "celeiro"]

static func _numero(n: Variant, minimo: float, maximo: float) -> bool:
	if not (n is int or n is float):
		return false
	return is_finite(float(n)) and float(n) >= minimo and float(n) <= maximo

static func _rgb(v: Variant) -> bool:
	if not v is Array or v.size() != 3:
		return false
	for n in v:
		if not _numero(n, 0.25, 1.0):
			return false
	return true

static func _cor(v: Array) -> Color:
	return Color(float(v[0]), float(v[1]), float(v[2]), 1.0)

static func validar(d: Variant) -> bool:
	if not d is Dictionary or d.get("schema", 0) != 1:
		return false
	var ext: Variant = d.get("exterior")
	var salas: Variant = d.get("interior")
	if not ext is Dictionary or not salas is Dictionary:
		return false
	var curva: Variant = ext.get("curva")
	var clima: Variant = ext.get("clima")
	if not curva is Array or curva.size() < 2 or curva.size() > 48 or not clima is Dictionary:
		return false
	var ultimo: int = -1
	for p in curva:
		if not p is Dictionary or not _numero(p.get("min"), 0, 1440) or not _rgb(p.get("rgb")):
			return false
		var minuto: float = float(p.min)
		if minuto != floorf(minuto) or minuto <= ultimo:
			return false
		ultimo = int(minuto)
	if int(curva[0].min) != 0 or ultimo != 1440 or _cor(curva[0].rgb) != _cor(curva[-1].rgb):
		return false
	if clima.size() != Defs.CLIMAS.size():
		return false
	for id in Defs.CLIMAS:
		if not _rgb(clima.get(id)):
			return false
	if salas.size() != LOCAIS.size():
		return false
	for id in LOCAIS:
		var s: Variant = salas.get(id)
		if not s is Dictionary or not _rgb(s.get("dia")) or not _rgb(s.get("noite")):
			return false
	return true

static func carregar() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if not validar(d):
		push_error("Iluminação: catálogo ambiental inválido")
		return {}
	# Converter uma vez; nenhum parse de JSON por quadro.
	var curva: Array = []
	for p in d.exterior.curva:
		curva.append({"min": int(p.min), "cor": _cor(p.rgb)})
	var climas: Dictionary = {}
	for id in d.exterior.clima:
		climas[id] = _cor(d.exterior.clima[id])
	var salas: Dictionary = {}
	for id in d.interior:
		salas[id] = {"dia": _cor(d.interior[id].dia), "noite": _cor(d.interior[id].noite)}
	return {"curva": curva, "clima": climas, "salas": salas}

static func _minuto(minuto: float) -> float:
	return fposmod(minuto, 1440.0) if is_finite(minuto) else 720.0

static func exterior(d: Dictionary, minuto: float, clima: String) -> Color:
	if d.is_empty():
		return Color.WHITE
	var t: float = _minuto(minuto)
	var curva: Array = d.curva
	var cor: Color = curva[0].cor
	for i in range(1, curva.size()):
		var b: Dictionary = curva[i]
		if t <= float(b.min):
			var a: Dictionary = curva[i - 1]
			var f: float = (t - float(a.min)) / float(int(b.min) - int(a.min))
			# Interpolação contínua, incluindo amanhecer, crepúsculo e meia-noite.
			f = smoothstep(0.0, 1.0, f)
			cor = (a.cor as Color).lerp(b.cor, f)
			break
	return cor * (d.clima.get(clima, Color.WHITE) as Color)

static func interior(d: Dictionary, loc: String, minuto: float) -> Color:
	if d.is_empty():
		return Color(1.0, 0.97, 0.92)
	var s: Dictionary = d.salas.get(loc, d.salas.padrao)
	var t: float = _minuto(minuto)
	var dia: float = smoothstep(330.0, 480.0, t) * (1.0 - smoothstep(1020.0, 1260.0, t))
	return (s.noite as Color).lerp(s.dia, dia)
