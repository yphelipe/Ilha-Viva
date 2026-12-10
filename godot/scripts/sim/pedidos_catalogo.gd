extends RefCounted
## Catálogo autoral de pedidos. Mantém o mesmo contrato persistido: item, qtd, dia, prazo, feito, morador.
const Defs = preload("res://scripts/sim/defs.gd")
const C = preload("res://scripts/sim/condicoes_mundo.gd")
const CAMINHO := "res://data/pedidos_comunidade.json"
const MORADORES := ["teo", "lucia", "bento"]
static var _cache: Dictionary = {}
static var _lido: bool = false

static func validar(d: Variant) -> String:
	if not d is Dictionary or d.get("schema") != 1 or not d.get("moradores") is Dictionary:
		return "catálogo inválido"
	var m: Dictionary = d.moradores
	if m.size() != MORADORES.size():
		return "moradores inválidos"
	var ids: Dictionary = {}
	for id in MORADORES:
		if not m.get(id) is Array or m[id].is_empty():
			return "pedidos ausentes: " + id
		for e in m[id]:
			if not e is Dictionary or not e.get("id") is String or String(e.id).is_empty() or ids.has(e.id):
				return "ID de pedido inválido/duplicado"
			ids[e.id] = true
			if not e.get("item") is String or not Defs.ITENS.has(e.item) or int(Defs.ITENS[e.item].get("venda", 0)) <= 0:
				return "item inválido: " + String(e.id)
			if not C.inteiro(e.get("qtd"), 1, 20) or not e.get("condicoes") is Array:
				return "quantidade/condições inválidas: " + String(e.id)
			if e.has("producao") and not e.producao is bool:
				return "flag de produção inválida"
			for c in e.condicoes:
				var erro: String = C.validar(c)
				if erro != "":
					return erro + " (" + String(e.id) + ")"
	return ""

static func dados() -> Dictionary:
	if not _lido:
		_lido = true
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		var e: String = validar(d)
		if e != "":
			push_error("Pedidos: " + e)
		else:
			_cache = d.moradores
	return _cache

static func ofertas(s: Object, morador: String) -> Array:
	var out: Array = []
	for e in dados().get(morador, []):
		if not C.atende(s, e.condicoes):
			continue
		# Contratos legados em andamento não são reavaliados. Novas carreiras
		# e novos pedidos de produção consultam as capacidades reais.
		if (not s.carreira.is_empty() or bool(e.get("producao", false))) and not s.pedido_viavel(String(e.item), int(e.qtd)):
			continue
		out.append(e.duplicate(true))
	return out
