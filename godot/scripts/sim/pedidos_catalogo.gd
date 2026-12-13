extends RefCounted
## Catálogo autoral de pedidos. Mantém o mesmo contrato persistido: item, qtd, dia, prazo, feito, morador.
const Correio = preload("res://scripts/sim/correio.gd")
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

## Seleção pura dentro da vez do morador. Um convite lido com produto
## em mãos ganha uma vez a preferência, do mais antigo para o mais novo.
static func escolher(s: Object, opcoes: Array) -> Dictionary:
	var escolhido: Dictionary = opcoes[(s.day * 7919 + 13) % opcoes.size()]
	var primeiro := 100001
	for e in opcoes:
		if not e.id.begins_with("convite_") or s.prog.stats.has(Correio.QUADRO+e.id):
			continue
		var leitura := int(s.prog.stats.get(Correio.LIDA+e.id,0))
		if leitura > 0 and leitura < primeiro and int(s.inv.get(e.item,0)) >= int(e.qtd):
			escolhido = e
			primeiro = leitura
	return escolhido

## Contrato criado, sem mudar o formato persistido de pedido. A combinação
## morador, item e quantidade é exclusiva de cada convite e testada no catálogo.
static func publicado(s: Object, p: Dictionary) -> void:
	for e in dados()[s.dono_pedido(p)]:
		if e.id.begins_with("convite_") and e.item==p.item and int(e.qtd)==int(p.qtd):
			if s.prog.stats.has(Correio.LIDA+e.id) and not s.prog.stats.has(Correio.QUADRO+e.id):
				s.prog.stats[Correio.QUADRO+e.id] = s.day
			return
