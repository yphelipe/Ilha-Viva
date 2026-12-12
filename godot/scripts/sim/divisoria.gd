extends RefCounted
## Peça interna do comedouro. A escolha só afeta as porções ainda não servidas.
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Mesa = preload("res://scripts/sim/mesa_praca.gd")
const KIT := "cocho_kit"
const INSTALADA := "cocho_instalado"
const CRIAS := "cocho_crias"
const CUSTO := {"madeira":4,"pedra":1}

static func validar(st: Dictionary, dia: int, carreira: bool) -> bool:
	if not st.has(KIT):
		return not st.has(INSTALADA) and not st.has(CRIAS)
	var kit := int(st[KIT])
	if not carreira or kit < 1 or kit > dia or not st.has(Mesa.SERVIDO+"bento"):
		return false
	if int(st[Mesa.SERVIDO+"bento"]) <= kit and not st.has(Mesa.LIDO+"bento"):
		return false
	if not st.has(INSTALADA):
		return not st.has(CRIAS)
	return int(st[INSTALADA]) >= kit and int(st[INSTALADA]) <= dia and int(st.get(CRIAS,-1)) in [0,1]

static func disponivel(s: Object) -> bool:
	var st: Dictionary = s.prog.stats
	return not s.carreira.is_empty() and not st.has(KIT) and st.has(Mesa.LIDO+"bento") and s.loc == "oficina" and s._perto_do_morador("bento")

static func fabricar(s: Object) -> bool:
	if not disponivel(s) or not Tx.lotes(s,["inv"],[CUSTO],[{}]).ok:
		return false
	s.prog.stats[KIT] = s.day
	return true

static func perto(s: Object) -> bool:
	return s.loc == "fazenda" and s._pe_livre(s.pos) and s.lay.gatilho(s.alvo()).get("tipo","") == "galinheiro"

static func ajustar(s: Object) -> bool:
	var st: Dictionary = s.prog.stats
	if not st.has(KIT) or not perto(s):
		return false
	if not st.has(INSTALADA):
		st[INSTALADA] = s.day
		st[CRIAS] = 0
	else:
		st[CRIAS] = 1-int(st[CRIAS])
	return true

static func crias_primeiro(s: Object) -> bool:
	return not s.carreira.is_empty() and s.prog.stats.get(CRIAS,0) == 1
