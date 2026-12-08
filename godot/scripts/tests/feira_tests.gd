extends SceneTree
## Feiras sazonais: calendario (1 por estacao, repete a cada ano), proxima feira, preco com bonus por categoria, cotacao = pagamento, bonus so no dia, eventos, missoes, save.
## godot --headless --path godot -s res://scripts/tests/feira_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Caixa = preload("res://scripts/ui/remessa.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
var falhas: int = 0
var checks: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _novo(dia: int) -> Object:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.day = dia
	s.prog.missoes_ok = Progresso.TUTORIAL.duplicate()
	return s

func _init() -> void:
	call_deferred("rodar")

func _textos(n: Node, acc: Array) -> Array:
	if n is Label:
		acc.append(String(n.text))
	for c in n.get_children():
		_textos(c, acc)
	return acc

func rodar() -> void:
	var s = _novo(1)
	# --- calendario: primavera 13, verao 14, outono 15, inverno 12; repete no ano 2
	var esperado := {13: "sementes", 42: "pesca", 71: "colheita", 96: "inverno", 125: "sementes", 154: "pesca"}
	for d in esperado:
		check(String(s.feira_do_dia(int(d)).get("id", "")) == String(esperado[d]), "feira do dia %d = %s" % [d, esperado[d]])
	var n_feiras: int = 0
	for d in range(1, 113):
		if not s.feira_do_dia(d).is_empty():
			n_feiras += 1
	check(n_feiras == 4, "exatamente 4 feiras em um ano (uma por estacao): %d" % n_feiras)
	for f in Defs.FEIRAS:
		check(int(f.dia) >= 1 and int(f.dia) < Defs.DIAS_ESTACAO and int(f.bonus) > 0 and int(f.bonus) <= 50 and not f.tipos.is_empty(), "feira %s com dados validos" % f.id)
		for t in f.tipos:
			var existe: bool = false
			for k in Defs.ITENS:
				if String(Defs.ITENS[k].get("tipo", "")) == String(t) and int(Defs.ITENS[k].get("venda", 0)) > 0:
					existe = true
			check(existe, "feira %s premia tipo '%s' que tem item vendavel" % [f.id, t])
	# --- proxima feira
	check(int(s.proxima_feira().dias) == 12 and s.proxima_feira().feira.id == "sementes", "do dia 1: sementes em 12 dias")
	s.day = 13
	check(int(s.proxima_feira().dias) == 0, "no dia da feira: hoje")
	s.day = 14
	check(s.proxima_feira().feira.id == "pesca" and int(s.proxima_feira().dias) == 28, "depois da feira: a proxima e a pesca em 28 dias")
	s.day = 97
	check(s.proxima_feira().feira.id == "sementes" and int(s.proxima_feira().dias) == 28, "depois do inverno: volta a primavera do ano 2")
	# --- preco: bonus so nas categorias premiadas, so no dia
	s.day = 13
	check(s.preco_venda("nabo") == 50 and s.preco_venda("flor") == 23, "sementes: nabo 40->50, flor 18->23 (arredonda)")
	check(s.preco_venda("ovo") == 12 and s.preco_venda("truta") == 45 and s.preco_venda("omelete") == 50, "sementes: ovo, truta e omelete sem bonus")
	check(s.preco_venda("semente_nabo") == 0 and s.preco_venda("inexistente") == 0, "sem preco de venda continua 0")
	s.day = 42
	check(s.preco_venda("carpa") == 35 and s.preco_venda("truta") == 56 and s.preco_venda("nabo") == 40, "pescaria: carpa 28->35, truta 45->56, nabo sem bonus")
	s.day = 71
	check(s.preco_venda("nabo") == 52 and s.preco_venda("sopa_tomate") == 286 and s.preco_venda("truta") == 45, "colheita (+30%): nabo 52, sopa 286, truta sem bonus")
	s.day = 96
	check(s.preco_venda("ovo") == 15 and s.preco_venda("ensopado") == 138, "inverno: ovo 12->15, ensopado 110->138")
	s.day = 12
	check(s.preco_venda("nabo") == 40, "dia anterior sem bonus")
	# --- cotacao e pagamento coincidem; extra registrado; eventos
	s = _novo(13)
	s.remessa = {"nabo": 4, "ovo": 5}
	s.inv.nabo = 0
	var pago_antes: int = s.gold
	check(s.cotar_remessa({"nabo": 4}) == 200, "cotacao na feira: 4 nabos = 200")
	s.dormir(false)
	check(int(s.prog.stats.ouro_vendido) == 4 * 50 + 5 * 12, "pagamento: 4 nabos com bonus + 5 ovos sem: %d" % int(s.prog.stats.ouro_vendido))
	check(s.gold - pago_antes == 4 * 50 + 5 * 12 + 80, "ouro = venda + recompensa da missao 'Dia de feira' (80)")
	check(int(s.prog.stats.get("ouro_feira", 0)) == 40 and "feira_venda" in s.log, "extra de feira (40) registrado e evento feira_venda")
	check("feira1" in s.prog.missoes_ok, "missao 'Dia de feira' cumprida e paga")
	check(not ("feira" in s.log), "dia 14 nao e feira: sem evento 'feira' na manha")
	var c = _novo(12)
	c.remessa = {"nabo": 4}
	var g0: int = c.gold
	c.dormir(false)
	check(int(c.prog.stats.ouro_vendido) == 160 and c.gold - g0 == 160 and not ("feira_venda" in c.log) and "feira" in c.log, "dia 12: sem bonus; amanha (13) e feira: evento 'feira' na manha")
	# --- venda fora da categoria premiada nao conta como venda de feira
	var o = _novo(13)
	o.remessa = {"ovo": 6}
	o.dormir(false)
	check(not ("feira_venda" in o.log) and not ("feira1" in o.prog.missoes_ok), "vender so ovos na feira de sementes: sem bonus nem missao")
	# --- 4 feiras = missao feira4
	var q = _novo(1)
	for d in [13, 42, 71, 96]:
		q.day = d
		q.remessa = {"nabo": 2, "carpa": 2, "ensopado": 1, "ovo": 1}
		q.dormir(false)
	check(int(q.prog.stats.get("feira_venda", 0)) == 4 and "feira4" in q.prog.missoes_ok, "quatro feiras vendidas: 'Freguês de feira' cumprida (stats=%s)" % q.prog.stats.get("feira_venda", 0))
	# --- save/carga preserva o extra de feira
	var d2: Dictionary = JSON.parse_string(JSON.stringify(q.para_dict()))
	var r = FarmSim.new()
	check(r.de_dict(d2) == "" and int(r.prog.stats.get("ouro_feira", 0)) == int(q.prog.stats.get("ouro_feira", 0)) and int(q.prog.stats.get("ouro_feira", 0)) > 0, "save/carga preserva ouro_feira")
	var ids: Array = []
	for m in Progresso.MISSOES:
		ids.append(String(m.id))
	check("feira1" in ids and "feira4" in ids and Progresso.missao("feira4").requer == ["feira1"], "missoes de feira existem e encadeiam")
	# --- interface: caixa de remessa mostra o preco de feira so no dia certo; diario mostra a proxima feira
	for caso in [[13, true], [12, false]]:
		var u = _novo(int(caso[0]))
		u.inv.nabo = 4
		u.inv.ovo = 2
		var cx = Caixa.new()
		root.add_child(cx)
		cx.abrir(u, ThemeDB.fallback_font)
		cx._definir("nabo", 4)
		var txt: String = " | ".join(_textos(cx, []))
		check(("50 moedas por unidade  (feira)" in txt) == bool(caso[1]) and ("40 moedas por unidade" in txt) == not bool(caso[1]), "remessa dia %d: preco de feira exibido=%s" % [caso[0], caso[1]])
		check(("Previsão da venda: %d moedas" % (200 if bool(caso[1]) else 160)) in txt, "remessa dia %d: previsao coerente com o pagamento" % caso[0])
		cx.queue_free()
		var m = Menu.new()
		root.add_child(m)
		m.abrir(u, ThemeDB.fallback_font, {})
		await process_frame
		m._ir("diario")
		await process_frame
		var t2: String = " | ".join(_textos(m, []))
		check(("Feira das Sementes hoje" in t2) if bool(caso[1]) else ("Feira das Sementes em 1 dia" in t2), "diario dia %d mostra a feira correta" % caso[0])
		m.queue_free()
	print("FEIRA_TESTES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("FEIRA_TESTES_OK")
	quit(0 if falhas == 0 else 1)
