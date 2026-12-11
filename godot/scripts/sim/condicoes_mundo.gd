extends RefCounted
## Condições declarativas autorais. Nada de eval, scripts ou expressões vindas dos dados.
## Reutilizável em pedidos, lojas, eventos e projetos. Consulta pura.
const Defs = preload("res://scripts/sim/defs.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= minimo and float(v) <= maximo

static func _contem_numero(valores: Array, n: int) -> bool:
	for v in valores:
		if inteiro(v, n, n):
			return true
	return false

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
		"climas":
			var climas: Variant = r.get("valores")
			if r.size() != 2 or not climas is Array or climas.is_empty():
				return "climas inválidos"
			var vistos: Array = []
			for v in climas:
				if not v is String or not v in Defs.CLIMAS or v in vistos:
					return "clima inválido/duplicado"
				vistos.append(v)
		"estatistica":
			if r.size() != 3 or not r.get("id") is String or not String(r.id).is_valid_identifier() or String(r.id).length() > 64 or not inteiro(r.get("min"), 1, 1000000000):
				return "estatística inválida"
		"amizade":
			if r.size() != 3 or not r.get("id") is String or not r.id in ["teo", "lucia", "bento"] or not inteiro(r.get("min"), 1, 1000):
				return "amizade inválida"
		"horario":
			if r.size() != 3 or not inteiro(r.get("de"), 0, Defs.DAY_END_MIN) or not inteiro(r.get("ate"), 0, Defs.DAY_END_MIN) or int(r.de) >= int(r.ate):
				return "horário inválido"
		"local":
			if r.size() != 2 or not r.get("id") is String or not (r.id in ["fazenda", "casa"] or r.id in Defs.SALAS_EXTRAS):
				return "local inválido"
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
				if not _contem_numero(r.valores, int(s.estacao())):
					return false
			"climas":
				if not s.clima in r.valores:
					return false
			"estatistica":
				if int(s.prog.stats.get(r.id, 0)) < int(r.min):
					return false
			"amizade":
				if int(s.vizinhos.amizades.get(r.id, {}).get("pontos", 0)) < int(r.min):
					return false
			"horario":
				if not is_finite(s.minute) or s.minute < float(r.de) or s.minute >= float(r.ate):
					return false
			"local":
				if s.loc != r.id:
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
