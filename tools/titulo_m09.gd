extends "ciclo_m09.gd"
## Prova do título com save intacto, erro recuperável, rotação de tamanho e
## escolha antes de o primeiro quadro chegar ao renderizador.
const Encerrar = preload("encerrar_m08.gd")
var telas := OS.get_environment("M09_OUT")
var redesenhos := 0

func esperar(n: int) -> void:
	for i in n:
		await process_frame
		await RenderingServer.frame_post_draw

func iniciar_titulo() -> void:
	m = Main.new()
	m.save_path = slot
	root.add_child(m)
	m.set_process(false)
	assert(m.pausado and is_instance_valid(m.titulo))

func conferir_titulo(tamanho: Vector2i) -> void:
	await esperar(6)
	assert(m._fundo_titulo.texture != null)
	assert(m._fundo_titulo.texture.get_size() == Vector2(tamanho))
	assert(not m.world.visible and not m.hud.visible and not m.touch.visible)
	for b: Button in m.titulo.find_children("*", "Button", true, false):
		assert(b.is_visible_in_tree() and b.get_parent().modulate.a == 1.0)
		assert(root.get_visible_rect().encloses(b.get_global_rect()))
	var n := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	assert(n > 0 and n < 40, "Mundo oculto redesenhado no título")
	print("TITULO_M09 ", tamanho, " chamadas=", n)
	assert(root.get_texture().get_image().save_png(telas.path_join("titulo_%d.png"%tamanho.x))==OK)

func conferir_retomada() -> void:
	assert(m.world.visible and m.hud.visible and m.touch.visible)
	assert(not m.pausado and m.touch.ativo)
	for camada in m.world.find_children("*", "CanvasLayer", true, false):
		assert(camada.visible)
	assert(m.sim.gold==777 and m.sim.tool_name()=="enxada")

func rodar() -> void:
	assert(not telas.is_empty() and DisplayServer.get_name()!="headless")
	assert(not FileAccess.file_exists(slot))
	var partida := Farm.new()
	partida.gold = 777
	partida.tool_idx = 0
	assert(partida.salvar(slot))
	var original := FileAccess.get_file_as_string(slot)
	iniciar_titulo()
	assert(m._escolher_titulo(true))
	await esperar(3)
	conferir_retomada()
	await Encerrar.liberar(m)
	iniciar_titulo()
	await conferir_titulo(Vector2i(1170,540))
	root.size = Vector2i(960,540)
	await conferir_titulo(Vector2i(960,540))
	root.size = Vector2i(1170,540)
	await conferir_titulo(Vector2i(1170,540))
	m._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert(original == FileAccess.get_file_as_string(slot))
	var erro := FileAccess.open(slot,FileAccess.WRITE)
	erro.store_string("{")
	erro.close()
	tocar(Vector2(292.5,116))
	await esperar(3)
	assert(m.pausado and "inválido" in m._titulo_aviso.text and FileAccess.get_file_as_string(slot)=="{")
	assert(partida.salvar(slot))
	tocar(Vector2(292.5,116))
	await esperar(3)
	conferir_retomada()
	m.hud.barra.draw.connect(func(): redesenhos+=1)
	for i in 8:
		m._process(PASSO)
		await esperar(1)
	var base := redesenhos
	for i in 4:
		m._process(PASSO)
		await esperar(1)
	assert(redesenhos==base)
	for campo in ["energy","tool_idx","semente","nivel"]:
		match campo:
			"energy": m.sim.energy -= 4
			"tool_idx": m.sim.tool_idx = 1
			"semente": m.sim.inv["semente_" + m.sim.semente_sel] = 99
			"nivel": m.sim.prog.melhorias.enxada = 1
		m._process(PASSO)
		await esperar(2)
		assert(redesenhos==base+1, campo)
		base = redesenhos
	await Encerrar.liberar(m)
	iniciar_titulo()
	await esperar(4)
	await botao(m.titulo.find_children("*","Button",true,false)[1])
	assert(m.pausado and m.world.visible and not m.touch.ativo)
	assert(FileAccess.get_file_as_string(slot)==original)
	await Encerrar.liberar(m)
	print("TITULO_M09_OK")
	quit()
