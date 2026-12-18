extends RefCounted
## Biblioteca de clips do próprio PixelLab, gerada do manifesto. Não consulta
## o filesystem a cada frame; não supõe que a numeração comece em zero.
const Art = preload("res://scripts/art.gd")
const CAMINHO := "res://data/catalogo_animacoes.json"
const DIRS := {"baixo": "south", "cima": "north", "esq": "west", "dir": "east"}
static var _dados: Dictionary = {}
static var _lido: bool = false

static func dados() -> Dictionary:
	if not _lido:
		_lido = true
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		if d is Dictionary and d.get("schema") == 1 and d.get("atores") is Dictionary:
			_dados = d.atores
		else:
			push_error("Catálogo de animações inválido ou ausente")
	return _dados

static func ator(id: String) -> Dictionary:
	return dados().get(id, {})

static func direcao(id: String, facing: String) -> String:
	var d: String = String(DIRS.get(facing, facing))
	var base: String = String(ator(id).get("lado_base", ""))
	return base if base != "" and d in ["east", "west"] else d

static func espelha(id: String, facing: String) -> bool:
	var d: String = String(DIRS.get(facing, facing))
	var base: String = String(ator(id).get("lado_base", ""))
	return base != "" and d in ["east", "west"] and d != base

# O catálogo é imutável durante a partida. Duração, fase e quadro
# consultam a mesma direção várias vezes por atualização.
static var _clips := {}
static var _repousos := {}

static func clip(id: String, estado: String, facing: String) -> Dictionary:
	if estado == "":
		return {}
	var chave := id + "/" + estado + "/" + facing
	if _clips.has(chave): return _clips[chave]
	var d: String = direcao(id, facing)
	var clips: Dictionary = ator(id).get("clips", {})
	for nome in [estado + "_v2", estado]:
		var c: Dictionary = clips.get(nome, {})
		var frames: Array = c.get("direcoes", {}).get(d, [])
		if not frames.is_empty():
			var dados_clip := {"frames": frames, "fps": float(c.fps), "loop": bool(c.loop), "modo": String(c.modo)}
			dados_clip.make_read_only()
			_clips[chave] = dados_clip
			return dados_clip
	return {}

static func quadros(id: String, estado: String, facing: String) -> Array:
	return clip(id, estado, facing).get("frames", [])

static func duracao(id: String, estado: String, facing: String) -> float:
	var c: Dictionary = clip(id, estado, facing)
	if c.is_empty():
		return 0.0
	return float(c.frames.size()) / float(c.fps)

static func repouso(id: String, facing: String) -> Texture2D:
	var chave := id + "/" + facing
	if not _repousos.has(chave):
		_repousos[chave] = String(ator(id).get("idle", {}).get(direcao(id, facing), ""))
	var k: String = _repousos[chave]
	return Art.tex(k) if k != "" else null

static func por_indice(id: String, estado: String, facing: String, indice: int) -> Texture2D:
	var fs: Array = quadros(id, estado, facing)
	if indice < 0 or fs.is_empty():
		return repouso(id, facing)
	return Art.tex(String(fs[mini(indice, fs.size() - 1)]))

static func por_tempo(id: String, estado: String, facing: String, t: float) -> Texture2D:
	var c: Dictionary = clip(id, estado, facing)
	if c.is_empty():
		return repouso(id, facing)
	var fs: Array = c.frames
	var i: int = floori(maxf(t, 0.0) * float(c.fps))
	i = i % fs.size() if bool(c.loop) else mini(i, fs.size() - 1)
	return Art.tex(String(fs[i]))
