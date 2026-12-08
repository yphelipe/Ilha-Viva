extends RefCounted
## Mapa da fazenda carregado de data/farm_layout.json (gerado por tools/make_layout.py). Terreno por célula + objetos com pegada de colisão.
## Códigos de terreno: g grama, p caminho de terra, f canteiro (lavrável), w água.
const Defs = preload("res://scripts/sim/defs.gd")
var w: int = 0
var h: int = 0
var rows: Array = []
var objects: Array = []          # {id, tipo, x, y, bloqueia:[[dx,dy]...], gatilhos:{...}}
var spawn: Vector2i = Vector2i.ZERO
var interior: Dictionary = {}    # sala "casa": {w,h,rows,objetos,cama:[x,y],porta:[x,y]}
var _block: Dictionary = {}

static func carregar(path: String = "res://data/farm_layout.json") -> Object:
	var l = load("res://scripts/sim/layout.gd").new()
	var txt: String = FileAccess.get_file_as_string(path)
	var d: Variant = JSON.parse_string(txt)
	if not d is Dictionary:
		push_error("layout invalido: " + path)
		return l
	l.w = int(d.w); l.h = int(d.h)
	l.rows = d.rows
	l.objects = d.objects
	l.spawn = Vector2i(int(d.spawn[0]), int(d.spawn[1]))
	l.interior = d.get("interior", {})
	l._indexar()
	return l

func _indexar() -> void:
	_block.clear()
	for o in objects:
		for c in o.get("bloqueia", []):
			_block[Vector2i(int(o.x) + int(c[0]), int(o.y) + int(c[1]))] = o.id

func terreno(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.x >= w or c.y >= h:
		return ""
	return String(rows[c.y]).substr(c.x, 1)

func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < w and c.y < h

## Bloqueio da célula na fazenda: água, objeto ou fora do mapa. (Não considera cultivos: plantas não bloqueiam.)
func bloqueada(c: Vector2i) -> bool:
	if not dentro(c):
		return true
	if terreno(c) == "w":
		return true
	return _block.has(c)

func objeto_em(c: Vector2i) -> String:
	return String(_block.get(c, ""))

func gatilho(c: Vector2i) -> Dictionary:
	for o in objects:
		for g in o.get("gatilhos", []):
			if Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy)) == c:
				return {"obj": o.id, "tipo": g.tipo}
	return {}

## Sala interior (casa): terreno 'f' = piso livre, '#' parede, objetos com bloqueio próprio.
func sala_bloqueada(c: Vector2i) -> bool:
	var iw: int = int(interior.w)
	var ih: int = int(interior.h)
	if c.x < 0 or c.y < 0 or c.x >= iw or c.y >= ih:
		return true
	if String(interior.rows[c.y]).substr(c.x, 1) == "#":
		return true
	for o in interior.objetos:
		for b in o.bloqueia:
			if Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1])) == c:
				return true
	return false

func sala_saida(c: Vector2i) -> bool:
	for q in interior.saida:
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

func sala_cama(c: Vector2i) -> bool:
	for q in interior.cama:
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

func sala_fogao(c: Vector2i) -> bool:
	for q in interior.get("fogao", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## A caixa de pedra existente na sala serve de despensa nesta fatia.
## Derivar a interação da pegada do móvel, sem duplicar coordenadas.
func sala_despensa(c: Vector2i) -> bool:
	for o in interior.get("objetos", []):
		if String(o.get("id", "")) != "caixa_pedra":
			continue
		for b in o.get("bloqueia", []):
			if Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1])) == c:
				return true
	return false

## Flor silvestre (objeto decorativo colhivel) na celula, ou "".
func flor_em(c: Vector2i) -> String:
	if _flores.is_empty():
		for o in objects:
			if String(o.tipo) in ["flor", "flor2"]:
				_flores[Vector2i(int(o.x), int(o.y))] = String(o.id)
	return String(_flores.get(c, ""))
var _flores: Dictionary = {}
