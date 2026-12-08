extends RefCounted
## Acesso único à arte. Toda textura vem de res://art/ (PixelLab, com linha no MANIFEST). Arte ausente NUNCA é substituída por placeholder silencioso:
## devolve null e registra em `faltando` (os testes e o CI reprovam se faltar algo que a cena pede).
static var _cache: Dictionary = {}
static var faltando: Array = []

static func tex(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]
	var p: String = "res://art/%s.png" % id
	var t: Texture2D = null
	if ResourceLoader.exists(p):
		t = load(p) as Texture2D
	if t == null and not faltando.has(id):
		faltando.append(id)
	_cache[id] = t
	return t

static func existe(id: String) -> bool:
	return ResourceLoader.exists("res://art/%s.png" % id)
