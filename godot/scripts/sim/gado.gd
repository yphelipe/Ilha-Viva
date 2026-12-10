extends RefCounted
## MM17-H1 | Pecuaria de zebus leiteiros (animal de fazenda malgaxe): comprar por encomenda na mercearia, alimentar, escovar (afeto) e ordenhar.
## Sem abate, sem dano, sem doenca letal: o animal nunca morre; descuido so reduz afeto e producao. Estado puro (Array de Dictionary) manipulado por FarmSim.
const Defs = preload("res://scripts/sim/defs.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
const VAGAS_CELEIRO: int = 2                       # baias do celeiro pronto
const RACAO_POR_ZEBU: int = 2                      # por dia
const AFETO_MAX: int = 10
const AFETO_GENEROSA: int = 8                      # a partir daqui a ordenha rende +1 leite
const LEITE_MAX: int = 2                           # leite parado na baia (2 dias sem ordenhar)
const NOMES := ["Mimosa", "Baunilha", "Tamarindo", "Pitanga"]

static func vagas(obras: Dictionary) -> int:
	return VAGAS_CELEIRO if ObrasProp.pronta(obras, "celeiro") else 0

static func novo(id: int, dia: int) -> Dictionary:
	return {"id": id, "afeto": 0, "alim": dia, "carinho": -1, "leite": 0}   # chega alimentada: o primeiro dia nao cobra o vendedor

static func nome(id: int) -> String:
	return String(NOMES[id % NOMES.size()])

static func alimentada(z: Dictionary, dia: int) -> bool:
	return int(z.alim) == dia

static func pode_escovar(z: Dictionary, dia: int) -> bool:
	return int(z.carinho) != dia

static func alimentar(z: Dictionary, dia: int) -> void:
	z.alim = dia

static func escovar(z: Dictionary, dia: int) -> bool:
	if not pode_escovar(z, dia):
		return false
	z.carinho = dia
	z.afeto = mini(int(z.afeto) + 1, AFETO_MAX)
	return true

## Retorna quanto leite foi retirado (0 = nada pronto); zebu confiante (afeto >= AFETO_GENEROSA) rende +1.
static func ordenhar(z: Dictionary) -> int:
	var n: int = int(z.leite)
	if n <= 0:
		return 0
	z.leite = 0
	return n + (1 if int(z.afeto) >= AFETO_GENEROSA else 0)

## Noite (dia que termina): quem foi alimentada hoje produz 1 leite (ate LEITE_MAX); quem ficou sem ração perde 1 de afeto (nunca morre).
static func noite(rebanho: Array, dia: int) -> Dictionary:
	var prod: int = 0
	var fome: int = 0
	for z in rebanho:
		if int(z.alim) == dia:
			if int(z.leite) < LEITE_MAX:
				z.leite = int(z.leite) + 1
				prod += 1
		else:
			z.afeto = maxi(int(z.afeto) - 1, 0)
			fome += 1
	return {"leite": prod, "fome": fome}

## O silo (ração estocada) alimenta a baia de manha, depois do bando. Retorna zebus alimentadas.
static func silo_amanhecer(rebanho: Array, silo: int, dia: int) -> Dictionary:
	var n: int = 0
	var gasto: int = 0
	for z in rebanho:
		if int(z.alim) == dia or silo - gasto < RACAO_POR_ZEBU:
			continue
		gasto += RACAO_POR_ZEBU
		z.alim = dia
		n += 1
	return {"n": n, "gasto": gasto}

static func validar(d: Variant, dia: int, vagas_celeiro: int) -> String:
	if not d is Array:
		return "gado invalido"
	if d.size() > VAGAS_CELEIRO or (vagas_celeiro > 0 and d.size() > vagas_celeiro):
		return "gado acima das baias"
	if d.size() > 0 and vagas_celeiro <= 0:
		return "gado sem celeiro"
	var vistos: Dictionary = {}
	for z in d:
		if not z is Dictionary:
			return "zebu invalido"
		for k in ["id", "afeto", "alim", "carinho", "leite"]:
			if not z.has(k) or not (z[k] is int or z[k] is float):
				return "zebu sem campo " + k
			if not is_finite(float(z[k])) or float(z[k]) != floorf(float(z[k])):
				return "zebu com valor nao inteiro " + k
		if int(z.id) < 0 or int(z.id) >= VAGAS_CELEIRO or vistos.has(int(z.id)):
			return "zebu com id invalido"
		vistos[int(z.id)] = true
		if int(z.afeto) < 0 or int(z.afeto) > AFETO_MAX or int(z.leite) < 0 or int(z.leite) > LEITE_MAX:
			return "zebu fora de faixa"
		if int(z.alim) < -1 or int(z.carinho) < -1 or int(z.alim) > dia or int(z.carinho) > dia:
			return "zebu com data invalida"
	return ""

static func normalizar(d: Array) -> Array:
	var r: Array = []
	for z in d:
		r.append({"id": int(z.id), "afeto": int(z.afeto), "alim": int(z.alim), "carinho": int(z.carinho), "leite": int(z.leite)})
	return r
