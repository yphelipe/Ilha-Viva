extends RefCounted
## Caderno de família. Cada pessoa ensina uma técnica só no encontro presencial.
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const D = preload("res://scripts/sim/defs.gd")
const INICIO := "caderno_madeira"
const CAPA := "caderno_capa"
const FIM := "caderno_lido"
const PAGINAS := {
	"lucia":["nabo","Na minha casa a gente guardava a rama do nabo. Minha avó misturava com milho para as galinhas.","Ração da horta"],
	"bento":["ovo","O primeiro ovo do dia era do meu pai. Quando a colheita apertava, ele dividia o ensopado comigo.","Ensopado de milho"],
	"teo":["bagre","Minha irmã levava flores para o cais. Duas iam no caldo, o resto enfeitava o barco.","Caldo da foz"]
}

static func total(st: Dictionary) -> int:
	var n := 0
	for id in PAGINAS:
		if st.has("caderno_"+id):
			n += 1
	return n

static func validar(st: Dictionary, dia: int, carreira: bool) -> bool:
	for k in st:
		if not k.begins_with("caderno_"):
			continue
		if not carreira or int(st[k]) < 1 or int(st[k]) > dia:
			return false
		if k == INICIO:
			continue
		if k == CAPA:
			if not st.has(INICIO) or st[k] < st[INICIO]:
				return false
		elif k == FIM:
			for id in PAGINAS:
				if not st.has("caderno_"+id) or st[k] < st["caderno_"+id]:
					return false
		elif not PAGINAS.has(k.trim_prefix("caderno_")) or not st.has(CAPA) or st[k] < st[CAPA]:
			return false
	return true

static func balcao(s: Object) -> bool:
	return not s.carreira.is_empty() and s.loc == "fazenda" and s.minute >= 480 and s.minute < 1080 and s._pe_livre(s.pos) and s.contexto().tipo == "mesa_praca"

static func encadernar(s: Object) -> bool:
	var st: Dictionary = s.prog.stats
	if not balcao(s) or st.has(INICIO) or not Tx.lotes(s,["inv"],[{"madeira":3}],[{}]).ok:
		return false
	st[INICIO] = s.day
	return true

static func disponivel(s: Object, id: String) -> bool:
	var st: Dictionary = s.prog.stats
	return PAGINAS.has(id) and st.has(CAPA) and not st.has("caderno_"+id) and not s.feira_aberta() and s._perto_do_morador(id)

static func aprender(s: Object, id: String) -> bool:
	if not disponivel(s,id):
		return false
	var item: String = PAGINAS[id][0]
	if not Tx.lotes(s,["inv"],[{item:1}],[{}]).ok:
		return false
	s.prog.stats["caderno_"+id] = s.day
	s.vizinhos._ganha(id,15)
	return true

static func partilhar(s: Object, horta: bool) -> bool:
	var st: Dictionary = s.prog.stats
	if not balcao(s) or total(st) != 3 or st.has(FIM):
		return false
	var premio := {"adubo":3} if horta else {"racao":12}
	if not Tx.lotes(s,["inv"],[{}],[premio]).ok:
		return false
	st[FIM] = s.day
	return true
