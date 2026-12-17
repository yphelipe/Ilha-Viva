extends "ciclo_m09.gd"
## Usar o mesmo script nos dois projetos, com diretório de save isolado.
## M09_PERF_SLOT é a partida obtida pelos controles em perf_android_m09_slot.gd.
var antes_render := 0
var medicoes := []
var destino := OS.get_environment("M09_OUT")

func marco() -> void:
	antes_render = Time.get_ticks_usec()

func medir(fase: String, trecho: int) -> void:
	var inicio := Time.get_ticks_usec()
	m._process(PASSO)
	var fim := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	var volta := Time.get_ticks_usec()
	assert(inicio <= fim and fim <= antes_render and antes_render <= volta)
	# Tempo de parede no retorno do motor, não um cronômetro da GPU.
	medicoes.append([fase, trecho, fim-inicio, antes_render-fim, volta-antes_render,
		volta-inicio, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])

func captura(id: String) -> void:
	assert(root.get_texture().get_image().save_png(destino.path_join(id+".png")) == OK)

func rodar() -> void:
	assert(not destino.is_empty() and DirAccess.make_dir_recursive_absolute(destino) == OK)
	assert(DisplayServer.get_name() != "headless")
	seed(909)
	assert(not FileAccess.file_exists(slot))
	assert(DirAccess.copy_absolute(OS.get_environment("M09_PERF_SLOT"), ProjectSettings.globalize_path(slot)) == OK)
	RenderingServer.frame_pre_draw.connect(marco)
	var inicio := Time.get_ticks_usec()
	m = Main.new()
	m.save_path = slot
	root.add_child(m)
	m.set_process(false)
	var montado := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	var primeiro := Time.get_ticks_usec()
	print("ABERTURA_US ", [montado-inicio, antes_render-montado, primeiro-antes_render, primeiro-inicio])
	assert(m.pausado and m.titulo != null)
	for i in 120:
		await medir("titulo", 0)
	captura("titulo")
	await process_frame
	var inicio_jogo := Time.get_ticks_usec()
	tocar(Vector2(292.5,116))
	var entrou := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	var abriu := Time.get_ticks_usec()
	print("CONTINUAR_US ", [entrou-inicio_jogo, abriu-entrou, abriu-inicio_jogo])
	s = m.sim
	assert(not m.pausado and s.pos == Vector2(168,190) and s.tool_name()=="mao")
	assert(s.soil.size()==3 and s.water==13 and s.energy==79 and s.inv.semente_nabo==9)
	for i in 60:
		m._process(PASSO)
		await RenderingServer.frame_post_draw
	for i in 8:
		var x := 14 if i%2==0 else 7
		var alvo := Vector2i(x,11)
		var pos := tela(alvo)
		assert((pos*2).round()==Vector2(2*(16*x+8),270))
		tocar(pos)
		var n := 0
		while s.pos.distance_to(Farm._centro(alvo))>0.05:
			n+=1
			assert(n<=40)
			if i<2:
				m._process(PASSO)
				await RenderingServer.frame_post_draw
			else:
				await medir("marcha", i-1)
		assert(n==(20 if i==0 else 35) and s.alvo()==Vector2i(15 if x==14 else 6,11))
	captura("volta")
	assert(medicoes.size()==330)
	var arquivo := FileAccess.open(destino.path_join("quadros.csv"),FileAccess.WRITE)
	arquivo.store_line("fase,trecho,controlador_us,preparo_us,render_us,quadro_us,draws")
	for linha: Array in medicoes:
		arquivo.store_csv_line(PackedStringArray(linha))
	arquivo.close()
	await preload("encerrar_m08.gd").liberar(m)
	print("PERFIL_QUADRO_OK")
	quit()
