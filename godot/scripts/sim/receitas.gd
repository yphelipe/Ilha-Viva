extends RefCounted
## Planejador de produção independente de UI, preço e salvamento.
## Uma transação usa somente estoque pré-existente, nunca o próprio produto.
const Defs = preload("res://scripts/sim/defs.gd")
const Condicoes = preload("res://scripts/sim/condicoes_mundo.gd")
const ARQUIVO := "res://data/receitas_variantes.json"
static var _variantes: Dictionary = {}
static var _lido: bool = false
const MAX_VARIANTES := 30
const MAX_LOTES: int = 20
const MAX_PILHA: int = 2147483647

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= minimo and float(v) <= maximo

static func receita(id: String) -> Dictionary:
	for r in Defs.RECEITAS:
		if String(r.id) == id:
			return r.duplicate(true)
	_carregar_variantes()
	return _variantes.get(id,{}).duplicate(true)

static func validar_variantes(d: Variant) -> String:
	if not d is Dictionary or d.get("schema",0) != 1 or not d.get("receitas") is Array or d.receitas.is_empty() or d.receitas.size() > MAX_VARIANTES:
		return "variantes: catálogo inválido"
	var todos: Array = Defs.RECEITAS.duplicate(true)
	todos.append_array(d.receitas)
	var erro: String = validar_catalogo(todos)
	if erro != "":
		return erro
	for r in d.receitas:
		if not r.has("saida") or not r.get("condicoes") is Array or r.condicoes.is_empty() or r.condicoes.size() > 4 or not r.get("dica") is String or String(r.dica).is_empty() or String(r.dica).length() > 64:
			return "variante: desbloqueio inválido"
		if not r.get("rotulo") is String or String(r.rotulo).length() > 45:
			return "variante: rótulo inválido"
		for cond in r.condicoes:
			# Só progresso monotônico; a técnica aprendida não desaparece.
			if Condicoes.validar(cond) != "" or not cond.tipo in ["pericia","estatistica"]:
				return "variante: condição inválida"
	return ""

static func _carregar_variantes() -> void:
	if _lido:
		return
	_lido = true
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	var erro: String = validar_variantes(d)
	if erro != "":
		push_error(erro)
		return
	for r in d.receitas:
		_variantes[String(r.id)] = r

static func variantes() -> Array:
	_carregar_variantes()
	return _variantes.values().duplicate(true)

static func disponivel(s: Object, id: String) -> bool:
	var r: Dictionary = receita(id)
	if r.is_empty():
		return false
	return not r.has("condicoes") or (not s.carreira.is_empty() and Condicoes.atende(s,r.condicoes))

static func validar_catalogo(catalogo: Array) -> String:
	var ids: Dictionary = {}
	for r in catalogo:
		if not r is Dictionary or not r.get("id") is String or not String(r.id).is_valid_identifier() or ids.has(r.id) or not r.get("saida",r.id) is String or not Defs.ITENS.has(r.get("saida",r.id)):
			return "receita inválida ou duplicada"
		ids[r.id] = true
		if not r.get("ing") is Dictionary or r.ing.is_empty() or r.ing.size() > 8:
			return "ingredientes inválidos"
		if not r.get("cat","cozinhar") in ["cozinhar","fabricar"] or not inteiro(r.get("qtd",1),1,100):
			return "rendimento inválido"
		for k in r.ing:
			if not Defs.ITENS.has(k) or k == r.get("saida",r.id) or not inteiro(r.ing[k],1,100):
				return "ingrediente inválido ou autorreferente"
		# Grupos explícitos disjuntos tornam a alocação exata, sem disputar o mesmo estoque.
		var grupos: Variant = r.get("grupos",[])
		if not grupos is Array or grupos.size()>2 or (not grupos.is_empty() and not r.has("condicoes")):
			return "grupos de ingredientes inválidos"
		var vistos: Array = r.ing.keys()
		for grupo in grupos:
			if not grupo is Dictionary or not grupo.get("nome") is String or String(grupo.nome).strip_edges().is_empty() or String(grupo.nome).length()>24 or not inteiro(grupo.get("qtd"),1,100) or not grupo.get("opcoes") is Array or grupo.opcoes.size()<2 or grupo.opcoes.size()>4:
				return "alternativas inválidas"
			for item in grupo.opcoes:
				if not item is String or not Defs.ITENS.has(item) or item==r.get("saida",r.id) or item in vistos:
					return "alternativa repetida, inválida ou autorreferente"
				vistos.append(item)
		if not grupos.is_empty() and vistos.size()>5:
			return "alternativas: no máximo cinco ingredientes visíveis"
	return ""

static func _falha(motivo: String) -> Dictionary:
	return {"ok":false,"motivo":motivo}

## Mochila primeiro, despensa só quando explicitamente habilitada.
## A quantidade máxima resulta de todos os insumos e da capacidade de saída.
static func planejar(id: String, lotes: Variant, mochila: Dictionary, despensa: Dictionary, usar_despensa: bool, bonus: int = 0) -> Dictionary:
	if not inteiro(lotes,1,MAX_LOTES):
		return _falha("quantidade_invalida")
	var r: Dictionary = receita(id)
	if r.is_empty():
		return _falha("receita_desconhecida")
	var q: int = int(lotes)
	var por: int = int(r.get("qtd",1)) + (maxi(0,bonus) if r.get("cat","cozinhar") == "fabricar" else 0)
	var saida: String = String(r.get("saida",id))
	var maximo: int = mini(MAX_LOTES, maxi(0, MAX_PILHA - int(mochila.get(saida,0))) / por)
	var m: Dictionary = {}
	var d: Dictionary = {}
	var faltam: Dictionary = {}
	for k in r.ing:
		var disponivel_m: int = maxi(0,int(mochila.get(k,0)))
		var disponivel_d: int = maxi(0,int(despensa.get(k,0))) if usar_despensa else 0
		maximo = mini(maximo,(disponivel_m + disponivel_d) / int(r.ing[k]))
		var necessidade: int = int(r.ing[k]) * q
		var na_mochila: int = mini(necessidade,disponivel_m)
		var guardado: int = mini(necessidade-na_mochila,disponivel_d)
		if na_mochila > 0:
			m[k] = na_mochila
		if guardado > 0:
			d[k] = guardado
		if na_mochila + guardado < necessidade:
			faltam[k] = necessidade-na_mochila-guardado
	# Grupo: pode combinar espécies/insumos. Prioridade de fontes igual à receita fixa;
	# dentro da fonte, ordem explícita do catálogo, exibida antes da confirmação.
	var grupos: Array = r.get("grupos",[])
	for i in range(grupos.size()):
		var g: Dictionary = grupos[i]
		var total: int = 0
		for item in g.opcoes:
			total += maxi(0,int(mochila.get(item,0)))
			if usar_despensa:
				total += maxi(0,int(despensa.get(item,0)))
		maximo = mini(maximo,total/int(g.qtd))
		var falta: int = int(g.qtd)*q
		for item in g.opcoes:
			var n: int = mini(falta,maxi(0,int(mochila.get(item,0))))
			if n>0:
				m[item]=n
				falta-=n
		if usar_despensa:
			for item in g.opcoes:
				var n: int = mini(falta,maxi(0,int(despensa.get(item,0))))
				if n>0:
					d[item]=n
					falta-=n
		if falta>0:
			faltam["grupo_"+str(i)]=falta
	var motivo: String = ""
	if not faltam.is_empty():
		motivo = "faltam_ingredientes"
	elif maximo < q:
		motivo = "limite_quantidade"
	return {"ok":motivo=="","motivo":motivo,"mochila":m,"despensa":d,"faltam":faltam,
		"maximo":maximo,"qtd":q*por,"lotes":q,"saida":saida,"cat":String(r.get("cat","cozinhar")),"variante":r.has("condicoes"),"flexivel":not grupos.is_empty()}
