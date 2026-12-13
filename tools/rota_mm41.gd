extends SceneTree
## A ave parte de baixo da trilha e chega à frente dos pés DEPOIS do toque.
## Só as posições iniciais são preparadas. Movimento e bando usam a simulação.
const F = preload("res://scripts/sim/farm_sim.gd")
const T = preload("res://scripts/sim/trajeto_toque.gd")
const ALVO := Vector2i(26,9)

func _init() -> void:
	for dt in [0.016,0.05,0.12,0.25]:
		_cruzar(dt, false)
	_cruzar(0.05, true)
	_limites()
	print("ROTA_MM41_OK")
	quit()

func _fazenda() -> Object:
	var s = F.new()
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.minute = 675
	s.day = 68
	s.clima = "sol"
	s.pos = F._centro(Vector2i(20,9))
	return s

func _cruzar(dt: float, cancelar: bool) -> void:
	var s = _fazenda()
	var a: Dictionary = s.bando.birds[0]
	a.pos = Vector2(376,168)
	a.rota = [Vector2(376,152)]
	a.espera = 0.0
	var t := T.new()
	t.planejar(s, ALVO)
	assert(F._centro(Vector2i(23,9)) in t.pontos)
	var contornou := false
	for i in 300:
		var antes: Vector2 = s.pos
		t.avancar(s, Vector2.ZERO, dt)
		assert(s.pos.distance_to(antes) <= 70.0 * dt + 0.001)
		s.tick_mundo(dt)
		assert(s._pe_livre(s.pos) and s.loc == "fazenda" and s.celula() != s.lay.PORTEIRA)
		if absf(s.pos.y - 158.0) > 8.0:
			contornou = true
		if cancelar and t.desvios > 0:
			assert(not t.pontos.is_empty())
			var contato: Vector2 = s.pos
			assert(t.avancar(s, Vector2.LEFT, dt))
			assert(s.pos.x < contato.x and t.pontos.is_empty())
			var parado: Vector2 = s.pos
			for j in 12:
				s.tick_mundo(dt)
				assert(not t.avancar(s, Vector2.ZERO, dt) and s.pos == parado)
			return
		if t.pontos.is_empty():
			break
	assert(not cancelar and contornou and t.desvios in range(1, T.MAX_DESVIOS+1))
	assert(t.pontos.is_empty() and s.pos.distance_to(F._centro(ALVO)) < 0.05)
	print("ROTA_MM41 dt=", dt, " desvios=", t.desvios, " pe=", s.pos)

func _limites() -> void:
	var s = _fazenda()
	var t := T.new()
	# Um alvo tomado depois do toque não vira uma ordem adiada.
	var alvo := Vector2i(22,9)
	t.planejar(s, alvo)
	assert(not t.pontos.is_empty())
	s.bando.birds[0].pos = Vector2(360,152)
	for i in 30:
		t.avancar(s, Vector2.ZERO, 0.05)
	assert(t.desvios == 1 and t.pontos.is_empty() and s._pe_livre(s.pos))
	s.bando.birds[0].pos = Vector2(360,136)
	assert(not t.avancar(s, Vector2.ZERO, 0.05))
	# Fechamento entre a ordem e a travessia. Desvio pela abertura de baixo.
	s.pos = F._centro(Vector2i(18,10))
	s.lay.porteira_aberta = true
	alvo = Vector2i(20,10)
	t.planejar(s, alvo)
	assert(F._centro(s.lay.PORTEIRA) in t.pontos)
	s.lay.porteira_aberta = false
	for i in 80:
		t.avancar(s, Vector2.ZERO, 0.05)
		assert(s.celula() != s.lay.PORTEIRA and s._pe_livre(s.pos))
		if t.pontos.is_empty():
			break
	assert(s.celula() == alvo and t.desvios == 1)
	t.planejar(s, s.lay.PORTEIRA)
	assert(t.pontos.is_empty())
	var portas := 0
	for c in s.lay._gatilhos:
		var tipo := String(s.lay.gatilho(c).get("tipo",""))
		if tipo == "entrar_casa" or tipo.begins_with("sala:"):
			t.planejar(s, c)
			assert(t.pontos.is_empty())
			portas += 1
	assert(portas >= 2)
