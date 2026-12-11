extends RefCounted
## Planejador de produção independente de UI, preço e salvamento.
## Uma transação usa somente estoque pré-existente, nunca o próprio produto.
const Defs = preload("res://scripts/sim/defs.gd")
const MAX_LOTES: int = 20
const MAX_PILHA: int = 2147483647

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= minimo and float(v) <= maximo

static func receita(id: String) -> Dictionary:
	for r in Defs.RECEITAS:
		if String(r.id) == id:
			return r.duplicate(true)
	return {}

static func validar_catalogo(catalogo: Array) -> String:
	var ids: Dictionary = {}
	for r in catalogo:
		if not r is Dictionary or not r.get("id") is String or not Defs.ITENS.has(r.id) or ids.has(r.id):
			return "receita inválida ou duplicada"
		ids[r.id] = true
		if not r.get("ing") is Dictionary or r.ing.is_empty() or r.ing.size() > 8:
			return "ingredientes inválidos"
		if not r.get("cat","cozinhar") in ["cozinhar","fabricar"] or not inteiro(r.get("qtd",1),1,100):
			return "rendimento inválido"
		for k in r.ing:
			if not Defs.ITENS.has(k) or k == r.id or not inteiro(r.ing[k],1,100):
				return "ingrediente inválido ou autorreferente"
	return ""

static func _falha(motivo: String) -> Dictionary:
	return {"ok":false,"motivo":motivo}

## Mochila primeiro, despensa só quando explicitamente habilitada.
## A quantidade máxima resulta de todos os insumos e da capacidade de saída.
static func planejar(id: String, lotes: Variant, mochila: Dictionary, despensa: Dictionary, usar_despensa: bool, bonus: int = 0) -> Dictionary:
	if not inteiro(lotes,1,MAX_LOTES):
		return _falha("quantidade_invalida")
	var r: Dictionary = receita(id)
	if r.is_empty():
		return _falha("receita_desconhecida")
	var q: int = int(lotes)
	var por: int = int(r.get("qtd",1)) + (maxi(0,bonus) if r.get("cat","cozinhar") == "fabricar" else 0)
	var maximo: int = mini(MAX_LOTES, maxi(0, MAX_PILHA - int(mochila.get(id,0))) / por)
	var m: Dictionary = {}
	var d: Dictionary = {}
	var faltam: Dictionary = {}
	for k in r.ing:
		var disponivel_m: int = maxi(0,int(mochila.get(k,0)))
		var disponivel_d: int = maxi(0,int(despensa.get(k,0))) if usar_despensa else 0
		maximo = mini(maximo,(disponivel_m + disponivel_d) / int(r.ing[k]))
		var necessidade: int = int(r.ing[k]) * q
		var na_mochila: int = mini(necessidade,disponivel_m)
		var guardado: int = mini(necessidade-na_mochila,disponivel_d)
		if na_mochila > 0:
			m[k] = na_mochila
		if guardado > 0:
			d[k] = guardado
		if na_mochila + guardado < necessidade:
			faltam[k] = necessidade-na_mochila-guardado
	var motivo: String = ""
	if not faltam.is_empty():
		motivo = "faltam_ingredientes"
	elif maximo < q:
		motivo = "limite_quantidade"
	return {"ok":motivo=="","motivo":motivo,"mochila":m,"despensa":d,"faltam":faltam,
		"maximo":maximo,"qtd":q*por,"lotes":q,"cat":String(r.get("cat","cozinhar"))}
