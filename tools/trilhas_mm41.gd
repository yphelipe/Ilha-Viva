extends SceneTree
## Alternar casas em ordem não linear deve produzir o mesmo piso que abrir o save.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Piso = preload("res://scripts/sim/passagens_roca.gd")
const Vista = preload("res://scripts/world/passagem_view.gd")
const Mats = preload("res://scripts/world/materiais_terreno.gd")
var s := Farm.new()
var materiais := Mats.carregar()
var vista := Vista.new()

func conferir() -> void:
	var plano := Piso.ler(s)
	var salvo: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	vista.sincronizar(s)
	var pontos := Vista.pontos(plano, s.lay)
	assert(vista.visible == (not pontos.is_empty()))
	assert(s.de_dict(salvo) == "" and plano == Piso.ler(s))
	var nova := Vista.new()
	nova.montar(materiais)
	nova.sincronizar(s)
	assert(nova._imagem.get_data() == vista._imagem.get_data())
	for c: Vector2i in pontos:
		assert(not s.lay.bloqueada(c) and s.lay.gatilho(c).is_empty())
		if not Piso.AREA.has_point(c):
			var centro := (c - Vista.RECORTE.position) * 16 + Vector2i(8, 8)
			var cor := nova._imagem.get_pixelv(centro)
			assert(cor.a > 0.95 and cor.r > cor.g)
	nova.free()

func _init() -> void:
	vista.montar(materiais)
	for modelo in [0, 1, 2]:
		assert(Piso.aplicar(s, modelo))
		conferir()
		if modelo == 1:
			assert(vista._assentadas.has(Vector2i(12,10)) and vista._assentadas.has(Vector2i(12,11)))
	assert(not vista._imagem.get_used_rect().has_area())
	for i in 60:
		var j := (i * 23) % 60
		var c := Piso.AREA.position + Vector2i(j%10, j/10)
		assert(Piso.alternar(s, c))
		conferir()
	for nivel in [1, 2, 0]:
		s.prog.melhorias["roca"] = nivel
		assert(s.lay.aplicar_expansoes(nivel) == nivel * 10)
		conferir()
		assert(Piso.ler(s) == [1023,1023,1023,1023,1023,1023])
	# Retirar a ponta também remove o trecho que a ligava à rua.
	assert(Piso.alternar(s, Vector2i(10,12)))
	conferir()
	assert(not vista._assentadas.has(Vector2i(10,11)))
	assert(not vista._imagem.get_region(Rect2i(112,32,16,16)).get_used_rect().has_area())
	vista.free()
	print("TRILHAS_MM41_OK")
	quit()
