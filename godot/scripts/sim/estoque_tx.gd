extends RefCounted
## MM22-B: transação síncrona de quantidades por ID, independente de UI.
## Planejar não modifica nenhuma fonte. Todas as retiradas dependem do estoque
## anterior, nunca de entradas da mesma transação. Ainda não representa qualidade.
const Defs = preload("res://scripts/sim/defs.gd")
const MAX_PILHA: int = 2147483647

static func quantidade_valida(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= 0.0 and float(v) <= MAX_PILHA

static func _falha(motivo: String) -> Dictionary:
	return {"ok": false, "motivo": motivo}

static func planejar(estoques: Array, retiradas: Array, entradas: Array) -> Dictionary:
	if estoques.is_empty() or estoques.size() != retiradas.size() or estoques.size() != entradas.size():
		return _falha("estoques_invalidos")
	var valores: Array[Dictionary] = []
	for i in range(estoques.size()):
		if not estoques[i] is Dictionary or not retiradas[i] is Dictionary or not entradas[i] is Dictionary:
			return _falha("estoques_invalidos")
		var origem: Dictionary = estoques[i]
		if origem.is_read_only():
			return _falha("estoques_invalidos")
		for j in range(i):
			if is_same(origem, estoques[j]):
				return _falha("estoques_invalidos")
		var chaves: Dictionary = {}
		var sai: Dictionary = retiradas[i]
		var entra: Dictionary = entradas[i]
		for k in sai:
			chaves[k] = true
		for k in entra:
			chaves[k] = true
		var final: Dictionary = {}
		for k in chaves:
			if not (k is String or k is StringName) or not Defs.ITENS.has(k):
				return _falha("item_desconhecido")
			var atual: Variant = origem.get(k, 0)
			var debito: Variant = sai.get(k, 0)
			var credito: Variant = entra.get(k, 0)
			if not quantidade_valida(atual) or not quantidade_valida(debito) or not quantidade_valida(credito):
				return _falha("quantidade_invalida")
			if int(debito) > int(atual):
				return _falha("sem_item")
			var saldo: int = int(atual) - int(debito) + int(credito)
			if saldo > MAX_PILHA:
				return _falha("limite_quantidade")
			final[k] = saldo
		valores.append(final)
	return {"ok": true, "motivo": "", "valores": valores}

## Não recebe plano externo: recalcula e aplica na mesma chamada, sem await,
## mantendo referências de dicionários e a convenção de zeros de cada fonte.
static func aplicar(estoques: Array, retiradas: Array, entradas: Array, remover_zeros: Array) -> Dictionary:
	if remover_zeros.size() != estoques.size():
		return _falha("estoques_invalidos")
	var p: Dictionary = planejar(estoques, retiradas, entradas)
	if not p.ok:
		return p
	for i in range(estoques.size()):
		var estoque: Dictionary = estoques[i]
		var valores: Dictionary = p.valores[i]
		for k in valores:
			if bool(remover_zeros[i]) and int(valores[k]) == 0:
				estoque.erase(k)
			else:
				estoque[k] = valores[k]
	return {"ok": true, "motivo": ""}
