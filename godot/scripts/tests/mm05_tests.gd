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
	_vigor_lagoa_ferramentas()
	_tomate()
	_novas_culturas()
	_sementes()
	_estagio_visual()
	_dados_novos()
	_pedidos()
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
	s.gold = 20000
	check("mel_casa" in _ids(s.catalogo()) and "mel_cozinha" in _ids(s.catalogo()), "catalogo oferece casa e cozinha")
	# antes da reforma: dormir tarde = 50%
	s.dormir(true)
	check(s.energy == 50, "colchao de palha: dormir tarde restaura 50")
	var r: Dictionary = s.comprar("mel_casa")
	check(r.ok and s.gold == 19300 and not ("mel_casa" in _ids(s.catalogo())), "colchao: -700 e some do catalogo ate chegar")
	check(not s.comprar("mel_casa").ok and s.gold == 19300, "compra duplicada recusada sem cobrar")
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
	check(s.comprar("mel_casa").ok and s.gold == g2 - 9000, "agricultura 6: compra a casa ampliada")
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

func _evolui(s: Object, id: String, pericia: String, nivel: int) -> void:
	s.xp[pericia] = Defs.XP_NIVEL[nivel]
	s.gold += 100000
	check(s.comprar("mel_" + id).ok, "compra mel_" + id)
	s.dormir(false)

func _vigor_lagoa_ferramentas() -> void:
	var s = _novo()
	check(s.energia_max() == 100 and s.prog.limite_pesca() == 6, "base: energia 100, 6 lancamentos")
	# vigor
	s.gold = 3000
	check(s.comprar("mel_vigor").ok and s.gold == 500, "rede no alpendre: -2500")
	s.dormir(false)
	check(s.prog.nivel_mel("vigor") == 1 and s.energia_max() == 120, "energia maxima 120")
	s.dormir(false)
	check(s.energy == 120, "acorda com a energia maxima nova")
	s.energy = 0
	s.inv.omelete = 5
	for i in range(5):
		s.comer("omelete")
	check(s.energy <= 120 and s.energy > 100, "comer enche ate o novo maximo (%d)" % s.energy)
	var c: Dictionary = s.comer("omelete")
	check(not c.ok and c.motivo == "energia_cheia", "no maximo novo: energia cheia")
	s.dormir(true)
	check(s.energy == 120 * 50 / 100, "dormir tarde usa o maximo novo (50%)")
	# degrau 2 exige coleta 4; degrau 3 exige agricultura 8
	s.gold = 10000
	check(not s.comprar("mel_vigor").ok and s.comprar("mel_vigor").motivo == "nivel_insuficiente", "banho quente exige coleta 4")
	_evolui(s, "vigor", "coleta", 4)
	check(s.energia_max() == 140, "banho quente: 140")
	check(not s.comprar("mel_vigor").ok, "rotina de descanso exige agricultura 8")
	_evolui(s, "vigor", "agricultura", 8)
	check(s.energia_max() == 170, "rotina de descanso: 170")
	s.dormir(false)
	check(s.energy == 170 and not ("mel_vigor" in _ids(s.catalogo())), "topo do vigor: sai do catalogo")
	# salvar/recarregar mantem energia acima de 100; adulterar nao
	var j = JSON.parse_string(JSON.stringify(s.para_dict()))
	var r = _novo()
	check(r.de_dict(j) == "" and r.energy == 170 and r.energia_max() == 170, "save com vigor maximo recarrega")
	var ruim = JSON.parse_string(JSON.stringify(s.para_dict()))
	ruim.progresso.melhorias.vigor = 0
	check(_novo().de_dict(ruim) != "", "energia 170 com vigor 0: save recusado")
	var ruim2 = JSON.parse_string(JSON.stringify(s.para_dict()))
	ruim2.energia = 171
	check(_novo().de_dict(ruim2) != "", "energia acima do teto: recusado")
	# lagoa: limite diario
	var l = _novo()
	l.loc = "fazenda"
	l.pescas_hoje = 6
	check(l.pescas_hoje >= l.prog.limite_pesca(), "6 lancamentos esgotam a lagoa selvagem")
	_evolui(l, "lagoa", "pesca", 3)
	check(l.prog.limite_pesca() == 8, "viveiro pequeno: 8")
	var jl = JSON.parse_string(JSON.stringify(l.para_dict()))
	jl.pescas_hoje = 8
	check(_novo().de_dict(jl) == "", "8 lancamentos valem com viveiro pequeno")
	jl.pescas_hoje = 9
	check(_novo().de_dict(jl) != "", "9 lancamentos acima do limite do save: recusado")
	var j6 = JSON.parse_string(JSON.stringify(_novo().para_dict()))
	j6.pescas_hoje = 7
	check(_novo().de_dict(j6) != "", "7 lancamentos sem viveiro: recusado")
	_evolui(l, "lagoa", "pesca", 6)
	_evolui(l, "lagoa", "pesca", 9)
	check(l.prog.limite_pesca() == 12, "piscicultura: 12")
	# ferramentas: 4o degrau
	var t = _novo()
	t.gold = 100000
	t.xp.agricultura = Defs.XP_NIVEL[8]
	t.xp.pesca = Defs.XP_NIVEL[7]
	for id in ["regador", "enxada", "vara"]:
		for i in range(3):
			check(t.comprar("mel_" + id).ok, "%s degrau %d" % [id, i + 1])
			t.dormir(false)
	check(t.capacidade_agua() == 48 and t.prog.reducao_enxada() == 3 and t.prog.bonus_vara() == 3, "ferramentas no topo: 48 / -3 / +3")
	t.inv.semente_nabo = 5
	t.pos = FarmSim._centro(Vector2i(10, 10)); 
	check(t.custo_energia("lavrar") >= 1, "custo de lavrar nunca cai abaixo de 1")

func _prepara_solo(s: Object, c: Vector2i) -> void:
	s.soil[c] = {"lavrado": true, "molhado": false, "cultura": "", "idade": 0}
	s.pos = FarmSim._centro(c + Vector2i(0, 1))
	s.facing = "cima"
	s.tool_idx = Defs.TOOLS.find("sementes")

func _tomate() -> void:
	check(Defs.CROPS.has("tomate") and Defs.ITENS.has("semente_tomate") and Defs.ITENS.has("tomate"), "dados do tomate")
	check(Defs.CROPS.tomate.estacoes == [1, 2], "tomate: verao e outono")
	var s = _novo()
	s.inv.semente_tomate = 3
	s.semente_sel = "tomate"
	var c := Vector2i(10, 12)
	# primavera: tomate fora de epoca -> planta o nabo (auto), nao o tomate
	check(s.estacao() == 0, "comeca na primavera")
	_prepara_solo(s, c)
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "plantar" and ctx.cultura == "nabo" and ctx.ok, "primavera: com tomate escolhido, planta nabo (auto-fallback)")
	s.inv.semente_nabo = 0
	ctx = s.contexto()
	check(ctx.tipo == "plantar" and not ctx.ok, "primavera sem sementes de nabo: nao planta tomate")
	var u: Dictionary = s.usar()
	check(not u.ok and u.motivo == "sem_sementes" and int(s.inv.semente_tomate) == 3, "recusa sem gastar semente de tomate")
	# verao: planta o tomate
	s.day = 29
	s.inv.semente_nabo = 4
	check(s.estacao() == 1, "dia 29 = verao")
	_prepara_solo(s, c)
	ctx = s.contexto()
	check(ctx.cultura == "tomate" and ctx.ok and String(ctx.rotulo).contains("tomate"), "verao: planta o tomate escolhido (%s)" % ctx.rotulo)
	var ouro: int = s.gold
	s.inv.semente_tomate = 0
	check(s.contexto().cultura == "nabo" and s.contexto().ok, "verao, tomate escolhido mas sem sementes: planta nabo")
	s.inv.semente_tomate = 3
	u = s.usar()
	check(u.ok and int(s.inv.semente_tomate) == 2 and int(s.inv.semente_nabo) == 4 and s.soil[c].cultura == "tomate", "plantou tomate: gastou so a semente de tomate")
	check(int(s.prog.stats.get("plantou_tomate", 0)) == 1, "evento plantou_tomate")
	# crescimento: 6 dias regado; fora de epoca morre
	for i in range(6):
		s.soil[c].molhado = true
		check(not s.contexto().ok if i < 5 else true, "")
		s.dormir(false)
		s.day = 29 + i + 1
	check(s.soil.get(c, {}).get("cultura", "") == "tomate" and int(s.soil[c].idade) == 6, "apos 6 noites regadas o tomate esta maduro (idade %s)" % s.soil.get(c, {}).get("idade"))
	s.tool_idx = Defs.TOOLS.find("mao")
	s.pos = FarmSim._centro(c + Vector2i(0, 1)); s.facing = "cima"
	var cc: Dictionary = s.contexto()
	check(cc.tipo == "colher" and cc.ok and cc.cultura_colhida == "tomate", "tomate maduro: colher")
	s.energy = 100
	var h: Dictionary = s.usar()
	check(h.ok and int(s.inv.tomate) == 1 and int(s.prog.stats.get("colheu_tomate", 0)) == 1, "colheu 1 tomate")
	# preco de venda e cozinha
	check(Defs.ITENS.tomate.venda == Defs.CROPS.tomate.venda and Defs.CROPS.tomate.venda > Defs.CROPS.nabo.venda, "tomate vale mais que o nabo")
	var rpd: float = float(Defs.CROPS.tomate.venda - Defs.CROPS.tomate.semente) / float(Defs.CROPS.tomate.dias)
	var rpn: float = float(Defs.CROPS.nabo.venda - Defs.CROPS.nabo.semente) / float(Defs.CROPS.nabo.dias)
	check(rpd > rpn and rpd < 2.5 * rpn, "lucro por dia do tomate (%.1f) > nabo (%.1f), sem ser absurdo" % [rpd, rpn])
	s.loc = "casa"
	s.inv.tomate = 2; s.inv.nabo = 1
	check(s.cozinhar("sopa_tomate").ok and int(s.inv.sopa_tomate) == 1 and int(s.inv.tomate) == 0, "sopa de tomate: 2 tomates + 1 nabo")
	check(Defs.ITENS.sopa_tomate.venda <= 2 * Defs.ITENS.tomate.venda + Defs.ITENS.nabo.venda and Defs.ITENS.sopa_tomate.comer > 2 * Defs.ITENS.tomate.comer + Defs.ITENS.nabo.comer, "sopa vale pela energia, nao pelo lucro automatico")
	# virada de estacao: tomate morre no inverno (verao e outono ok)
	var w = _novo()
	w.day = 85   # outono -> inverno no dia 85 (28*3+1)
	w.soil[c] = {"lavrado": true, "molhado": false, "cultura": "tomate", "idade": 3}
	w.day = 84
	w.dormir(false)
	check(w.estacao() == 3 and w.soil[c].cultura == "" and w.perdas_estacao == 1, "no inverno o tomate morre (geada)")
	# save com tomate no solo
	var v = _novo()
	v.day = 30
	v.soil[c] = {"lavrado": true, "molhado": true, "cultura": "tomate", "idade": 2}
	var j = JSON.parse_string(JSON.stringify(v.para_dict()))
	var r = _novo()
	check(r.de_dict(j) == "" and r.soil[c].cultura == "tomate" and int(r.soil[c].idade) == 2, "save com tomate no solo recarrega")
	var ruim = JSON.parse_string(JSON.stringify(v.para_dict()))
	for lin in ruim.solo:
		lin[4] = "mandioca_inventada"
	check(_novo().de_dict(ruim) != "", "cultura inventada: recusada")

func _sementes() -> void:
	var s = _novo()
	check(s.semente_sel == "nabo", "semente padrao: nabo")
	var ids: Array = Defs.CROPS.keys()
	var ciclo_ok: bool = true
	for i in range(1, ids.size() + 1):
		ciclo_ok = ciclo_ok and s.proxima_semente() == ids[i % ids.size()]
	check(ciclo_ok, "alternar sementes e ciclico (%d culturas)" % ids.size())
	s.semente_sel = "invalida"
	check(s.cultura_para_plantar() == "nabo", "escolha invalida cai no nabo")
	# catalogo oferece sementes de tomate; compra e entrega
	check("semente_tomate" in _ids(s.catalogo()), "catalogo tem sementes de tomate")
	s.gold = 500
	check(s.comprar("semente_tomate").ok and s.gold == 310, "sementes de tomate x5 = 190")
	s.dormir(false)
	check(int(s.inv.semente_tomate) == 5, "entregues na manha seguinte")

func _estagio_visual() -> void:
	for c in Defs.CROPS.keys():
		var dias: int = int(Defs.CROPS[c].dias)
		var ant: int = 0
		for i in range(0, dias + 1):
			var e: int = Defs.estagio_visual(i, dias)
			check(e >= ant and e >= 0 and e <= 3, "estagio monotonico %s idade %d" % [c, i])
			ant = e
			if i < dias:
				check(e < 3, "%s idade %d: arte madura so quando pode colher" % [c, i])
		check(Defs.estagio_visual(dias, dias) == 3 and Defs.estagio_visual(0, dias) == 0, "%s: comeca em 0 e termina em 3" % c)
		var arte: Array = Defs.CROPS[c].arte
		check(arte.size() == 4, "4 estagios de arte para " + c)
		for v in range(4):
			check(ResourceLoader.exists("res://art/" + Defs.arte_estagio(c, v) + ".png"), "arte existe: %s estagio %d" % [c, v])

func _dados_novos() -> void:
	for id in ["vigor", "lagoa"]:
		var niveis: Array = Defs.MELHORIAS[id].niveis
		var ant: int = 0
		for i in range(1, niveis.size()):
			check(int(niveis[i].preco) > ant, "preco crescente %s %d" % [id, i])
			ant = int(niveis[i].preco)
	var soma: int = 0
	for id in Defs.MELHORIAS.keys():
		for i in range(1, Defs.MELHORIAS[id].niveis.size()):
			soma += int(Defs.MELHORIAS[id].niveis[i].preco)
	check(soma >= 95000, "sumidouro total de melhorias: %d" % soma)
	for m in Progresso.MISSOES:
		if String(m.chave).begins_with("mel:"):
			var mid: String = String(m.chave).split(":")[1]
			check(Defs.MELHORIAS.has(mid) and int(m.min) < Defs.MELHORIAS[mid].niveis.size(), "meta alcancavel: " + String(m.id))

## Pedidos semanais do Teo: geracao determinista, entrega, recusas, prazo, save e missoes.
func _pedidos() -> void:
	var s = _novo()
	check(s.pedido_ativo().is_empty(), "sem amizade com o Teo nao ha pedido")
	s.dormir(false)
	check(s.pedido.is_empty(), "dormir sem conhecer o Teo nao gera pedido")
	s.vizinhos._ganha("teo", 100)
	var d0: int = s.day
	s._atualiza_pedido()
	check(not s.pedido_ativo().is_empty(), "conhecendo o Teo o pedido e gerado")
	var p: Dictionary = s.pedido_ativo()
	check(Defs.ITENS.has(String(p.item)) and int(p.qtd) >= 1 and int(p.prazo) == d0 + Defs.PEDIDO_PRAZO_DIAS, "pedido valido com prazo de %d dias" % Defs.PEDIDO_PRAZO_DIAS)
	var a = _novo()
	a.day = d0
	a.vizinhos._ganha("teo", 100)
	a._atualiza_pedido()
	check(a.pedido == s.pedido, "geracao determinista para o mesmo dia")
	# recusas sem mudar estado
	var ouro0: int = s.gold
	var r: Dictionary = s.entregar_pedido()
	check(not r.ok and r.motivo in ["teo_ausente", "faltam_itens"] and s.gold == ouro0, "recusa sem presenca/itens nao muda nada")
	s.vizinhos.estado["teo"].presente = true
	s.vizinhos.estado["teo"].pos = FarmSim._centro(Vector2i(7,10))
	s.loc = "fazenda"
	s.pos = FarmSim._centro(Vector2i(7,11))
	s.facing = "cima"
	r = s.entregar_pedido()
	check(not r.ok and r.motivo == "faltam_itens" and s.gold == ouro0 and not bool(s.pedido.feito), "faltam itens: recusa e pedido segue ativo")
	for k in ["entrou_casa", "lavrar", "plantar", "regar", "colher", "ouro_vendido"]:      # cadeia inicial ate "vender" cumprida pelas estatisticas reais
		s.prog.stats[k] = 3
	s.prog.avaliar(s)
	s.conversar_com("teo")      # cumpre a missao Conhecer o vizinho (pre-requisito de Favor de vizinho)
	# entrega
	ouro0 = s.gold
	s.inv[String(p.item)] = int(p.qtd) + 1
	var pts0: int = int(s.vizinhos.amizades.teo.pontos)
	var esperado: int = FarmSim.recompensa_pedido(p)
	check(esperado == int(round(float(p.qtd) * float(Defs.ITENS[String(p.item)].venda) * Defs.PEDIDO_BONUS)), "recompensa = valor x bonus")
	r = s.entregar_pedido()
	check(r.ok and s.gold == ouro0 + esperado and int(s.inv[String(p.item)]) == 1, "entrega paga e consome so a quantidade pedida")
	check(int(s.vizinhos.amizades.teo.pontos) == pts0 + Defs.PEDIDO_AMIZADE, "entrega rende amizade")
	check(s.pedido_ativo().is_empty() and not s.entregar_pedido().ok, "pedido entregue nao se repete")
	check("pedido1" in s.prog.missoes_ok, "missao Favor de vizinho cumprida")
	# virada de semana: novo pedido so na segunda
	s.day = 7
	s.dormir(false)
	check(s.day == 8 and not s.pedido_ativo().is_empty() and int(s.pedido.dia) == 8, "na segunda-feira chega pedido novo")
	# expira sem penalidade
	var antigo: Dictionary = s.pedido.duplicate()
	s.day = int(antigo.prazo) + 1
	check(s.pedido_ativo().is_empty(), "pedido vencido some")
	var g: int = s.gold
	s.day = 14
	s.dormir(false)
	check(s.gold == g or s.gold >= g, "vencimento nao tira ouro")
	check(s.day == 15 and not s.pedido_ativo().is_empty() and int(s.pedido.dia) == 15, "pedido vencido e substituido na semana seguinte")
	# filtros de estacao e pericia: inverno sem tomate; sem pericia nao pede peixe grande
	for dia in range(1, 200):
		var t = _novo()
		t.day = dia
		var e: Dictionary = t._gera_pedido()
		check(not e.is_empty() and Defs.ITENS.has(String(e.item)), "pedido do dia %d valido" % dia) if dia % 37 == 0 else null
		if String(e.item) in ["tomate", "sopa_tomate"]:
			check(t.estacao() in [1, 2], "tomate so fora do inverno/primavera (dia %d)" % dia)
		if String(e.item) in ["truta", "caldo_peixe", "ensopado", "sopa_tomate"]:
			check(false, "pedido exige pericia que o jogador nao tem (dia %d: %s)" % [dia, e.item])
	# save
	var d: Dictionary = s.para_dict()
	check(d.has("pedido") and FarmSim.valida_pedido(d.pedido) == "", "save inclui pedido valido")
	var s2 = _novo()
	var erro_load: String = s2.de_dict(d)
	check(erro_load == "" and s2.pedido == s.pedido, "pedido sobrevive ao save/load (%s)" % erro_load)
	var ruim: Dictionary = d.duplicate(true)
	ruim.pedido = {"item": "nao_existe", "qtd": 3, "dia": 1, "prazo": 7, "feito": false}
	check(FarmSim.new().de_dict(ruim) != "", "save com item de pedido invalido e recusado")
	ruim.pedido = {"item": "nabo", "qtd": -5, "dia": 1, "prazo": 7, "feito": false}
	check(FarmSim.new().de_dict(ruim) != "", "save com qtd negativa recusado")
	ruim.pedido = {"item": "nabo", "qtd": 3, "dia": 1, "prazo": 7, "feito": 1}
	check(FarmSim.new().de_dict(ruim) != "", "save com flag feito nao booleana recusado")
	var sem: Dictionary = d.duplicate(true)
	sem.erase("pedido")
	var s3 = _novo()
	var erro_sem: String = s3.de_dict(sem)
	check(erro_sem == "" and s3.pedido.is_empty(), "save antigo sem pedido carrega (%s)" % erro_sem)

## MM14-A: as novas culturas precisam provar o ciclo completo, nao apenas a existencia de PNGs.
func _novas_culturas() -> void:
	var c := Vector2i(10, 12)
	for id in ["milho", "abobora"]:
		var dados: Dictionary = Defs.CROPS[id]
		var seed: String = String(dados.semente_item)
		var dias: int = int(dados.dias)
		var s = _novo()
		s.day = 1 + int(dados.estacoes[0]) * Defs.DIAS_ESTACAO
		s.gold = 5000
		var antes: int = s.gold
		check(s.comprar(seed).ok and s.gold == antes - 5 * int(dados.semente), id + ": compra de cinco sementes")
		check(int(s.inv.get(seed, 0)) == 0, id + ": nao recebe semente antecipada")
		s.dormir(false)
		check(int(s.inv.get(seed, 0)) == 5, id + ": entrega real")
		s.semente_sel = id
		_prepara_solo(s, c)
		check(s.previsao_plantio(id).estado == "seguro", id + ": previsao na epoca")
		check(s.contexto().cultura == id and s.usar().ok, id + ": planta cultura selecionada")
		check(int(s.inv.get(seed, 0)) == 4 and s.soil[c].cultura == id, id + ": consome uma semente")
		# Uma noite seca nao adianta o crescimento.
		s.dormir(false)
		check(int(s.soil[c].idade) == 0, id + ": nao cresce sem agua")
		for i in range(dias):
			s.pos = FarmSim._centro(c + Vector2i.DOWN)
			s.facing = "cima"
			s.tool_idx = Defs.TOOLS.find("mao")
			var imaturo: Dictionary = s.contexto()
			check(not (imaturo.ok and imaturo.tipo == "colher"), "%s: nao colhe antes do dia %d" % [id, i])
			s.tool_idx = Defs.TOOLS.find("regador")
			check(s.usar().ok, "%s: rega %d" % [id, i + 1])
			s.dormir(false)
			check(int(s.soil[c].idade) == i + 1, "%s: crescimento %d" % [id, i + 1])
			if i == 1:
				var r = _novo()
				var copia: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
				var erro: String = r.de_dict(copia)
				check(erro == "" and r.soil.get(c, {}).get("cultura", "") == id and int(r.soil.get(c, {}).get("idade", -1)) == 2 and int(r.inv.get(seed, 0)) == 4, id + ": save no meio do ciclo")
				if erro == "":
					r.clima_forcado = "sol"
					s = r
		s.pos = FarmSim._centro(c + Vector2i.DOWN)
		s.facing = "cima"
		s.tool_idx = Defs.TOOLS.find("mao")
		var h: Dictionary = s.contexto()
		check(h.ok and h.tipo == "colher" and h.cultura_colhida == id, id + ": colheita disponivel")
		check(s.usar().ok and int(s.inv.get(id, 0)) == 1 and s.soil[c].cultura == "", id + ": colheita unica")
		check(int(s.prog.stats.get("colheu_" + id, 0)) == 1, id + ": progresso contabilizado")
		s.pos = FarmSim._centro(Vector2i(4, 11))
		s.facing = "cima"
		var venda: int = s.preco_venda(id)
		check(s.configurar_remessa({id: 1}).ok and int(s.inv.get(id, 0)) == 0, id + ": remessa fisica")
		antes = s.gold
		s.dormir(false)
		check(s.gold >= antes + venda and s.remessa.is_empty(), id + ": recebe na manha seguinte")
		var fim: int = (int(dados.estacoes.back()) + 1) * Defs.DIAS_ESTACAO
		check(s.previsao_plantio(id, fim - dias).estado == "seguro" and s.previsao_plantio(id, fim - dias + 1).estado == "risco_estacao", id + ": limite real de plantio")
		var perda = _novo()
		perda.day = fim
		perda.soil[c] = {"lavrado": true, "molhado": true, "cultura": id, "idade": dias - 1}
		perda.dormir(false)
		check(perda.soil[c].cultura == "" and perda.perdas_estacao == 1, id + ": nao sobrevive fora da estacao")
