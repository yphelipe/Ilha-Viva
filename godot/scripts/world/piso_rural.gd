extends RefCounted
## O mesmo atlas PixelLab desenha as margens e o miolo. A camada assada
## distingue o caminho batido da argila cultivável antes da primeira enxadada.
const Art = preload("res://scripts/art.gd")
var atlas := {}

func tile(chave: String, roca: bool, inversao: int) -> Image:
	var id := "%s/%s/%s" % [chave, int(roca), inversao]
	if atlas.has(id):
		return atlas[id]
	var tex := Art.tex("terrain/grass_dirt/"+chave)
	if tex == null:
		return null
	var im: Image = tex.get_image().duplicate()
	im.convert(Image.FORMAT_RGBA8)
	# Preserva pixel a pixel a grama, as transições de silhueta e o relevo
	# desenhado. O pousio é ocre. O barro escuro indica que a enxada já passou.
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x,y)
			if c.r <= c.g:
				continue
			var peso := smoothstep(0.0, 0.09, c.r - c.g)
			var terra := Color(c.r + 0.113, c.g + 0.148, c.b + 0.027, c.a)
			if not roca:
				terra = Color(c.r + 0.205, c.g + 0.159, c.b + 0.083, c.a)
			im.set_pixel(x,y,c.lerp(terra,peso).clamp())
	if inversao & 1:
		im.flip_x()
	if inversao & 2:
		im.flip_y()
	atlas[id] = im
	return im

## Aproveitar o contorno irregular da trilha rural sem pintar quadrados de
## grama sobre a vegetação sazonal. Não alterar o atlas compartilhado.
func leito(chave: String) -> Image:
	var id := "leito/" + chave
	if not atlas.has(id):
		var origem := tile(chave, false, 0)
		if origem == null:
			return null
		var recorte: Image = origem.duplicate()
		for y in recorte.get_height():
			for x in recorte.get_width():
				var c := recorte.get_pixel(x, y)
				if c.g >= c.r:
					recorte.set_pixel(x, y, Color.TRANSPARENT)
		atlas[id] = recorte
	return atlas[id]

## Terra ainda não lavrada. A relva clara do gerador cede lugar à grama
## sazonal da fazenda. Só a areia e os torrões recebem a luz do chão.
func pousio(chave: String, giro: int) -> Image:
	var id := "pousio/%s/%d" % [chave, giro]
	if atlas.has(id):
		return atlas[id]
	var tex := Art.tex("terrain/pousio_m09/" + chave)
	if tex == null:
		return null
	var im: Image = tex.get_image().duplicate()
	im.convert(Image.FORMAT_RGBA8)
	# No contorno, alternar a franja desta leira com recortes da
	# trilha de capim. Inverter só ao longo da borda mantém o lado
	# cultivável e os centros sempre no lugar.
	var recorte: Image
	var recuo := Vector2i.ZERO
	if chave != "uuuu" and giro & 4:
		recorte = Art.tex("terrain/grass_dirt/" + chave).get_image()
		# Alternar os dois perfis do talude sem mover os centros.
		match chave:
			"lluu": recuo = Vector2i.UP
			"uull": recuo = Vector2i.DOWN
			"lulu": recuo = Vector2i.LEFT
			"ulul": recuo = Vector2i.RIGHT
		recuo *= 2 if giro & 8 else 1
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var terra := smoothstep(0.0, 0.105, c.r - c.g)
			if recorte != null:
				var borda := recorte.get_pixelv((Vector2i(x,y) + recuo).clamp(Vector2i.ZERO, im.get_size() - Vector2i.ONE))
				if borda.g >= borda.r:
					terra = 0.0
			# Argila clara, com menos amarelo que o caminho e as folhas
			# de outono. A sombra fria vem só na terra ainda sem sulcos.
			im.set_pixel(x, y, c * Color(0.797, 0.838, 1.12, terra))
	if giro & 1:
		im.flip_x()
	if giro & 2:
		im.flip_y()
	atlas[id] = im
	return im
