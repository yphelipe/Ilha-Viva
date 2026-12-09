extends RefCounted
## Mapa da fazenda carregado de data/farm_layout.json (gerado por tools/make_layout.py). Terreno por célula + objetos com pegada de colisão.
## Códigos de terreno: g grama, p caminho de terra, f canteiro (lavrável), w água.
const Defs = preload("res://scripts/sim/defs.gd")
var w: int = 0
var h: int = 0
var rows: Array = []
var objects: Array = []          # {id, tipo, x, y, bloqueia:[[dx,dy]...], gatilhos:{...}}
var spawn: Vector2i = Vector2i.ZERO
var expansoes: Array = []        # [{id, nivel, rect:[x0,y0,x1,y1]}]: gramado reservado que vira canteiro ('f') com a melhoria 'roca'
var interior: Dictionary = {}    # sala "casa": {w,h,rows,objetos,cama:[x,y],porta:[x,y]}
var salas: Dictionary = {}       # MM12-1: salas extras (id -> {nome,w,h,rows,arte,objetos,saida,spawn,fora,balcao,abre,fecha}); "casa" continua em `interior`
var _block: Dictionary = {}
var _cond_de: Dictionary = {}     # id de objeto -> condicao (MM11: reservatorio so existe com a rede de gotejo; decidido em tempo de execucao, nada vai ao save)
var cond_fn: Callable = Callable()
var _rows_base: Array = []
var superficies: Dictionary = {} # classes de acabamento, independentes da colisao e cultivo
var _superficie_em: Dictionary = {}

static func carregar(path: String = "res://data/farm_layout.json") -> Object:
	var l = load("res://scripts/sim/layout.gd").new()
	var txt: String = FileAccess.get_file_as_string(path)
	var d: Variant = JSON.parse_string(txt)
	if not d is Dictionary:
		push_error("layout invalido: " + path)
		return l
	l.w = int(d.w); l.h = int(d.h)
	l.rows = d.rows
	l._rows_base = d.rows.duplicate()
	l.objects = d.objects
	l.spawn = Vector2i(int(d.spawn[0]), int(d.spawn[1]))
	l.interior = d.get("interior", {})
	l.salas = d.get("salas", {})
	l.expansoes = d.get("expansoes", [])
	l.superficies = d.get("superficies", {})
	for id in l.superficies:
		for xy in l.superficies[id]:
			l._superficie_em[Vector2i(int(xy[0]), int(xy[1]))] = String(id)
	l._indexar()
	return l

func _indexar() -> void:
	_block.clear()
	_cond_de.clear()
	for o in objects:
		if o.has("cond"):
			_cond_de[String(o.id)] = String(o.cond)
		for c in o.get("bloqueia", []):
			_block[Vector2i(int(o.x) + int(c[0]), int(o.y) + int(c[1]))] = o.id

## Roca do leste: converte em canteiro os gramados reservados ate o `nivel` da melhoria. Idempotente; so toca celulas ainda gramadas e sem objeto.
func aplicar_expansoes(nivel: int) -> int:
	if not _rows_base.is_empty():
		rows = _rows_base.duplicate()                # parte sempre do mapa base: carregar um save de nivel menor desfaz a expansao
	var n: int = 0
	for e in expansoes:
		if int(e.nivel) > nivel:
			continue
		var r: Array = e.rect
		for y in range(int(r[1]), int(r[3]) + 1):
			for x in range(int(r[0]), int(r[2]) + 1):
				var c: Vector2i = Vector2i(x, y)
				if terreno(c) == "g" and objeto_em(c) == "":
					rows[y] = String(rows[y]).substr(0, x) + "f" + String(rows[y]).substr(x + 1)
					n += 1
	return n

func canteiros_extra(nivel: int) -> int:
	var n: int = 0
	for e in expansoes:
		if int(e.nivel) <= nivel:
			n += (int(e.rect[2]) - int(e.rect[0]) + 1) * (int(e.rect[3]) - int(e.rect[1]) + 1)
	return n

func terreno(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.x >= w or c.y >= h:
		return ""
	return String(rows[c.y]).substr(c.x, 1)

## Acabamento visual de caminho; nunca transforma solo cultivavel em pavimento.
func material_terreno(c: Vector2i) -> String:
	if terreno(c) != "p":
		return terreno(c)
	return String(_superficie_em.get(c, "caminho"))

func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < w and c.y < h

## Bloqueio da célula na fazenda: água, objeto ou fora do mapa. (Não considera cultivos: plantas não bloqueiam.)
func bloqueada(c: Vector2i) -> bool:
	if not dentro(c):
		return true
	if terreno(c) == "w":
		return true
	return objeto_em(c) != ""

## Objeto condicional (ex.: reservatorio) so conta quando a condicao vale; sem cond_fn ele esta ausente.
func ativo(id: String) -> bool:
	if not _cond_de.has(id):
		return true
	return cond_fn.is_valid() and bool(cond_fn.call(String(_cond_de[id])))

func objeto_em(c: Vector2i) -> String:
	var id: String = String(_block.get(c, ""))
	return id if id != "" and ativo(id) else ""

func gatilho(c: Vector2i) -> Dictionary:
	for o in objects:
		if not ativo(String(o.id)):
			continue
		for g in o.get("gatilhos", []):
			if Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy)) == c:
				var r: Dictionary = {"obj": o.id, "tipo": g.tipo, "texto": String(g.get("texto", ""))}
				if g.has("servico"):
					r["servico"] = String(g.servico)
				return r
	return {}

## Dados da sala por id: "casa" = interior original; outros ids vem de `salas` (MM12-1).
func sala_dados(loc: String) -> Dictionary:
	if loc == "casa":
		return interior
	return salas.get(loc, {})

func eh_sala(loc: String) -> bool:
	return loc == "casa" or salas.has(loc)

## Sala interior: terreno 'f' = piso livre, '#' parede, objetos com bloqueio próprio.
func sala_bloqueada(c: Vector2i, loc: String = "casa") -> bool:
	var sd: Dictionary = sala_dados(loc)
	if sd.is_empty():
		return true
	var iw: int = int(sd.w)
	var ih: int = int(sd.h)
	if c.x < 0 or c.y < 0 or c.x >= iw or c.y >= ih:
		return true
	if String(sd.rows[c.y]).substr(c.x, 1) == "#":
		return true
	for o in sd.objetos:
		for b in o.bloqueia:
			if Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1])) == c:
				return true
	return false

func sala_saida(c: Vector2i, loc: String = "casa") -> bool:
	for q in sala_dados(loc).get("saida", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## Balcao de atendimento (catalogo) da sala: celulas bloqueadas que o jogador interage de frente.
func sala_balcao(c: Vector2i, loc: String) -> bool:
	for q in sala_dados(loc).get("balcao", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## Celulas do balcao diante da atendente: interagir ali e conversar com ela (o resto do balcao abre o catalogo).
func sala_encomendas(c: Vector2i, loc: String) -> bool:
	for q in sala_dados(loc).get("encomendas", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

func sala_conversar(c: Vector2i, loc: String) -> bool:
	for q in sala_dados(loc).get("conversar", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## Micro-historia da sala (MM12-ID): objetos com `leituras` [{cells, texto}] mostram um texto curto ao serem observados de frente. "" = nada a ler.
func sala_leitura(c: Vector2i, loc: String) -> String:
	for l in sala_dados(loc).get("leituras", []):
		for q in l.cells:
			if Vector2i(int(q[0]), int(q[1])) == c:
				return String(l.texto)
	return ""

## Horario de funcionamento (minutos do dia): sem `abre` a sala esta sempre aberta.
func sala_aberta(loc: String, minuto: float) -> bool:
	var sd: Dictionary = sala_dados(loc)
	return minuto >= float(sd.get("abre", 0)) and minuto < float(sd.get("fecha", 100000))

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
			if String(o.tipo) in ["flor", "flor2", "girassol"]:
				_flores[Vector2i(int(o.x), int(o.y))] = String(o.id)
	return String(_flores.get(c, ""))
var _flores: Dictionary = {}

## Arvore frutifera (tipo "pomar") cujo TRONCO esta na celula: devolve o id ou "". O tronco bloqueia; colhe-se de frente.
func fruta_em(c: Vector2i) -> String:
	if _frutas.is_empty():
		for o in objects:
			if String(o.tipo) == "pomar":
				_frutas[Vector2i(int(o.x), int(o.y))] = String(o.id)
	return String(_frutas.get(c, ""))
var _frutas: Dictionary = {}
