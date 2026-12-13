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
