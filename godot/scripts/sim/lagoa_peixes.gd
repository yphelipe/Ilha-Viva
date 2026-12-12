extends RefCounted
## MM17-H1 | Estoque FINITO de peixes da lagoa (ecologia nao violenta: pesca consciente, sem extincao definitiva).
## Cada especie tem um estoque (float) com capacidade de suporte K (cresce com o manejo da lagoa) e rebrota logistica noturna mais uma
## pequena imigracao do rio, entao uma pesca abusiva esvazia a lagoa por alguns dias mas ela se recupera. Funcoes estaticas puras:
## FarmSim guarda o dicionario `estoque` e chama aqui; nada de aleatoriedade (o sorteio continua no seed da linha).
const ESPECIES: Array = ["carpa", "truta", "bagre"]
const K_BASE := {"carpa": 24.0, "truta": 14.0, "bagre": 16.0}
const K_POR_NIVEL_MANEJO: float = 0.7        # +70% de capacidade por degrau do manejo (viveiro): sustenta o limite diario de cada degrau (6/8/10/12)
const R_REBROTA: float = 0.35                # taxa logistica por noite
const IMIGRACAO: float = 0.50                # peixes/noite que chegam do rio enquanto o estoque esta abaixo de K (evita extincao)

static func capacidade(especie: String, nivel_manejo: int) -> float:
	return float(K_BASE.get(especie, 0.0)) * (1.0 + K_POR_NIVEL_MANEJO * float(nivel_manejo))

static func novo(nivel_manejo: int) -> Dictionary:
	var d: Dictionary = {}
	for e in ESPECIES:
		d[e] = capacidade(e, nivel_manejo)
	return d

## Rebrota de uma noite. Nunca passa de K; abaixo de K sempre sobe (imigracao), entao a lagoa nunca zera para sempre.
static func noite(estoque: Dictionary, nivel_manejo: int) -> void:
	for e in ESPECIES:
		var k: float = capacidade(e, nivel_manejo)
		var s: float = clampf(float(estoque.get(e, k)), 0.0, k)
		var folga: float = 1.0 - s / k
		s = minf(k, s + R_REBROTA * s * folga + IMIGRACAO * folga)
		estoque[e] = s

## Fracao disponivel (0..1) para ponderar o sorteio; abaixo de 1 peixe inteiro a especie nao pode ser pescada.
static func fracao(estoque: Dictionary, especie: String, nivel_manejo: int) -> float:
	var s: float = float(estoque.get(especie, 0.0))
	if s < 1.0:
		return 0.0
	return clampf(s / capacidade(especie, nivel_manejo), 0.0, 1.0)

static func total_pescavel(estoque: Dictionary) -> int:
	var n: int = 0
	for e in ESPECIES:
		n += int(floor(float(estoque.get(e, 0.0))))
	return n

static func cheio(estoque: Dictionary, nivel_manejo: int) -> bool:
	for e in ESPECIES:
		if absf(float(estoque.get(e, 0.0)) - capacidade(e, nivel_manejo)) > 0.0001:
			return false
	return true

## Pesos inteiros por especie (mesma ordem de ESPECIES) ja ponderados pelo estoque. `base` = pesos sazonais/clima.
static func pesos(base: Array, estoque: Dictionary, nivel_manejo: int) -> Array:
	var w: Array = []
	for i in range(ESPECIES.size()):
		w.append(int(round(float(base[i]) * 100.0 * fracao(estoque, ESPECIES[i], nivel_manejo))))
	return w

static func retira(estoque: Dictionary, especie: String) -> void:
	estoque[especie] = maxf(0.0, float(estoque.get(especie, 0.0)) - 1.0)

## Validacao de save: especies conhecidas, numeros finitos, 0 <= s <= K_max (nivel maximo de manejo). Retorna "" se ok.
static func validar(d: Variant, nivel_manejo_max: int) -> String:
	if not d is Dictionary:
		return "estoque da lagoa invalido"
	for k in d.keys():
		if not k is String or not k in ESPECIES:
			return "especie desconhecida no estoque: " + String(k)
		var v: Variant = d[k]
		if not (v is int or v is float) or is_nan(float(v)) or is_inf(float(v)):
			return "estoque nao numerico: " + String(k)
		if float(v) < 0.0 or float(v) > capacidade(String(k), nivel_manejo_max) + 0.0001:
			return "estoque fora de faixa: " + String(k)
	return ""

## Os dois corpos d'água da expansão leste estão separados por terra seca.
## Os pesos são relativos aos da estação. A cota de lançamentos é compartilhada.
const NOMES := {"lagoa":"Lagoa", "mata":"Lago da mata", "enseada":"Enseada"}
const PERFIS := {"mata":[1,3,1], "enseada":[1,1,3]}

static func habitat(agua: Vector2i) -> String:
	if agua.x < 80:
		return "lagoa"
	return "mata" if agua.y < 20 else "enseada"

static func validar_habitats(d: Variant) -> bool:
	if not d is Dictionary or d.is_empty():
		return false
	for local in d:
		if not local in PERFIS or not d[local] is Dictionary or d[local].size() != ESPECIES.size():
			return false
		if validar(d[local],0) != "":
			return false
	return true
