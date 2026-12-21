extends RefCounted
## Acesso único à arte. Toda textura vem de res://art/ (origem registrada no MANIFEST). Arte ausente NUNCA é substituída por placeholder silencioso:
## devolve null e registra em `faltando` (os testes e o CI reprovam se faltar algo que a cena pede).
static var _cache: Dictionary = {}
static var faltando: Array = []

const FEIRA = ["carpa","nabo","semente_tomate","racao","tomate","ovo","flor","bagre","omelete","ensopado","salada","truta_ervas","bolinho_bagre","sopa_tomate","adubo","caldo_peixe","molho_peixe","truta","milho","abobora","laranja","semente_abobora","semente_milho","mandioca","semente_mandioca","batata_doce","semente_batata_doce","galinha","madeira","pedra","farinha","fuba","achard","leite","aloe","queijo_fresco","semente_nabo"]

static func _resolver(id: String) -> String:
	if id.begins_with("sprites/icone32_"):
		var item := id.trim_prefix("sprites/icone32_")
		if item in FEIRA:
			return "sprites/r21_feira_" + item
	return id

static func tex(id: String) -> Texture2D:
	id = _resolver(id)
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
	return ResourceLoader.exists("res://art/%s.png" % _resolver(id))

