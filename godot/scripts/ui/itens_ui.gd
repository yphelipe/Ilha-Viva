extends RefCounted
## MM50C. O catálogo tem arte própria em 32 px e mantém as siglas para a grade compacta.
## A grade preserva pixels originais e usa sigla quando nao existe icone valido.
const Defs = preload("res://scripts/sim/defs.gd")
const Art = preload("res://scripts/art.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ORDEM_TIPO: Array[String] = ["semente", "racao", "insumo", "cultura", "animal", "coleta", "material", "processado", "peixe", "prato"]
const NOMES_TIPO := {"semente": "Semente", "racao": "Ração", "insumo": "Insumo", "cultura": "Cultura", "animal": "Produto animal", "coleta": "Coleta", "material": "Material", "processado": "Beneficiado", "peixe": "Peixe", "prato": "Prato"}
const CORES_TIPO := {"semente": Color(0.40, 0.58, 0.28), "racao": Color(0.62, 0.50, 0.30), "insumo": Color(0.48, 0.42, 0.36), "cultura": Color(0.78, 0.48, 0.22),
	"animal": Color(0.86, 0.80, 0.62), "coleta": Color(0.74, 0.40, 0.55), "material": Color(0.55, 0.42, 0.28), "processado": Color(0.80, 0.66, 0.38), "peixe": Color(0.30, 0.50, 0.68), "prato": Color(0.66, 0.30, 0.24)}
const SIGLAS := {"muda_salina":"Mud","vagem_verde":"Vag","baunilha":"Bau","broa_flor":"BrV","salicornia":"Slc", "favo_serra":"Fav", "mel_serra":"Mel",
	"semente_nabo": "SNb", "semente_tomate": "STm", "racao": "Raç", "nabo": "Nab", "tomate": "Tom", "ovo": "Ovo", "leite": "Lei", "flor": "Flr", "semente_milho": "SMl", "semente_abobora": "SAb", "semente_mandioca": "SMd", "semente_batata_doce": "SBd", "batata_doce": "Bat", "mandioca": "Mnd", "milho": "Mil", "abobora": "Abo", "laranja": "Lrj", "aloe": "Alo", "carpa": "Crp", "truta": "Trt",
	"bagre": "Bag", "omelete": "Oml", "ensopado": "Ens", "salada": "Sal", "truta_ervas": "TrE", "caldo_peixe": "Cld", "bolinho_bagre": "Bol", "sopa_tomate": "Sop",
	"molho_peixe": "TrM", "adubo": "Adb", "madeira": "Mad", "pedra": "Ped", "farinha": "Far", "broa":"Bro", "fuba": "Fub", "achard": "Ach", "queijo_fresco": "Qjo"}
const AJUDA := {"semente": "Plante em solo arado na estação certa.", "racao": "Alimente as galinhas junto ao galinheiro.",
	"insumo": "Adube plantas em crescimento. Regue para ativar.", "cultura": "Venda, cozinhe ou guarde para usar depois.",
	"animal": "Venda, cozinhe ou use no ninho.", "coleta": "Flores rebrotam após alguns dias.", "material": "Para obras e reformas. Junte galhos e pedras ou compre do Bento.",
	"processado": "Feito na Casa de Beneficiamento. Agrega valor ao produto.",
	"peixe": "Pesca limitada por dia. Venda ou prepare um prato.", "prato": "Recupera energia. Compare os preços na cozinha."}

static func ids_ordenados(inv: Dictionary) -> Array:
	var itens: Array = []
	for k in inv.keys():
		if int(inv[k]) > 0 and Defs.ITENS.has(k):
			itens.append(String(k))
	var base: Array = Defs.ITENS.keys()
	itens.sort_custom(func(a: String, b: String) -> bool:
		var ta: int = ORDEM_TIPO.find(String(Defs.ITENS[a].tipo))
		var tb: int = ORDEM_TIPO.find(String(Defs.ITENS[b].tipo))
		return ta < tb if ta != tb else base.find(a) < base.find(b))
	return itens

## Apenas apresentação: recorte estável sem limite de catálogo ou mutação da lista.
static func recorte_pagina(ids: Array, pagina: int, capacidade: int) -> Dictionary:
	var cap: int = maxi(1, capacidade)
	var total: int = maxi(1, ceili(float(ids.size()) / cap))
	var atual: int = clampi(pagina, 0, total - 1)
	return {"pagina": atual, "total": total, "ids": ids.slice(atual * cap, mini(ids.size(), (atual + 1) * cap))}

static func ids_filtrados(inv: Dictionary, tipos: Array) -> Array:
	var ids: Array = ids_ordenados(inv)
	if tipos.is_empty():
		return ids
	var resultado: Array = []
	for id in ids:
		if String(Defs.ITENS[id].tipo) in tipos:
			resultado.append(id)
	return resultado

static func sigla(id: String) -> String:
	return String(SIGLAS.get(id, String(Defs.ITENS.get(id, {}).get("nome", id)).substr(0, 3)))

static func cor(id: String) -> Color:
	return CORES_TIPO.get(String(Defs.ITENS.get(id, {}).get("tipo", "")), Color(0.5, 0.45, 0.4))

static func icone(id: String) -> Texture2D:
	if id=="favo_serra": return Art.tex("sprites/oficio_serra_favo")
	if id=="muda_salina": return Art.tex("sprites/oficio_rota_muda")
	if id=="vagem_verde": return Art.tex("sprites/oficio_encosta_verde")
	if id=="baunilha": return Art.tex("sprites/oficio_encosta_cura")
	if id=="broa_flor": return Art.tex("sprites/oficio_encosta_broa")
	if id=="mel_serra": return Art.tex("sprites/oficio_serra_pote")
	if id=="salicornia": return Art.tex("sprites/oficio_mangue_ramo")
	if id=="broa":
		var fatia:=AtlasTexture.new()
		fatia.atlas=Art.tex("sprites/icone32_bolinho_bagre")
		fatia.region=Rect2(11,0,16,11)
		return fatia
	for c in ["sprites/icone32_" + id, "ui/icone_" + id]:
		if Art.existe(c):
			return Art.tex(c)
	return null

## Dados para Estilo.desenha_slot a partir de um item e quantidade.
static func dados_slot(id: String, qtd: int, sel: bool = false, tam: int = Estilo.SLOT_ITEM) -> Dictionary:
	var ic: Texture2D = icone(id)
	if not Estilo.cabe_icone(ic, Vector2(tam, tam)):
		ic = null                                  # fallback tipografico; nunca comprimir, cortar ou deformar o PNG
	return {"id": id, "qtd": qtd, "sel": sel, "icone": ic, "sigla": "" if ic != null else sigla(id), "cor": cor(id) if ic == null else Color(0, 0, 0, 0)}

static func descricao(id: String) -> String:
	if id == "salicornia":
		return "Na vazante, colha dois ramos para Lúcia."
	if id == "favo_serra":
		return "Leve dois à centrífuga da Casa de Apicultura."
	if id=="muda_salina": return "Leve ao Entreposto da Mata com um nabo."
	if id=="vagem_verde": return "Escalde na tina da Casa de Cura."
	if id=="baunilha": return "Na padaria, junte à massa com mel."
	if id=="broa_flor": return "Entregue duas no balcão da padaria."
	if id == "mel_serra":
		return "Misture na padaria para dobrar a fornada."
	if id == "leite":
		return "Ordenhe um zebu. Venda ou transforme em queijo."
	if id == "queijo_fresco":
		return "Dois leites e um dia na Casa de Beneficiamento."
	return String(AJUDA.get(String(Defs.ITENS.get(id, {}).get("tipo", "")), ""))
