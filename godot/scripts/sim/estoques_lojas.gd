extends RefCounted
## Estoque diário por lote de compra. Um fornecedor atende todos os canais.
## Não limita sementes ou ração, nem altera partidas legadas.
const Defs = preload("res://scripts/sim/defs.gd")
const Condicoes = preload("res://scripts/sim/condicoes_mundo.gd")
const CAMINHO := "res://data/estoques_lojas.json"
static var _limites: Dictionary = {}
static var _desbloqueios: Dictionary = {}
static var _lido: bool = false

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= minimo and float(v) <= maximo

static func validar_catalogo(d: Variant) -> String:
	if not d is Dictionary or d.get("schema", 0) != 1 or not d.get("limites_diarios") is Dictionary:
		return "estoque: catálogo inválido"
	var rs: Dictionary = d.limites_diarios
	if rs.size() > 32:
		return "estoque: catálogo grande demais"
	var itens: Array[String] = []
	for e in Defs.CATALOGO:
		itens.append(String(e.id))
	for k in rs:
		if not k is String or not k in itens or not Defs.ITENS.has(k) or String(Defs.ITENS[k].tipo) != "material":
			return "estoque: item não é material de construção"
		if not inteiro(rs[k], 1, 100):
			return "estoque: limite inválido"
	var desbloqueios: Variant = d.get("desbloqueios", {})
	if not desbloqueios is Dictionary or desbloqueios.size() > 32:
		return "lojas: desbloqueios inválidos"
	for k in desbloqueios:
		var regra: Variant = desbloqueios[k]
		if not k is String or not k in itens or not regra is Dictionary or not regra.get("condicoes") is Array or regra.condicoes.is_empty():
			return "lojas: regra inválida"
		if regra.get("motivo") != "sem_celeiro" or not regra.get("rotulo") is String or String(regra.rotulo).strip_edges().is_empty():
			return "lojas: feedback inválido"
		for cond in regra.condicoes:
			if Condicoes.validar(cond) != "":
				return "lojas: condição inválida"
	return ""

static func limites() -> Dictionary:
	if not _lido:
		_lido = true
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		var erro: String = validar_catalogo(d)
		if erro != "":
			push_error(erro)
		else:
			for k in d.limites_diarios:
				_limites[k] = int(d.limites_diarios[k])
			_desbloqueios = d.get("desbloqueios", {}).duplicate(true)
	return _limites.duplicate()

static func bloqueio(s: Object, id: String) -> Dictionary:
	limites()
	var regra: Dictionary = _desbloqueios.get(id, {})
	if regra.is_empty() or Condicoes.atende(s, regra.condicoes):
		return {}
	return {"motivo": regra.motivo, "rotulo": regra.rotulo}

static func restante(compras: Dictionary, id: String, ativo: bool) -> int:
	if not ativo:
		return -1
	var limite: int = int(limites().get(id, -1))
	return -1 if limite < 0 else maxi(0, limite - int(compras.get(id, 0)))

static func validar_save(d: Variant) -> String:
	if not d is Dictionary or d.is_empty():
		return "estoque de lojas inválido"
	var ls: Dictionary = limites()
	for k in d:
		if not k is String or not ls.has(k) or not inteiro(d[k], 1, int(ls[k])):
			return "estoque de lojas: compra diária inválida"
	return ""

static func normalizar(d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in d:
		out[String(k)] = int(d[k])
	return out
