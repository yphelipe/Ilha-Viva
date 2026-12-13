extends RefCounted
## Acabamento da entrada sobre as trilhas existentes. A horta, a passagem na
## cerca e os acessos continuam definidos exclusivamente pelo layout.
const Art = preload("res://scripts/art.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const Materiais = preload("res://scripts/world/materiais_terreno.gd")
const T := 16
const AREA := Rect2i(4, 7, 15, 4)
const PORTA := Vector2i(7, 7)
const ORIGEM := AREA.position * T - Vector2i(8, 8)
const CAPACHO := Rect2i(108, 176, 41, 16)

static func montar(terreno: Node2D, lay: Object, materiais: Dictionary = {}) -> void:
	if terreno.has_node("Quintal") or lay.gatilho(PORTA).get("tipo") != "entrar_casa":
		return
	var tamanho := (AREA.size + Vector2i.ONE) * T
	var piso := Image.create(tamanho.x, tamanho.y, false, Image.FORMAT_RGBA8)
	_assentar(piso, lay, (materiais if not materiais.is_empty() else Materiais.carregar()).get("praca", {}))
	_soleira(piso)
	var quintal := Sprite2D.new()
	quintal.name = "Quintal"
	quintal.centered = false
	quintal.position = ORIGEM
	quintal.texture = ImageTexture.create_from_image(piso)
	quintal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	quintal.use_parent_material = true
	terreno.add_child(quintal)

## Exigir o trecho inteiro livre evita sugerir passagem por um obstáculo.
static func _faixa(lay: Object, pedras: Dictionary, trecho: Rect2i) -> bool:
	var faixa := {}
	for y in range(trecho.position.y, trecho.end.y):
		for x in range(trecho.position.x, trecho.end.x):
			var c := Vector2i(x, y)
			if lay.material_terreno(c) != "caminho" or lay.bloqueada(c):
				return false
			faixa[c] = true
	pedras.merge(faixa)
	return true

static func _assentar(piso: Image, lay: Object, pedras: Dictionary) -> void:
	if pedras.is_empty():
		return
	# Um cotovelo da porta à remessa e uma faixa de serviço na lateral.
	var piso_de_pedra := {}
	if _faixa(lay, piso_de_pedra, Rect2i(PORTA, Vector2i(2, 3))):
		if lay.gatilho(Vector2i(4, 10)).get("tipo") == "remessa":
			_faixa(lay, piso_de_pedra, Rect2i(4, 10, 5, 1))
	var composteira := Vector2i(14, 8)
	if lay.gatilho(composteira).get("tipo") == "composteira" and lay.gatilho(Vector2i(18, 7)).get("tipo") == "galinheiro":
		_faixa(lay, piso_de_pedra, Rect2i(composteira, Vector2i(5, 1)))
	# Uma pedra de transição em cada curva, sem tapar a bifurcação.
	for c in [Vector2i(6,10),Vector2i(9,9),Vector2i(10,9),Vector2i(13,8),Vector2i(17,9),Vector2i(18,9),Vector2i(18,10)]:
		_faixa(lay, piso_de_pedra, Rect2i(c, Vector2i.ONE))
	# Mesma ordem dos quatro cantos do terreno em grade dupla.
	for y in range(AREA.position.y, AREA.end.y + 1):
		for x in range(AREA.position.x, AREA.end.x + 1):
			var v := Vector2i(x, y)
			var chave := ""
			for c in [v - Vector2i.ONE, v + Vector2i.UP, v + Vector2i.LEFT, v]:
				chave += "u" if piso_de_pedra.has(c) else "l"
			if chave != "llll":
				piso.blend_rect(pedras[chave], Rect2i(0, 0, T, T), (v - AREA.position) * T)

static func _soleira(piso: Image) -> void:
	# A trama é a mesma vista ao entrar na casa. O fundo plano entre as
	# franjas sai por chave de cor, preservando o contorno do capacho.
	var interior := Art.tex("sprites/interior_casa_d")
	var fachada := Art.tex("sprites/casa_d")
	if interior == null or fachada == null:
		return
	var sala := interior.get_image()
	var fundo := sala.get_pixel(0, CAPACHO.position.y).to_rgba32()
	var capacho := Materiais.recortar(sala.get_region(CAPACHO), {fundo: true})
	# Alinhar com a última linha visível, acima da margem vazia da fachada.
	var centro := (PORTA + Vector2i.ONE) * T
	centro.y += Apoio.linha(fachada) - fachada.get_height()
	var destino := centro - ORIGEM - Vector2i(CAPACHO.size.x >> 1, 0)
	piso.blend_rect(capacho, Rect2i(Vector2i.ZERO, CAPACHO.size), destino)
