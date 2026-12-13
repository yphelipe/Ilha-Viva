extends SceneTree
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Toque = preload("res://scripts/sim/trajeto_toque.gd")
const QA = preload("res://scripts/tests/qa_play.gd")
const Main = preload("res://scripts/main.gd")
const INICIO := Vector2(392.0,154.9228)

func _init() -> void:
	var m := Main.new()
	var s = Farm.new()
	var qa := QA.new()
	m.sim=s
	qa.main=m
	s.tool_idx=Farm.Defs.TOOLS.find("mao")
	s.pos=INICIO
	for i in 2:
		s.bando.birds[i].pos=[Vector2(392.0,157.9229),Vector2(389.8433,136.0)][i]
		s.bando.birds[i].abrigada=false
	assert(s._pe_livre(s.pos) and not s._pe_livre(Farm._centro(s.celula())))
	var praca:= Vector2i(60,21)
	var caminho: Array = qa.rota_recuperacao(praca,{})
	assert(not caminho.is_empty() and caminho[0] is Vector2 and caminho.back()==praca)
	print("DESVIO_QA ",caminho.slice(0,3))
	# Mesmo controle direcional do teste de partida, com as duas aves imóveis.
	for p in caminho:
		var fim: Vector2 = p if p is Vector2 else Farm._centro(p)
		for i in 60:
			if s.pos.distance_to(fim)<0.05:
				break
			assert(s.mover(((fim-s.pos)/3.5).limit_length(),0.05))
			assert(s._pe_livre(s.pos) and s.loc=="fazenda")
		assert(s.pos.distance_to(fim)<0.05)
	assert(s.celula()==praca)
	var t := Toque.new()
	for dt in [0.016,0.05,0.12,0.25]:
		for destino in [Vector2i(23,9),Vector2i(26,9),Vector2i(24,7)]:
			s.pos=INICIO
			t.planejar(s,destino)
			assert(not t.pontos.is_empty() and s.pos==INICIO)
			for i in 200:
				var v := t.direcao(s.pos,dt)
				if v==Vector2.ZERO:
					break
				assert(s.mover(v,dt) and s._pe_livre(s.pos))
			assert(s.celula()==destino and s.pos.distance_to(Farm._centro(destino))<0.05)
	s.pos=INICIO
	for c in [Vector2i(25,10),Vector2i(24,8),s.lay.PORTEIRA]:
		t.planejar(s,c)
		assert(t.pontos.is_empty())
	assert(s.pos==INICIO)
	m.free()
	qa.free()
	print("DESVIO_MM40C_OK")
	quit()
