extends RefCounted
## Central registry of original PixelLab portraits, native 64x64 display area.
## Missing expressions use the SAME character's neutral portrait; never another actor or placeholder.
const Art = preload("res://scripts/art.gd")
const Expressoes = preload("res://scripts/sim/expressoes.gd")
const CATALOGO := "res://data/retratos.json"
const QUADRO := 64
static var _dados: Dictionary = {}
static var _lido: bool = false

static func dados() -> Dictionary:
	if not _lido:
		_lido = true
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOGO))
		if d is Dictionary and d.get("schema") == 1 and d.get("atores") is Dictionary:
			_dados = d.atores
	return _dados

static func textura(ator: String, expressao: String = "neutro") -> Texture2D:
	if ator == "jogador" or not dados().has(ator):
		return null
	var variantes: Variant = dados().get(ator)
	if not variantes is Dictionary:
		return null
	var nome: String = expressao if Expressoes.valida(expressao) else "neutro"
	for chave in [nome, "neutro"]:
		var id: String = String(variantes.get(chave, ""))
		if id == "" or not Art.existe(id):
			continue
		var t: Texture2D = Art.tex(id)
		if t != null and t.get_width() <= QUADRO and t.get_height() <= QUADRO:
			return t
	return null

static func configurar(ret: TextureRect) -> void:
	ret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ret.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	ret.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ret.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ret.size = Vector2(QUADRO, QUADRO)
