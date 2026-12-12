extends RefCounted
## MM22-B: transação síncrona de quantidades por ID, independente de UI.
## Planejar não modifica nenhuma fonte. Todas as retiradas dependem do estoque
## anterior, nunca de entradas da mesma transação.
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
	_confirmar(estoques, p.valores, remover_zeros)
	return {"ok": true, "motivo": ""}

static func _confirmar(estoques: Array, saldos: Array, remover_zeros: Array) -> void:
	for i in range(estoques.size()):
		var estoque: Dictionary = estoques[i]
		var valores: Dictionary = saldos[i]
		for k in valores:
			if bool(remover_zeros[i]) and int(valores[k]) == 0:
				estoque.erase(k)
			else:
				estoque[k] = valores[k]

## MM22-C. Só o subconjunto selecionado tem metadado. Normal = total - selecionado.
## A primeira cultura usa dois graus. O mapa esparso é indexado pelo compartimento.
const PRODUTO := "nabo"
const FONTES := ["inv", "despensa", "remessa"]

static func graus_validos(graus: Variant, d: Variant) -> bool:
	if not graus is Dictionary:
		return false
	for fonte in graus:
		if not fonte in FONTES or not quantidade_valida(graus[fonte]) or int(graus[fonte]) == 0:
			return false
		var estoque: Variant = d.get(fonte)
		if not estoque is Dictionary or not quantidade_valida(estoque.get(PRODUTO)) or int(graus[fonte]) > int(estoque[PRODUTO]):
			return false
	return true

## Retira normais primeiro. Transferência move os mesmos lotes entre duas
## fontes, produção consome graus e cria produto normal salvo colheita explícita.
static func lotes(s: Object, fontes: Array, sai: Array, entra: Array, mover: bool = false, colher: bool = false, confirmar: bool = true) -> Dictionary:
	var estoques := []
	var esparsos := []
	for fonte in fontes:
		if not fonte in FONTES:
			return _falha("estoques_invalidos")
		estoques.append(s.get(fonte))
		esparsos.append(fonte != "inv")
	var p := planejar(estoques, sai, entra)
	if not p.ok:
		return p
	var graus: Dictionary = s.selecionados.duplicate()
	if not graus_validos(graus, s) or (mover and (fontes.size() != 2 or colher or sai[0] != entra[1] or sai[1] != entra[0])):
		return _falha("qualidade_invalida")
	if colher and (fontes != ["inv"] or entra[0].get(PRODUTO) != 1):
		return _falha("colheita_invalida")
	for i in fontes.size():
		var fonte: String = fontes[i]
		var normais := int(estoques[i].get(PRODUTO, 0)) - int(s.selecionados.get(fonte, 0))
		var especiais := maxi(0, int(sai[i].get(PRODUTO, 0)) - normais)
		if especiais > 0:
			graus[fonte] = int(graus[fonte]) - especiais
			if graus[fonte] == 0:
				graus.erase(fonte)
			if mover:
				var destino: String = fontes[1-i]
				graus[destino] = int(graus.get(destino, 0)) + especiais
	if colher:
		graus.inv = int(graus.get("inv", 0)) + 1
	if confirmar:
		_confirmar(estoques, p.valores, esparsos)
		s.selecionados = graus
	return {"ok": true, "motivo": "", "graus": graus}
