extends RefCounted
## Rede localizada com água finita. A bomba manual e a lagoa abastecem o mesmo tanque.
const Defs = preload("res://scripts/sim/defs.gd")
const Manejo = preload("res://scripts/sim/manejo_solo.gd")
const Layout = preload("res://scripts/sim/layout.gd")
const CUSTO_ENERGIA: int = 4

# A bomba poupa o trajeto até a lagoa, mas o enchimento total exige
# mais esforço. A frente esquerda conserva a consulta do reservatório.
const BICA:=Vector2i(17,13)
const POR_GOLPE:=6
const ESFORCO:=2

static func contexto_bomba(s:Object,c:Vector2i)->Dictionary:
	if s.loc!="fazenda" or s.tool_name()!="mao" or s.facing!="cima" or s.celula()!=c+Vector2i.DOWN:
		return {}
	if c!=BICA or s.prog.nivel_mel("irrigacao")<1 or s.lay.objeto_em(c)!="reservatorio":
		return {}
	var cap:int=degrau(s.prog.nivel_mel("irrigacao")).cap
	var qtd:=mini(POR_GOLPE,cap-int(s.irrigacao.agua))
	var msg:="Bombear +%d · −%d energia"%[qtd,ESFORCO]
	if qtd<=0:
		msg="Tanque cheio · %d/%d"%[cap,cap]
	elif s.energy<ESFORCO:
		msg="Faltam forças · custa %d"%ESFORCO
	return {"tipo":"bombear","ok":qtd>0 and s.energy>=ESFORCO,"rotulo":msg,
		"dia":s.day,"antes":s.irrigacao.agua,"qtd":qtd,"cap":cap}

static func bombear(s:Object,ctx:Dictionary)->Dictionary:
	if not ctx.get("ok",false) or contexto_bomba(s,s.alvo())!=ctx or not s._pe_livre(s.pos):
		return {"tipo":"bombear","ok":false,"motivo":"nada_aqui"}
	s.irrigacao.agua+=ctx.qtd
	s.energy-=ESFORCO
	return {"tipo":"bombear","ok":true,"qtd":ctx.qtd,
		"msg":"Tanque %d/%d · −%d energia"%[s.irrigacao.agua,ctx.cap,ESFORCO]}

static func novo() -> Dictionary:
	return {"centro": [-1, -1], "agua": 0, "regadas": 0}

static func degrau(nivel: int) -> Dictionary:
	return Defs.MELHORIAS.irrigacao.niveis[nivel]

static func centro(s: Dictionary) -> Vector2i:
	return Vector2i(int(s.centro[0]), int(s.centro[1]))

static func cobertura(lay: Object, ponto: Vector2i, nivel: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if nivel <= 0 or lay.terreno(ponto) != "f" or lay.objeto_em(ponto) != "":
		return cells
	var raio: int = int(degrau(nivel).raio)
	for dist in range(2 * raio + 1):
		for y in range(ponto.y - raio, ponto.y + raio + 1):
			for x in range(ponto.x - raio, ponto.x + raio + 1):
				var c := Vector2i(x, y)
				if absi(x - ponto.x) + absi(y - ponto.y) != dist:
					continue
				if lay.terreno(c) == "f" and lay.objeto_em(c) == "" and not lay.bloqueada(c):
					cells.append(c)
	return cells

static func amanhecer(s: Dictionary, solo: Dictionary, lay: Object, nivel: int, estacao: int, clima: String) -> void:
	s.regadas = 0
	if nivel <= 0 or estacao == 3 or clima in ["chuva", "neve"] or int(s.agua) <= 0:
		return
	var teto: int = mini(int(s.agua), int(degrau(nivel).limite))
	for c in cobertura(lay, centro(s), nivel):
		if int(s.regadas) >= teto:
			break
		if not solo.has(c):
			continue
		var p: Dictionary = solo[c]
		var cultura: String = String(p.get("cultura", ""))
		if not bool(p.get("lavrado", false)) or bool(p.get("molhado", false)) or not Defs.CROPS.has(cultura) or not estacao in Defs.CROPS[cultura].estacoes:
			continue
		if int(p.idade) >= int(Defs.CROPS[cultura].dias):
			continue
		Manejo.regar(p)
		solo[c] = p
		s.agua -= 1
		s.regadas += 1

static func validar(s: Variant, nivel: int, nivel_roca: int) -> String:
	if not s is Dictionary or s.size() != 3 or not s.has("centro") or not s.has("agua") or not s.has("regadas"):
		return "irrigacao: estado invalido"
	if not s.centro is Array or s.centro.size() != 2 or not Manejo.inteiro(s.centro[0], -1, 32767) or not Manejo.inteiro(s.centro[1], -1, 32767):
		return "irrigacao: centro invalido"
	if not Manejo.inteiro(s.agua, 0, int(degrau(nivel).cap)) or not Manejo.inteiro(s.regadas, 0, int(degrau(nivel).limite)):
		return "irrigacao: agua ou regadas invalidas"
	var c: Vector2i = centro(s)
	if c == Vector2i(-1, -1):
		return "" if int(s.regadas) == 0 else "irrigacao: rega sem area"
	if nivel <= 0:
		return "irrigacao: area sem melhoria"
	var lay: Object = Layout.carregar()
	lay.aplicar_expansoes(nivel_roca)
	if not lay.dentro(c) or lay.terreno(c) != "f" or lay.objeto_em(c) != "" or lay.bloqueada(c):
		return "irrigacao: area fora de canteiro"
	return ""

static func carregar(s: Dictionary) -> Dictionary:
	return {"centro": [int(s.centro[0]), int(s.centro[1])], "agua": int(s.agua), "regadas": int(s.regadas)}
