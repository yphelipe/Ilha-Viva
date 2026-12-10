extends SceneTree
## MM17-H1-C5 | Cutscene dirigida por dados: validacao, determinismo, falas que esperam confirmacao, pular = estado final, retomar apos serializar, save de cenas vistas.
const Cena = preload("res://scripts/sim/cena_dirigida.gd")
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const ATORES := ["jogador", "teo", "lucia", "bento"]
var falhas := 0

func ok(c: bool, m: String) -> void:
	if not c:
		falhas += 1
		print("FALHA: ", m)

func _dados() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/cenas/chegada_teo.json"))

## roda a cena inteira confirmando cada fala depois de `atraso` s; devolve {eventos, atores, camera, tempo}
func _roda(c: Cena, atraso: float, dt: float, limite: float = 120.0) -> Dictionary:
	var eventos: Array = []
	var tempo := 0.0
	var fala_desde := -1.0
	while not c.fim and tempo < limite:
		var ev: Array = c.avancar(dt)
		tempo += dt
		for e in ev:
			eventos.append(e)
			if e.tipo == "fala":
				fala_desde = tempo
		if c.aguarda_fala and fala_desde >= 0.0 and tempo - fala_desde >= atraso:
			c.confirmar()
			fala_desde = -1.0
	# O fim pode ficar pendente quando confirmar() termina a ultima fala.
	eventos.append_array(c.avancar(0.0))
	return {"eventos": eventos, "atores": c.atores.duplicate(), "camera": c.camera, "tempo": tempo}

func _init() -> void:
	var d: Dictionary = _dados()
	ok(Cena.validar(d, ATORES) == "", "cena de chegada valida: " + Cena.validar(d, ATORES))
	# validacao negativa
	var m: Dictionary = d.duplicate(true)
	m.passos.pop_back()
	ok(Cena.validar(m, ATORES) != "", "sem 'fim' final e recusada")
	m = d.duplicate(true)
	m.atores["fantasma"] = [1, 1]
	ok(Cena.validar(m, ATORES) != "", "ator desconhecido recusado")
	m = d.duplicate(true)
	m.passos[1].vel = 0
	ok(Cena.validar(m, ATORES) != "", "velocidade zero recusada")
	m = d.duplicate(true)
	m.passos[2].texto = ""
	ok(Cena.validar(m, ATORES) != "", "fala vazia recusada")
	m = d.duplicate(true)
	m.passos[0] = {"t": "teleporte"}
	ok(Cena.validar(m, ATORES) != "", "passo desconhecido recusado")
	m = d.duplicate(true)
	m.passos[1].ator = "lucia"
	ok(Cena.validar(m, ATORES) != "", "mover ator que nao esta na cena recusado")
	ok(Cena.validar("x", ATORES) != "" and Cena.validar({}, ATORES) != "", "dados de tipo errado recusados")
	# Expressao opcional por fala, preservada na emissao e recusada se desconhecida.
	var exp: Dictionary = {"id": "expressao", "atores": {"teo": [1, 1]}, "passos": [{"t": "fala", "ator": "teo", "texto": "Olá!", "expressao": "feliz"}, {"t": "fim"}]}
	ok(Cena.validar(exp, ATORES) == "", "expressao conhecida valida")
	var ce: Cena = Cena.new()
	ce.iniciar(exp)
	var ee: Array = ce.avancar(0.1)
	ok(ee.size() == 1 and ee[0].get("expressao", "") == "feliz", "expressao chega ao renderer")
	exp.passos[0].expressao = "../outro"
	ok(Cena.validar(exp, ATORES) != "", "expressao desconhecida recusada")
	exp.passos[0].expressao = 3
	ok(Cena.validar(exp, ATORES) != "", "expressao nao textual recusada")
	# execucao completa: 3 falas, termina, ator chega ao destino final
	var a: Cena = Cena.new()
	a.iniciar(d)
	var ra: Dictionary = _roda(a, 0.3, 1.0 / 30.0)
	var falas := 0
	for e in ra.eventos:
		if e.tipo == "fala":
			falas += 1
	ok(a.fim and falas == 3 and ra.eventos[ra.eventos.size() - 1].tipo == "fim", "cena roda ate o fim com 3 falas (%d)" % falas)
	ok((ra.atores.teo as Vector2).distance_to(Vector2(14, 9)) < 0.001 and (ra.atores.jogador as Vector2).distance_to(Vector2(8, 9)) < 0.001, "atores terminam nos destinos")
	ok((ra.camera as Vector2).distance_to(Vector2(7, 9)) < 0.001, "camera termina no ultimo foco")
	# determinismo e independencia do passo de integracao externo
	var b: Cena = Cena.new()
	b.iniciar(d)
	var rb: Dictionary = _roda(b, 0.3, 1.0 / 30.0)
	ok(JSON.stringify(ra.eventos) == JSON.stringify(rb.eventos) and ra.atores.teo == rb.atores.teo, "mesma entrada, mesma saida")
	var c2: Cena = Cena.new()
	c2.iniciar(d)
	var rc: Dictionary = _roda(c2, 0.3, 0.25)
	ok(rc.atores.teo == ra.atores.teo and (rc.camera as Vector2).is_equal_approx(ra.camera), "dt grosso (0,25 s) chega ao mesmo estado final")
	# fala espera: sem confirmar, nada avanca por mais que o tempo passe
	var e: Cena = Cena.new()
	e.iniciar(d)
	for i in range(600):
		e.avancar(0.1)
	ok(e.aguarda_fala and not e.fim and e.falas_vistas == 0, "sem confirmar a fala, a cena espera")
	# pular: estado final igual ao da execucao completa e sem falas intermediarias
	var f: Cena = Cena.new()
	f.iniciar(d)
	f.avancar(0.5)
	var ev_pular: Array = f.pular()
	ok(f.fim and f.pulada and ev_pular.size() == 1 and ev_pular[0].tipo == "fim" and ev_pular[0].pulada == true, "pular emite so o fim (pulada)")
	ok(f.atores.teo == ra.atores.teo and f.atores.jogador == ra.atores.jogador and f.camera == ra.camera, "pular = estado final da cena completa")
	ok(f.pular().is_empty(), "pular de novo nao emite nada")
	# retomar: serializa no meio (JSON), reconstrui e termina igual ao fluxo continuo
	var g: Cena = Cena.new()
	g.iniciar(d)
	var pre: Array = []
	for i in range(40):
		pre.append_array(g.avancar(0.1))
	ok(g.aguarda_fala or not g.fim, "meio da cena")
	var salvo: Dictionary = JSON.parse_string(JSON.stringify(g.para_dict()))
	var h: Cena = Cena.new()
	ok(h.de_dict(d, salvo) == "", "retoma progresso valido")
	var cont_g: Dictionary = _roda(g, 0.3, 1.0 / 30.0)
	var cont_h: Dictionary = _roda(h, 0.3, 1.0 / 30.0)
	ok(JSON.stringify(cont_g.eventos) == JSON.stringify(cont_h.eventos) and cont_g.atores.teo == cont_h.atores.teo and g.fim and h.fim, "cena retomada termina igual (eventos e posicoes)")
	var h2: Cena = Cena.new()
	ok(h2.de_dict(d, {"id": "outra", "idx": 0}) != "" and h2.de_dict(d, {"id": "chegada_teo", "idx": 999}) != "" and h2.de_dict(d, "x") != "", "progresso de outra cena/indice invalido recusado")
	# Jarbas: encerramento de cenas curtas e reutilizacao do motor.
	var curta: Dictionary = {"id": "curta", "atores": {"teo": [1, 1]}, "passos": [{"t": "fala", "ator": "teo", "texto": "Ate logo!"}, {"t": "fim"}]}
	var lifecycle: Cena = Cena.new()
	ok(Cena.validar(curta, ATORES) == "", "cena curta valida")
	lifecycle.iniciar(curta)
	var primeira: Array = lifecycle.avancar(0.1)
	ok(primeira.size() == 1 and primeira[0].tipo == "fala", "fala inicial emitida")
	lifecycle.confirmar()
	var terminal: Array = lifecycle.avancar(0.0)
	ok(lifecycle.fim and terminal.size() == 1 and terminal[0].tipo == "fim", "fala final libera a cena no frame seguinte")
	ok(lifecycle.avancar(0.1).is_empty() and lifecycle.pular().is_empty(), "fim emitido exatamente uma vez")
	lifecycle.iniciar(curta)
	var repetida: Array = lifecycle.avancar(0.1)
	ok(repetida.size() == 1 and repetida[0].tipo == "fala", "motor reutilizado emite nova fala")
	lifecycle.confirmar()
	terminal = lifecycle.avancar(0.1)
	ok(terminal.size() == 1 and terminal[0].tipo == "fim", "motor reutilizado emite novo fim")
	var vazia: Dictionary = {"id": "vazia", "atores": {}, "passos": [{"t": "fim"}]}
	lifecycle.iniciar(vazia)
	terminal = lifecycle.avancar(0.0)
	ok(terminal.size() == 1 and terminal[0].tipo == "fim", "cena instantanea nao prende jogador")
	var paralela: Dictionary = {"id": "paralela", "atores": {"teo": [1, 1]}, "passos": [{"t": "mover", "ator": "teo", "para": [3, 1], "vel": 2, "paralelo": true}, {"t": "fim"}]}
	lifecycle.iniciar(paralela)
	ok(not lifecycle.fim, "fim aguarda movimento paralelo")
	lifecycle.avancar(0.25)
	ok(not lifecycle.fim and lifecycle.atores.teo.x > 1.0 and lifecycle.atores.teo.x < 3.0, "movimento paralelo nao e cortado")
	var rp: Dictionary = _roda(lifecycle, 0.0, 0.1)
	ok(lifecycle.fim and rp.atores.teo == Vector2(3, 1), "movimento paralelo chega antes de fim")
	lifecycle.iniciar(paralela)
	lifecycle.avancar(0.25)
	var pulou: Array = lifecycle.pular()
	ok(lifecycle.fim and lifecycle.atores.teo == rp.atores.teo and pulou.size() == 1 and pulou[0].pulada, "pular movimento paralelo preserva destino")
	var retomado: Cena = Cena.new()
	ok(retomado.de_dict(paralela, JSON.parse_string(JSON.stringify(lifecycle.para_dict()))) == "" and retomado.fim, "snapshot terminal de pular pode ser lido")
	m = curta.duplicate(true)
	m.camera_inicial = "invalida"
	ok(Cena.validar(m, ATORES) != "", "camera inicial malformada recusada")
	m = curta.duplicate(true)
	m.passos.push_front({"t": "fim"})
	ok(Cena.validar(m, ATORES) != "", "fim prematuro com passos mortos recusado")
	# save: cenas vistas (uma vez por jogo), round-trip, validacao, saves antigos
	var s: FarmSim = FarmSim.new()
	ok(not s.cena_vista("chegada_teo"), "cena inedita")
	s.cena_marcar("chegada_teo")
	s.cena_marcar("chegada_teo")
	ok(s.cena_vista("chegada_teo") and s.cenas_vistas.size() == 1, "marcar duas vezes nao duplica")
	var sd: Dictionary = s.para_dict()
	ok(FarmSim.validar(sd) == "", "save com cenas vistas valido: " + FarmSim.validar(sd))
	var s2: FarmSim = FarmSim.new()
	s2.de_dict(sd)
	ok(s2.cena_vista("chegada_teo"), "round-trip das cenas vistas")
	var velho: Dictionary = sd.duplicate(true)
	velho.erase("cenas_vistas")
	var s3: FarmSim = FarmSim.new()
	ok(s3.de_dict(velho) == "" and not s3.cena_vista("chegada_teo"), "save sem o campo carrega (nenhuma cena vista)")
	var ruim: Dictionary = sd.duplicate(true)
	ruim.cenas_vistas = [123]
	ok(FarmSim.validar(ruim) != "", "save com cena vista adulterada e recusado")
	# a cena toca na fazenda real: todo ator inicial/destino e todo trecho entre eles precisa estar livre (nada de atravessar cerca, casa ou arvore)
	var fz: FarmSim = FarmSim.new()
	ok(fz.loc == "fazenda", "partida nova comeca ao ar livre")
	var ultimo: Dictionary = {}
	for k in d.atores.keys():
		ultimo[k] = Vector2(d.atores[k][0], d.atores[k][1])
	var pontos: Array = []
	for k in ultimo.keys():
		pontos.append([k, ultimo[k], ultimo[k]])
	for ps in d.passos:
		if ps.t == "mover":
			var de: Vector2 = ultimo[ps.ator]
			var para: Vector2 = Vector2(ps.para[0], ps.para[1])
			pontos.append([ps.ator, de, para])
			ultimo[ps.ator] = para
	for t in pontos:
		var pa: Vector2 = t[1]
		var pb: Vector2 = t[2]
		var n: int = int(maxf(1.0, ceilf(pa.distance_to(pb) * 4.0)))
		var livre := true
		for i in range(n + 1):
			var q: Vector2 = pa.lerp(pb, float(i) / float(n))
			if fz.lay.bloqueada(Vector2i(int(floorf(q.x)), int(floorf(q.y)))):
				livre = false
		ok(livre, "trecho da cena livre de obstaculos: %s %s -> %s" % [t[0], str(pa), str(pb)])
	print("cena_dirigida: falhas=%d" % falhas)
	quit(1 if falhas > 0 else 0)
