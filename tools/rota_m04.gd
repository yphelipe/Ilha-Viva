extends "rota_tramas.gd"
## M04 | Circulação e comandos. Carreira nova e isolada por execução.
## ROTA_AVATAR=feminino|masculino  ROTA_CONTROLE=analogico|toque  (um par por execução; carreira, save e log próprios)
## M04_OUT=<pasta de provas>  M04_CURTO=1 limita ao trecho casa↔vila↔ruína (verificação rápida)
##
## SIMULAÇÃO DE ENTRADA, NÃO TESTE FÍSICO: os eventos entram por m.touch._input (InputEventScreenTouch/Drag), o mesmo
## caminho do aparelho, mas o "dedo" é este script. O guia de mundo só escolhe o ponto da tela a tocar ou a direção do
## analógico; quem anda, colide e atravessa portas é o jogo. Nada é teleportado nem injetado.
##
## Em cada quadro mede: salto de posição, pé livre (nunca dentro de sólido), pé apoiado (linha de apoio da textura =
## pos), parada com comando ativo (bloqueio invisível) e classifica a causa. Termina com M04_ROTA_OK.
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const Peg = preload("res://scripts/sim/pegada.gd")
const DT := 0.05
const SALTO_MAX := 3.9          # 70 px/s x 0.05 s = 3.5 px + folga de arredondamento
const PARADO_MAX := 10          # quadros seguidos sem sair do lugar com o comando ativo
const CASA_FRENTE := Vector2i(7, 10)
const TRECHOS := [              # nome, destino (celula livre de frente para o lugar)
	["vila", Vector2i(50, 18)],
	["ruina", Vector2i(46, 9)],
	["costa", Vector2i(59, 62)],
	["fazenda", Vector2i(27, 65)],
]
var controle: String = OS.get_environment("ROTA_CONTROLE")
var saida_m04: String = OS.get_environment("M04_OUT")
var dedo_analogico := false
var comando_ativo := false
var guiado := true          # true: o guia garante caminho livre, qualquer parada e falha; false: caminhada livre numa sala (parede esperada)
var parados := 0
var met := {"quadros": 0, "maior_passo": 0.0, "pe_erro": 0.0, "parada_max": 0, "bloqueios": [], "cancelamentos": 0,
	"trocas": 0, "parada_guiada_max": 0, "paredes_esperadas": 0, "recargas": 0, "portas": [], "trechos": [], "taps": 0, "arrastos": 0}

# ---------- comandos (eventos reais de tela) ----------
func origem_stick() -> Vector2:
	return Vector2(52, root.get_visible_rect().size.y - 56)

func stick(dir: Vector2) -> void:
	if not dedo_analogico:
		dedo(origem_stick(), true)
		dedo_analogico = true
	var arrasto := InputEventScreenDrag.new()
	arrasto.position = origem_stick() + dir.normalized() * 48
	m.touch._input(arrasto)
	met.arrastos += 1
	assert(m.touch.vetor.length() > 0.95, "analógico engajado: " + str(m.touch.vetor))

func largar_stick(cancelar := false) -> void:
	var fim := InputEventScreenTouch.new()
	fim.canceled = cancelar
	fim.pressed = false
	m.touch._input(fim)
	dedo_analogico = false
	assert(m.touch.vetor == Vector2.ZERO)

func tocar_chao(c: Vector2i) -> bool:
	m.world.camera.force_update_scroll()
	var p: Vector2 = m.world.get_global_transform_with_canvas() * (Vector2(c * 16) + Vector2(8, 8))
	if not root.get_visible_rect().has_point(p) or int(m.touch.seletor_slot.call(p)) >= 0:
		return false
	dedo(p, true)
	dedo(p, false)
	met.taps += 1
	return not m.trajeto.pontos.is_empty()

# ---------- medição por quadro ----------
func pe_visual_erro() -> float:
	var w = m.world
	var tx: Texture2D = w.jogador.texture
	if tx == null or not w.jogador.visible:
		return 0.0
	var pe_y: float = w.jogador.position.y + w.jogador.offset.y + float(Apoio.linha(tx))
	return absf(pe_y - w.pos_visual(s.pos).y)

func causa(c: Vector2i) -> String:
	if s.loc != "fazenda":
		return "interior:" + ("sala_bloqueada" if s.lay.sala_bloqueada(c, s.loc) else "livre")
	var t: String = s.lay.terreno(c)
	if t == "w": return "agua"
	if not s.lay.dentro(c): return "limite"
	if c in s.lay.CERCAS or c == s.lay.PORTEIRA: return "cerca"
	var o: String = s.lay.objeto_em(c)
	if o != "": return "objeto:" + o
	if s.lay.bloqueada(c): return "bloqueio_sem_objeto"
	for r in s._corpos_locais():
		if Peg.celulas(r).has(c): return "corpo_local"
	return "LIVRE_SEM_CAUSA"

func tick() -> void:
	var antes: Vector2 = s.pos
	var loc0: String = s.loc
	m._process(DT)
	met.quadros += 1
	if s.loc != loc0:
		parados = 0
		return
	var d: float = s.pos.distance_to(antes)
	met.maior_passo = maxf(met.maior_passo, d)
	assert(d <= SALTO_MAX, "salto de posição %.2f px em %s" % [d, str(s.celula())])
	assert(s._pe_livre(s.pos) or s.loc != "fazenda", "pé dentro de sólido em " + str(s.celula()))
	var e: float = pe_visual_erro()
	met.pe_erro = maxf(met.pe_erro, e)
	assert(e <= 1.01, "pé flutuante %.2f px em %s %s" % [e, s.loc, str(s.celula())])
	if comando_ativo and d < 0.05 and not m.pausado and m.cena == null:
		parados += 1
		met.parada_max = maxi(met.parada_max, parados)
		if guiado: met.parada_guiada_max = maxi(met.parada_guiada_max, parados)
		if parados == PARADO_MAX:
			var f: Vector2i = s.celula() + Vector2i(roundi(signf(m.touch.vetor.x)), roundi(signf(m.touch.vetor.y)))
			var reg := {"celula": str(s.celula()), "loc": s.loc, "frente": str(f), "causa": causa(f), "vetor": str(m.touch.vetor)}
			var sem_causa: bool = String(reg.causa) in ["LIVRE_SEM_CAUSA", "bloqueio_sem_objeto", "interior:livre"]
			reg["guiado"] = guiado
			if guiado or sem_causa:
				met.bloqueios.append(reg)
				print("BLOQUEIO_PARADO ", reg)
			else:
				met.paredes_esperadas += 1
	else:
		parados = 0

func quadros_m04(q: int) -> void:
	for i in q:
		tick()

# ---------- percurso ----------
func guia_para(fim: Vector2i):
	var g = GUIA.new()
	g.marcar(s, fim)
	assert(g.distancias.has(s.celula()), "sem caminho " + str(s.celula()) + " -> " + str(fim))
	return g

func proximo_passos(g, n: int) -> Vector2i:
	var alvo: Vector2i = s.celula()
	for i in n:
		if int(g.distancias.get(alvo, 0)) <= 0:
			break
		var achou := false
		for r: Vector2i in GUIA.RUMOS:
			if g.distancias.get(alvo + r, -99) == g.distancias[alvo] - 1:
				alvo += r
				achou = true
				break
		if not achou:
			break
	return alvo

## Analógico: o dedo gira para a célula do guia 2 passos à frente (curva suave, como alguém olhando o mapa).
func andar_analogico(fim: Vector2i, orcamento := 4000, ate_parar := -1) -> void:
	var g = guia_para(fim)
	comando_ativo = true
	var feitos := 0
	for i in orcamento:
		if s.celula() == fim and s.pos.distance_to(s._centro(fim)) < 7.0:
			break
		if ate_parar >= 0 and feitos >= ate_parar:
			break
		var alvo: Vector2i = fim if s.celula() == fim else proximo_passos(g, 2)
		var dir: Vector2 = s._centro(alvo) - s.pos
		if dir.length() < 1.0:
			dir = Vector2(0.001, 0)
		stick(dir)
		tick()
		feitos += 1
		if i % 60 == 59:
			g = guia_para(fim)
	comando_ativo = false
	largar_stick()
	for i in 3:
		tick()
	if ate_parar < 0:
		assert(s.celula() == fim, "analógico não chegou: %s -> %s" % [str(s.celula()), str(fim)])

## Toque: toca o chão até 10 células à frente; o planejador do jogo conduz até o toque seguinte.
func andar_toque(fim: Vector2i, orcamento := 60, ate_parar := -1) -> void:
	var feitos := 0
	for t in orcamento:
		if s.celula() == fim:
			break
		if ate_parar >= 0 and feitos >= ate_parar:
			return
		var g = guia_para(fim)
		var alvo: Vector2i = s.celula()
		var ok := false
		for n in [10, 8, 6, 4, 3, 2, 1]:
			alvo = proximo_passos(g, n)
			if alvo != s.celula() and tocar_chao(alvo):
				ok = true
				break
		assert(ok, "toque sem trajeto de " + str(s.celula()) + " rumo " + str(alvo))
		comando_ativo = true
		for i in 160:
			if m.trajeto.pontos.is_empty():
				break
			tick()
			feitos += 1
			if ate_parar >= 0 and feitos >= ate_parar:
				comando_ativo = false
				return
		comando_ativo = false
		for i in 2:
			tick()
	assert(s.celula() == fim, "toque não chegou: %s -> %s" % [str(s.celula()), str(fim)])

func ir(fim: Vector2i, modo := "") -> void:
	var cmd: String = modo if modo != "" else controle
	if cmd == "analogico":
		await andar_analogico(fim)
	else:
		await andar_toque(fim)

# ---------- cancelamento, retomada e troca de comando ----------
func cancelar_e_retomar(fim: Vector2i) -> void:
	var antes: Vector2i = s.celula()
	var inicio: Vector2 = s.pos
	if controle == "analogico":
		await andar_analogico(fim, 4000, 40)          # 40 quadros de marcha
		comando_ativo = true
		stick(Vector2.RIGHT)
		largar_stick(true)                            # canceled=true: ligação perdida / foco perdido
	else:
		await andar_toque(fim, 60, 40)
		assert(not m.trajeto.pontos.is_empty() or s.celula() == fim)
		# o polegar entra no analógico no meio do trajeto: o toque cai e o dedo passa a mandar
		stick(Vector2.UP)
		tick()
		largar_stick(true)
	comando_ativo = false
	assert(m.touch.vetor == Vector2.ZERO)
	var parou: Vector2 = s.pos
	for i in 12:
		tick()
	assert(s.pos.distance_to(parou) < 0.5, "cancelado deve parar (andou %.2f)" % s.pos.distance_to(parou))
	assert(m.trajeto.pontos.is_empty(), "trajeto de toque limpo após cancelar")
	met.cancelamentos += 1
	print("CANCELOU ", s.avatar, " ", controle, " ", antes, " -> ", s.celula())
	await ir(fim)                                     # retomada no mesmo comando
	assert(s.celula() == fim and inicio != s.pos)

func trocar_comando(fim: Vector2i) -> void:
	var primeiro: String = controle
	var segundo: String = "toque" if controle == "analogico" else "analogico"
	var meio: Vector2i = s.celula()
	# primeira metade com o comando da execução, segunda com o outro (sem soltar a carreira)
	if primeiro == "analogico":
		await andar_analogico(fim, 4000, 70)
	else:
		await andar_toque(fim, 60, 70)
	var pos0: Vector2 = s.pos
	comando_ativo = false
	if dedo_analogico: largar_stick()
	tick()
	assert(s.pos.distance_to(pos0) < 4.0, "troca sem salto")
	met.trocas += 1
	print("TROCA ", primeiro, " -> ", segundo, " em ", s.celula(), " (saiu de ", meio, ")")
	await ir(fim, segundo)
	assert(s.celula() == fim)

func recarregar(rotulo: String) -> void:
	var c: Vector2i = s.celula()
	var p: Vector2 = s.pos
	var dia: int = s.day
	var ouro: int = s.gold
	conferir_save()
	assert(s.carregar(arquivo) == "")
	m.world.redesenhar()
	m.touch.limpar_entrada()
	dedo_analogico = false
	assert(s.celula() == c and s.pos.distance_to(p) < 0.01 and s.day == dia and s.gold == ouro, "estado igual após recarregar")
	for i in 6: tick()
	assert(s.pos.distance_to(p) < 0.5 and m.touch.vetor == Vector2.ZERO)
	met.recargas += 1
	print("RECARGA ", rotulo, " ", c, " dia=", dia)

# ---------- portas com moradores ----------
func porta(local: String, linha: int, frente: Vector2i, hora: int) -> void:
	await ir(frente)
	if hora > s.minute:
		esperar(hora)
	var antes: Vector2i = s.celula()
	var res: Variant = s.vizinhos.residente(local)
	# entrada pelo comando da execução: analógico para cima ou toque na soleira
	if controle == "analogico":
		comando_ativo = true
		stick(Vector2.UP)
		for i in 60:
			tick()
			if s.loc == local and s.celula().y == linha: break
		comando_ativo = false
		largar_stick()
	else:
		comando_ativo = true
		stick(Vector2.UP)                              # toque na porta é local; a passagem é do analógico (regra do jogo)
		for i in 60:
			tick()
			if s.loc == local and s.celula().y == linha: break
		comando_ativo = false
		largar_stick()
	for i in 4: tick()
	assert(s.loc == local, "entrou em %s (loc=%s %s)" % [local, s.loc, str(s.celula())])
	var morador: Variant = s.vizinhos.residente(local)
	print("RESIDENTE ", local, " ", s.hora_texto(), " ", morador)
	var cel_res: Variant = morador.get("cell") if (morador is Dictionary and not morador.is_empty()) else null
	# interior: caminhada livre até a parede/móvel à direita e volta à coluna da entrada (parede é esperada)
	var p0: Vector2 = s.pos
	guiado = false
	comando_ativo = true
	stick(Vector2.RIGHT)
	for i in 30: tick()
	stick(Vector2.LEFT)
	for i in 90:
		tick()
		if s.pos.x <= p0.x + 0.5: break
	assert(absf(s.pos.x - p0.x) <= 4.0, "voltou à coluna da porta: %s %s" % [str(s.pos), str(p0)])
	comando_ativo = false
	largar_stick()
	guiado = true
	# saída
	comando_ativo = true
	stick(Vector2.DOWN)
	for i in 80:
		tick()
		if s.loc == "fazenda": break
	comando_ativo = false
	largar_stick()
	for i in 6: tick()
	assert(s.loc == "fazenda", "saiu de " + local)
	met.portas.append({"local": local, "hora": s.hora_texto(), "morador": str(cel_res) if cel_res != null else "fora: " + resumo_fora(local), "entrada_de": str(antes), "saiu_em": str(s.celula())})
	print("PORTA ", local, " ", s.hora_texto(), " morador=", cel_res, " ", s.avatar, " ", controle)

func resumo_fora(local: String) -> String:
	var spec: Dictionary = s.vizinhos._moradia(local)
	if spec.is_empty() or not s.vizinhos.estado.has(String(spec.id)):
		return "sem morador"
	var e: Dictionary = s.vizinhos.estado[String(spec.id)]
	return "%s presente=%s pos=%s" % [spec.id, e.get("presente"), str(e.get("pos", e.get("celula", "?")))]

# ---------- execução ----------
func rodar():
	assert(controle in ["analogico", "toque"], "ROTA_CONTROLE")
	s = F.nova_carreira_configurada(F.Perfis.criar("vida_livre", "classico", true))
	s.avatar = OS.get_environment("ROTA_AVATAR")
	if s.avatar.is_empty(): s.avatar = "feminino"
	assert(s.avatar in ["feminino", "masculino"])
	arquivo = "user://m04_%s_%s.json" % [s.avatar, controle]
	assert(s.salvar(arquivo))
	await continuar_slot()
	if s.loc == "casa":
		await sair()
	print("M04_INICIO ", s.avatar, " ", controle, " ", s.celula(), " ", s.hora_texto())
	var curto := OS.has_environment("M04_CURTO")
	var origem: Vector2i = s.celula()
	var pontos: Array = TRECHOS.slice(0, 2) if curto else TRECHOS
	# ---- sentido de ida: casa -> vila -> ruina -> costa -> fazenda(sul) ----
	for i in pontos.size():
		var nome: String = pontos[i][0]
		var fim: Vector2i = pontos[i][1]
		var q0: int = met.quadros
		if i == 0:
			await cancelar_e_retomar(fim)
		elif i == 1:
			await trocar_comando(fim)
		else:
			await ir(fim)
		conferir_save()
		met.trechos.append({"sentido": "ida", "ate": nome, "celula": str(s.celula()), "quadros": met.quadros - q0})
		print("TRECHO ida ", nome, " ", s.celula(), " quadros=", met.quadros - q0, " ", s.avatar, " ", controle)
		if nome == "vila":
			# portas da vila em horas diferentes (moradores em posições diferentes) + recarga na praça
			await porta("mercearia", 8, Vector2i(50, 18), 481)
			await recarregar("praca")
			await ir(Vector2i(60, 12))
			await porta("teo", 7, Vector2i(60, 12), 700)
			await ir(Vector2i(69, 19))
			await porta("oficina", 7, Vector2i(69, 19), 760)
			await ir(fim)
	# ---- sentido inverso: de volta pelo mesmo caminho, na ordem contrária ----
	var volta: Array = pontos.duplicate()
	volta.reverse()
	for i in volta.size():
		var nome2: String = volta[i][0]
		var fim2: Vector2i = volta[i][1]
		var q1: int = met.quadros
		if s.celula() != fim2:
			await ir(fim2)
		met.trechos.append({"sentido": "volta", "ate": nome2, "celula": str(s.celula()), "quadros": met.quadros - q1})
		print("TRECHO volta ", nome2, " ", s.celula(), " quadros=", met.quadros - q1, " ", s.avatar, " ", controle)
		if nome2 == "ruina" and not curto:
			await recarregar("ruina")
	await ir(origem)
	await recarregar("casa")
	assert(met.bloqueios.is_empty(), "bloqueios invisíveis: " + str(met.bloqueios))
	assert(met.pe_erro <= 1.01)
	if saida_m04 != "":
		DirAccess.make_dir_recursive_absolute(saida_m04)
		var f := FileAccess.open(saida_m04.path_join("rota_%s_%s.json" % [s.avatar, controle]), FileAccess.WRITE)
		f.store_string(JSON.stringify(met, "\t"))
		f.close()
	print("M04_METRICAS ", JSON.stringify(met))
	print("M04_ROTA_OK avatar=", s.avatar, " controle=", controle, " quadros=", met.quadros, " maior_passo=%.2f" % met.maior_passo,
		" pe_erro=%.2f" % met.pe_erro, " parada_max=", met.parada_max, " parada_guiada_max=", met.parada_guiada_max, " cancelamentos=", met.cancelamentos, " trocas=", met.trocas,
		" recargas=", met.recargas, " portas=", met.portas.size(), " toques=", met.taps, " arrastos=", met.arrastos)
	await encerrar()
	quit()
