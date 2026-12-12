extends SceneTree
## Teste de movimento. Só o início de cada ensaio é posicionado à mão.
const F = preload("res://scripts/sim/farm_sim.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
const Layout = preload("res://scripts/sim/layout.gd")
var falhas := 0
var checks := 0
var travessias := 0
var portas := 0

func testar(ok: bool, caso: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		print("FALHA ", caso)

func _init() -> void:
	call_deferred("rodar")

func atravessar(de: Vector2i, ate: Vector2i, dx: int, fps: int) -> void:
	var s = F.new()
	s.minute = 600
	s.pos = F._centro(de) + Vector2(dx, 0)
	var alvo := F._centro(ate) + Vector2(dx, 0)
	var dir := Vector2(ate - de).normalized()
	var dt := 1.0 / fps
	var ok: bool = s._pe_livre(s.pos)
	# 64 px/s, um quarto de segundo por célula. Sem reposicionar nas curvas.
	for i in range(roundi(s.pos.distance_to(alvo) * fps / 64.0)):
		var antes: Vector2 = s.pos
		s.tick_mundo(dt)
		s.mover(dir, dt, 64.0)
		if s.loc != "fazenda" or not s._pe_livre(s.pos) or antes.distance_to(s.pos) > 64.0 * dt + 0.002:
			ok = false
			break
	ok = ok and s.pos.distance_to(alvo) < 0.02
	testar(ok, "%s até %s dx=%d fps=%d parou em %s" % [de, ate, dx, fps, s.pos])
	travessias += int(ok)

func testar_portas() -> void:
	for id in ["casa", "mercearia", "teo", "oficina"]:
		var s = F.new()
		var portal: Dictionary = s.lay.portal_sala(id)
		testar(not portal.is_empty(), "Portal " + id)
		if portal.is_empty():
			continue
		for porta in portal.portas:
			s = F.new()
			s.minute = 600
			s.pos = F._centro(porta + Vector2i.DOWN)
			for i in 30:
				s.mover(Vector2.UP, 1.0 / 60.0)
				if s.loc != "fazenda":
					break
			testar(s.loc == id and s._pe_livre(s.pos) and s.log.count("entrou_" + id) == 1, "Entrar em " + id)
			for i in 60:
				s.mover(Vector2.DOWN, 1.0 / 60.0)
				if s.loc == "fazenda":
					break
			testar(s.loc == "fazenda" and s.celula() == portal.retorno and s._pe_livre(s.pos)
				and s.log.count("saiu_" + id) == 1, "Voltar de " + id)
			portas += 1

func testar_solidos() -> void:
	# Aproximação frontal a 256 px/s, inclusive uma faixa de parede ao lado da porta.
	for par in [[Vector2i(51,18), Vector2i(51,17)],
		[Vector2i(43,15), Vector2i(42,15)], [Vector2i(43,14), Vector2i(44,14)],
		[Vector2i(45,18), Vector2i(45,17)], [Vector2i(54,19), Vector2i(54,18)],
		[Vector2i(56,20), Vector2i(56,19)], [Vector2i(66,9), Vector2i(66,8)]]:
		var s = F.new()
		var alvo: Vector2i = par[1]
		var de: Vector2i = par[0]
		s.pos = F._centro(de)
		testar(s._pe_livre(s.pos) and s.lay.bloqueada(alvo), "Sólido e aproximação " + str(alvo))
		s.mover(Vector2(alvo - de), 0.25, 256.0)
		testar(s.loc == "fazenda" and s.celula() == de and s._pe_livre(s.pos), "Respeitar " + str(alvo))
	var m = F.new()
	m.pos = F._centro(Vector2i(61,17))
	var teo: Dictionary = m.vizinhos.estado.teo
	teo.presente = true
	teo.pos = F._centro(Vector2i(61,16))
	m.mover(Vector2.UP, 0.25, 256.0)
	testar(m.pos.y >= teo.pos.y + 4.99 and not Pegada.humano(m.pos).intersects(Pegada.humano(teo.pos)), "Morador na folhagem")
	# A folga de 2 px termina na madeira da bananeira. Não é licença para
	# atravessar pelo centro do tronco ou acionar o mesmo recuo em paredes.
	var contato := F._centro(Vector2i(14,4)) + Vector2(5,0)
	testar(m._pe_livre(contato) and not m._pe_livre(contato + Vector2.RIGHT), "Limite lateral do tronco")
	testar(m.vizinhos._livre_exterior(contato, []) and not m.vizinhos._livre_exterior(contato + Vector2.RIGHT, []), "Mesma largura para morador")
	testar(not m._pe_livre(F._centro(Vector2i(43,14)) + Vector2(5,0)), "Parede não recebe a folga lateral")

func testar_jardins() -> void:
	var s = F.new()
	var c := Vector2i(63,16)
	s.pos = F._centro(c)
	testar(not s.lay.bloqueada(c) and s.lay.objeto_em(c) == "banana_v2", "Folhagem ainda ocupa o solo")
	var novo = F.new()
	var erro: String = novo.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
	testar(erro.is_empty() and novo.pos == s.pos and novo._pe_livre(novo.pos), "Recarregar dentro do jardim")
	# Verifica a regra usando o mesmo indexador após alterar a função da planta.
	var l := Layout.new()
	l.w = 1
	l.h = 1
	l.rows = ["g"]
	var o := {"id":"folha","tipo":"pervinca","x":0,"y":0,"bloqueia":[[0,0]],"gatilhos":[]}
	for especial in [{"recurso":{"item":"flor"}}, {"gatilhos":[{"tipo":"ler","dx":0,"dy":0}]}]:
		l.objects = [o.merged(especial, true)]
		l._indexar()
		testar(l.bloqueada(Vector2i.ZERO), "Não liberar recurso ou interação")
	l.objects = [o, o.merged({"id":"madeira","tipo":"banco"}, true)]
	l._indexar()
	testar(l.bloqueada(Vector2i.ZERO), "Não liberar sólido alternativo na mesma célula")
	l.objects = [o]
	l._indexar()
	testar(not l.bloqueada(Vector2i.ZERO), "Reindexar limpa o bloqueio antigo")
	l.rows = ["w"]
	testar(l.bloqueada(Vector2i.ZERO), "Uma folha não é uma ponte")

func rodar() -> void:
	for fps in [20, 60]:
		for par in [[Vector2i(63,18), Vector2i(63,13)], [Vector2i(61,18), Vector2i(61,13)],
			[Vector2i(52,15), Vector2i(54,15)], [Vector2i(58,17), Vector2i(58,12)],
			[Vector2i(46,20), Vector2i(46,18)]]:
			atravessar(par[0], par[1], 0, fps)
			atravessar(par[1], par[0], 0, fps)
		# A 5 px do centro, só os 2 px laterais da sola entram na célula vizinha.
		atravessar(Vector2i(43,16), Vector2i(43,14), -5, fps)
		atravessar(Vector2i(14,3), Vector2i(14,5), 5, fps)
		atravessar(Vector2i(14,5), Vector2i(14,3), -5, fps)
	testar_solidos()
	testar_jardins()
	testar_portas()
	print("CIRCULACAO_VILA checks=", checks, " travessias=", travessias, " portas=", portas, " falhas=", falhas)
	if falhas == 0:
		print("CIRCULACAO_VILA_OK")
	quit(int(falhas > 0))
