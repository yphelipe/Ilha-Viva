extends RefCounted
## MM09-B: indice de manejo para gameplay, nao medida agronomica real.
const Defs = preload("res://scripts/sim/defs.gd")
const BASE: int = 50
const LIMIAR_RETENCAO: int = 80
const ADUBO_GANHO: int = 12

static func saude(s: Dictionary) -> int:
	return int(s.get("saude_solo", BASE))

static func ultima(s: Dictionary) -> String:
	return String(s.get("ultima_cultura", ""))

static func carga(s: Dictionary) -> int:
	return int(s.get("reserva_umidade", 1)) if bool(s.get("molhado", false)) else 0

static func regar(s: Dictionary) -> void:
	s.molhado = true
	s.reserva_umidade = 1

static func desgaste(s: Dictionary, cultura: String, rotacao: bool = false) -> int:
	if rotacao and ultima(s) != "" and ultima(s) != cultura:
		return 0
	return 8 if ultima(s) == cultura else 4

## Projeção de um plantio novo, com rega diária, enquanto a estação permitir.
static func planejar(s: Dictionary, cultura: String, rotacao: bool = false) -> Dictionary:
	var dias := int(Defs.CROPS[cultura].dias)
	var doses := maxi(0, ceili(float(LIMIAR_RETENCAO - saude(s)) / ADUBO_GANHO))
	# Cada aplicação efetiva avança dois estágios, inclusive o último ímpar.
	return {"solo":saude(s), "perda":desgaste(s,cultura,rotacao), "doses":doses,
		"possivel":doses <= (dias + 1) / 2, "noites":maxi(dias - doses, (dias + 1) / 2)}

static func colher(s: Dictionary, cultura: String, rotacao: bool = false) -> void:
	s.saude_solo = maxi(0, saude(s) - desgaste(s, cultura, rotacao))
	s.ultima_cultura = cultura
	s.adubado = false

static func noite(s: Dictionary, proxima_estacao: int, proximo_clima: String) -> void:
	var cultura: String = String(s.get("cultura", ""))
	var umido: bool = bool(s.get("molhado", false))
	var agua_nova: int = carga(s)
	if cultura != "" and umido and int(s.idade) < int(Defs.CROPS[cultura].dias):
		var adubado: bool = bool(s.get("adubado", false))
		s.idade = mini(int(s.idade) + 1 + (1 if adubado else 0), int(Defs.CROPS[cultura].dias))
		if adubado:
			s.saude_solo = mini(100, saude(s) + ADUBO_GANHO)
		s.adubado = false
	elif cultura == "" and bool(s.get("lavrado", false)) and saude(s) < BASE:
		# Recuperacao simplificada ate o neutro, pressupoe residuos implicitos.
		s.saude_solo = mini(BASE, saude(s) + 2)
	var tempo_ameno: bool = proxima_estacao != 3 and proximo_clima != "neve" and not (proxima_estacao == 1 and proximo_clima == "sol")
	# Uma rega nova pode sustentar UMA noite adicional, nunca indefinidamente.
	s.molhado = bool(s.get("lavrado", false)) and umido and agua_nova == 1 and saude(s) >= LIMIAR_RETENCAO and tempo_ameno
	s.reserva_umidade = 0

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	if not (v is int or v is float):
		return false
	var n: float = float(v)
	return is_finite(n) and n == floorf(n) and n >= float(minimo) and n <= float(maximo)

static func linha(c: Vector2i, s: Dictionary) -> Array:
	return [c.x, c.y, saude(s), ultima(s), carga(s)]

static func validar(solo: Array, manejo: Variant) -> String:
	if not manejo is Array or manejo.size() != solo.size():
		return "manejo_solo: quantidade invalida"
	var celulas: Dictionary = {}
	for s in solo:
		if not inteiro(s[0], 0, 32767) or not inteiro(s[1], 0, 32767) or not inteiro(s[3], 0, 1):
			return "manejo_solo: solo invalido"
		var c := Vector2i(int(s[0]), int(s[1]))
		if celulas.has(c):
			return "manejo_solo: solo duplicado"
		celulas[c] = int(s[3]) == 1
	var vistos: Dictionary = {}
	for r in manejo:
		if not r is Array or r.size() != 5:
			return "manejo_solo: linha invalida"
		if not inteiro(r[0], 0, 32767) or not inteiro(r[1], 0, 32767):
			return "manejo_solo: coordenada invalida"
		var c := Vector2i(int(r[0]), int(r[1]))
		if not celulas.has(c) or vistos.has(c):
			return "manejo_solo: celula ausente ou duplicada"
		if not inteiro(r[2], 0, 100) or not r[3] is String or (r[3] != "" and not Defs.CROPS.has(r[3])) or not inteiro(r[4], 0, 1):
			return "manejo_solo: estado invalido"
		if int(r[4]) == 1 and not bool(celulas[c]):
			return "manejo_solo: reserva sem agua"
		vistos[c] = true
	return ""

static func carregar(solo: Dictionary, manejo: Array) -> void:
	for r in manejo:
		var c := Vector2i(int(r[0]), int(r[1]))
		var s: Dictionary = solo[c]
		s.saude_solo = int(r[2])
		s.ultima_cultura = String(r[3])
		s.reserva_umidade = int(r[4])
		solo[c] = s
