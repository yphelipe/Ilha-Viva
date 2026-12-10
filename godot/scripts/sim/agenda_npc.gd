extends RefCounted
## Regras de agenda externas: seleção determinística, sem execução de texto/código.
## As rotas e seus horários são autorais; o estudo do APK só fundamenta a arquitetura.
const Defs = preload("res://scripts/sim/defs.gd")
const ARQUIVO := "res://data/agendas_npc.json"

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	if not (v is int or v is float):
		return false
	var n := float(v)
	return is_finite(n) and n == floor(n) and n >= minimo and n <= maximo

static func lista_inteiros(v: Variant, minimo: int, maximo: int) -> bool:
	if not v is Array or v.is_empty():
		return false
	var vistos: Array = []
	for n in v:
		if not inteiro(n, minimo, maximo) or int(n) in vistos:
			return false
		vistos.append(int(n))
	return true

static func validar(d: Variant, moradores: Array) -> bool:
	if not d is Dictionary or d.get("schema", 0) != 1 or not d.get("variantes", null) is Array:
		return false
	var ids: Array = []
	var prioridades: Array = []
	for r in d.variantes:
		if not r is Dictionary or not r.get("id", null) is String or not r.get("morador", null) is String:
			return false
		if r.id.is_empty() or r.id in ids or not r.morador in moradores or not inteiro(r.get("prioridade"), 1, 10000):
			return false
		var chave := "%s:%d" % [r.morador, int(r.prioridade)]
		if chave in prioridades:
			return false
		ids.append(r.id)
		prioridades.append(chave)
		for campo in r:
			if not campo in ["id", "morador", "prioridade", "estacoes", "dias_estacao", "dias_semana", "climas", "rota"]:
				return false
		if r.has("estacoes") and not lista_inteiros(r.estacoes, 0, 3):
			return false
		if r.has("dias_estacao") and not lista_inteiros(r.dias_estacao, 1, Defs.DIAS_ESTACAO):
			return false
		if r.has("dias_semana") and not lista_inteiros(r.dias_semana, 0, 6):
			return false
		if r.has("climas"):
			if not r.climas is Array or r.climas.is_empty():
				return false
			for clima in r.climas:
				if not clima in Defs.CLIMAS:
					return false
		var rota: Variant = r.get("rota")
		if not rota is Array or rota.size() < 2:
			return false
		var ultimo := 359
		for etapa in rota:
			if not etapa is Dictionary or not etapa.has("cell") or not inteiro(etapa.get("de"), 360, 1560) or int(etapa.de) <= ultimo:
				return false
			ultimo = int(etapa.de)
			var cell: Variant = etapa.cell
			if cell != null:
				if not cell is Array or cell.size() != 2 or not inteiro(cell[0], 0, 1000) or not inteiro(cell[1], 0, 1000):
					return false
		if int(rota[0].de) != 360 or rota[0].cell != null or rota[-1].cell != null:
			return false
	return true

static func carregar(moradores: Array) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if not validar(d, moradores):
		push_warning("Agendas especiais invalidas; usando rotinas normais.")
		return {}
	var out := {}
	for r in d.variantes:
		# JSON do Godot representa números como float. Normalizar uma vez
		# evita divergência no Array.has e nas coordenadas do catálogo.
		var regra: Dictionary = r.duplicate(true)
		regra.prioridade = int(regra.prioridade)
		for k in ["estacoes", "dias_estacao", "dias_semana"]:
			if regra.has(k):
				var ns: Array[int] = []
				for v in regra[k]:
					ns.append(int(v))
				regra[k] = ns
		for etapa in regra.rota:
			etapa.de = int(etapa.de)
			if etapa.cell != null:
				etapa.cell = [int(etapa.cell[0]), int(etapa.cell[1])]
		out[String(regra.id)] = regra
	return out

static func _contem_numero(lista: Array, n: int) -> bool:
	for v in lista:
		if inteiro(v, n, n):
			return true
	return false

static func selecionar(regras: Dictionary, morador: String, dia: int, clima: String) -> String:
	if dia < 1:
		return ""
	var estacao: int = ((dia - 1) / Defs.DIAS_ESTACAO) % 4
	var dia_estacao: int = ((dia - 1) % Defs.DIAS_ESTACAO) + 1
	var dia_semana: int = (dia - 1) % 7
	var melhor := ""
	var prioridade := 0
	for id in regras:
		var r: Dictionary = regras[id]
		if r.morador != morador or int(r.prioridade) <= prioridade:
			continue
		if r.has("estacoes") and not _contem_numero(r.estacoes, estacao):
			continue
		if r.has("dias_estacao") and not _contem_numero(r.dias_estacao, dia_estacao):
			continue
		if r.has("dias_semana") and not _contem_numero(r.dias_semana, dia_semana):
			continue
		if r.has("climas") and not clima in r.climas:
			continue
		melhor = String(id)
		prioridade = int(r.prioridade)
	return melhor
