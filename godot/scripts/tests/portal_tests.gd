extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Layout = preload("res://scripts/sim/layout.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, m: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	var s = FarmSim.new()
	for id in ["casa", "mercearia", "teo", "oficina"]:
		var p: Dictionary = s.lay.portal_sala(id)
		check(not p.is_empty(), id + ": portal registrado")
		if p.is_empty():
			continue
		check(Layout.portal_para_mundo(p, p.ancora_interna) == p.ancora_externa, id + ": soleiras alinhadas pelo centro")
		var pos: Vector2 = FarmSim._centro(p.entrada)
		check(Layout.portal_para_sala(p, Layout.portal_para_mundo(p, pos)) == pos, id + ": inversa exata")
		check(Layout.portal_para_mundo(p, pos + Vector2(16, 0)) - Layout.portal_para_mundo(p, pos) == Vector2(16, 0), id + ": escala nativa")
		check("sala_excede_envelope" in p.pendencias, id + ": incompatibilidade atual registrada")
		print("PORTAL ", id, " envelope=", p.envelope.size, " interior=", p.projecao.size, " pendencias=", p.pendencias)
		for porta in p.portas:
			var a = FarmSim.new()
			a.minute = 600.0
			a.pos = FarmSim._centro(porta + Vector2i.DOWN)
			check(a._pe_livre(a.pos), id + ": acesso externo " + str(porta))
			for i in range(180):
				a.mover(Vector2.UP, 0.02)
				if a.loc != "fazenda":
					break
			check(a.loc == id and a.celula() == p.entrada, id + ": entrada por movimento " + str(porta))
			check(a.log.count("entrou_" + id) == 1, id + ": evento unico")
		for saida in p.saidas:
			var b = FarmSim.new()
			b.minute = 600.0
			b.loc = id
			b.pos = FarmSim._centro(saida + Vector2i.UP)
			check(b._pe_livre(b.pos), id + ": acesso interno " + str(saida))
			for i in range(180):
				b.mover(Vector2.DOWN, 0.02)
				if b.loc == "fazenda":
					break
			check(b.loc == "fazenda" and b.celula() == p.retorno and b._pe_livre(b.pos), id + ": saida por movimento " + str(saida))
			check(b.log.count("saiu_" + id) == 1, id + ": evento unico de saida")
	# Fixture geométrica, não é arte nem mapa jogável.
	var l = Layout.new()
	l.w = 8
	l.h = 8
	for y in range(l.h):
		l.rows.append("gggggggg")
	l.interior = {"w":3,"h":3,"rows":["fff","fff","#f#"],"objetos":[],
		"saida":[[1,2]],"spawn":[1,1],"fora":[3,5]}
	l.objects = [{"id":"casa","tipo":"casa","x":2,"y":4,
		"bloqueia":[[0,-2],[1,-2],[2,-2],[0,-1],[1,-1],[2,-1],[0,0],[2,0]],
		"gatilhos":[{"dx":1,"dy":0,"tipo":"entrar_casa"}]}]
	l._indexar()
	var valido: Dictionary = l.portal_sala("casa")
	check(not valido.is_empty() and valido.pendencias.is_empty(), "fixture 1:1 passa as precondicoes")
	l.interior.saida = [[0,2],[1,2]]
	check(l.portal_sala("casa").is_empty(), "recusa soleira bloqueada")
	l.interior.saida = [[1,2]]
	l.interior.fora = [3,4]
	check(l.portal_sala("casa").is_empty(), "recusa retorno sobre gatilho")
	l.interior.fora = [3,5]
	l.objects.append({"id":"duplicada","tipo":"casa","x":6,"y":5,"bloqueia":[],"gatilhos":[{"dx":0,"dy":0,"tipo":"entrar_casa"}]})
	l._indexar()
	check(l.portal_sala("casa").is_empty(), "recusa duas construcoes para a mesma sala")
	check(s.lay.portal_sala("inexistente").is_empty(), "recusa sala inexistente")
	print("PORTAIS checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("PORTAIS_OK")
	quit(0 if falhas == 0 else 1)
