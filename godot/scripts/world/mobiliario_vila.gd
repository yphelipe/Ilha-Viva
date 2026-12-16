extends RefCounted
## Peças frontais montadas na escala nativa com regiões dos sprites PixelLab.
## Texturas compartilhadas entre os mapas. A montagem nunca altera os originais.
const Art = preload("res://scripts/art.gd")
const LOJA = "sprites/mercearia_f5"
const MOSTRUARIO = "sprites/interior_mercearia_f1"
const OFICINA = "sprites/oficina_f1"
const POCO = "sprites/poco_f1"
static var _cache := {}

static func textura(tipo: String) -> Texture2D:
	if tipo not in ["poco","mesa_feira"]:
		push_error("Montagem desconhecida " + tipo)
		return null
	if not _cache.has(tipo):
		var im := _barraca() if tipo == "mesa_feira" else _poco()
		_cache[tipo] = ImageTexture.create_from_image(im)
	return _cache[tipo]

static func _fonte(id: String) -> Image:
	var im := Art.tex(id).get_image()
	if im.is_compressed():
		im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	return im

## Os interiores têm fundo uniforme atrás da prateleira e da bancada.
## Chave de transparência tirada da própria região, sem criar novas cores.
static func _item(dst: Image, src: Image, rect: Rect2i, p: Vector2i, chaves: Array[Color]) -> void:
	var parte := src.get_region(rect)
	for y in parte.get_height():
		for x in parte.get_width():
			if parte.get_pixel(x,y) in chaves:
				parte.set_pixel(x,y, Color.TRANSPARENT)
	dst.blend_rect(parte, Rect2i(Vector2i.ZERO,rect.size),p)

static func _barraca() -> Image:
	var out := Image.create(42,40,false,Image.FORMAT_RGBA8)
	var loja := _fonte(LOJA)
	var itens := _fonte(MOSTRUARIO)
	var oficina := _fonte(OFICINA)
	# Esteios, travessa e toldo listrado da rua do mercado.
	for x in [4,33]:
		out.blit_rect(loja,Rect2i(59,69,6,19),Vector2i(x,7))
	out.blit_rect(loja,Rect2i(4,44,37,5),Vector2i(2,0))   # lote 20: viga do beiral (antes y=19)
	out.blit_rect(loja,Rect2i(33,45,2,4),Vector2i(38,0))
	# Sete gomos de lona, encaixados nas costuras.
	for i in 7:
		var u: int = [11,18,25,32,39,46,54][i]
		out.blit_rect(loja,Rect2i(u,69,6,8),Vector2i(6*i,4))
	out.blit_rect(loja,Rect2i(13,68,42,1),Vector2i(0,3))
	# Bancada e mercadorias. Pés inteiros e vãos transparentes.
	var vao := oficina.get_pixel(25,78)
	_item(out,oficina,Rect2i(15,68,39,17),Vector2i(2,23),[vao])
	for x in [7,33]:
		out.blit_rect(loja,Rect2i(13,68,3,1),Vector2i(x,39))
	var parede: Array[Color] = [itens.get_pixel(65,39), itens.get_pixel(81,44)]
	_item(out,itens,Rect2i(40,39,10,11),Vector2i(5,14),parede)
	_item(out,itens,Rect2i(68,42,16,8),Vector2i(15,17),parede)
	_item(out,itens,Rect2i(111,43,8,7),Vector2i(31,18),parede)
	return out

static func _poco() -> Image:
	var out := Image.create(33,38,false,Image.FORMAT_RGBA8)
	var poco := _fonte(POCO)
	var loja := _fonte(LOJA)
	var oficina := _fonte(OFICINA)
	# Anel, armação e poço escuro. O rodapé de grama não acompanha a alvenaria.
	out.blit_rect(poco,Rect2i(6,19,21,11),Vector2i(6,20))
	out.blit_rect(poco,Rect2i(7,30,18,6),Vector2i(7,31))
	for x in [8,20]:
		for y in range(15,20):
			out.blit_rect(poco,Rect2i(x,19,4,1),Vector2i(x,y))
	out.blit_rect(poco,Rect2i(8,36,16,1),Vector2i(8,37))
	# Telhas da oficina e cumeeira da loja com os beirais nas extremidades.
	out.blit_rect(loja,Rect2i(4,44,29,5),Vector2i(2,0))   # lote 20: viga do beiral na mercearia de telhado de quatro aguas (antes y=19)
	out.blit_rect(loja,Rect2i(33,45,1,4),Vector2i(30,1))
	out.blit_rect(oficina,Rect2i(80,27,28,10),Vector2i(2,4))
	for x in [1,30]:
		out.blit_rect(loja,Rect2i(7,72,1,9),Vector2i(x,4))
	out.blit_rect(loja,Rect2i(15,67,24,2),Vector2i(4,14))
	out.blit_rect(loja,Rect2i(13,68,14,1),Vector2i(9,37))
	return out
