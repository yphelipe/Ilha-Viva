extends RefCounted
## Apresentacao dos itens na interface (grade da mochila, despensa, informacoes): ordem por categoria, sigla, cor da categoria, texto de ajuda.
## Os icones 16x16 por item ainda NAO existem em arte PixelLab (a amostra 16x16 foi reprovada; a 32x32 aprovada cobre so a carpa): ate a autorizacao da familia de icones
## o espaco do slot mostra a SIGLA do item sobre a cor da categoria. Isto e tipografia da interface, nao arte provisoria disfarcada: o PNG so entra quando existir e passar no gate.
const Defs = preload("res://scripts/sim/defs.gd")
const Art = preload("res://scripts/art.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ORDEM_TIPO: Array[String] = ["semente", "racao", "insumo", "cultura", "animal", "coleta", "peixe", "prato"]
const NOMES_TIPO := {"semente": "Semente", "racao": "Ração", "insumo": "Insumo", "cultura": "Cultura", "animal": "Produto animal", "coleta": "Coleta", "peixe": "Peixe", "prato": "Prato"}
const CORES_TIPO := {"semente": Color(0.40, 0.58, 0.28), "racao": Color(0.62, 0.50, 0.30), "insumo": Color(0.48, 0.42, 0.36), "cultura": Color(0.78, 0.48, 0.22),
	"animal": Color(0.86, 0.80, 0.62), "coleta": Color(0.74, 0.40, 0.55), "peixe": Color(0.30, 0.50, 0.68), "prato": Color(0.66, 0.30, 0.24)}
const SIGLAS := {"semente_nabo": "SNb", "semente_tomate": "STm", "racao": "Raç", "nabo": "Nab", "tomate": "Tom", "ovo": "Ovo", "flor": "Flr", "carpa": "Crp", "truta": "Trt",
	"bagre": "Bag", "omelete": "Oml", "ensopado": "Ens", "salada": "Sal", "truta_ervas": "TrE", "caldo_peixe": "Cld", "bolinho_bagre": "Bol", "sopa_tomate": "Sop",
	"molho_peixe": "TrM", "adubo": "Adb"}
const AJUDA := {"semente": "Plante em solo arado e regue todo dia. Cada cultura tem as suas estações.", "racao": "Alimento das galinhas. Reponha no cocho do galinheiro.",
	"insumo": "Melhora o solo. Espalhe nos canteiros antes de plantar.", "cultura": "Colhida na fazenda. Vende bem na caixa de remessa ou vira prato.",
	"animal": "Produto das galinhas, cuidadas com carinho. Vende ou vira prato.", "coleta": "Colhida na natureza, sem esgotar: a flor rebrota em poucos dias.",
	"peixe": "Pescado na lagoa, que tem peixes limitados por dia. Vende ou vira prato.", "prato": "Feito na cozinha. Restaura muita energia e vale mais que os ingredientes."}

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

static func sigla(id: String) -> String:
	return String(SIGLAS.get(id, String(Defs.ITENS.get(id, {}).get("nome", id)).substr(0, 3)))

static func cor(id: String) -> Color:
	return CORES_TIPO.get(String(Defs.ITENS.get(id, {}).get("tipo", "")), Color(0.5, 0.45, 0.4))

static func icone(id: String) -> Texture2D:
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
	return String(AJUDA.get(String(Defs.ITENS.get(id, {}).get("tipo", "")), ""))
