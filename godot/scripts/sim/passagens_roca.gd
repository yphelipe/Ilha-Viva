extends RefCounted
## Pedras soltas da roça inicial. A posição das fileiras é uma escolha da
## partida. O acesso aos 60 canteiros e a colisão continuam no layout.
const AREA := Rect2i(6, 12, 10, 6)
const LINHAS := 6
const COLUNAS := 10
const TODAS := 1023
const CHAVE := "piso_roca_"
const NOMES := ["Cruzamento", "Dois corredores", "Só terra"]

const CRUZAMENTO := [16, 16, 16, TODAS, 0, 0]

static func modelo(indice: int) -> Array:
	match indice:
		0: return CRUZAMENTO.duplicate()
		1: return [72, 72, 72, 72, 72, 72]
		_: return [0, 0, 0, 0, 0, 0]

static func validar(stats: Dictionary) -> bool:
	var quantidade := 0
	for k in stats:
		if k is String and k.begins_with(CHAVE):
			var y: String = k.trim_prefix(CHAVE)
			if y.length() != 1 or not y.is_valid_int() or int(y) < 0 or int(y) >= LINHAS:
				return false
			var v: Variant = stats[k]
			if not (v is float or v is int) or not is_finite(float(v)) or v != int(v) or v < 0 or v > TODAS:
				return false
			quantidade += 1
	return quantidade == 0 or quantidade == LINHAS

static func livre(s: Object, c: Vector2i) -> bool:
	return AREA.has_point(c) and s.lay.terreno(c) == "f" and not s.lay.bloqueada(c) and not s.soil.get(c, {}).get("lavrado", false) and s.soil.get(c, {}).get("cultura", "") == ""

static func _disponiveis(s: Object, padrao: Array) -> Array:
	var r := padrao.duplicate()
	for y in LINHAS:
		for x in COLUNAS:
			if (int(r[y]) & (1 << x)) != 0 and not livre(s, AREA.position + Vector2i(x, y)):
				r[y] = int(r[y]) & ~(1 << x)
	return r

## O HUD lê somente o bit sob a mira, sem reconstruir as 60 casas por quadro.
static func tem_pedra(s: Object, c: Vector2i) -> bool:
	if not livre(s, c):
		return false
	var local := c - AREA.position
	var linha := int(s.prog.stats.get(CHAVE + str(local.y), CRUZAMENTO[local.y]))
	return (linha & (1 << local.x)) != 0

static func ler(s: Object) -> Array:
	var r := modelo(0)
	for y in LINHAS:
		r[y] = int(s.prog.stats.get(CHAVE + str(y), r[y]))
	return _disponiveis(s, r)

static func _guardar(s: Object, linhas: Array) -> void:
	for y in LINHAS:
		s.prog.stats[CHAVE + str(y)] = linhas[y]

static func aplicar(s: Object, indice: int) -> bool:
	if indice < 0 or indice >= NOMES.size():
		return false
	_guardar(s, _disponiveis(s, modelo(indice)))
	return true

static func alternar(s: Object, c: Vector2i) -> bool:
	if not livre(s, c):
		return false
	var r := ler(s)
	var local := c - AREA.position
	r[local.y] = int(r[local.y]) ^ (1 << local.x)
	_guardar(s, r)
	return true

## A enxada recolhe a pedra só no alvo, sem custo ou item adicional.
static func recolher(s: Object, c: Vector2i) -> void:
	if not AREA.has_point(c):
		return
	var local := c - AREA.position
	var r := ler(s)
	if int(r[local.y]) & (1 << local.x):
		r[local.y] = int(r[local.y]) & ~(1 << local.x)
		_guardar(s, r)
