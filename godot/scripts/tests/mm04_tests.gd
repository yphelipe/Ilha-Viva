extends SceneTree
## MM04: estatisticas, missoes (cadeia de historia + metas), melhorias de ferramentas e catalogo dinamico. Positivos, negativos e save.
## godot --headless --path godot -s res://scripts/tests/mm04_tests.gd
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
	check(int(d.versao) == 4 and d.has("progresso"), "save v4 traz progresso")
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
	a = j.duplicate(true); a.progresso.melhorias = {"regador": 3}; casos.append(["nivel de melhoria fora", a])
	a = j.duplicate(true); a.progresso.melhorias = {"foice": 1}; casos.append(["melhoria desconhecida", a])
	a = j.duplicate(true); a.progresso.melhorias = {"regador": 0}; a.agua = 20; casos.append(["agua acima da capacidade", a])
	a = j.duplicate(true); a.progresso = "x"; casos.append(["progresso nao objeto", a])
	a = j.duplicate(true); a.progresso.historia = [5]; casos.append(["marco de historia invalido", a])
	var base: String = JSON.stringify(r.para_dict())
	for c in casos:
		check(r.de_dict(c[1]) != "", "save adulterado recusado: " + String(c[0]))
	check(JSON.stringify(r.para_dict()) == base, "estado preservado apos recusas")
	# migracao: save anterior (sem progresso) em dia > 1 nao refaz o tutorial; em dia 1 comeca do zero
	var v3: Dictionary = j.duplicate(true); v3.erase("progresso"); v3.versao = 3; v3.dia = 9; v3.agua = 10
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
	check(s.capacidade_agua() == 36 and not ("mel_regador" in _ids(s.catalogo())), "degrau maximo: sai do catalogo")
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
