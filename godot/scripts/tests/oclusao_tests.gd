extends SceneTree
## MM12-V: Godot 4, renderer real. Fixtures de teste, nao arte do jogo.
## xvfb-run -a godot --path godot --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/oclusao_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)
	else:
		print("OK: " + msg)

func _init() -> void:
	call_deferred("rodar")

func _grupo(y: int, h: int, cor: Color) -> Node2D:
	var n := Node2D.new()
	n.position = Vector2(0, y)
	n.y_sort_enabled = false
	var im := Image.create(20, h, false, Image.FORMAT_RGBA8)
	im.fill(cor)
	var sp := Sprite2D.new()
	sp.centered = false
	sp.texture = ImageTexture.create_from_image(im)
	sp.position = Vector2(20, -h)
	n.add_child(sp)
	return n

func _pixel(vp: SubViewport) -> Color:
	for i in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	if img == null or img.is_empty():
		return Color.BLACK
	return img.get_pixel(25, 45)

func rodar() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(96, 96)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var plano := Node2D.new()
	plano.y_sort_enabled = true
	vp.add_child(plano)
	# Vermelho tem base mais ao sul (60) e topo mais ao norte (24).
	# Azul tem base mais ao norte (50) e topo mais ao sul (38).
	# Inserimos o vermelho primeiro: a ordem da arvore nao decide.
	var frente := _grupo(60, 36, Color.RED)
	var atras := _grupo(50, 12, Color.BLUE)
	plano.add_child(frente)
	plano.add_child(atras)
	var c: Color = await _pixel(vp)
	check(c.r > 0.8 and c.b < 0.2, "volume em frente oculta o objeto atras, pela BASE")
	# Controle negativo: a configuracao anterior achata grupos de Y-sort.
	frente.y_sort_enabled = true
	atras.y_sort_enabled = true
	c = await _pixel(vp)
	check(c.b > 0.8 and c.r < 0.2, "regressao reproduzida: Y-sort interno ordena pelo topo")
	frente.y_sort_enabled = false
	atras.y_sort_enabled = false
	c = await _pixel(vp)
	check(c.r > 0.8 and c.b < 0.2, "restaurar agrupamento corrige o pixel")
	vp.queue_free()
	await process_frame
	# A mesma regra deve existir no mundo de producao, nao apenas na fixture.
	var w = WorldView.new()
	root.add_child(w)
	w.iniciar(FarmSim.new())
	check(w.mundo.y_sort_enabled, "mundo ordena por Y")
	var total: int = 0
	for n in w.mundo.get_children():
		if n is CanvasItem:
			total += 1
			check(not n.y_sort_enabled, "grupo visual atomico: " + String(n.name))
	check(total > 30, "grupos reais da cena verificados: %d" % total)
	w.queue_free()
	await process_frame
	print("OCLUSAO_OK" if falhas == 0 else "OCLUSAO_FALHA %d" % falhas)
	quit(1 if falhas > 0 else 0)
