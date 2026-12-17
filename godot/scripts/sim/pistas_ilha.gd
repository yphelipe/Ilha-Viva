extends RefCounted
## O mapa só consulta. O registro nasce da mão ao examinar a marca certa
## no mundo, sem consumir materiais nem dar acesso a outra área.
const MATA := 3
const SERRA := 4
const CAIS := 7
const MARCAS := {
	MATA: ["trilha_mata","Clareira","Casca riscada","Dois sulcos na casca se juntam acima das raízes."],
	SERRA: ["trilha_gruta","Cume da Serra","Friso na rocha","A pedra lisa parece encaixar no friso. Há outra marca sob o musgo."],
	CAIS: ["trilha_pier","Píer","Encaixes no cais","Cinco entalhes à mesma altura. Na cheia, a água esconde todos."]
}
const ALVOS := {
	Vector2i(99,11): MATA, Vector2i(100,11): MATA,
	Vector2i(103,10): MATA, Vector2i(104,10): MATA, Vector2i(105,10): MATA,
	Vector2i(107,4): SERRA, Vector2i(107,3): SERRA,
	Vector2i(122,66): CAIS, Vector2i(123,66): CAIS, Vector2i(124,66): CAIS,
}

static func validar(st: Dictionary) -> bool:
	for m in MARCAS.values():
		if st.has(m[0]) and st[m[0]] != 1:
			return false
	return true

static func _falta(s: Object, i: int) -> String:
	match i:
		MATA:
			if s.nivel("coleta") < 1: return "Mata · Alcance o nível 1 de coleta."
			if int(s.inv.get("madeira",0)) < 2: return "Mata · Leve 2 madeiras para reconhecer a casca."
		SERRA:
			if s.nivel("coleta") < 2: return "Serra · Alcance o nível 2 de coleta."
			if int(s.inv.get("pedra",0)) < 3: return "Serra · Leve 3 pedras para comparar as marcas."
		CAIS:
			if not s.pesca_liberada(): return "Píer · Procure Teo para ganhar a vara."
			if int(s.inv.get("madeira",0)) < 5: return "Píer · Leve 5 madeiras para examinar o cais."
			if "minute" in s and s.Mares.alta(s): return "Píer · Volte na maré baixa, às 6h ou às 18h."
	return ""

static func pista(s: Object, i: int) -> String:
	if "prog" in s and s.prog.stats.has(MARCAS[i][0]):
		return "Pista registrada · " + MARCAS[i][1]
	var falta := _falta(s,i)
	if not falta.is_empty():
		return falta
	match i:
		MATA: return "Use a mão no baobá à direita da clareira."
		SERRA: return "No cume, use a mão nas marcas da rocha ao norte."
		CAIS: return "Na maré baixa, use a mão de lado na ponta do píer."
	return ""

static func contexto(s: Object, c: Vector2i) -> Dictionary:
	# A mesma mão lança a linha. Mirar a água continua reservado à pesca.
	var i: int = ALVOS.get(c,-1)
	if i < 0 or not s._pe_livre(s.pos):
		return {}
	if i == MATA and c.y == 11:
		if c.x == 100 and s.celula() != Vector2i(99,11):
			return {}
		return {"tipo":"ler", "ok":true, "rotulo":"Clareira",
				"texto":"O baobá à direita tem duas marcas. Examine a casca com a mão."}
	var m: Array = MARCAS[i]
	var texto := _falta(s,i)
	var nova: bool = texto.is_empty() and not s.prog.stats.has(m[0])
	if texto.is_empty() or s.prog.stats.has(m[0]):
		texto = ("Pista registrada · " if nova else "") + m[3]
	return {"tipo":"ler", "ok":true, "rotulo":m[2], "texto":texto,
			"marca_ilha":m[0] if nova else ""}

static func examinar(s: Object, ctx: Dictionary) -> Dictionary:
	if not ctx.marca_ilha.is_empty():
		s.prog.stats[ctx.marca_ilha] = 1
	s.log.append("aviso:" + ctx.texto)
	return ctx
