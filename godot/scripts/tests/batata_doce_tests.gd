extends SceneTree
## MM17 | cultura batata-doce (arte H1 ja existia sem uso): dados, mercearia, epoca (primavera/outono, nao no verao), ciclo de 5 dias, colheita, venda e pedido do Teo.
## godot --headless --path godot -s res://scripts/tests/batata_doce_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _por(s: Object, c: Vector2i, dir: String) -> void:
	s.pos = FarmSim._centro(c)
	s.facing = dir

func _init() -> void:
	var cd: Dictionary = Defs.CROPS.batata_doce
	check(int(cd.venda) > int(cd.semente) * 2 and int(cd.dias) == 5 and cd.estacoes == [0, 2], "dados: ciclo 5 dias, primavera/outono, margem de lucro")
	for e in range(4):
		check(load("res://art/" + Defs.arte_estagio("batata_doce", e) + ".png") != null, "arte do estagio %d" % e)
	check(load("res://art/sprites/icone32_batata_doce.png") != null and load("res://art/sprites/icone32_semente_batata_doce.png") != null, "icones PixelLab 32")
	check(Defs.ITENS.has("batata_doce") and Defs.ITENS.has("semente_batata_doce") and Defs.PEDIDOS.any(func(p): return p.item == "batata_doce"), "itens e pedido do Teo")
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.gold = 2000
	var ids: Array = []
	for e in s.catalogo_mercearia():
		ids.append(String(e.id))
	check(ids.has("semente_batata_doce"), "primavera: a mercearia da Lucia vende a semente (balcao)")
	check(s.comprar_mercearia("semente_batata_doce").ok if s.has_method("comprar_mercearia") else s.comprar("semente_batata_doce").ok, "comprar a semente")
	# plantio na primavera: ciclo de 5 dias regando
	var m = FarmSim.new()
	m.clima_forcado = "sol"
	m.inv.semente_batata_doce = 3
	var plot := Vector2i(8, 13)
	m.soil[plot] = {"lavrado": true, "molhado": false, "cultura": "", "idade": 0}
	_por(m, Vector2i(8, 12), "baixo")
	m.tool_idx = 2
	m.semente_sel = "batata_doce"
	check(m.usar().ok and String(m.soil[plot].cultura) == "batata_doce" and int(m.inv.semente_batata_doce) == 2, "primavera: planta e consome 1 semente")
	for d in range(5):
		m.soil[plot].molhado = true
		m.dormir(false)
		_por(m, Vector2i(8, 12), "baixo")
	check(int(m.soil[plot].idade) >= 5 and Defs.estagio_visual(int(m.soil[plot].idade), 5) == 3, "maduro em 5 dias regados")
	m.tool_idx = 3
	var antes: int = int(m.inv.get("batata_doce", 0))
	check(m.usar().ok and int(m.inv.get("batata_doce", 0)) > antes, "colheita entrega a batata-doce")
	# verao: recusa e preserva a semente; o estoque da mercearia a esconde
	var v = FarmSim.new()
	v.clima_forcado = "sol"
	v.day = Defs.DIAS_ESTACAO + 3
	for k in ["semente_nabo", "semente_tomate", "semente_milho", "semente_abobora", "semente_mandioca"]:
		v.inv[k] = 0                                    # sem outra semente da epoca: o jogo nao escolhe outra cultura por ele
	v.inv.semente_batata_doce = 3
	v.soil[plot] = {"lavrado": true, "molhado": false, "cultura": "", "idade": 0}
	_por(v, Vector2i(8, 12), "baixo")
	v.tool_idx = 2
	v.semente_sel = "batata_doce"
	check(not v.usar().ok and int(v.inv.semente_batata_doce) == 3 and String(v.soil[plot].cultura) == "", "verao: recusa e preserva a semente")
	var vids: Array = []
	for e in v.catalogo_mercearia():
		vids.append(String(e.id))
	check(not vids.has("semente_batata_doce"), "verao: a mercearia nao oferece a semente")
	check(s.vizinhos.reacao_de("lucia", "batata_doce") == "gosta" and s.vizinhos.reacao_de("bento", "batata_doce") == "gosta" and s.vizinhos.reacao_de("teo", "batata_doce") == "neutro", "presente: Lucia e Bento gostam; Teo e neutro")
	print("BATATA_DOCE checks=%d falhas=%d" % [checks, falhas])
	print("BATATA_DOCE_OK" if falhas == 0 else "BATATA_DOCE_FALHA")
	quit(1 if falhas > 0 else 0)
