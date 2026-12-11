extends RefCounted
## Especializações independentes, escolhidas no nível 5. O nível 10
## aperfeiçoa a escolha existente; nenhuma profissão impede outro ofício.
const Defs = preload("res://scripts/sim/defs.gd")
const ARQUIVO := "res://data/profissoes.json"
const NIVEL_ESCOLHA := 5
const NIVEL_MESTRE := 10
const EFEITOS := {
	"agricultura":["venda_cultura","venda_animal"],
	"pesca":["venda_peixe","janela_pesca_ms"],
	"coleta":["venda_coleta","material_extra"],
	"culinaria":["energia_prato","fabricacao_extra"]}
const LIMITES := {"venda_cultura":20,"venda_animal":20,"venda_peixe":20,"venda_coleta":20,
	"janela_pesca_ms":500,"material_extra":2,"energia_prato":20,"fabricacao_extra":2}
static var _lido: bool = false
static var _dados: Dictionary = {}

static func _inteiro(v: Variant, a: int, b: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= a and float(v) <= b

static func validar_catalogo(d: Variant) -> String:
	if not d is Dictionary or d.get("schema",0) != 1 or d.get("nivel_escolha",0) != NIVEL_ESCOLHA or d.get("nivel_mestre",0) != NIVEL_MESTRE or not d.get("pericias") is Dictionary or d.pericias.size() != Defs.PERICIAS.size():
		return "profissões: catálogo inválido"
	var ids: Dictionary = {}
	for p in Defs.PERICIAS:
		var opcoes: Variant = d.pericias.get(p)
		if not opcoes is Array or opcoes.size() != 2:
			return "profissões: opções inválidas"
		var efeitos: Array = []
		for e in opcoes:
			if not e is Dictionary or not e.get("id") is String or not String(e.id).is_valid_identifier() or ids.has(e.id):
				return "profissões: id inválido"
			ids[e.id] = true
			if not e.get("nome") is String or String(e.nome).is_empty() or String(e.nome).length() > 40 or not e.get("descricao") is String or String(e.descricao).is_empty() or String(e.descricao).length() > 90:
				return "profissões: descrição inválida"
			if not e.get("efeito") is String or not e.efeito in EFEITOS[p] or e.efeito in efeitos:
				return "profissões: efeito incompatível"
			efeitos.append(e.efeito)
			if not e.get("graus") is Array or e.graus.size() != 2 or not _inteiro(e.graus[0],1,int(LIMITES[e.efeito])) or not _inteiro(e.graus[1],int(e.graus[0])+1,int(LIMITES[e.efeito])):
				return "profissões: benefício inválido"
	return ""

static func _carregar() -> void:
	if _lido:
		return
	_lido = true
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	var erro: String = validar_catalogo(d)
	if erro != "":
		push_error(erro)
		return
	_dados = d.pericias

static func opcoes(p: String) -> Array:
	_carregar()
	return _dados.get(p,[]).duplicate(true)

static func entrada(p: String, id: String) -> Dictionary:
	for e in opcoes(p):
		if e.id == id:
			return e
	return {}

static func nivel_xp(v: int) -> int:
	var n: int = 0
	for i in range(1,Defs.XP_NIVEL.size()):
		if v >= Defs.XP_NIVEL[i]:
			n = i
	return n

static func beneficio(escolhas: Dictionary, xp: Dictionary, efeito: String) -> int:
	for p in escolhas:
		var e: Dictionary = entrada(String(p),String(escolhas[p]))
		var n: int = nivel_xp(int(xp.get(p,0)))
		if not e.is_empty() and e.efeito == efeito and n >= NIVEL_ESCOLHA:
			return int(e.graus[1 if n >= NIVEL_MESTRE else 0])
	return 0

static func validar_estado(d: Variant, xp: Dictionary) -> String:
	if not d is Dictionary or d.is_empty() or d.size() > Defs.PERICIAS.size():
		return "profissões: estado inválido"
	for p in d:
		if not p is String or not p in Defs.PERICIAS or not d[p] is String or entrada(p,d[p]).is_empty():
			return "profissão desconhecida"
		if not _inteiro(xp.get(p,0),Defs.XP_NIVEL[NIVEL_ESCOLHA],100000):
			return "profissão sem experiência suficiente"
	return ""
