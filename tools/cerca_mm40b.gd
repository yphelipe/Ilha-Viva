extends SceneTree
## Verifica os recortes que o mundo realmente usa e o vão após abrir e carregar.
const F = preload("res://scripts/sim/farm_sim.gd")
const W = preload("res://scripts/world/world_view.gd")
var s := F.new()
var w := W.new()

func _init() -> void:
	call_deferred("rodar")

func verificar(aberta: bool) -> void:
	w.atualizar(0.05)
	var grupo := w._servico
	var portao: Vector2i = s.lay.PORTEIRA
	assert(s.lay.porteira_aberta == aberta)
	assert(s.lay.bloqueada(portao) != aberta)
	assert(grupo.folha.is_visible_in_tree() != aberta)
	assert(grupo.recolhida.is_visible_in_tree() == aberta)
	assert(grupo._batente.is_visible_in_tree() != aberta)
	assert(grupo.recolhida.global_position == Vector2((portao+Vector2i.UP)*16))
	assert(grupo.folha.global_position == Vector2(portao*16))
	assert(not s.lay.bloqueada(portao+Vector2i.DOWN))
	for c in s.lay.CERCAS:
		assert(s.lay.bloqueada(c))

func rodar() -> void:
	s.pos = F._centro(Vector2i(18,10))
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.facing = "dir"
	root.add_child(w)
	w.iniciar(s)
	verificar(false)
	var lateral := w._servico.folha.texture
	var im := lateral.get_image()
	assert(im.get_size() == Vector2i(16,32))
	for y in 32:
		var faixa := im.get_region(Rect2i(0,y,16,1)).get_used_rect()
		assert(faixa.size.x >= 2 and faixa.size.x <= 8)
	assert(s.usar().ok)
	verificar(true)
	var salvo := JSON.parse_string(JSON.stringify(s.para_dict())) as Dictionary
	assert(s.usar().ok)
	verificar(false)
	assert(s.de_dict(salvo) == "")
	verificar(true)
	assert(w._servico.folha.texture == lateral)
	w._servico.mostrar_exterior(false,s)
	assert(not w._servico.recolhida.is_visible_in_tree())
	w._servico.mostrar_exterior(true,s)
	verificar(true)
	print("CERCA_MM40B_OK")
	w.queue_free()
	await process_frame
	quit()
