extends SceneTree
## M04 (adendo) | A saída ocupada se libera sozinha, pela simulação normal.
## O corpo (morador, ave ou zebu) é colocado UMA vez na célula de chegada do exterior. Depois só corre o laço do jogo
## (avancar_minutos + tick_mundo + o jogador empurrando a porta); o teste nunca remove nem reposiciona o bloqueador.
## Mede o tempo de liberação por caso (segundos de jogo e quadros) e repete após salvar e recarregar com o jogador dentro.
## Simulação headless; não é teste em aparelho físico.
const F := preload("res://scripts/sim/farm_sim.gd")
const DT := 0.05
const LIMITE_S := 60.0           # teto de espera aceito: 1 minuto real
const HORAS := [8 * 60, 12 * 60, 17 * 60]
const SALAS := ["mercearia", "teo", "oficina"]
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

func preparar(loc: String, corpo: String, minuto: int, quem := "") -> Object:
	var s = F.new()
	s.minute = minuto
	var portal: Dictionary = s.lay.portal_sala(loc)
	s.loc = loc
	s.vizinhos.preparar_residencia(loc, [])
	s.pos = s._centro(portal.entrada)
	match corpo:
		"morador":
			s.vizinhos.estado[quem].presente = true
			s.vizinhos.estado[quem].pos = s._centro(portal.retorno)
		"ave":
			s.bando.birds[0].abrigada = false
			s.bando.birds[0].pos = s._centro(portal.retorno)
		"zebu":
			s.rebanho.animais[0].ativo = true
			s.rebanho.animais[0].pos = s._centro(portal.retorno)
	return s

func ocupada(s: Object, retorno: Vector2i) -> bool:
	var l: String = s.loc
	s.loc = "fazenda"
	var r: bool = not s._pe_livre(s._centro(retorno))
	s.loc = l
	return r

## Um quadro do laço do jogo (main.gd): tempo, mundo e o jogador empurrando a saída.
func quadro(s: Object) -> void:
	s.avancar_minutos(DT * s.minutos_por_segundo())
	s.tick_mundo(DT)
	s.mover(Vector2.DOWN, DT)

## Corre o laço até sair ou estourar o limite. Devolve {saiu, quadros, segundos, avisos, seguro, na_celula}.
func esperar(s: Object, retorno: Vector2i, dia0: int) -> Dictionary:
	var quadros := 0
	var avisos := 0
	var seguro := true
	var max_q := int(LIMITE_S / DT)
	while s.loc != "fazenda" and quadros < max_q and s.day == dia0:
		var n0: int = s.log.size()
		quadro(s)
		quadros += 1
		for e in s.log.slice(n0):
			if String(e).begins_with("aviso:Aguarde"):
				avisos += 1
		if s.loc != "fazenda" and not s._pe_livre(s.pos):
			seguro = false
	return {"saiu": s.loc == "fazenda", "quadros": quadros, "segundos": snappedf(quadros * DT, 0.05),
		"avisos": avisos, "seguro": seguro, "na_celula": s.loc == "fazenda" and s.celula() == retorno,
		"pe_livre": s._pe_livre(s.pos), "virou_dia": s.day != dia0}

func caso(loc: String, corpo: String, minuto: int, quem := "") -> void:
	var rot := "%s/%s%s %02d:%02d" % [loc, corpo, ("(" + quem + ")") if quem != "" else "", minuto / 60, minuto % 60]
	var s = preparar(loc, corpo, minuto, quem)
	var retorno: Vector2i = s.lay.portal_sala(loc).retorno
	check(ocupada(s, retorno), "%s: premissa, o corpo ocupa a chegada" % rot)
	var dia0: int = s.day
	var r: Dictionary = esperar(s, retorno, dia0)
	check(r.saiu, "%s: JOGADOR PRESO, não saiu em %.0f s (limite)" % [rot, LIMITE_S])
	check(r.seguro, "%s: o jogador ficou em posição inválida durante a espera" % rot)
	check(not r.virou_dia, "%s: a espera atravessou o dia" % rot)
	if r.saiu:
		check(r.na_celula and r.pe_livre, "%s: saiu fora da célula de retorno (teleporte?)" % rot)
	if r.quadros > 1 and r.saiu:
		check(r.avisos >= 1, "%s: esperou %d quadros sem aviso" % [rot, r.quadros])
	relatorio.append({"caso": rot, "fluxo": "direto", "saiu": r.saiu, "segundos_de_jogo": r.segundos, "quadros": r.quadros, "avisos": r.avisos})

	# Salvar e recarregar com o jogador dentro e a saída ocupada; a nova tentativa vem da simulação recarregada.
	var s2 = preparar(loc, corpo, minuto, quem)
	var bloq_antes: bool = ocupada(s2, retorno)
	for i in 2:
		quadro(s2)
	if s2.loc == "fazenda":
		relatorio.append({"caso": rot, "fluxo": "recarga", "saiu": true, "segundos_de_jogo": 0.1, "quadros": 2, "avisos": 0, "nota": "saiu antes de salvar"})
		return
	var arq := "user://m04_liberacao.json"
	check(s2.salvar(arq), "%s: salvar com o jogador dentro" % rot)
	var s3 = F.new()
	var rc: String = s3.carregar(arq)
	check(rc == "" or rc == "ok", "%s: recarregar (%s)" % [rot, rc])
	check(s3.loc == loc and s3._pe_livre(s3.pos), "%s: recarga mantém o jogador dentro e em posição livre (loc=%s)" % [rot, s3.loc])
	var bloq_depois: bool = ocupada(s3, retorno)
	var dia1: int = s3.day
	var r3: Dictionary = esperar(s3, retorno, dia1)
	check(r3.saiu, "%s: JOGADOR PRESO após recarregar, não saiu em %.0f s" % [rot, LIMITE_S])
	check(r3.seguro, "%s: posição inválida durante a espera após recarregar" % rot)
	if r3.saiu:
		check(r3.na_celula and r3.pe_livre, "%s: saiu fora da célula de retorno após recarregar" % rot)
	relatorio.append({"caso": rot, "fluxo": "recarga", "saiu": r3.saiu, "segundos_de_jogo": r3.segundos, "quadros": r3.quadros, "avisos": r3.avisos,
		"bloqueio_antes_de_salvar": bloq_antes, "bloqueio_apos_recarregar": bloq_depois})

func rodar() -> void:
	var base = F.new()
	var moradores: Array = []
	for id in base.vizinhos.estado.keys():
		if String(id) != "ria":
			moradores.append(String(id))
	for loc in SALAS:
		var dono := String(base.vizinhos._moradia(loc).get("id", ""))
		for h in HORAS:
			for id in moradores:
				if id == dono:
					continue
				caso(loc, "morador", h, id)
			caso(loc, "ave", h)
			caso(loc, "zebu", h)
	var maior := 0.0
	var pior := ""
	for r in relatorio:
		if r.saiu and float(r.segundos_de_jogo) > maior:
			maior = float(r.segundos_de_jogo)
			pior = "%s [%s]" % [r.caso, r.fluxo]
	print("LIBERACAO_RELATORIO ", JSON.stringify(relatorio))
	print("LIBERACAO_MAIOR_ESPERA segundos=", maior, " caso=", pior)
	print("PORTAS_LIBERACAO checks=", checks, " falhas=", falhas)
	var saida := OS.get_environment("LIBERACAO_OUT")
	if saida != "":
		var f := FileAccess.open(saida, FileAccess.WRITE)
		f.store_string(JSON.stringify(relatorio, "\t"))
		f.close()
	print("PORTAS_LIBERACAO_OK" if falhas == 0 else "PORTAS_LIBERACAO_FALHA")
	quit(1 if falhas > 0 else 0)
