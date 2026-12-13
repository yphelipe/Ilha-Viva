extends SceneTree
## Partida descartável. O teste prepara quatro pés de milho maduros e
## verifica o alvo antes de uma colheita real, sem acionar o relógio.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const Solo = preload("res://scripts/world/solo_canteiro.gd")
const C := Vector2i(8, 13)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var s := Farm.new()
	s.day = 11
	s.clima = "sol"
	s.minute = 675
	s.tool_idx = 3
	for d in [Vector2i.ZERO, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		s.soil[C+d] = {"lavrado":true, "molhado":false, "cultura":"milho", "idade":6}
	var w := World.new()
	root.add_child(w)
	w.iniciar(s)
	w.redesenhar()
	await process_frame
	await process_frame
	w.atualizar(0.2)
	var solo := w.solo_canteiro
	var antes: Dictionary = solo._juntas.duplicate()
	s.soil[C].molhado = true
	w._canteiros()
	assert(solo._partida.size() == 4 and solo._juntas == antes)
	for d in Solo.CANTOS:
		assert(solo._partida.has(C+d))
	w.atualizar(0.2)
	assert(solo._partida.is_empty())
	var frente: Node2D = w.cultivos_nodes[C+Vector2i.DOWN]
	for nome in Farm.Defs.DIRS:
		s.facing = nome
		s.pos = Farm._centro(C - Farm.Defs.DIRS[nome])
		w.atualizar(0.2)
		assert(s.alvo() == C and s.contexto().ok and s.contexto().tipo == "colher")
		assert(w.mira_solo.visible and w.mira_solo.position == Vector2(C*16))
		assert(w.cultivos_nodes[C].modulate.r > 1.0 and frente.modulate.a < 0.6)
	s.facing = "baixo"
	s.pos = Farm._centro(C - Vector2i.DOWN)
	s.tool_idx = 4
	w.atualizar(0.2)
	assert(not w.mira_solo.visible and frente.modulate == Color.WHITE)
	s.tool_idx = 3
	assert(s.usar().ok)
	w.redesenhar()
	await process_frame
	await process_frame
	w.atualizar(0.2)
	assert(not w.cultivos_nodes.has(C) and w.cultivos_nodes.size() == 3)
	assert(solo._juntas == antes and s.soil[C].molhado)
	solo.sincronizar({})
	await process_frame
	assert(solo._juntas.is_empty() and solo.vertices.is_empty())
	w.queue_free()
	await process_frame
	print("SOLO_MM41_OK")
	quit()
