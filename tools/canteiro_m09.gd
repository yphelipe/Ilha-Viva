extends "res://scripts/tests/enxada_solo_tests.gd"
## M09 · Câmera fixa e canteiro misto. O percurso sem estado preparado
## fica em ciclo_m09.gd. M09_BASE=1 permite a mesma fotografia em d45bd058.
const SLOT := "user://qa_canteiro_m09.json"
const Encerrar = preload("encerrar_m08.gd")
var base := OS.get_environment("M09_BASE") == "1"

func medir() -> void:
	var quadro := SubViewport.new()
	quadro.size = Vector2i(96, 96)
	quadro.world_2d = World2D.new()
	quadro.transparent_bg = true
	quadro.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(quadro)
	var solo := Solo.new()
	quadro.add_child(solo)
	var forma := {}
	for x in range(1, 5):
		forma[Vector2i(x, 1)] = false
		forma[Vector2i(1, x)] = false
	forma[Vector2i(2, 3)] = false
	forma[Vector2i(3, 4)] = false
	solo.sincronizar(forma)
	await process_frame
	await RenderingServer.frame_post_draw
	var seco := quadro.get_texture().get_image()
	var alturas := {}
	var larguras := {}
	var emendas := 0
	for i in range(24,72):
		var y := 16
		while y < 24 and seco.get_pixel(i,y).a == 0.0:
			y += 1
		alturas[y] = true
		var x := 16
		while x < 24 and seco.get_pixel(x,i).a == 0.0:
			x += 1
		larguras[x] = true
		if seco.get_pixel(24,i).a == 1.0 and seco.get_pixel(i,24).a == 1.0:
			emendas += 1
	checar(emendas == 48, "continuidade nos dois eixos")
	checar(alturas.size() >= 3 and larguras.size() >= 3, "perfis externos em passos de pixel")
	var alvo := Vector2i(2,1)
	forma[alvo] = true
	solo.sincronizar(forma)
	for dt in [0.06,0.12]:
		solo.atualizar(dt)
		await process_frame
		await RenderingServer.frame_post_draw
		var depois := quadro.get_texture().get_image()
		for x in 6:
			for y in 6:
				var c := Vector2i(x,y)
				var area := Rect2i(c*16,Vector2i(16,16))
				var a := seco.get_region(area)
				var b := depois.get_region(area)
				checar((a.get_data() != b.get_data()) == (c == alvo), "rega só no alvo %s"%c)
				checar(forma.has(c) or not b.get_used_rect().has_area(), "intacto %s"%c)
	print("M09_BORDAS eixos=",emendas," alturas=",alturas.keys()," larguras=",larguras.keys())
	quadro.queue_free()
	await process_frame

func rodar() -> void:
	saida = OS.get_environment("M09_OUT")
	if not saida.is_empty():
		checar(DirAccess.make_dir_recursive_absolute(saida)==OK,"pasta")
	checar(DisplayServer.get_name() != "headless","requer render")
	if not base:
		await medir()
	var inicial := F.new()
	checar(inicial.salvar(SLOT),"slot isolado")
	m = Main.new()
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	checar(m._escolher_titulo(true),"continuar")
	var s: Object = m.sim
	s.minute = 720
	s.clima = "sol"
	s.tool_idx = 1
	# Três filas com vãos, um cotovelo e um canto isolado.
	# . intacto, - preparado, ~ regado, 0..4 idade do nabo.
	var filas := [".0.14.----","--0~-...--","-~0~-.14..","..1~-.1-..","..23-..-..","-.....-.3."]
	for y in filas.size():
		for x in filas[y].length():
			var c := Vector2i(6+x,12+y)
			var marca: String = filas[y][x]
			if marca == "." or s.lay.terreno(c) != "f":
				continue
			s.soil[c] = {"lavrado":true,"molhado":marca in ["~","1","3"],
				"cultura":"nabo" if marca.is_valid_int() else "","idade":int(marca)}
	m.world.redesenhar()
	posicionar(C + Vector2i.UP)
	checar(s.soil.has(C) and s.soil.has(Vector2i(9,12)),"alvos na roça")
	for i in 18:
		m._process(1.0 / 60.0)
	await foto("fileiras")
	var toca := Vector2i(9,12)
	var antes: Dictionary = s.soil.duplicate(true)
	var energia: int = s.energy
	var agua: int = s.water
	dedo(ponto(toca),true)
	m._process(0.01)
	await foto("vizinho")
	if not base:
		var texto: String = m.hud.rotulo_ctx.text
		checar(m.world.mira_solo.position == Vector2(toca*16) and s.alvo()==C,"uma mira sem girar")
		checar(m.touch.centro_direcional().distance_to(ponto(toca)) > m.touch.RAIO + 8,"analógico fora do alvo")
		checar("broto" in texto and "úmido" in texto and "3 noites" in texto, "prévia "+texto)
		checar(not m.hud.rotulo_ctx.get_rect().intersects(Rect2(ponto(toca)-Vector2(8,8),Vector2(16,16))),"texto fora do alvo")
	dedo(ponto(toca),false,true)
	m._process(0.01)
	if not base:
		var texto: String = m.hud.rotulo_ctx.text
		checar("semente" in texto and "seco" in texto and "4 noites" in texto and "2 energia" in texto,"voltou ao alvo "+texto)
		checar(s.soil == antes and energia == s.energy and agua == s.water,"sem efeito da prévia")
	s.minute = 1260
	for i in 8:
		m._process(1.0 / 60.0)
	await foto("noite")
	if not base:
		# A variação de cada pé é estável. A luz da semente termina
		# no broto e não deve clarear a sombra em nenhuma das fases.
		var planta: Sprite2D = m.world.cultivos_nodes[C].get_child(0)
		var tom := planta.self_modulate
		var sombra: Node2D = planta.get_node("Sombra")
		checar(planta.modulate.r > 1.0, "luz do grão")
		checar((sombra.self_modulate * planta.modulate).is_equal_approx(Color.WHITE), "sombra no chão")
		s.soil[C].idade = 1
		m.world.redesenhar()
		await process_frame
		await process_frame
		checar(planta.self_modulate == tom and planta.modulate == Color.WHITE, "tom estável no broto")
		checar(sombra.self_modulate == Color.WHITE, "sombra do broto")
	await Encerrar.liberar(m)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	if falhas == 0:
		print("CANTEIRO_M09_OK base=",base)
	quit(int(falhas != 0))
