extends Sprite2D
## Uma textura pequena sob o solo. Não repinta o atlas da ilha a cada toque.
const Piso = preload("res://scripts/sim/passagens_roca.gd")
const Art = preload("res://scripts/art.gd")
const T := 16
const RECORTE := Rect2i(3, 10, 16, 8)
const VIZINHOS := [Vector2i.ONE, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.ZERO]
var _anterior := []
var _tiles := {}
var _terra: Image
var _textura: ImageTexture

func montar(materiais: Dictionary) -> void:
	name = "PassagensRoca"
	position = Vector2(RECORTE.position * T)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	use_parent_material = true
	centered = false
	_tiles = materiais.get("praca", {})
	_terra = Art.tex("terrain/grass_dirt/uuuu").get_image()
	_terra.convert(Image.FORMAT_RGBA8)

static func pontos(linhas: Array, lay: Object) -> Dictionary:
	var pontos_ativos := {}
	for y in Piso.LINHAS:
		for x in Piso.COLUNAS:
			if int(linhas[y]) & (1 << x):
				pontos_ativos[Piso.AREA.position + Vector2i(x, y)] = true
	# O corredor norte encontra o terreiro. Os braços laterais levam à
	# remessa e à lagoa. O extremo sul permanece livre em frente à cerca.
	for x in Piso.COLUNAS:
		var topo := Piso.AREA.position + Vector2i(x, 0)
		if pontos_ativos.has(topo) and lay.terreno(topo + Vector2i(0,-2)) == "p":
			_ligar(lay, pontos_ativos, topo, Vector2i.UP, 1)
	for y in Piso.LINHAS:
		var inicio := Piso.AREA.position + Vector2i(0, y)
		for lado in [Vector2i.LEFT, Vector2i.RIGHT]:
			var ponta: Vector2i = inicio if lado == Vector2i.LEFT else inicio + Vector2i(9, 0)
			if pontos_ativos.has(ponta) and pontos_ativos.has(ponta - lado):
				_ligar(lay, pontos_ativos, ponta, lado, 3)
	return pontos_ativos

static func _ligar(lay: Object, atuais: Dictionary, origem: Vector2i, direcao: Vector2i, limite: int) -> void:
	var trecho := []
	for i in range(1, limite+1):
		var c := origem + direcao * i
		if not RECORTE.has_point(c) or lay.bloqueada(c) or lay.terreno(c) not in ["p","g"] or not lay.gatilho(c).is_empty():
			return
		trecho.append(c)
		if lay.terreno(c) == "p" or lay.terreno(c + direcao) == "p":
			for v in trecho:
				atuais[v] = true
			return

func sincronizar(s: Object) -> void:
	var linhas := Piso.ler(s)
	var chave := linhas + [s.prog.nivel_mel("irrigacao")]
	if chave == _anterior or _tiles.is_empty():
		return
	_anterior = chave
	var ativas := pontos(linhas, s.lay)
	visible = not ativas.is_empty()
	if not visible:
		return
	var im := Image.create(RECORTE.size.x * T, RECORTE.size.y * T, false, Image.FORMAT_RGBA8)
	var vertices := {}
	for c: Vector2i in ativas:
		if s.lay.terreno(c) == "g":
			im.blit_rect(_terra, Rect2i(0, 0, T, T), (c - RECORTE.position) * T)
		for d in VIZINHOS:
			vertices[c + d] = true
	# Recortar por quadrante garante que nenhum pixel de pedra invade
	# a célula vizinha ao lavrar, mesmo nas diagonais.
	for v: Vector2i in vertices:
		var id := ""
		for d in VIZINHOS:
			id += "u" if ativas.has(v - d) else "l"
		var canto := (v - RECORTE.position) * T - Vector2i(8, 8)
		for d in VIZINHOS:
			if not ativas.has(v - d):
				continue
			var q: Vector2i = (Vector2i.ONE - d) * 8
			im.blend_rect(_tiles[id], Rect2i(q, Vector2i(8, 8)), canto + q)
	if _textura == null:
		_textura = ImageTexture.create_from_image(im)
		texture = _textura
	else:
		_textura.update(im)
