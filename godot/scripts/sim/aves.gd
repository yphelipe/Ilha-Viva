extends RefCounted
## Identidade individual duravel. Producao de ovos e racao continuam pelo bando.
const Defs = preload("res://scripts/sim/defs.gd")
const Manejo = preload("res://scripts/sim/manejo_solo.gd")
const NOMES := ["Pipoca", "Canela", "Pérola", "Amora", "Fubá", "Mel", "Nuvem", "Jasmim"]
const TIPOS := ["Curiosa", "Tranquila", "Sociável"]

static func perfil(id: int) -> String:
	return String(TIPOS[posmod(id, TIPOS.size())])

static func nova(id: int) -> Dictionary:
	return {"id": id, "dias": 0, "bem_estar": 50, "vinculo": 0, "ultimo_cuidado": 0}

## Copia defensiva: serializacao e leitura nunca mutam a simulacao.
static func ajustar(aves: Array, n: int) -> Array:
	var r: Array = aves.duplicate(true)
	while r.size() > n:
		r.pop_back()
	while r.size() < n:
		r.append(nova(r.size()))
	return r

## Distribuicao diaria rotativa quando falta racao, sem mudar consumo total.
static func alimentada(id: int, n: int, qtd: int, dia: int) -> bool:
	return n > 0 and posmod(id - (dia - 1), n) < clampi(qtd, 0, n)

static func noite(aves: Array, n: int, qtd: int, dia: int) -> Array:
	var r: Array = ajustar(aves, n)
	for i in range(n):
		var a: Dictionary = r[i]
		a.dias = mini(1000000, int(a.dias) + 1)
		a.bem_estar = clampi(int(a.bem_estar) + (3 if alimentada(i, n, qtd, dia) else -8), 0, 100)
	return r

## Crescimento de pintinhos por noites alimentadas, não idade de calendário.
## Prioridade rotativa evita que o mesmo jovem fique sempre sem ração.
## Não toca na lista original; a promoção a adulto ocorre uma vez, no chamador.
static func crescer_pintos(pintos: Array, alimentados: int, dia: int, nutricao_ativa: bool) -> Dictionary:
	var jovens: Array = []
	var adultos: int = 0
	var n: int = pintos.size()
	for i in range(n):
		var idade: int = int(pintos[i])
		if not nutricao_ativa or alimentada(i, n, alimentados, dia):
			idade += 1
		if idade >= Defs.DIAS_PINTO:
			adultos += 1
		else:
			jovens.append(idade)
	return {"jovens": jovens, "adultos": adultos}

static func cuidar(a: Dictionary, dia: int) -> bool:
	if int(a.ultimo_cuidado) == dia:
		return false
	a.ultimo_cuidado = dia
	a.vinculo = mini(100, int(a.vinculo) + (4 if perfil(int(a.id)) == "Sociável" else 3))
	return true

static func validar(aves: Variant, n: int, dia: int) -> String:
	if not aves is Array or aves.size() != n:
		return "aves: quantidade invalida"
	for i in range(n):
		var a: Variant = aves[i]
		if not a is Dictionary or a.size() != 5:
			return "aves: registro invalido"
		for k in ["id", "dias", "bem_estar", "vinculo", "ultimo_cuidado"]:
			if not a.has(k):
				return "aves: campo ausente"
		if not Manejo.inteiro(a.id, i, i) or not Manejo.inteiro(a.dias, 0, mini(dia, 1000000)) or not Manejo.inteiro(a.bem_estar, 0, 100) or not Manejo.inteiro(a.vinculo, 0, 100) or not Manejo.inteiro(a.ultimo_cuidado, 0, dia):
			return "aves: valor invalido"
	return ""

static func carregar(aves: Array) -> Array:
	var r: Array = []
	for a in aves:
		r.append({"id": int(a.id), "dias": int(a.dias), "bem_estar": int(a.bem_estar), "vinculo": int(a.vinculo), "ultimo_cuidado": int(a.ultimo_cuidado)})
	return r
