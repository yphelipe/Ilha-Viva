extends SceneTree
## Feira como ACONTECIMENTO (MM07): evento por feira (horario, praca, barracas, concurso), Teo vai a praca no horario e volta, fala na barraca,
## concurso com premios deterministas, save/carga (e compatibilidade com saves sem o campo), missao e botao do dialogo. Sem arte nova.
## godot --headless --path godot -s res://scripts/tests/feira_evento_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Dialogo = preload("res://scripts/ui/dialogo.gd")
var falhas: int = 0
var checks: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _novo(dia: int, minuto: float = 700.0) -> Object:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.day = dia
	s.minute = minuto
	s.loc = "fazenda"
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

## Avanca o relogio e a rotina dos moradores ate `ate` (minutos do dia), em passos de 0,5 s de jogo.
func _ate(s: Object, ate: float) -> void:
	var n: int = 0
	while s.minute < ate and n < 40000:
		s.minute += 0.5
		s.tick_mundo(0.5)
		n += 1

func rodar() -> void:
	# --- dados: todo evento e coerente
	for f in Defs.FEIRAS:
		var ev: Dictionary = f.evento
		check(int(ev.abre) >= 540 and int(ev.fecha) <= 1140 and int(ev.abre) < int(ev.fecha), "feira %s: horario valido" % f.id)
		check(ev.praca is Array and ev.praca.size() == 2, "feira %s: praca definida" % f.id)
		check(ev.ambientacao.has("bandeirolas") and ev.ambientacao.has("musica"), "feira %s: ambientacao (bandeirolas/musica) em dados" % f.id)
		for b in ev.barracas:
			check(Moradores.DADOS.has(String(b.dono)) and String(b.fala) != "", "feira %s: barraca de morador real com fala" % f.id)
		var c: Dictionary = ev.concurso
		check(c.premios.size() == 3 and c.premios[0] > c.premios[1] and c.premios[1] > c.premios[2], "feira %s: 3 premios decrescentes" % f.id)
		for t in c.tipos:
			var existe: bool = false
			for k in Defs.ITENS:
				if String(Defs.ITENS[k].get("tipo", "")) == String(t) and int(Defs.ITENS[k].get("venda", 0)) > 0:
					existe = true
			check(existe, "feira %s: concurso aceita tipo '%s' que tem item" % [f.id, t])
	# --- Teo vai a praca no horario: ausente antes, na barraca durante, some depois
	var s = _novo(13, 360.0)
	s.vizinhos.novo_dia(13)
	var ev13: Dictionary = s.feira_evento()
	var praca := Vector2i(int(ev13.praca[0]), int(ev13.praca[1]))
	_ate(s, float(ev13.abre) - 35.0)
	check(not s.vizinhos.presente("teo"), "antes de abrir-30 o Teo ainda nao saiu de casa")
	_ate(s, float(ev13.abre) + 20.0)
	check(s.vizinhos.presente("teo") and s.vizinhos.celula("teo") == praca, "com a feira aberta o Teo esta na barraca da praca %s (esta em %s)" % [praca, s.vizinhos.celula("teo")])
	check(s.feira_aberta(), "feira aberta no horario")
	_ate(s, float(ev13.fecha) + 90.0)
	check(not s.vizinhos.presente("teo"), "uma hora depois de fechar o Teo ja foi para casa e saiu do mapa")
	check(not s.feira_aberta(), "feira fechada depois do horario")
	# dia comum: rotina normal, nunca na praca (dia 14 = sabado? usa dia util 15)
	var comum = _novo(15, 360.0)
	comum.vizinhos.novo_dia(15)
	check(comum.feira_evento().is_empty() and not comum.feira_aberta(), "dia comum: sem evento")
	_ate(comum, float(ev13.abre) + 20.0)
	check(comum.vizinhos.presente("teo") and comum.vizinhos.celula("teo") != praca, "dia comum: Teo na rotina normal (pesca), nao na praca (esta em %s)" % comum.vizinhos.celula("teo"))
	# mau tempo: a barraca e coberta, o Teo vai
	var chuva = _novo(13, 360.0)
	chuva.clima_forcado = "chuva"
	chuva.vizinhos.novo_dia(13)
	_ate(chuva, float(ev13.abre) + 20.0)
	check(chuva.vizinhos.presente("teo"), "feira com chuva: barraca coberta, Teo presente")
	# --- falas: na barraca, a primeira fala e a da feira; fora da feira, fala normal
	var barraca: Dictionary = Moradores.barraca_de("teo", ev13)
	var r1: Dictionary = s.vizinhos.conversar("teo", 13, 0, "sol", ev13)
	check(String(r1.texto) != "", "conversa fora da barraca (Teo ausente) segue normal")
	var t = _novo(13, 360.0)
	t.vizinhos.novo_dia(13)
	_ate(t, float(ev13.abre) + 20.0)
	var r2: Dictionary = t.conversar_com("teo")
	check(String(r2.texto) == String(barraca.fala), "na barraca a primeira fala e a da feira")
	var r3: Dictionary = t.conversar_com("teo")
	check(String(r3.texto) != String(barraca.fala), "a segunda fala volta ao repertorio normal")
	check(Moradores.barraca_de("teo", {}).is_empty() and Moradores.barraca_de("ninguem", ev13).is_empty(), "sem evento ou sem barraca: nada")
	# --- concurso
	var c1 = _novo(13, 700.0)
	c1.inv.nabo = 3
	c1.inv.ovo = 2
	var g0: int = c1.gold
	var rr: Dictionary = c1.concurso_inscrever("nabo")
	check(rr.ok and rr.posicao >= 1 and rr.posicao <= 3, "inscricao com nabo na feira das sementes: ok, posicao %s" % rr.get("posicao"))
	check(c1.gold - g0 == int(ev13.concurso.premios[int(rr.posicao) - 1]) and int(c1.inv.nabo) == 2, "ouro = premio da posicao; item consumido")
	check(int(c1.prog.stats.get("feira_concursos", 0)) == 1 and "feira_concurso" in c1.log, "estatistica e evento registrados")
	check(c1.concurso_inscrever("nabo").motivo == "ja_inscrito", "uma inscricao por feira")
	var c2 = _novo(13, 700.0)
	c2.inv.nabo = 1
	c2.inv.ovo = 1
	check(c2.concurso_inscrever("ovo").motivo == "item_invalido", "ovo nao e do tipo do concurso de sementes")
	check(c2.concurso_inscrever("truta").motivo == "item_invalido", "item que nao tem na mochila")
	c2.minute = 1100.0
	check(c2.concurso_inscrever("nabo").motivo == "fechada", "feira fechada: sem inscricao")
	c2.minute = 700.0
	c2.loc = "casa"
	check(c2.concurso_inscrever("nabo").motivo == "fora_da_praca", "dentro de casa nao se inscreve")
	var c3 = _novo(12, 700.0)
	c3.inv.nabo = 1
	check(c3.concurso_inscrever("nabo").motivo == "sem_feira", "dia sem feira")
	# determinismo: mesmo ano/feira/item = mesmo resultado
	var d1 = _novo(13, 700.0); d1.inv.nabo = 1
	var d2 = _novo(13, 700.0); d2.inv.nabo = 1
	var a: Dictionary = d1.concurso_inscrever("nabo")
	var b: Dictionary = d2.concurso_inscrever("nabo")
	check(a.posicao == b.posicao and a.rivais == b.rivais and a.ouro == b.ouro, "resultado determinista (sem sorteio escondido)")
	# extremos: sopa de tomate (220 -> 130 pontos > maximo dos rivais 119) = 1o; ovo no inverno (12 -> 26 < 40) = 3o
	var topo = _novo(71, 700.0); topo.inv.sopa_tomate = 1
	var rt: Dictionary = topo.concurso_inscrever("sopa_tomate")
	check(rt.ok and rt.posicao == 1 and rt.ouro == 450, "prato forte na colheita: 1o lugar, 450 de ouro")
	var base = _novo(96, 800.0); base.inv.ovo = 1
	var rb: Dictionary = base.concurso_inscrever("ovo")
	check(rb.ok and rb.posicao == 3 and rb.ouro == 90, "ovo no mercado de inverno: 3o lugar, 90 de ouro")
	var amizade0: int = int(topo.vizinhos.amizades.teo.pontos)
	check(amizade0 >= 15, "podio (1o/2o) rende amizade com o Teo (%d)" % amizade0)
	check(int(base.vizinhos.amizades.teo.pontos) == 0, "3o lugar nao rende amizade extra")
	# anos diferentes: nova chance (chave por ano)
	topo.day = 71 + 112
	topo.minute = 700.0
	topo.inv.sopa_tomate = 1
	check(topo.concurso_inscrever("sopa_tomate").ok, "no ano seguinte a mesma feira libera nova inscricao")
	# --- missao
	var m = _novo(13, 700.0)
	m.prog.missoes_ok.append("feira1")
	m.inv.nabo = 1
	m.concurso_inscrever("nabo")
	m.prog.avaliar(m) if m.prog.has_method("avaliar") else null
	check(int(m.prog.stats.get("feira_concursos", 0)) == 1 and Progresso.missao("feira_concurso").requer == ["feira1"], "missao 'Na praca' existe e encadeia em feira1")
	# --- save/carga
	var sv = JSON.parse_string(JSON.stringify(topo.para_dict()))
	var ld = FarmSim.new()
	check(ld.de_dict(sv) == "" and ld.feira_feitas.size() == topo.feira_feitas.size() and ld.feira_feitas.size() == 2, "save/carga preserva as participacoes (2 anos)")
	var antigo: Dictionary = sv.duplicate(true)
	antigo.erase("feira_feitas")
	var ld2 = FarmSim.new()
	check(ld2.de_dict(antigo) == "" and ld2.feira_feitas.is_empty(), "save antigo sem o campo carrega (migracao)")
	var ruim: Dictionary = sv.duplicate(true)
	ruim.feira_feitas = {"0_sementes": {"posicao": 0, "ouro": 5}}
	check(FarmSim.validar(ruim) != "", "save com posicao invalida e rejeitado")
	ruim.feira_feitas = [1]
	check(FarmSim.validar(ruim) != "", "save com feira_feitas de tipo errado e rejeitado")
	# --- dialogo: botao Concurso so com a feira aberta e Teo na barraca
	for caso in [[13, 700.0, true], [13, 1100.0, false], [15, 700.0, false]]:
		var u = _novo(int(caso[0]), float(caso[1]))
		u.vizinhos.novo_dia(int(caso[0]))
		var dl = Dialogo.new()
		root.add_child(dl)
		dl.abrir(u, ThemeDB.fallback_font, "teo")
		await process_frame
		var tem: bool = dl.opcoes.get_node_or_null("concurso") != null
		check(tem == bool(caso[2]), "dia %d min %d: botao Concurso presente=%s (esperado %s)" % [caso[0], caso[1], tem, caso[2]])
		if bool(caso[2]):
			u.inv.nabo = 2
			dl._menu_concurso()
			await process_frame
			check(dl.opcoes.get_node_or_null("concurso_nabo") != null, "menu do concurso lista o nabo da mochila")
			dl._inscrever("nabo")
			await process_frame
			check(" lugar" in String(dl.texto.text) or "º" in String(dl.texto.text), "resultado do concurso aparece na caixa de dialogo: " + String(dl.texto.text))
		dl.queue_free()
	print("FEIRA_EVENTO_TESTES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("FEIRA_EVENTO_TESTES_OK")
	quit(0 if falhas == 0 else 1)
