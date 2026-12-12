extends RefCounted
## Acordos de cuidado separados da pontuação social. Um convite é revogável.
## Nem amizade nem uma visita concedem romance ou direito de morar na casa.
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const D = preload("res://scripts/sim/defs.gd")
const Campo = preload("res://scripts/sim/campo_ria.gd")
const CONVITE := "convivencia_ria_convite"
const VISITA := "convivencia_ria_visita"
const PRIMEIRA := "convivencia_ria_primeira"

static func motivo(s: Object) -> String:
	if s.carreira.is_empty() or not s.prog.stats.has(Campo.ROTACAO):
		return "Envie os registros para combinar uma manhã de rega."
	if s.vizinhos.amizades.ria.pontos < 300:
		return "Ria propõe ajudar na horta ao chegar a 300 de amizade."
	if s.prog.stats.has(CONVITE):
		return "Visita combinada para amanhã. Pode cancelar até dormir."
	var faltam := int(s.prog.stats.get(VISITA,-7))+7-int(s.day)
	if faltam > 0:
		return "Ria pode voltar em %d dia(s)." % faltam
	if not s.feira_do_dia(s.day+1).is_empty():
		return "Amanhã vou à feira. Combinamos outro dia?"
	return ""

static func combinar(s: Object) -> bool:
	if s.prog.stats.has(CONVITE):
		s.prog.stats.erase(CONVITE)
		return true
	if motivo(s) != "":
		return false
	s.prog.stats[CONVITE] = s.day
	return true

static func amanhecer(s: Object) -> void:
	var st: Dictionary = s.prog.stats
	if not st.has(CONVITE):
		return
	var marcado := int(st[CONVITE])
	st.erase(CONVITE)
	if marcado+1 != s.day or not s.feira_do_dia().is_empty() or s.vizinhos.amizades.ria.pontos < 300:
		return
	var canteiros: Array = s.soil.keys()
	canteiros.sort()
	var n := 0
	for c in canteiros:
		var p: Dictionary = s.soil[c]
		if p.cultura == "" or p.molhado or p.idade >= D.CROPS[p.cultura].dias:
			continue
		Solo.regar(p)
		n += 1
		if n == 6:
			break
	if n == 0:
		s.log.append("aviso:Ria não encontrou mudas secas. Combine outra manhã.")
		return
	st[VISITA] = s.day
	if not st.has(PRIMEIRA):
		st[PRIMEIRA] = s.day
		s.log.append("aviso:Ria deixou uma folha prensada no seu caderno.")
	s.log.append("aviso:Ria regou %d canteiro(s)." % n)

static func validar(st: Dictionary, dia: int, carreira: bool) -> bool:
	for k in st:
		if not String(k).begins_with("convivencia_"):
			continue
		if not carreira or not k in [CONVITE,VISITA,PRIMEIRA] or not st.has(Campo.ROTACAO):
			return false
		if not Solo.inteiro(st[k],int(st[Campo.ROTACAO]),dia):
			return false
	if st.has(CONVITE) and (st[CONVITE] != dia or dia-int(st.get(VISITA,-7))<7):
		return false
	return st.has(VISITA)==st.has(PRIMEIRA) and st.get(PRIMEIRA,0) <= st.get(VISITA,0)
