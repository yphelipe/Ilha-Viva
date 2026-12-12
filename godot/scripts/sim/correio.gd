extends RefCounted
const EstoqueTx = preload("res://scripts/sim/estoque_tx.gd")
## Correio autoral: acontecimento -> condições -> registro de chegada -> leitura.
## Reusa stats persistidas; nenhum script, eval ou ação arbitrária nos dados.
const Origens = preload("res://scripts/sim/origens.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Cond = preload("res://scripts/sim/condicoes_mundo.gd")
const ARQUIVO := "res://data/correio.json"
const CHEGOU := "correio_chegou_"
const LIDA := "correio_lida_"
static var _catalogo: Dictionary = {}
static var _lido: bool = false

static func validar_catalogo(d: Variant) -> String:
	if not d is Dictionary or d.get("schema", 0) != 1 or not d.get("cartas") is Array:
		return "correio: catálogo inválido"
	if d.cartas.is_empty() or d.cartas.size() > 256:
		return "correio: quantidade inválida"
	var ids: Dictionary = {}
	for c in d.cartas:
		if not c is Dictionary:
			return "correio: carta inválida"
		for k in ["id", "remetente", "titulo", "texto"]:
			if not c.get(k) is String or String(c[k]).strip_edges().is_empty():
				return "correio: campo inválido"
		if not String(c.id).is_valid_identifier() or String(c.id).length() > 40 or ids.has(c.id):
			return "correio: id inválido/duplicado"
		ids[c.id] = true
		if c.has("origem") and (not c.origem is String or not Origens.ROTAS.has(c.origem) or c.has("anexo")):
			return "correio: origem inválida ou com recompensa"
		if not c.remetente in ["Lúcia","Teo","Bento","Ria","Soa","Vola","Tovo"] or String(c.titulo).length() > 50 or String(c.texto).length() > 260:
			return "correio: texto inválido"
		if not c.get("condicoes") is Array or c.condicoes.is_empty() or c.condicoes.size() > 8:
			return "correio: condições inválidas"
		for regra in c.condicoes:
			if Cond.validar(regra) != "":
				return "correio: condição inválida"
			# Nenhuma carta depende de outra carta emitida no mesmo lote.
			if regra.tipo == "estatistica" and String(regra.id).begins_with("correio_"):
				return "correio: dependência circular"
		var anexo: Variant = c.get("anexo", {})
		if not anexo is Dictionary or anexo.size() > 4:
			return "correio: anexo inválido"
		for id in anexo:
			if not Defs.ITENS.has(id) or not Cond.inteiro(anexo[id],1,10):
				return "correio: item de anexo inválido"
	return ""

static func _dados() -> Dictionary:
	if not _lido:
		_lido = true
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
		var erro: String = validar_catalogo(d)
		if erro != "":
			push_error(erro)
		else:
			for c in d.cartas:
				_catalogo[String(c.id)] = c
	return _catalogo

## Uma entrega por ID durante toda a carreira. O momento da consulta não altera o estado.
static func amanhecer(s: Object) -> int:
	if s.carreira.is_empty():
		return 0
	var n: int = 0
	var d: Dictionary = _dados()
	for id in d:
		if s.prog.stats.has(CHEGOU + id) or not Cond.atende(s,d[id].condicoes):
			continue
		if d[id].has("origem"):
			if not Origens.guiada(s) or d[id].origem != s.avatar:
				continue
			# O desfecho só chega numa manhã posterior à leitura da pista.
			# Ações feitas antes da descoberta continuam valendo.
			if id.ends_with("_fim"):
				var pista: String = id.trim_suffix("_fim") + "_pista"
				if int(s.prog.stats.get(LIDA+pista,s.day)) >= s.day:
					continue
		s.prog.stats[CHEGOU + id] = s.day
		n += 1
	return n

static func listar(stats: Dictionary) -> Array:
	var out: Array = []
	var d: Dictionary = _dados()
	for id in d:
		if int(stats.get(CHEGOU + id,0)) <= 0:
			continue
		var c: Dictionary = d[id].duplicate(true)
		c.erase("condicoes")
		c.dia = int(stats[CHEGOU + id])
		c.lida = int(stats.get(LIDA + id,0)) > 0
		out.append(c)
	# Não lidas primeiro, depois mais recentes. ID desempata de forma estável.
	out.sort_custom(func(a,b):
		if a.lida != b.lida:
			return not bool(a.lida)
		if int(a.dia) != int(b.dia):
			return int(a.dia) > int(b.dia)
		return String(a.id) < String(b.id))
	return out

static func nao_lidas(stats: Dictionary) -> int:
	var n: int = 0
	for id in _dados():
		if int(stats.get(CHEGOU + id,0)) > 0 and not stats.has(LIDA + id):
			n += 1
	return n

## Receber anexo e marcar leitura é uma transação síncrona na simulação.
## Reler nunca entrega novamente. Não requer caixa física: é o diário.
static func ler(s: Object, id: String) -> Dictionary:
	var d: Dictionary = _dados()
	if s.carreira.is_empty() or not d.has(id) or int(s.prog.stats.get(CHEGOU + id,0)) <= 0:
		return {"ok":false,"motivo":"carta_indisponivel"}
	if s.prog.stats.has(LIDA + id):
		return {"ok":true,"nova":false,"anexo":{}}
	var anexo: Dictionary = d[id].get("anexo", {})
	var tx: Dictionary = EstoqueTx.lotes(s, ["inv"], [{}], [anexo])
	if not tx.ok:
		return tx
	s.prog.stats[LIDA + id] = s.day
	return {"ok":true,"nova":true,"anexo":anexo.duplicate()}

## Marcadores permanecem no formato de stats que versões anteriores já conservam.
## Validar antes de FarmSim alterar qualquer estado do slot.
static func validar_estado(stats: Dictionary, dia: int, carreira: bool) -> String:
	for k in stats:
		if not k is String:
			continue
		if not k.begins_with(CHEGOU) and not k.begins_with(LIDA):
			continue
		if not carreira:
			return "correio em partida legada"
		var leitura: bool = k.begins_with(LIDA)
		var id: String = k.substr(LIDA.length() if leitura else CHEGOU.length())
		if not _dados().has(id) or not Cond.inteiro(stats[k],1,dia):
			return "correio: data ou id inválido"
		if _dados()[id].has("origem") and id.ends_with("_fim") and not leitura:
			var lida := LIDA+id.trim_suffix("_fim")+"_pista"
			if not Cond.inteiro(stats.get(lida),1,int(stats[k])-1):
				return "correio: desfecho sem leitura anterior"
		if leitura and (not stats.has(CHEGOU+id) or not Cond.inteiro(stats[CHEGOU+id],1,int(stats[k]))):
			return "correio: leitura antes da entrega"
	return ""
