extends RefCounted
## Ponto de apoio na mata. Datas e estoque ficam em Progresso.stats.
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const OBRA := "mutirao_oficina"
const INSTALADO := "mutirao_barril"
const REMESSA := "mutirao_cozinha"
const PORCOES := "mutirao_porcoes"
const ULTIMA := "mutirao_refeicao"
const PROJETOS := {
	"bento":{"sala":"oficina","insumos":{"madeira":4,"pedra":2},"texto":"Leve 4 madeiras e 2 pedras à oficina de Bento (7h–18h)."},
	"lucia":{"sala":"mercearia","insumos":{"milho":1,"ovo":1},"texto":"Leve 1 milho e 1 ovo a Lúcia (8h–20h) para três refeições."}
}

static func validar(st: Dictionary, dia: int) -> bool:
	var anterior := 0
	for k in [OBRA,INSTALADO,REMESSA]:
		if st.has(k):
			if k != OBRA and anterior == 0:
				return false
			if int(st[k]) < maxi(1,anterior) or int(st[k]) > dia:
				return false
		anterior = int(st.get(k,0))
	if st.has(PORCOES) != st.has(REMESSA):
		return false
	if st.has(ULTIMA) and (not st.has(REMESSA) or int(st[ULTIMA]) < 1 or int(st[ULTIMA]) > dia):
		return false
	if st.has(PORCOES):
		var n := int(st[PORCOES])
		if n < 0 or n > 3 or (n < 3 and (not st.has(ULTIMA) or int(st[ULTIMA]) < anterior + 3-n)):
			return false
	return true

static func objetivo(s: Object) -> String:
	var st: Dictionary = s.prog.stats
	if not st.has(OBRA):
		return PROJETOS.bento.texto
	if not st.has(INSTALADO):
		return "Instale o suporte no barril do acampamento, a leste da clareira."
	if int(st.get(PORCOES,0)) == 0:
		return PROJETOS.lucia.texto
	if s.day == int(st[REMESSA]):
		return "As refeições chegam amanhã ao banco do acampamento."
	return "Banco do acampamento · %d refeições · uma por dia (+24 energia)." % int(st[PORCOES])

static func disponivel(s: Object, id: String) -> bool:
	if not PROJETOS.has(id) or s.loc != PROJETOS[id].sala or not s._perto_do_morador(id):
		return false
	var st: Dictionary = s.prog.stats
	if id == "bento":
		return not st.has(OBRA)
	return st.has(INSTALADO) and int(st.get(PORCOES,0)) == 0

static func contribuir(s: Object, id: String) -> bool:
	if not disponivel(s,id) or not Tx.lotes(s,["inv"],[PROJETOS[id].insumos],[{}]).ok:
		return false
	var st: Dictionary = s.prog.stats
	if id == "bento":
		st[OBRA] = s.day
	else:
		st[REMESSA] = s.day
		st[PORCOES] = 3
	return true

static func contexto(s: Object, obj: String) -> Dictionary:
	var st: Dictionary = s.prog.stats
	if not st.has(OBRA):
		return {}
	if obj == "mb_barril_213":
		if not st.has(INSTALADO) and s.tool_name() == "mao":
			return {"tipo":"instalar_suporte","ok":true,"rotulo":"Instalar suporte"}
		if st.has(INSTALADO) and s.tool_name() == "regador":
			return {"tipo":"encher","ok":s.water < s.capacidade_agua(),"rotulo":"Encher no barril"}
	if obj == "mb_banco_214" and s.tool_name() == "mao" and int(st.get(PORCOES,0)) > 0:
		var msg := "Refeição amanhã"
		if s.day > int(st[REMESSA]) and s.day > int(st.get(ULTIMA,0)):
			if s.energy < s.energia_max():
				return {"tipo":"refeicao_mata","ok":true,"rotulo":"Comer (+%d)" % mini(24,s.energia_max()-s.energy)}
			msg = "Energia cheia"
		return {"tipo":"refeicao_mata","ok":false,"rotulo":msg}
	return {}
