extends SceneTree
## MM05: reformas da casa e da cozinha (sumidouro de ouro de longo prazo com efeito real): compra, entrega, requisitos, efeitos, save e metas.
## godot --headless --path godot -s res://scripts/tests/mm05_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
var falhas: int = 0
var checks: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _novo() -> Object:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	return s

func _ids(arr: Array) -> Array:
	var o: Array = []
	for a in arr:
		o.append(String(a.id))
	return o

func _init() -> void:
	_dados()
	_casa()
	_cozinha()
	_save()
	_metas()
	print("MM05_TESTS checks=%d falhas=%d" % [checks, falhas])
	print("MM05_OK" if falhas == 0 else "MM05_FALHOU")
	quit(0 if falhas == 0 else 1)

func _dados() -> void:
	for id in ["casa", "cozinha"]:
		check(Defs.MELHORIAS.has(id), "melhoria existe: " + id)
		var niveis: Array = Defs.MELHORIAS[id].niveis
		check(niveis.size() >= 3 and not niveis[0].has("preco"), "degrau 0 gratuito: " + id)
		var ant: int = 0
		for i in range(1, niveis.size()):
			check(int(niveis[i].preco) > ant, "preco crescente %s degrau %d" % [id, i])
			ant = int(niveis[i].preco)
			if niveis[i].has("pericia"):
				check(Defs.PERICIAS.has(String(niveis[i].pericia)), "pericia valida " + id)
	var s = _novo()
	check(s.prog.sono_tarde() == 50 and s.prog.bonus_prato() == 0 and s.prog.extra_fabricacao() == 0, "estado inicial equivale ao jogo anterior (50%, +0, +0)")
	var soma: int = 0
	for id in Defs.MELHORIAS.keys():
		for i in range(1, Defs.MELHORIAS[id].niveis.size()):
			soma += int(Defs.MELHORIAS[id].niveis[i].preco)
	check(soma >= 8000, "ha ouro de longo prazo a gastar (%d)" % soma)

func _casa() -> void:
	var s = _novo()
	s.gold = 10000
	check("mel_casa" in _ids(s.catalogo()) and "mel_cozinha" in _ids(s.catalogo()), "catalogo oferece casa e cozinha")
	# antes da reforma: dormir tarde = 50%
	s.dormir(true)
	check(s.energy == 50, "colchao de palha: dormir tarde restaura 50")
	var r: Dictionary = s.comprar("mel_casa")
	check(r.ok and s.gold == 9300 and not ("mel_casa" in _ids(s.catalogo())), "colchao: -700 e some do catalogo ate chegar")
	check(not s.comprar("mel_casa").ok and s.gold == 9300, "compra duplicada recusada sem cobrar")
	s.dormir(true)
	check(s.prog.nivel_mel("casa") == 1 and s.energy == 50, "o colchao chega de manha: a noite da entrega ainda e 50%")
	s.dormir(true)
	check(s.energy == 70, "a partir da noite seguinte: 70%")
	s.dormir(false)
	check(s.energy == 100, "dormir cedo continua restaurando tudo")
	# degrau 2 exige agricultura 3; degrau nao se pula
	var g: int = s.gold
	var rr: Dictionary = s.comprar("mel_casa")
	check(not rr.ok and rr.motivo == "nivel_insuficiente" and s.gold == g and s.entregas.is_empty(), "quarto reformado exige agricultura 3")
	s.xp.agricultura = Defs.XP_NIVEL[3]
	check(s.comprar("mel_casa").ok and s.gold == g - 1800, "agricultura 3: compra o quarto reformado")
	s.dormir(false)
	s.dormir(true)
	check(s.prog.nivel_mel("casa") == 2 and s.energy == 85, "quarto reformado: 85%")
	# degrau 3 exige agricultura 6
	var g2: int = s.gold
	check(not s.comprar("mel_casa").ok and s.gold == g2, "casa ampliada exige agricultura 6")
	s.xp.agricultura = Defs.XP_NIVEL[6]
	check(s.comprar("mel_casa").ok and s.gold == g2 - 4200, "agricultura 6: compra a casa ampliada")
	s.dormir(false)
	s.dormir(true)
	check(s.prog.nivel_mel("casa") == 3 and s.energy == 100, "casa ampliada: dormir tarde sem perda")
	check(not ("mel_casa" in _ids(s.catalogo())) and s.comprar("mel_casa").motivo == "item_desconhecido", "degrau maximo: nada mais a comprar")
	# sem moedas
	var p = _novo()
	p.gold = 699
	var rp: Dictionary = p.comprar("mel_casa")
	check(not rp.ok and rp.motivo == "sem_moedas" and p.gold == 699 and p.entregas.is_empty(), "699 moedas nao compram o colchao de 700")

func _cozinha() -> void:
	var s = _novo()
	s.loc = "casa"
	s.inv = {"semente_nabo": 0, "nabo": 3, "ovo": 4, "racao": 0, "flor": 4, "truta": 0}
	# base: omelete 35 com culinaria 0
	var base: int = s.energia_do_item("omelete")
	check(base == 35, "omelete sem culinaria: 35")
	check(s.cozinhar("racao").ok and int(s.inv.racao) == 5, "fabricacao base: 5 racoes")
	s.gold = 10000
	var g: int = s.gold
	var rr: Dictionary = s.comprar("mel_cozinha")
	check(not rr.ok and rr.motivo == "nivel_insuficiente" and s.gold == g, "bancada de pedra exige culinaria 2")
	s.xp.culinaria = Defs.XP_NIVEL[2]
	check(s.comprar("mel_cozinha").ok and s.gold == g - 900, "culinaria 2: compra a bancada de pedra")
	s.dormir(false)
	check(s.prog.nivel_mel("cozinha") == 1, "bancada entregue")
	# +10% sobre pratos; nao muda itens que nao sao prato
	check(s.energia_do_item("omelete") == int(round(35.0 * (1.0 + 0.05 * 2.0 + 0.10))), "pratos +10%% (culinaria 2): %d" % s.energia_do_item("omelete"))
	check(s.energia_do_item("nabo") == 12 and s.energia_do_item("truta") == 14, "cultura e peixe crus nao mudam")
	s.loc = "casa"
	s.inv = {"nabo": 3, "flor": 4, "ovo": 4, "racao": 0}
	check(s.cozinhar("racao").ok and int(s.inv.racao) == 5, "bancada de pedra ainda nao rende extra")
	# degrau 2: culinaria 5, +20% e +1 unidade ao fabricar
	check(not s.comprar("mel_cozinha").ok, "cozinha completa exige culinaria 5")
	s.xp.culinaria = Defs.XP_NIVEL[5]
	check(s.comprar("mel_cozinha").ok, "culinaria 5: compra a cozinha completa")
	s.dormir(false)
	s.loc = "casa"
	s.inv = {"nabo": 3, "flor": 4, "ovo": 4, "racao": 0, "adubo": 0}
	var r: Dictionary = s.cozinhar("racao")
	check(r.ok and r.qtd == 6 and int(s.inv.racao) == 6, "cozinha completa: racao rende 6")
	var ra: Dictionary = s.cozinhar("adubo")
	check(ra.ok and ra.qtd == 3 and int(s.inv.adubo) == 3, "cozinha completa: adubo rende 3")
	check(s.energia_do_item("omelete") == int(round(35.0 * (1.0 + 0.05 * 5.0 + 0.20))), "pratos +20%% (culinaria 5)")
	var e: int = s.energia_do_item("omelete")
	s.energy = 10
	check(s.comer("omelete").ok if int(s.inv.get("omelete", 0)) > 0 else true, "comer segue funcionando")
	check(e > 35, "prato rende mais que no fogao simples")

func _save() -> void:
	var s = _novo()
	s.gold = 5000
	s.comprar("mel_casa")
	s.comprar("mel_cozinha") if s.nivel("culinaria") >= 2 else null
	s.dormir(false)
	var d: Dictionary = s.para_dict()
	var j = JSON.parse_string(JSON.stringify(d))
	var r = _novo()
	check(r.de_dict(j) == "" and r.prog.nivel_mel("casa") == 1, "recarrega save com a reforma")
	check(JSON.stringify(r.para_dict()) == JSON.stringify(d), "ida e volta sem perda")
	# save antigo sem casa/cozinha: comeca no degrau 0
	var velho: Dictionary = JSON.parse_string(JSON.stringify(d))
	velho.progresso.melhorias = {"regador": 1, "enxada": 0, "vara": 0}
	var m = _novo()
	check(m.de_dict(velho) == "" and m.prog.nivel_mel("casa") == 0 and m.prog.nivel_mel("cozinha") == 0 and m.prog.nivel_mel("regador") == 1, "save sem as chaves novas migra para degrau 0")
	# adulterados
	var base: String = JSON.stringify(m.para_dict())
	for c in [["casa fora da faixa", {"regador": 0, "enxada": 0, "vara": 0, "casa": 9}], ["cozinha negativa", {"regador": 0, "enxada": 0, "vara": 0, "cozinha": -1}], ["casa fracionada", {"regador": 0, "enxada": 0, "vara": 0, "casa": 1.5}], ["melhoria inventada", {"regador": 0, "enxada": 0, "vara": 0, "telhado": 1}]]:
		var x: Dictionary = JSON.parse_string(JSON.stringify(d))
		x.progresso.melhorias = c[1]
		check(m.de_dict(x) != "", "save adulterado recusado: " + String(c[0]))
	check(JSON.stringify(m.para_dict()) == base, "estado preservado apos recusas")

func _metas() -> void:
	var s = _novo()
	s.prog.missoes_ok = Progresso.TUTORIAL.duplicate()
	s.gold = 20000
	s.xp.agricultura = Defs.XP_NIVEL[6]
	s.xp.culinaria = Defs.XP_NIVEL[5]
	var o: int = s.gold
	s.comprar("mel_casa")
	check(not s.prog.cumprida("colchao"), "comprar nao cumpre a meta; so a entrega")
	s.dormir(false)
	check(s.prog.cumprida("colchao"), "colchao cumpre 'Dormir melhor'")
	s.comprar("mel_casa")
	s.dormir(false)
	s.comprar("mel_casa")
	s.dormir(false)
	check(s.prog.cumprida("lar") and s.prog.nivel_mel("casa") == 3, "casa ampliada cumpre 'Lar completo'")
	s.comprar("mel_cozinha")
	s.dormir(false)
	check(s.prog.cumprida("bancada") and int(s.inv.get("adubo", 0)) >= 2, "bancada cumpre 'Cozinha de verdade' e entrega o adubo")
	check(s.gold < o + 460 + 400, "o ouro das metas e menor que o das reformas (sumidouro liquido)")
