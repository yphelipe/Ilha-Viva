extends Node2D
## Cada vértice recebe dois índices Wang. Lavrado é a base contínua,
## molhado é a cobertura. Nenhum deles recompõe o chão da fazenda.
const Art = preload("res://scripts/art.gd")
const Materiais = preload("res://scripts/world/materiais_terreno.gd")
const T: int = preload("res://scripts/sim/defs.gd").TILE
const CANTOS := [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]
const TRANSICAO := 0.13
var vertices: Dictionary = {}
var _anterior: Dictionary = {}
var _partida := {}
var _juntas := {}
var _fase := 1.0
var _iniciado := false

# A mesma textura atende a roça inteira. Cada coluna guarda uma junta
# de 16 px. A primeira fila é seca e a segunda recebe a textura úmida.
static var _atlas: ImageTexture

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

static func _montar_atlas() -> ImageTexture:
	var atlas := Image.create(16 * T, 2 * T, false, Image.FORMAT_RGBA8)
	var barro := Art.tex("terrain/barro_m09/uuuu").get_image()
	for chave in range(1, 16):
		if chave in [6, 9]:
			continue # Diagonais usam dois cantos simples, sem ponte de terra.
		var terra := Art.tex("terrain/sulco_m09/" + Materiais.CHAVES[chave]).get_image()
		var perfil: Image
		var vertical := chave == 5 or chave == 10
		if vertical or chave in [3, 12]:
			var id := "lluu" if chave in [3, 5] else "uull"
			perfil = Art.tex("terrain/solo_molhado/" + id).get_image()
		for y in T:
			for x in T:
				var c := terra.get_pixel(x, y)
				if c.g >= c.r:
					continue # A relva opaca da amostra cede ao chão real.
				if perfil != null:
					var p := perfil.get_pixel(y, x) if vertical else perfil.get_pixel(x, y)
					if p.g >= p.r:
						continue
				# O torrão da rega acompanha o sulco, sem alargar o contorno.
				# Os pontos mais claros do barro retêm o reflexo da água.
				var gota := barro.get_pixel(y, x)
				var luz := smoothstep(0.19, 0.26, gota.g)
				var umido := (c * Color(0.68,0.71,0.82)).lerp(
					gota * Color(1.2,1.04,1.21 + luz * 0.66), 0.52)
				atlas.set_pixel(chave * T + x, y, c * Color(1.31,1.27,1.18))
				atlas.set_pixel(chave * T + x, y + T, umido)
	return ImageTexture.create_from_image(atlas)

static func mascaras(celulas: Dictionary) -> Dictionary:
	var saida := {}
	for c: Vector2i in celulas:
		for i in 4:
			var v: Vector2i = c + CANTOS[i]
			var bits: Vector2i = saida.get(v, Vector2i.ZERO)
			bits.x |= 1 << i
			if celulas[c]:
				bits.y |= 1 << i
			saida[v] = bits
	return saida

## Os cantos de dois canteiros em diagonal são independentes. No atlas,
## as variantes 6 e 9 fecham o vértice mesmo sem um vizinho lateral.
static func chave_canto(mascara: int, i: int) -> int:
	var bit := 1 << i
	if (mascara & bit) == 0:
		return 0
	return bit if mascara == 6 or mascara == 9 else mascara

func sincronizar(celulas: Dictionary) -> void:
	if _iniciado and celulas == _anterior:
		return
	# A malha guarda os comandos de desenho de cada junta. Na rega de
	# uma célula só suas quatro junções precisam de transição.
	for v: Vector2i in _partida:
		_juntas[v].queue_redraw()
	_partida.clear()
	var proximos := mascaras(celulas)
	for v: Vector2i in vertices:
		if not proximos.has(v):
			var antiga: Node2D = _juntas[v]
			antiga.hide()
			antiga.queue_free()
			_juntas.erase(v)
	for v: Vector2i in proximos:
		var anterior: Vector2i = vertices.get(v, Vector2i.ZERO)
		if anterior == proximos[v]:
			continue
		var junta: Node2D = _juntas.get(v)
		if junta == null:
			junta = Node2D.new()
			junta.position = Vector2(v * T) - Vector2.ONE * (T / 2.0)
			junta.draw.connect(_desenhar_junta.bind(v))
			add_child(junta)
		_juntas[v] = junta
		if _iniciado:
			_partida[v] = anterior
		junta.queue_redraw()
	_fase = 1.0 if _partida.is_empty() else 0.0
	_iniciado = true
	_anterior = celulas.duplicate()
	vertices = proximos

func atualizar(dt: float) -> void:
	if _fase >= 1.0:
		return
	_fase = minf(1.0, _fase + dt / TRANSICAO)
	for v: Vector2i in _partida:
		_juntas[v].queue_redraw()
	if _fase >= 1.0:
		_partida.clear()

func _quadrante(junta: Node2D, recorte: Rect2, chave: int, molhado: bool, peso := 1.0) -> void:
	var fonte := Rect2(recorte.position + Vector2(chave, int(molhado)) * T, recorte.size)
	junta.draw_texture_rect_region(_atlas, recorte, fonte, Color(1, 1, 1, peso))

func _desenhar_junta(v: Vector2i) -> void:
	if _atlas == null:
		_atlas = _montar_atlas()
	var junta: Node2D = _juntas[v]
	var t := smoothstep(0.0, 1.0, _fase)
	var bits: Vector2i = vertices[v]
	var antes: Vector2i = _partida.get(v, bits)
	if antes == bits and bits.x == 15 and bits.y in [0, 15]:
		_quadrante(junta, Rect2(0, 0, T, T), 15, bits.y == 15)
		return
	var tamanho := Vector2.ONE * (T / 2.0)
	for i in 4:
		var atual := chave_canto(bits.x, i)
		if atual == 0:
			continue
		var anterior := chave_canto(antes.x, i)
		var recorte := Rect2(Vector2(CANTOS[3 - i]) * tamanho, tamanho)
		var regado := bool(bits.y & (1 << i))
		var era_regado := bool(antes.y & (1 << i))
		var muda := t < 1.0 and (atual != anterior or regado != era_regado)
		if muda and anterior != 0:
			_quadrante(junta, recorte, anterior, era_regado)
		_quadrante(junta, recorte, atual, regado, t if muda else 1.0)
