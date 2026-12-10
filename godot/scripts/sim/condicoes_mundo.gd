extends RefCounted
## Condições declarativas autorais. Nada de eval, scripts ou expressões vindas dos dados.
## Reutilizável em pedidos, lojas, eventos e projetos. Consulta pura.
const Defs = preload("res://scripts/sim/defs.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= minimo and float(v) <= maximo

static func validar(r: Variant) -> String:
	if not r is Dictionary or not r.get("tipo") is String:
		return "condição inválida"
	match String(r.tipo):
		"estacoes":
			var vs: Variant = r.get("valores")
			if r.size() != 2 or not vs is Array or vs.is_empty():
				return "estações inválidas"
			var vistos: Array = []
			for v in vs:
				if not inteiro(v, 0, 3) or int(v) in vistos:
					return "estação inválida/duplicada"
				vistos.append(int(v))
		"pericia":
			if r.size() != 3 or not r.get("id") is String or not r.id in Defs.PERICIAS or not inteiro(r.get("min"), 0, 10):
				return "perícia inválida"
		"obra":
			if r.size() != 2 or not r.get("id") is String or not Obras.ids().has(r.id):
				return "obra inválida"
		"dia":
			if r.size() != 2 or not inteiro(r.get("min"), 1, 100000):
				return "dia inválido"
		"gado", "galinhas":
			if r.size() != 2 or not inteiro(r.get("min"), 0, 20):
				return "animais inválidos"
		"pesca":
			if r.size() != 1:
				return "pesca inválida"
		_:
			return "tipo de condição desconhecido: " + String(r.tipo)
	return ""

static func atende(s: Object, regras: Array) -> bool:
	for r in regras:
		if validar(r) != "":
			return false
		match String(r.tipo):
			"estacoes":
				if not s.estacao() in r.valores:
					return false
			"pericia":
				if s.nivel(String(r.id)) < int(r.min):
					return false
			"obra":
				if not Obras.pronta(s.obras, String(r.id)):
					return false
			"dia":
				if s.day < int(r.min):
					return false
			"gado":
				if s.gado.size() < int(r.min):
					return false
			"galinhas":
				if s.galinhas < int(r.min):
					return false
			"pesca":
				if not s.pesca_liberada():
					return false
	return true
