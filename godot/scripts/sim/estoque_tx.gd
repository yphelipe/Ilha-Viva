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

## v21: fonte -> produto -> grau -> quantidade. Normal é sempre o restante.
const FONTES := ["inv", "despensa", "remessa"]
const GRAU := "selecionado"

static func cultura(id: String) -> bool:
	return Defs.CROPS.has(id) and Defs.CROPS[id].item == id

static func quantidade(graus: Dictionary, fonte: String, id: String) -> int:
	return int(graus.get(fonte, {}).get(id, {}).get(GRAU, 0))

static func _somar(graus: Dictionary, fonte: String, id: String, delta: int) -> void:
	var n := quantidade(graus, fonte, id) + delta
	if n > 0:
		if not graus.has(fonte):
			graus[fonte] = {}
		graus[fonte][id] = {GRAU: n}
	else:
		graus[fonte].erase(id)
		if graus[fonte].is_empty():
			graus.erase(fonte)

static func graus_validos(graus: Variant, d: Variant) -> bool:
	if not graus is Dictionary:
		return false
	for fonte in graus:
		if not fonte in FONTES or not graus[fonte] is Dictionary or graus[fonte].is_empty():
			return false
		var estoque: Variant = d.get(fonte)
		if not estoque is Dictionary:
			return false
		for id in graus[fonte]:
			var lote: Variant = graus[fonte][id]
			if not id is String or not cultura(id) or not quantidade_valida(estoque.get(id)):
				return false
			if not lote is Dictionary or lote.size() != 1 or not quantidade_valida(lote.get(GRAU)):
				return false
			if int(lote[GRAU]) <= 0 or int(lote[GRAU]) > int(estoque[id]):
				return false
	return true

## Converte v19/20 sem coagir os valores antes da validação.
static func ler_graus(d: Dictionary) -> Dictionary:
	if d.has("qualidade"):
		return d.qualidade.duplicate(true)
	var graus := {}
	for fonte in d.get("nabo_selecionado", {}):
		graus[fonte] = {"nabo": {GRAU: d.nabo_selecionado[fonte]}}
	return graus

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
	var graus: Dictionary = s.selecionados.duplicate(true)
	if not graus_validos(graus, s) or (mover and (fontes.size() != 2 or colher or sai[0] != entra[1] or sai[1] != entra[0])):
		return _falha("qualidade_invalida")
	if colher and (fontes != ["inv"] or entra[0].size() != 1 or not cultura(entra[0].keys()[0]) or entra[0].values()[0] != 1):
		return _falha("colheita_invalida")
	for i in fontes.size():
		var fonte: String = fontes[i]
		for id in sai[i]:
			var normais := int(estoques[i].get(id, 0)) - quantidade(s.selecionados, fonte, id)
			var especiais := maxi(0, int(sai[i][id]) - normais)
			if especiais > 0:
				_somar(graus, fonte, id, -especiais)
				if mover:
					_somar(graus, fontes[1-i], id, especiais)
	if colher:
		_somar(graus, "inv", entra[0].keys()[0], 1)
	if confirmar:
		_confirmar(estoques, p.valores, esparsos)
		s.selecionados = graus
	return {"ok": true, "motivo": "", "graus": graus}
