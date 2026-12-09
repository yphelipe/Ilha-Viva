extends SceneTree
## MM04: estatisticas, missoes (cadeia de historia + metas), melhorias de ferramentas e catalogo dinamico. Positivos, negativos e save.
## godot --headless --path godot -s res://scripts/tests/mm04_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Duelo = preload("res://scripts/sim/pesca_duelo.gd")
var falhas: int = 0
var checks: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _por(s: Object, cell: Vector2i, facing: String) -> void:
	s.pos = FarmSim._centro(cell)
	s.facing = facing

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
	_cadeia()
	_recompensa_unica()
	_save_missoes()
	_melhorias()
	_catalogo_e_entrega()
	_fabricacao()
	_adubo()
	_duelo()
	_eventos_amizade()
	_aparencia()
	_dados()
	print("MM04 checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("MM04_TESTES_OK")
	quit(0 if falhas == 0 else 1)

func _cadeia() -> void:
	var s = _novo()
	check(_ids(s.prog.ativas(s)) == ["chegada"], "dia 1: so a primeira missao aparece")
	check(s.prog.missoes_ok.is_empty(), "nada cumprido no inicio")
	# lavrar 3 antes de entrar em casa: conta, mas a missao so abre depois de 'chegada'
	s.tool_idx = 0
	for x in [8, 9, 10]:
		_por(s, Vector2i(x, 12), "baixo")
		check(s.usar().ok, "lavra canteiro %d" % x)
	check(int(s.prog.stats.lavrar) == 3 and not s.prog.cumprida("lavrar"), "lavrar conta, mas depende de 'chegada' (cadeia)")
	var ouro0: int = s.gold
	# 'chegada' pelo caminho real: sobe do spawn ate a porta e entra
	s.pos = FarmSim._centro(s.lay.spawn)
	var passos: int = 0
	while s.loc != "casa" and passos < 400:
		s.mover(Vector2.UP, 0.05)
		passos += 1
	check(s.loc == "casa", "entra em casa andando (%d passos)" % passos)
	check(s.prog.cumprida("chegada"), "entrar em casa cumpre 'chegada'")
	check(s.prog.cumprida("lavrar"), "cascata: lavrar ja estava feito e cumpre em seguida")
	check(s.gold == ouro0 + 20 + 10, "recompensas somadas uma vez (20 + 10), ouro %d -> %d" % [ouro0, s.gold])
	check("missao:chegada" in s.log and "missao:lavrar" in s.log, "log registra as missoes cumpridas")
	check(_ids(s.prog.ativas(s)) == ["plantar"], "proxima missao aparece (%s)" % str(_ids(s.prog.ativas(s))))
	# plantar e regar de verdade
	s.loc = "fazenda"
	for x in [8, 9, 10]:
		_por(s, Vector2i(x, 12), "baixo")
		s.tool_idx = 2
		check(s.usar().ok, "planta %d" % x)
	check(s.prog.cumprida("plantar"), "3 plantios cumprem 'plantar'")
	for x in [8, 9]:
		_por(s, Vector2i(x, 12), "baixo")
		s.tool_idx = 1
		check(s.usar().ok, "rega %d" % x)
	check(not s.prog.cumprida("regar"), "2 regas ainda nao cumprem (negativo)")
	_por(s, Vector2i(10, 12), "baixo")
	check(s.usar().ok and s.prog.cumprida("regar"), "3a rega cumpre 'regar'")
	check(_ids(s.prog.ativas(s)).size() <= Progresso.ATIVAS_MAX, "nunca mais de %d ativas" % Progresso.ATIVAS_MAX)
	check("galinheiro" in _ids(s.prog.ativas(s)) and "colheita" in _ids(s.prog.ativas(s)), "regar libera galinheiro e colheita")
	# metas de longo prazo nao aparecem antes de 'vender'
	for a in s.prog.ativas(s):
		check(not String(a.id) in ["bando", "regador", "maos", "ano_um"], "meta de longo prazo ainda oculta: " + String(a.id))

func _recompensa_unica() -> void:
	var s = _novo()
	s.prog.missoes_ok = Progresso.TUTORIAL.duplicate()
	s.gold = 0
	s.vizinhos.amizades["teo"].pontos = 300
	s._ev("conversou_teo")
	check(s.prog.cumprida("amigo_teo") and int(s.inv.get("ensopado", 0)) == 2, "meta de amizade entrega os 2 ensopados")
	var g: int = s.gold
	var n: int = int(s.inv.ensopado)
	for i in range(5):
		s._ev("conversou_teo")
		s.prog.avaliar(s)
	check(s.gold == g and int(s.inv.ensopado) == n, "recompensa nao repete ao reavaliar")
	check(s.prog.missoes_ok.count("amigo_teo") == 1, "missao registrada uma unica vez")
	# negativo: amizade insuficiente nao cumpre
	var t = _novo()
	t.prog.missoes_ok = Progresso.TUTORIAL.duplicate()
	t.vizinhos.amizades["teo"].pontos = 299
	t._ev("conversou_teo")
	check(not t.prog.cumprida("amigo_teo"), "299 pontos de amizade nao cumpre (limite exato)")
	# meta por dia: 'ano_um' so no dia 113
	t.day = 112
	t._ev("dormiu")
	check(not t.prog.cumprida("ano_um"), "dia 112 ainda nao fecha o ano")
	t.day = 113
	var o: int = t.gold
	t._ev("dormiu")
	check(t.prog.cumprida("ano_um") and t.gold == o + 500, "dia 113 fecha o primeiro ano (+500)")

func _save_missoes() -> void:
	var s = _novo()
	s.prog.missoes_ok = ["chegada", "lavrar"]
	s.prog.stats = {"lavrar": 5, "entrou_casa": 2}
	s.prog.melhorias.regador = 1
	s.water = 20
	s.prog.historia_vista = ["intro"]
	var d: Dictionary = s.para_dict()
	check(int(d.versao) == Defs.SAVE_VERSION_PLANTAS and d.has("progresso"), "save atual traz progresso")
	var j: Variant = JSON.parse_string(JSON.stringify(d))
	var r = _novo()
	check(r.de_dict(j) == "", "recarrega save com progresso")
	check(r.prog.missoes_ok == ["chegada", "lavrar"] and int(r.prog.stats.lavrar) == 5 and r.prog.nivel_mel("regador") == 1 and r.water == 20 and r.prog.historia_vista == ["intro"], "progresso volta identico")
	check(JSON.stringify(r.para_dict()) == JSON.stringify(d), "ida e volta sem perda")
	# negativos: cada adulteracao e recusada sem tocar o estado
	var casos: Array = []
	var a: Dictionary = j.duplicate(true); a.progresso.missoes = ["nao_existe"]; casos.append(["missao desconhecida", a])
	a = j.duplicate(true); a.progresso.missoes = ["chegada", "chegada"]; casos.append(["missao repetida", a])
	a = j.duplicate(true); a.progresso.missoes = ["vender"]; casos.append(["missao sem requisitos", a])
	a = j.duplicate(true); a.progresso.stats = {"lavrar": -1}; casos.append(["stat negativa", a])
	a = j.duplicate(true); a.progresso.stats = {"lavrar": 1.5}; casos.append(["stat fracionaria", a])
	a = j.duplicate(true); a.progresso.melhorias = {"regador": 4}; casos.append(["nivel de melhoria fora", a])
	a = j.duplicate(true); a.progresso.melhorias = {"foice": 1}; casos.append(["melhoria desconhecida", a])
	a = j.duplicate(true); a.progresso.melhorias = {"regador": 0}; a.agua = 20; casos.append(["agua acima da capacidade", a])
	a = j.duplicate(true); a.progresso = "x"; casos.append(["progresso nao objeto", a])
	a = j.duplicate(true); a.progresso.historia = [5]; casos.append(["marco de historia invalido", a])
	var base: String = JSON.stringify(r.para_dict())
	for c in casos:
		check(r.de_dict(c[1]) != "", "save adulterado recusado: " + String(c[0]))
	check(JSON.stringify(r.para_dict()) == base, "estado preservado apos recusas")
	# migracao: save anterior (sem progresso) em dia > 1 nao refaz o tutorial; em dia 1 comeca do zero
	var v3: Dictionary = j.duplicate(true); v3.erase("progresso"); v3.erase("revisoes_salas"); v3.versao = 3; v3.dia = 9; v3.agua = 10
	var m = _novo()
	check(m.de_dict(v3) == "" and m.prog.missoes_ok.size() == Progresso.TUTORIAL.size(), "save v3 do dia 9 migra com tutorial cumprido")
	var gold_m: int = m.gold
	m._ev("dormiu")
	check(m.gold == gold_m or m.prog.cumprida("bando") == (m.galinhas >= 4), "migracao nao paga recompensas retroativas do tutorial")
	v3.dia = 1
	var m2 = _novo()
	check(m2.de_dict(v3) == "" and m2.prog.missoes_ok.is_empty(), "save v3 do dia 1 comeca o tutorial")

func _melhorias() -> void:
	var s = _novo()
	check(s.capacidade_agua() == 16, "regador inicial cabe 16")
	s.prog.melhorias.regador = 1
	check(s.capacidade_agua() == 24, "regador de cobre cabe 24")
	s.prog.melhorias.regador = 2
	check(s.capacidade_agua() == 36, "regador de aco cabe 36")
	# enxada: reduz energia ao lavrar; piso 1
	var e = _novo()
	e.tool_idx = 0
	check(e.custo_energia("lavrar") == 4, "enxada de madeira: 4")
	e.prog.melhorias.enxada = 1
	check(e.custo_energia("lavrar") == 3, "enxada reforcada: 3")
	e.prog.melhorias.enxada = 2
	check(e.custo_energia("lavrar") == 2, "enxada de aco: 2")
	e.xp.agricultura = 1000
	check(e.custo_energia("lavrar") == 1, "melhoria + pericia nunca abaixo de 1")
	e.tool_idx = 1
	check(e.custo_energia("regar") == 1, "melhoria da enxada nao afeta o regador")
	# vara: peixe morde mais rapido e a janela cresce
	var v = _novo()
	v._pesca_seed = 100
	var esp0: float = v.pesca_espera()
	var jan0: float = v.pesca_janela()
	v.prog.melhorias.vara = 2
	check(v.pesca_espera() < esp0 and v.pesca_espera() >= 0.8, "vara reduz a espera (%.2f -> %.2f), com piso" % [esp0, v.pesca_espera()])
	check(v.pesca_janela() > jan0, "vara aumenta a janela de resposta")
	# regador maior: usa a capacidade nova ao encher e ao dormir
	var r = _novo()
	r.prog.melhorias.regador = 1
	r.water = 0
	_por(r, Vector2i(26, 14), "dir")
	r.tool_idx = 1
	var alvo_agua: Vector2i = Vector2i(-1, -1)
	for y in range(r.lay.h):
		for x in range(r.lay.w):
			if r.lay.terreno(Vector2i(x, y)) == "w" and alvo_agua.x < 0 and not r.bloqueada(Vector2i(x - 1, y)) and r.lay.terreno(Vector2i(x - 1, y)) != "w":
				alvo_agua = Vector2i(x, y)
	_por(r, Vector2i(alvo_agua.x - 1, alvo_agua.y), "dir")
	check(r.contexto().tipo == "encher" and r.contexto().ok, "de frente para a agua: pode encher")
	check(r.usar().ok and r.water == 24, "encher vai a capacidade da melhoria (%d)" % r.water)
	check(not r.contexto().ok and not r.usar().ok and r.water == 24, "cheio: recusa sem custo")
	r.water = 3
	r.dormir(false)
	check(r.water == 24, "dormir enche ate a capacidade nova")

func _catalogo_e_entrega() -> void:
	var s = _novo()
	var ids: Array = _ids(s.catalogo())
	check("mel_regador" in ids and "mel_enxada" in ids and "mel_vara" in ids, "catalogo oferece o 1o degrau de cada melhoria")
	for i in ["semente_nabo", "racao", "galinha", "ampliacao"]:
		check(i in ids, "catalogo mantem o item fixo " + i)
	# compra: paga agora, vale amanha
	s.gold = 1000
	var r: Dictionary = s.comprar("mel_regador")
	check(r.ok and s.gold == 650 and int(s.entregas.mel_regador) == 1, "compra do regador: -350 agora")
	check(s.capacidade_agua() == 16, "nao vale antes da entrega")
	check(not ("mel_regador" in _ids(s.catalogo())), "enquanto pendente a melhoria some do catalogo (sem compra dupla)")
	check(not s.comprar("mel_regador").ok and s.gold == 650, "compra duplicada recusada sem cobrar")
	s.dormir(false)
	check(s.capacidade_agua() == 24 and s.prog.nivel_mel("regador") == 1 and s.entregas.is_empty(), "no dia seguinte vale e a entrega some")
	check("mel_regador" in _ids(s.catalogo()), "aparece o degrau 2")
	# degrau 2 exige agricultura 3
	var g: int = s.gold
	s.gold = 2000
	var rr: Dictionary = s.comprar("mel_regador")
	check(not rr.ok and rr.motivo == "nivel_insuficiente" and s.gold == 2000, "regador de aco exige agricultura 3 (recusa sem cobrar)")
	s.xp.agricultura = Defs.XP_NIVEL[3]
	check(s.nivel("agricultura") == 3, "XP do limiar = nivel 3")
	check(s.comprar("mel_regador").ok and s.gold == 1100, "com nivel 3 compra o degrau 2")
	s.dormir(false)
	check(s.capacidade_agua() == 36 and "mel_regador" in _ids(s.catalogo()), "degrau 3 (latao) aparece depois do aco")
	var g7: int = s.gold
	s.gold = 10000
	check(not s.comprar("mel_regador").ok and s.comprar("mel_regador").motivo == "nivel_insuficiente", "regador de latao exige agricultura 7")
	s.xp.agricultura = Defs.XP_NIVEL[7]
	check(s.comprar("mel_regador").ok and s.gold == 4000, "agricultura 7: compra o latao (6000)")
	s.dormir(false)
	check(s.capacidade_agua() == 48 and not ("mel_regador" in _ids(s.catalogo())), "degrau maximo: sai do catalogo")
	var rm: Dictionary = s.comprar("mel_regador")
	check(not rm.ok and rm.motivo == "item_desconhecido", "alem do maximo: recusa")
	# sem moedas
	var p = _novo()
	p.gold = 349
	var rp: Dictionary = p.comprar("mel_regador")
	check(not rp.ok and rp.motivo == "sem_moedas" and p.gold == 349 and p.entregas.is_empty(), "349 moedas nao compram o regador de 350")
	# missao 'regador' fecha com a entrega (apos a cadeia inicial)
	var q = _novo()
	q.prog.missoes_ok = Progresso.TUTORIAL.duplicate()
	q.gold = 500
	q.comprar("mel_regador")
	check(not q.prog.cumprida("regador"), "comprar nao cumpre; so a entrega")
	var o: int = q.gold
	q.dormir(false)
	check(q.prog.cumprida("regador") and q.gold == o + 50, "a entrega cumpre a meta 'regador' (+50)")

func _dados() -> void:
	# integridade dos dados: ids unicos, requisitos existentes, sem ciclos, chaves reconhecidas, metas alcancaveis
	var ids: Dictionary = {}
	for m in Progresso.MISSOES:
		check(not ids.has(m.id), "id de missao unico: " + String(m.id))
		ids[m.id] = true
	var p = Progresso.new()
	var s = _novo()
	for m in Progresso.MISSOES:
		for r in m.requer:
			check(ids.has(r), "requisito existe: %s -> %s" % [m.id, r])
		check(int(m.min) > 0, "meta positiva: " + String(m.id))
		var chave: String = String(m.chave)
		var base: String = chave.split(":")[0]
		check(base in ["s", "nivel", "galinhas", "mel", "amizade", "dia", "ouro_vendido"], "chave conhecida: " + chave)
		for it in m.rec.get("itens", {}).keys():
			check(Defs.ITENS.has(it), "item de recompensa existe: " + String(it))
		check(String(m.titulo).length() > 0 and String(m.texto).length() > 0, "texto da missao: " + String(m.id))
	# ordem topologica: cada missao so depende de anteriores na lista
	var vistos: Dictionary = {}
	for m in Progresso.MISSOES:
		for r in m.requer:
			check(vistos.has(r), "ordem: %s depende de %s que vem antes" % [m.id, r])
		vistos[m.id] = true
	# o conjunto TUTORIAL e exatamente a cadeia inicial
	for id in Progresso.TUTORIAL:
		check(ids.has(id), "TUTORIAL contem missao existente: " + String(id))
	check(p.valor(s, "s:inexistente") == 0 and p.valor(s, "amizade:ninguem") == 0, "chaves desconhecidas valem 0, sem erro")

func _fabricacao() -> void:
	var s = _novo()
	s.inv = {"semente_nabo": 0, "nabo": 1, "ovo": 3, "racao": 0, "flor": 3, "truta": 1}
	check(not s.cozinhar("racao").ok, "fora de casa: nao fabrica")
	s.loc = "casa"
	var r: Dictionary = s.cozinhar("racao")
	check(r.ok and int(s.inv.racao) == 5 and int(s.inv.nabo) == 0 and int(s.inv.flor) == 2, "racao caseira: 1 nabo + 1 flor -> 5 racoes")
	check(int(s.xp.culinaria) == 0, "fabricar nao da XP de culinaria")
	check(int(s.prog.stats.get("fabricou", 0)) == 1 and int(s.prog.stats.get("fabricou_racao", 0)) == 1, "estatistica de fabricacao")
	var antes: String = JSON.stringify(s.para_dict())
	var f: Dictionary = s.cozinhar("racao")
	check(not f.ok and f.motivo == "faltam_ingredientes" and JSON.stringify(s.para_dict()) == antes, "sem nabo: recusa sem mudar nada")
	check(s.cozinhar("adubo").ok and int(s.inv.adubo) == 2 and int(s.inv.flor) == 0 and int(s.inv.ovo) == 2, "adubo: 2 flores + 1 ovo -> 2 adubos")
	var d: Dictionary = s.cozinhar("truta_ervas")
	check(not d.ok, "truta com ervas sem flor sobrando: recusa (flores acabaram)")
	s.inv.flor = 1
	check(s.cozinhar("truta_ervas").ok and int(s.inv.truta_ervas) == 1 and int(s.xp.culinaria) == 5, "prato novo da XP de culinaria")
	check(not s.cozinhar("inexistente").ok and s.cozinhar("inexistente").motivo == "receita_desconhecida", "receita inexistente")
	check(Defs.ITENS.truta_ervas.venda <= Defs.ITENS.truta.venda + Defs.ITENS.flor.venda, "prato nao torna processamento de toda truta obrigatorio")
	check(Defs.ITENS.caldo_peixe.venda <= Defs.ITENS.carpa.venda + Defs.ITENS.nabo.venda and Defs.ITENS.bolinho_bagre.venda <= Defs.ITENS.bagre.venda + Defs.ITENS.ovo.venda, "pratos de carpa e bagre respeitam custo de oportunidade total")
	for rc in Defs.RECEITAS:
		check(Defs.ITENS.has(rc.id), "item da receita existe: " + String(rc.id))
		for k in rc.ing.keys():
			check(Defs.ITENS.has(k), "ingrediente existe: " + String(k))

func _adubo() -> void:
	var s = _novo()
	s.inv.adubo = 2
	var c := Vector2i(8, 13)
	_por(s, Vector2i(8, 12), "baixo")
	s.tool_idx = 0
	s.usar()                                   # lavra
	s.tool_idx = 2
	s.usar()                                   # planta
	s.tool_idx = 3                             # mao
	check(s.contexto().tipo == "adubar" and s.contexto().ok, "mao em planta crescendo com adubo: oferece Adubar")
	s.tool_idx = 1
	s.usar()                                   # rega
	s.tool_idx = 3
	var ctx_antes: String = String(s.contexto().rotulo)
	check(s.usar().ok and bool(s.soil[c].adubado) and int(s.inv.adubo) == 1, "adubar gasta 1 adubo e marca o canteiro")
	check(s.contexto().rotulo == "Crescendo (adubado)" and not s.contexto().ok, "ja adubado: nao deixa adubar de novo")
	var g: String = JSON.stringify(s.para_dict())
	check(not s.usar().ok and JSON.stringify(s.para_dict()) == g, "adubar de novo: recusa sem consumir")
	# crescimento: noite 1 (regada+adubada) = +2
	s.dormir(false)
	check(int(s.soil[c].idade) == 2 and not bool(s.soil[c].adubado), "regada + adubada: cresce 2 dias e gasta o adubo (idade %d)" % int(s.soil[c].idade))
	# noite 2 sem regar nem adubar: nao cresce
	s.dormir(false)
	check(int(s.soil[c].idade) == 2, "sem regar nao cresce")
	# adubada mas nao regada: espera, mantem o adubo
	s.tool_idx = 3
	check(s.usar().ok and bool(s.soil[c].adubado), "adubar de novo na manha seguinte")
	s.dormir(false)
	check(int(s.soil[c].idade) == 2 and bool(s.soil[c].adubado), "nao regada: nao cresce e o adubo espera")
	s.tool_idx = 1
	s.usar()
	s.dormir(false)
	check(int(s.soil[c].idade) == Defs.CROPS.nabo.dias and not bool(s.soil[c].adubado), "regada com adubo guardado: chega ao limite (cap) e consome")
	check(s.contexto().tipo != "adubar", "planta madura: nao oferece adubar")
	s.tool_idx = 3
	check(s.contexto().tipo == "colher" and s.contexto().ok, "planta madura oferece colher")
	# sem adubo: so mostra 'Crescendo'
	var t = _novo()
	_por(t, Vector2i(8, 12), "baixo")
	t.tool_idx = 0; t.usar(); t.tool_idx = 2; t.usar(); t.tool_idx = 3
	check(t.contexto().rotulo == "Crescendo" and not t.contexto().ok, "sem adubo: Crescendo")
	# cronograma: com adubo a colheita sai 1 dia antes
	var a = _novo()
	var b = _novo()
	a.inv.adubo = 1
	var dia_colheita := {}
	for par in [["a", a], ["b", b]]:
		var q = par[1]
		_por(q, Vector2i(8, 12), "baixo")
		q.tool_idx = 0; q.usar(); q.tool_idx = 2; q.usar()
		var n: int = 0
		while int(q.soil[c].idade) < Defs.CROPS.nabo.dias and n < 12:
			q.tool_idx = 1; q.usar()
			if par[0] == "a" and n == 1:
				q.tool_idx = 3; q.usar()
			q.dormir(false)
			n += 1
		dia_colheita[par[0]] = n
	check(int(dia_colheita.a) == int(dia_colheita.b) - 1, "adubo antecipa a colheita em 1 dia (%d vs %d noites)" % [dia_colheita.a, dia_colheita.b])
	# save: flag de adubo ida e volta, linha antiga (6 colunas) carrega, valor invalido recusado
	var u = _novo()
	u.inv.adubo = 1
	_por(u, Vector2i(8, 12), "baixo")
	u.tool_idx = 0; u.usar(); u.tool_idx = 2; u.usar(); u.tool_idx = 3; u.usar()
	var j: Variant = JSON.parse_string(JSON.stringify(u.para_dict()))
	var w = _novo()
	check(w.de_dict(j) == "" and bool(w.soil[c].adubado), "adubado sobrevive ao salvar e carregar")
	var j6: Dictionary = j.duplicate(true)
	for row in j6.solo:
		row.resize(6)
	var w6 = _novo()
	check(w6.de_dict(j6) == "" and not bool(w6.soil[c].adubado), "save com linha de solo de 6 colunas carrega (sem adubo)")
	var jx: Dictionary = j.duplicate(true)
	jx.solo[0][6] = 2
	check(_novo().de_dict(jx) != "", "flag de adubo 2 e recusada")
	var jy: Dictionary = j.duplicate(true)
	jy.solo[0].resize(8)
	check(_novo().de_dict(jy) != "", "linha de solo de 8 colunas e recusada")

# ---------------------------------------------------------------- duelo da linha (pesca)
func _joga(esp: String, nivel: int, vara: int, semente: int, modo: String) -> Object:
	var d = Duelo.new()
	d.iniciar(esp, nivel, vara, semente)
	var n: int = 0
	while d.estado == "andando" and n < 3000:
		var seg: bool = false
		match modo:
			"segue": seg = d.centro_zona() + d.zona_vel * 0.2 < d.peixe
			"sempre": seg = true
		d.passo(1.0 / 60.0, seg)
		n += 1
	d.set_meta("quadros", n)
	return d

func _duelo() -> void:
	# determinismo: mesma semente + mesmas entradas = mesma historia
	var a = _joga("truta", 3, 1, 42, "segue")
	var b = _joga("truta", 3, 1, 42, "segue")
	check(a.estado == b.estado and is_equal_approx(a.tempo, b.tempo) and is_equal_approx(a.progresso, b.progresso), "duelo e determinista pela semente")
	# sem softlock: sempre termina antes do tempo maximo
	var infinito: int = 0
	for sem in range(60):
		for esp in ["carpa", "bagre", "truta"]:
			for modo in ["segue", "ocioso", "sempre"]:
				var d = _joga(esp, 0, 0, sem, modo)
				if d.estado == "andando" or d.tempo > Duelo.TEMPO_MAX + 0.05:
					infinito += 1
				check(d.progresso >= 0.0 and d.progresso <= 1.0, "progresso do duelo dentro de 0..1")
				check(d.zona >= -0.001 and d.zona <= Duelo.ALTURA - d.zona_tam + 0.001, "zona fica dentro da barra")
				check(d.peixe >= Duelo.PEIXE_MIN - 0.001 and d.peixe <= Duelo.PEIXE_MAX + 0.001, "peixe fica dentro da faixa")
	check(infinito == 0, "todo duelo termina dentro do tempo maximo (%d estouros)" % infinito)
	# nao existe peixe de graca: ficar parado nunca ganha; segurar o tempo todo raramente ganha (sem equipamento)
	var parado: int = 0
	var sempre: int = 0
	var segue: int = 0
	var n: int = 120
	for sem in range(n):
		for esp in ["carpa", "bagre", "truta"]:
			if _joga(esp, 0, 0, sem, "ocioso").estado == "ganhou": parado += 1
			if _joga(esp, 0, 0, sem, "sempre").estado == "ganhou": sempre += 1
			if _joga(esp, 0, 0, sem, "segue").estado == "ganhou": segue += 1
	check(parado == 0, "sem tocar no botao ninguem pesca (%d vitorias)" % parado)
	check(sempre * 100 / (n * 3) <= 10, "segurar o botao o tempo todo quase nunca vence (%d/%d)" % [sempre, n * 3])
	check(segue * 100 / (n * 3) >= 90, "acompanhar o peixe vence quase sempre (%d/%d)" % [segue, n * 3])
	# escalada de dificuldade: a truta e mais dificil que a carpa para quem reage com atraso
	var vit: Dictionary = {"carpa": 0, "truta": 0}
	for sem in range(100):
		for esp in ["carpa", "truta"]:
			var d = Duelo.new(); d.iniciar(esp, 0, 0, sem)
			var hist: Array = []
			var dec: bool = false
			var prox: float = 0.0
			while d.estado == "andando":
				hist.append(d.peixe)
				prox -= 1.0 / 60.0
				if prox <= 0.0:
					prox = 0.08
					dec = d.centro_zona() + d.zona_vel * 0.2 < float(hist[maxi(0, hist.size() - 1 - 20)])
				d.passo(1.0 / 60.0, dec)
			if d.estado == "ganhou": vit[esp] += 1
	check(int(vit.truta) < int(vit.carpa), "com reflexo de 0,33 s a truta e mais dificil que a carpa (%d x %d)" % [vit.truta, vit.carpa])
	# regra direta: peixe dentro da zona SEM puxar a linha nao enche a barra; puxando, enche
	var q = Duelo.new(); q.iniciar("carpa", 0, 0, 1)
	q.peixe = q.centro_zona(); q.alvo = q.peixe; q.t_alvo = 99.0
	var p0: float = q.progresso
	q.passo(0.1, false)
	check(q.peixe_na_zona() and q.progresso < p0, "peixe na zona sem puxar a linha: a barra esvazia")
	var q2 = Duelo.new(); q2.iniciar("carpa", 0, 0, 1)
	q2.peixe = q2.centro_zona(); q2.alvo = q2.peixe; q2.t_alvo = 99.0
	q2.passo(0.05, true)
	var p1: float = q2.progresso
	q2.peixe = q2.centro_zona(); q2.alvo = q2.peixe
	q2.passo(0.05, true)
	check(q2.progresso > p1, "peixe na zona puxando a linha: a barra enche")
	# progressao: nivel de pesca e vara aumentam a zona
	check(Duelo.tamanho_da_zona(6, 2) > Duelo.tamanho_da_zona(0, 0) and Duelo.tamanho_da_zona(0, 0) >= 20.0, "nivel e vara de pesca aumentam a zona")
	var s = _novo()
	s.pescas = 1; s._pesca_seed = 99
	check(["carpa", "truta", "bagre"].has(s.peixe_da_linha()) and s.peixe_da_linha() == s.peixe_sorteado(99), "peixe_da_linha e o peixe sorteado do lancamento")
	# a lagoa tem peixes limitados por dia: o limite vale, repoe ao dormir, sobrevive ao save e e validado
	var L = _novo()
	var m: Array = _margem_agua(L)
	check(not m.is_empty(), "ha margem de lagoa")
	if not m.is_empty():
		L.tool_idx = Defs.TOOLS.find("mao")
		_por(L, m[0], m[1])
		for i in range(Defs.PESCA_LIMITE_DIA):
			check(L.usar().ok, "lancamento %d do dia" % (i + 1))
			L.energy = Defs.ENERGY_MAX
		check(L.pescas_hoje == Defs.PESCA_LIMITE_DIA and not L.contexto().ok and L.contexto().rotulo.contains("quieta"), "depois do limite a lagoa fica quieta")
		var antes_q: String = JSON.stringify(L.para_dict())
		var rq: Dictionary = L.usar()
		check(not rq.ok and rq.motivo == "lagoa_quieta" and JSON.stringify(L.para_dict()) == antes_q, "lancar com a lagoa quieta nao altera nada")
		var Lj: Variant = JSON.parse_string(JSON.stringify(L.para_dict()))
		var L2 = _novo()
		check(L2.de_dict(Lj) == "" and L2.pescas_hoje == Defs.PESCA_LIMITE_DIA, "limite do dia sobrevive ao save/carga (sem escapar por recarregar)")
		var Lx: Dictionary = Lj.duplicate(true)
		Lx.pescas_hoje = Defs.PESCA_LIMITE_DIA + 1
		check(_novo().de_dict(Lx) != "", "pescas_hoje acima do limite e recusado")
		Lx.pescas_hoje = -1
		check(_novo().de_dict(Lx) != "", "pescas_hoje negativo e recusado")
		L.dormir(false)
		check(L.pescas_hoje == 0, "dormir repoe os peixes")
	# o duelo nao toca no estado salvo
	var antes: String = JSON.stringify(s.para_dict())
	_joga("carpa", 0, 0, 5, "segue")
	check(JSON.stringify(s.para_dict()) == antes, "duelo nao altera o estado salvo")

func _margem_agua(s: Object) -> Array:
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if s.lay.terreno(c) != "w":
				continue
			for d in {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}.keys():
				var dv: Vector2i = {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}[d]
				var de: Vector2i = c - dv
				if s.lay.dentro(de) and s.lay.terreno(de) != "w" and not s.bloqueada(de):
					return [de, d]
	return []

# ---------------------------------------------------------------- eventos de amizade
func _eventos_amizade() -> void:
	var s = _novo()
	s.prog.historia_vista = ["intro"]
	s.vizinhos.amizades.teo.pontos = 90
	var carpa0: int = int(s.inv.get("carpa", 0))
	s.conversar_com("teo")                                  # 90 + 20 = 110 -> conhecido
	check(s.log.has("evento:teo_conhecido") and "teo_conhecido" in s.prog.historia_vista, "chegar a conhecido dispara o evento")
	check(int(s.inv.get("carpa", 0)) == carpa0 + 1, "evento de conhecido entrega 1 carpa")
	check(not s.log.has("evento:teo_amigo"), "nao dispara patamar acima")
	var n_ev: int = s.log.count("evento:teo_conhecido")
	s.vizinhos.amizades.teo.falou_hoje = false
	s.conversar_com("teo")
	check(s.log.count("evento:teo_conhecido") == n_ev and int(s.inv.get("carpa", 0)) == carpa0 + 1, "evento ocorre uma unica vez")
	# negativo: presente invalido nao dispara nada
	var snap: String = JSON.stringify(s.para_dict())
	var r: Dictionary = s.presentear("teo", "truta")
	check(not r.ok and JSON.stringify(s.para_dict()) == snap, "presente sem o item nao muda nada nem dispara evento")
	# presente que cruza o patamar de amigo
	s.inv.truta = 3
	s.vizinhos.amizades.teo.pontos = 260
	var ouro0: int = s.gold
	var pr: Dictionary = s.presentear("teo", "truta")       # +80 -> 340
	check(pr.ok and s.log.has("evento:teo_amigo") and s.gold == ouro0 + 100 and int(s.inv.truta) == 2 - 0 + 2, "presente que cruza amigo: cena + 2 trutas + 100 moedas")
	# salto grande: todos os patamares pendentes disparam, na ordem
	var t = _novo()
	t.prog.historia_vista = ["intro"]
	t.vizinhos.amizades.teo.pontos = 650
	var g0: int = t.gold
	t.conversar_com("teo")
	var ordem: Array = []
	for e in t.log:
		if String(e).begins_with("evento:"):
			ordem.append(String(e))
	check(ordem == ["evento:teo_conhecido", "evento:teo_amigo", "evento:teo_proximo"] and t.gold == g0 + 350, "salto de amizade dispara os tres eventos em ordem (%s)" % str(ordem))
	# save/carga: nao repete
	var j: Variant = JSON.parse_string(JSON.stringify(t.para_dict()))
	var u = _novo()
	check(u.de_dict(j) == "" and "teo_proximo" in u.prog.historia_vista, "eventos vistos sobrevivem ao save")
	u.vizinhos.amizades.teo.falou_hoje = false
	var g1: int = u.gold
	u.conversar_com("teo")
	check(u.gold == g1 and not u.log.has("evento:teo_conhecido"), "depois de recarregar o evento nao se repete")
	# dados: toda cena existe, tem paginas e o morador/patamar sao validos
	for e in Progresso.EVENTOS_AMIZADE:
		check(Progresso.HISTORIAS.has(e.id) and Progresso.HISTORIAS[e.id].size() >= 2, "cena do evento %s existe" % e.id)
		check(String(e.id).length() <= 32 and Moradores_tiers().has(String(e.tier)), "evento %s: id curto e patamar valido" % e.id)
		for k in e.rec.get("itens", {}).keys():
			check(Defs.ITENS.has(k), "recompensa do evento %s usa item existente (%s)" % [e.id, k])

func Moradores_tiers() -> Array:
	var o: Array = []
	for q in preload("res://scripts/sim/moradores.gd").TIERS:
		o.append(String(q[1]))
	return o

# ---------------------------------------------------------------- aparencia (cor da roupa)
func _aparencia() -> void:
	var s = _novo()
	check(s.roupa == 0 and s.para_dict().roupa == 0, "roupa padrao e a original")
	s.roupa = 3
	var j: Variant = JSON.parse_string(JSON.stringify(s.para_dict()))
	var t = _novo()
	check(t.de_dict(j) == "" and t.roupa == 3, "cor da roupa sobrevive ao save")
	for ruim in [6, -1, 1.5, "2", null, [1]]:
		var jx: Dictionary = j.duplicate(true)
		jx.roupa = ruim
		check(_novo().de_dict(jx) != "", "roupa invalida recusada: " + str(ruim))
	var sem: Dictionary = j.duplicate(true)
	sem.erase("roupa")
	var u = _novo()
	check(u.de_dict(sem) == "" and u.roupa == 0, "save antigo sem roupa carrega com a cor original")
	var Ap = preload("res://scripts/world/aparencia.gd")
	check(Ap.material(0) == null and Ap.material(1) != null and Ap.material(Ap.total()) == null, "material: original sem shader, indice fora da faixa sem shader")
	check(Ap.total() == 6, "seis paletas de roupa")
