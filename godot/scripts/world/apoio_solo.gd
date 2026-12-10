extends RefCounted
## Contato visual no mesmo plano da posição física. Sem levantar, reamostrar ou modificar PNGs.
## Ações com ferramentas usam a linha de apoio estável do rig de caminhada; o envelope
## da ferramenta pode passar abaixo do pé, portanto não é usado como âncora.
const A = preload("res://scripts/world/catalogo_animacoes.gd")
const Art = preload("res://scripts/art.gd")
static var _linhas: Dictionary = {}
static var _pads: Dictionary = {}

static func linha(tx: Texture2D) -> int:
	if tx == null:
		return 0
	var k: int = tx.get_instance_id()
	if _linhas.has(k):
		return int(_linhas[k])
	var im: Image = tx.get_image()
	if im == null or im.is_empty():
		return 0
	if im.is_compressed() and im.decompress() != OK:
		push_error("Não foi possível medir a linha de apoio")
		return 0
	var b: int = im.get_height()
	while b > 0:
		for x in range(im.get_width()):
			if im.get_pixel(x, b - 1).a > 0.1:
				_linhas[k] = b
				return b
		b -= 1
	_linhas[k] = 0
	return 0

static func deslocamento(tx: Texture2D) -> Vector2:
	if tx == null:
		return Vector2.ZERO
	return Vector2(-float(tx.get_width()) * 0.5, -float(linha(tx))).round()

static func pad_caminhada(id: String, dir: String) -> int:
	var k: String = id + "/" + dir
	if not _pads.has(k):
		var pads: Array[int] = []
		for key in A.quadros(id, "walk", dir):
			var t: Texture2D = Art.tex(String(key))
			var b: int = linha(t)
			if t != null and b > 0:
				pads.append(t.get_height() - b)
		pads.sort()
		_pads[k] = pads[pads.size() / 2] if not pads.is_empty() else 0
	return int(_pads[k])

static func deslocamento_acao(tx: Texture2D, id: String, dir: String) -> Vector2:
	if tx == null:
		return Vector2.ZERO
	return Vector2(-float(tx.get_width()) * 0.5, -float(tx.get_height() - pad_caminhada(id, dir))).round()
