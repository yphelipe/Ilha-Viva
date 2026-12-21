extends Control
## Janela local do guia. Só lê a cartografia e o desvio já calculado pela
## simulação. Não constrói outro mundo nem procura rotas a cada quadro.
const Mapa = preload("res://scripts/ui/mapa_ilha.gd")
const Guia = preload("res://scripts/sim/guia_mundo.gd")
const Art = preload("res://scripts/art.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const ESCALA := 3
const AREA := Vector2i(30, 14)
const BORDA := Vector2(8, 8)
var terreno: Texture2D
var recorte := Rect2()
var caminho := PackedVector2Array()
var chegada := false
var marcos: Array = []
var celula := Vector2i(-1, -1)
var _origem := Vector2i.ZERO
var _destino := ""
var _marca := Vector2i.ZERO
var _dia := -1
var _caderno := ""
var _indicacao := ""
var _desvio := 0

func _init() -> void:
	size = Vector2(AREA * ESCALA)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true

func _tela(c: Vector2i) -> Vector2:
	return (Vector2(c - _origem) + Vector2(0.5, 0.5)) * ESCALA

func atualizar(s: Object, solo: Texture2D, indicacao: String) -> void:
	var pe: Vector2i = s.celula()
	var guia: Guia = s.guia
	var desvio := hash(guia.desvio)
	if pe == celula and terreno == solo and _destino == guia.destino and _marca == guia.marca \
			and _dia == s.day and _indicacao == indicacao and _desvio == desvio and _caderno == guia.caderno:
		return
	celula = pe
	terreno = solo
	_destino = guia.destino
	_marca = guia.marca
	_dia = s.day
	_caderno = guia.caderno
	_indicacao = indicacao
	_desvio = desvio
	# Uma fileira a mais ao norte deixa a cumeeira visível junto à varanda.
	_origem = (pe - AREA / 2 + Vector2i.UP).clamp(Vector2i.ZERO, Vector2i(s.lay.w, s.lay.h) - AREA)
	recorte = Rect2(Vector2(_origem), Vector2(AREA))
	_marcos(s)
	_rota(s, guia)
	queue_redraw()

func _marcos(s: Object) -> void:
	marcos.clear()
	var busca := recorte.grow(12.0)
	for o in s.lay.objects:
		if not busca.has_point(Vector2(o.x, o.y)) or (not Mapa.FACHADAS.has(o.tipo) and not Mapa.ANEXOS.has(o.tipo)) or not s.lay.ativo(o.id):
			continue
		if not Mapa.World.SPRITES.has(o.tipo):
			continue
		var ficha: Dictionary = Mapa.World.SPRITES[o.tipo]
		var tex := Mapa.World.textura_objeto(o, ficha)
		if tex == null:
			continue
		var tam := tex.get_size() / Defs.TILE
		var base := Mapa.posicao_mundo(o,ficha,tam)
		if recorte.intersects(Rect2(base, tam)):
			marcos.append([tex, Rect2(((base - recorte.position) * ESCALA).round(), (tam * ESCALA).round())])

func _rota(s: Object, guia: Guia) -> void:
	var c := celula
	caminho.clear()
	caminho.append(_tela(c))
	# Um morador pode fechar a primeira curva ou forçar uma volta. O segmento
	# inicial tem que concordar com a direção escrita pelo guia nesse instante.
	if guia.desvio.size() > 1 and guia.desvio[0] == c:
		for proxima in guia.desvio.slice(1):
			c = proxima
			caminho.append(_tela(c))
			if not recorte.has_point(Vector2(c)):
				break
	while recorte.has_point(Vector2(c)) and guia.distancias.get(c, -1) > 0:
		var proxima := c
		var corpos: Array = s._corpos_exteriores() if caminho.size() == 1 else []
		for d in Guia.RUMOS:
			if guia.distancias.get(c+d, -1) == guia.distancias[c]-1 and (corpos.is_empty() or guia._livre(s, c, c+d, corpos)):
				proxima = c+d
				break
		if proxima == c:
			break
		c = proxima
		caminho.append(_tela(c))
	chegada = guia.distancias.get(c, -1) == 0 and recorte.has_point(Vector2(c))

func _draw() -> void:
	if terreno == null:
		return
	draw_texture_rect_region(terreno, Rect2(Vector2.ZERO, size),
			Rect2(recorte.position * Defs.TILE, recorte.size * Defs.TILE))
	for marco in marcos:
		draw_texture_rect(marco[0], marco[1], false)
	if caminho.size() > 1:
		draw_polyline(caminho, Mapa.TINTA, 3.0)
		draw_polyline(caminho, Mapa.OURO, 1.0)
		if chegada:
			draw_circle(caminho[-1], 3.5, Mapa.TINTA)
			draw_circle(caminho[-1], 2.3, Mapa.OURO)
	draw_circle(caminho[0], 3.6, Mapa.TINTA)
	draw_circle(caminho[0], 2.5, Mapa.AZUL)
	draw_circle(caminho[0], 1.2, Color("134b64"))
