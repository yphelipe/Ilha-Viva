extends RefCounted
## Encaixe em pixels inteiros do próprio recurso importado. Na padaria a
## chaminé termina abaixo da cumeeira, separada do banco. Na casa de mel o
## lanternim tem duas fiadas de venezianas para ventilar a sala de extração.
## Não alterar portas, máscaras de luz, apoios ou o arquivo de origem.
static var _encaixes := {}
static var _texturas := {}

static func montar(id: String, tx: Texture2D) -> Texture2D:
	if _texturas.has(id):
		return _texturas[id]
	if _encaixes.is_empty():
		_encaixes = JSON.parse_string(FileAccess.get_file_as_string("res://data/encaixes_fachadas.json"))
	var r: Array = _encaixes[id].fonte
	var p: Array = _encaixes[id].destino
	var fonte := tx.get_image()
	var img := fonte.duplicate() as Image
	img.blit_rect(fonte,Rect2i(r[0],r[1],r[2],r[3]),Vector2i(p[0],p[1]))
	_texturas[id] = ImageTexture.create_from_image(img)
	return _texturas[id]
