extends RefCounted
## MM13-T: compoe os tiles PixelLab de acabamento como camada por finalidade.
## Status pendente e deliberadamente INATIVO. Nao inventa uma textura substituta.
## O gate offline verifica o manifesto e o ledger antes de publicar uma familia.
const Art = preload("res://scripts/art.gd")
const CHAVES := ["llll","lllu","llul","lluu","lull","lulu","luul","luuu","ulll","ullu","ulul","uluu","uull","uulu","uuul","uuuu"]
const CLASSES := ["praca","servico"]

static func paleta(im: Image) -> Dictionary:
	var p: Dictionary = {}
	for y in range(im.get_height()):
		for x in range(im.get_width()):
			var c: Color = im.get_pixel(x,y)
			if c.a > 0.99:
				p[c.to_rgba32()] = true
	return p

## Remove somente cores opacas comprovadamente exclusivas da base inferior.
## A fonte PixelLab permanece intacta; a composicao nao gera arte nova.
static func recortar(im: Image, inferior: Dictionary) -> Image:
	var out: Image = im.duplicate()
	out.convert(Image.FORMAT_RGBA8)
	for y in range(out.get_height()):
		for x in range(out.get_width()):
			var c: Color = out.get_pixel(x,y)
			if inferior.has(c.to_rgba32()):
				out.set_pixel(x,y,Color(0,0,0,0))
	return out

## A terra real aparece nas juntas e entre as pedras do largo. Usar a mesma
## regra nos 16 recortes evita linhas no encontro dos tiles. Só no preparo
## do material, antes de assar o mapa, sem filtro na cena ou nos personagens.
static func _assentar_pedra(tile: Image) -> void:
	for y in tile.get_height():
		for x in tile.get_width():
			var cor := tile.get_pixel(x,y)
			# O atlas original transita para grama, mas o largo termina na terra.
			# Retirar também os verdes intermediários que não existem em llll.
			if cor.g > maxf(cor.r,cor.b) + 0.035:
				tile.set_pixel(x,y,Color.TRANSPARENT)
			elif cor.a > 0.0:
				# A junta escura recebe mais terra que a face da pedra.
				cor.a *= lerpf(0.36, 0.64, smoothstep(0.28, 0.50, cor.v))
				tile.set_pixel(x,y,cor)

static func carregar() -> Dictionary:
	var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/materiais_terreno.json"))
	if not cfg is Dictionary:
		push_error("Materiais de terreno: configuracao invalida")
		return {}
	var familias: Dictionary = cfg.get("familias",{})
	var saida: Dictionary = {}
	for classe in CLASSES:
		var spec: Dictionary = familias.get(classe,{})
		if String(spec.get("status","")) == "pendente":
			continue
		if String(spec.get("status","")) != "candidato_em_cena":
			push_error("Material de terreno sem status valido: " + classe)
			continue
		var id: String = String(spec.get("tileset",""))
		if not id.begins_with(classe + "_") or not id.is_valid_identifier():
			push_error("Material de terreno com id invalido: " + id)
			continue
		var imagens: Dictionary = {}
		for k in CHAVES:
			var tx: Texture2D = Art.tex("terrain/%s/%s" % [id,k])
			if tx == null or tx.get_width() != 16 or tx.get_height() != 16:
				push_error("Familia de terreno incompleta/invalida: %s/%s" % [id,k])
				break
			var im: Image = tx.get_image()
			im.convert(Image.FORMAT_RGBA8)
			imagens[k] = im
		if imagens.size() != CHAVES.size():
			continue
		var baixo: Dictionary = paleta(imagens["llll"])
		var alto: Dictionary = paleta(imagens["uuuu"])
		var conflito: bool = baixo.is_empty() or alto.is_empty()
		for cor in alto:
			if baixo.has(cor):
				conflito = true
		if conflito:
			push_error("Material de terreno com paletas inferior/superior ambiguas: " + id)
			continue
		var recortes: Dictionary = {}
		for k in CHAVES:
			recortes[k] = recortar(imagens[k],baixo)
			if id == "praca_f1":
				_assentar_pedra(recortes[k])
		saida[classe] = recortes
	return saida
