extends Node2D
## Uma textura pequena sob o solo. Não repinta o atlas da ilha a cada toque.
const Piso = preload("res://scripts/sim/passagens_roca.gd")
const PisoRural = preload("res://scripts/world/piso_rural.gd")
const T := 16
const RECORTE := Rect2i(3, 10, 16, 8)
const VIZINHOS := [Vector2i.ONE, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.ZERO]
var _anterior := []
var _tiles := {}
var _terra := PisoRural.new()
var _assentadas := {}
var _imagem: Image
var _transicao := {}
var _textura: ImageTexture

func montar(materiais: Dictionary) -> void:
	name = "PassagensRoca"
	position = Vector2(RECORTE.position * T)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	use_parent_material = true
	_tiles = materiais.get("praca", {})
	_imagem = Image.create(RECORTE.size.x * T, RECORTE.size.y * T, false, Image.FORMAT_RGBA8)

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
		if pontos_ativos.has(topo):
			# A rua recua uma casa junto do segundo corredor (x=12).
			_ligar(lay, pontos_ativos, topo, Vector2i.UP, 2)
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
		var alvo := c if lay.terreno(c) == "p" else c + direcao
		if lay.terreno(alvo) == "p" and not lay.bloqueada(alvo) and lay.gatilho(alvo).is_empty():
			for v in trecho:
				atuais[v] = true
			return

# Nas ligações externas, o primeiro trecho ainda tem algumas pedras.
# No segundo aparece apenas terra batida. Nunca adicionar laje onde o
# jogador escolheu plantar, inclusive na diagonal da passagem.
static func _com_pedra(c: Vector2i) -> bool:
	return Piso.AREA.grow(1).has_point(c)

func _pedra_gasta(id: String) -> Image:
	if not _transicao.has(id):
		var im: Image = _tiles[id].duplicate()
		for y in T:
			for x in T:
				var cor := im.get_pixel(x, y)
				# O atlas da praça já limita o alfa a 0,64. Na argila clara
				# manter a sombra das juntas e destacar as faces na chuva,
				# deixando terra visível até sob a pedra mais clara.
				cor.a = minf(0.84, cor.a * lerpf(0.22, 1.30, smoothstep(0.32, 0.48, cor.v)))
				im.set_pixel(x, y, cor)
		_transicao[id] = im
	return _transicao[id]

func _vertice(v: Vector2i, ativas: Dictionary, lay: Object) -> void:
	var pedra := ""
	var terra := ""
	var ligacao := false
	for d in VIZINHOS:
		var c: Vector2i = v - d
		var ativa := ativas.has(c)
		ligacao = ligacao or (ativa and not Piso.AREA.has_point(c))
		pedra += "u" if ativa and _com_pedra(c) else "l"
		terra += "u" if ativa or lay.terreno(c) == "p" else "l"
	var canto := (v - RECORTE.position) * T - Vector2i(8, 8)
	var r := Rect2i(canto, Vector2i(T, T)).intersection(Rect2i(Vector2i.ZERO, _imagem.get_size()))
	if r.has_area():
		_imagem.fill_rect(r, Color(0,0,0,0))
	var leito: Image = _terra.leito(terra) if ligacao else null
	for d in VIZINHOS:
		var c: Vector2i = v - d
		if not ativas.has(c):
			continue
		var q: Vector2i = (Vector2i.ONE - d) * 8
		var fonte := Rect2i(q, Vector2i(8, 8))
		var externa := not Piso.AREA.has_point(c)
		if externa and leito != null:
			_imagem.blend_rect(leito, fonte, canto + q)
		if _com_pedra(c):
			_imagem.blend_rect(_pedra_gasta(pedra), fonte, canto + q)

func sincronizar(s: Object) -> void:
	var linhas := Piso.ler(s)
	var chave := linhas + [s.prog.nivel_mel("irrigacao")]
	if chave == _anterior or _tiles.is_empty():
		return
	_anterior = chave
	var ativas := pontos(linhas, s.lay)
	visible = not ativas.is_empty()
	# A grade dupla não se sobrepõe. Refazer só os quatro vértices de
	# cada alteração, inclusive as ligações perdidas e a última pedra.
	var vertices := {}
	for grupo in [_assentadas, ativas]:
		for c: Vector2i in grupo:
			if ativas.has(c) != _assentadas.has(c):
				for d in VIZINHOS:
					vertices[c + d] = true
	_assentadas = ativas
	if vertices.is_empty():
		return
	for v: Vector2i in vertices:
		_vertice(v, ativas, s.lay)
	if _textura == null:
		_textura = ImageTexture.create_from_image(_imagem)
	else:
		_textura.update(_imagem)
	queue_redraw()

func _draw() -> void:
	# O shader do terreno combina iluminação e estação a cada fragmento.
	# Desenhar apenas as faixas ocupadas, conservando a posição das juntas.
	if _textura == null:
		return
	for y in range(RECORTE.position.y, RECORTE.end.y):
		var inicio := -1
		for x in range(RECORTE.position.x, RECORTE.end.x + 1):
			if x < RECORTE.end.x and _assentadas.has(Vector2i(x,y)):
				if inicio < 0:
					inicio = x
			elif inicio >= 0:
				var faixa := Rect2((Vector2i(inicio,y)-RECORTE.position)*T, Vector2i(x-inicio,1)*T)
				draw_texture_rect_region(_textura, faixa, faixa)
				inicio = -1
