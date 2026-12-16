extends SceneTree
## M04 | Portas com moradores em posições distintas. Sem renderer.
## godot --headless --path godot -s res://scripts/tests/portas_moradores_tests.gd
##
## Cobre, para mercearia, casa do Teo e oficina:
##  A. ENTRADA com o morador interno em CADA lugar da rotina (e também em cada célula caminhável da sala): o jogador entra,
##     fica com o pé livre e alcança a saída; se a entrada for adiada, o jogo diz por quê (aviso).
##  B. SAÍDA com alguém (morador de fora, ave, zebu) parado na célula de chegada exterior: a porta nunca fica muda; o jogador
##     sai (chegada ao lado mais próximo) ou recebe aviso. Regressão reproduzida antes da correção: sem saída e sem aviso.
##  C. Cancelar e retomar: soltar o analógico (cancelado) em frente à porta não atravessa; retomar atravessa.
const F = preload("res://scripts/sim/farm_sim.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
var checks := 0
var falhas := 0
var relatorio: Array = []

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		print("FALHA: ", msg)

func nova(minuto := 12 * 60) -> Object:
	var s = F.new()
	s.minute = minuto
	return s

func andar(s: Object, dir: Vector2, quadros: int, ate_mudar := true) -> void:
	var loc0: String = s.loc
	for i in quadros:
		s.mover(dir, 0.05)
		if ate_mudar and s.loc != loc0:
			return

func celulas_caminhaveis(s: Object, loc: String) -> Array:
	var d: Dictionary = s.lay.sala_dados(loc)
	var out: Array = []
	for y in int(d.get("h", 0)):
		for x in int(d.get("w", 0)):
			var c := Vector2i(x, y)
			if not s.lay.sala_bloqueada(c, loc) and not s.lay.sala_saida(c, loc):
				out.append(c)
	return out

## BFS por pés livres (inclui o corpo do morador) de `de` até uma célula acima da saída.
func alcanca_saida(s: Object, loc: String, de: Vector2i) -> bool:
	var vistos := {de: true}
	var fila: Array = [de]
	var i := 0
	var d: Dictionary = s.lay.sala_dados(loc)
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		for r in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var v: Vector2i = c + r
			if vistos.has(v) or not Rect2i(0, 0, int(d.w), int(d.h)).has_point(v):
				continue
			if s.lay.sala_saida(v, loc):
				return true
			if s.lay.sala_bloqueada(v, loc) or not s._pe_livre(s._centro(v)):
				continue
			vistos[v] = true
			fila.append(v)
	return false

func entrada_com_morador(loc: String, cel_morador: Vector2i, hora: int) -> String:
	var s = nova(hora)
	var spec: Dictionary = s.vizinhos._moradia(loc)
	var id: String = String(spec.id)
	s.vizinhos.estado[id].presente = false
	s.vizinhos.estado[id].casa = {"pos": s._centro(cel_morador), "facing": "baixo", "caminho": [], "alvo": Vector2i(-1, -1), "espera": 0.0}
	var portal: Dictionary = s.lay.portal_sala(loc)
	var frente: Vector2i = portal.retorno
	s.loc = "fazenda"
	s.pos = s._centro(frente + Vector2i.DOWN)
	check(s._pe_livre(s.pos), "%s: ponto de partida livre %s" % [loc, str(frente)])
	s.log.clear()
	andar(s, Vector2.UP, 60)
	if s.loc != loc:
		var avisos: Array = s.log.filter(func(e): return String(e).begins_with("aviso:"))
		check(not avisos.is_empty(), "%s morador %s: entrada adiada deve avisar (log=%s)" % [loc, str(cel_morador), str(s.log)])
		return "adiada" if not avisos.is_empty() else "MUDA"
	check(s._pe_livre(s.pos), "%s morador %s: pé livre ao entrar (pos=%s)" % [loc, str(cel_morador), str(s.pos)])
	check(alcanca_saida(s, loc, s.celula()), "%s morador %s: saída alcançável de %s" % [loc, str(cel_morador), str(s.celula())])
	return "entrou"

func saida_com_corpo_fora(loc: String, corpo: String) -> String:
	var s = nova()
	var portal: Dictionary = s.lay.portal_sala(loc)
	var retorno: Vector2i = portal.retorno
	s.loc = loc
	s.vizinhos.preparar_residencia(loc, [])
	s.pos = s._centro(portal.entrada)
	# o corpo exterior ocupa exatamente a célula de chegada
	match corpo:
		"morador":
			var fora := ""
			for id in s.vizinhos.estado.keys():
				if String(s.vizinhos._moradia(loc).get("id", "")) != String(id) and id != "ria":
					fora = String(id)
					break
			s.vizinhos.estado[fora].presente = true
			s.vizinhos.estado[fora].pos = s._centro(retorno)
		"nenhum":
			pass
		"ave":
			if s.bando == null or s.bando.birds.is_empty():
				return "sem_bando"
			s.bando.birds[0].abrigada = false
			s.bando.birds[0].pos = s._centro(retorno)
		"zebu":
			if s.rebanho == null or s.rebanho.animais.is_empty():
				return "sem_rebanho"
			s.rebanho.animais[0].ativo = true
			s.rebanho.animais[0].pos = s._centro(retorno)
	var bloqueio_real := false
	var loc0: String = s.loc
	s.loc = "fazenda"
	bloqueio_real = not s._pe_livre(s._centro(retorno))
	s.loc = loc0
	if corpo != "nenhum":
		check(bloqueio_real, "%s/%s: o corpo realmente ocupa a chegada (premissa do caso)" % [loc, corpo])
	else:
		check(not bloqueio_real, "%s: controle sem corpo, chegada livre" % loc)
	s.log.clear()
	andar(s, Vector2.DOWN, 80)
	var saiu: bool = s.loc == "fazenda"
	var avisou: bool = not s.log.filter(func(e): return String(e).begins_with("aviso:")).is_empty()
	check(saiu or avisou, "%s/%s: porta muda (não saiu e não avisou) log=%s loc=%s" % [loc, corpo, str(s.log), s.loc])
	if corpo == "nenhum":
		check(saiu and s.celula() == retorno, "%s: sem corpo a saída é imediata" % loc)
	else:
		# contrato de portal_tests: ocupada = o jogador espera dentro, seguro, COM aviso; liberada = sai na célula exata
		check(not saiu and avisou and s._pe_livre(s.pos), "%s/%s: espera dentro com aviso (saiu=%s)" % [loc, corpo, str(saiu)])
		s.log.clear()
		match corpo:
			"morador":
				for id in s.vizinhos.estado.keys():
					s.vizinhos.estado[id].presente = false
			"ave":
				s.bando.birds[0].pos = Vector2(-500, -500)
			"zebu":
				s.rebanho.animais[0].pos = Vector2(-500, -500)
		andar(s, Vector2.DOWN, 80)
		check(s.loc == "fazenda" and s.celula() == retorno and s._pe_livre(s.pos), "%s/%s: liberada, atravessa na célula da porta" % [loc, corpo])
		saiu = s.loc == "fazenda"
	if corpo == "nenhum":
		return "saiu" if saiu else "PRESO"
	return "avisou_e_saiu_ao_liberar" if saiu else ("avisou" if avisou else "MUDA")

func rodar() -> void:
	var t0 := Time.get_ticks_msec()
	var teste = F.new()
	print("F.new ms=", Time.get_ticks_msec() - t0)
	for loc in ["mercearia", "teo", "oficina"]:
		var s0 = nova()
		var spec: Dictionary = s0.vizinhos._moradia(loc)
		var cont := {}
		var lugares: Array = []
		for xy in spec.get("lugares", []):
			lugares.append(Vector2i(int(xy[0]), int(xy[1])))
		for c in lugares:
			var r: String = entrada_com_morador(loc, c, 12 * 60)
			cont[r] = int(cont.get(r, 0)) + 1
		# estrito: cada célula caminhável da sala
		var total := 0
		for c in (celulas_caminhaveis(s0, loc) if not spec.is_empty() else []):
			var r2: String = entrada_com_morador(loc, c, 12 * 60)
			cont[r2] = int(cont.get(r2, 0)) + 1
			total += 1
		print("ENTRADA %s lugares=%d celulas=%d resultado=%s" % [loc, lugares.size(), total, str(cont)])
		relatorio.append({"loc": loc, "entrada": cont})
		for corpo in ["nenhum", "morador", "ave", "zebu"]:
			var r3: String = saida_com_corpo_fora(loc, corpo)
			print("SAIDA %s corpo=%s -> %s" % [loc, corpo, r3])
			relatorio.append({"loc": loc, "saida_corpo": corpo, "resultado": r3})
	# C. cancelar e retomar diante da porta
	var s = nova()
	var portal: Dictionary = s.lay.portal_sala("mercearia")
	s.loc = "fazenda"
	s.pos = s._centro(portal.retorno + Vector2i.DOWN)
	var p0: Vector2 = s.pos
	var c0: Vector2i = s.celula()
	s.mover(Vector2.ZERO, 0.05)
	check(s.pos == p0 and s.loc == "fazenda", "sem comando não anda")
	andar(s, Vector2.UP, 60)
	check(s.loc == "mercearia", "retomar atravessa a porta")
	print("PORTAS_MORADORES checks=%d falhas=%d" % [checks, falhas])
	print("PORTAS_MORADORES_RELATORIO ", JSON.stringify(relatorio))
	print("PORTAS_MORADORES_OK" if falhas == 0 else "PORTAS_MORADORES_FALHA")
	quit(1 if falhas > 0 else 0)
