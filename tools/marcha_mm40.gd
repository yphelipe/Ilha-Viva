extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const SLOT := "user://marcha_mm40.json"

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	s.pos = F._centro(Vector2i(7,15))
	s.minute = 675
	s.avatar = "masculino"
	assert(s.salvar(SLOT))
	var m := Main.new()
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	var tempos := []
	var texturas := {}
	var atualizacoes := []
	var anterior := Time.get_ticks_usec()
	for i in 270:
		m.touch.vetor = Vector2.RIGHT if i%120<60 else Vector2.LEFT
		var inicio := Time.get_ticks_usec()
		m._process(0.025)
		if i>=30:
			atualizacoes.append((Time.get_ticks_usec()-inicio)/1000.0)
			texturas[m.world._grama_tex.get_instance_id()] = true
		await process_frame
		await RenderingServer.frame_post_draw
		var agora := Time.get_ticks_usec()
		if i>=30:
			tempos.append((agora-anterior)/1000.0)
		anterior = agora
		if i==269:
			root.get_texture().get_image().save_png(OS.get_environment("FOTO"))
	assert(texturas.size()==1)
	atualizacoes.sort()
	print("PROCESSO mediana_ms=",atualizacoes[120]," p95_ms=",atualizacoes[227]," texturas_chao=",texturas.size()," nos=",get_node_count())
	tempos.sort()
	print("MARCHA n=",tempos.size()," mediana_ms=",tempos[120]," p95_ms=",tempos[227]," tela=",root.size," pos=",m.sim.pos)
	for voz in m.find_children("*", "AudioStreamPlayer", true, false):
		voz.stop()
		voz.stream = null
	await create_timer(0.35).timeout
	m.queue_free()
	m = null
	s = null
	await process_frame
	await process_frame
	await create_timer(0.20).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	quit()
