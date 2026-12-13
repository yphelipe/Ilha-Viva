extends SceneTree
## Reproduz a barra, o toque no gramado e três usos de A do emulador.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const M = preload("res://scripts/main.gd")

func _init() -> void:
	call_deferred("rodar")

func toque(m: Node, p: Vector2) -> void:
	for pressionado in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.index = 1
		e.pressed = pressionado
		m.touch._input(e)

func rodar() -> void:
	root.content_scale_size = Vector2i(585, 270)
	root.size = Vector2i(1170, 540)
	for avatar in ["masculino", "feminino"]:
		var sim = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
		sim.avatar = avatar
		var m := M.new()
		m.save_path = "user://prova_canteiro_" + avatar + ".json"
		assert(sim.salvar(m.save_path))
		root.add_child(m)
		m.set_process(false)
		await process_frame
		assert(m._escolher_titulo(true))
		var s = m.sim
		await process_frame
		m._process(0.05)
		m.world.camera.force_update_scroll()
		await process_frame
		var centro := 292.5
		print("MARGEM ", avatar, " ", s.pos, " ", m.world.get_global_transform_with_canvas()*Vector2(120,184))
		toque(m, Vector2(centro,248))
		assert(s.tool_name()=="mao")
		toque(m, Vector2(120,161))
		for i in 25:
			m._process(0.1)
		print("ROCA ",s.pos," ",s.celula()," ",s.alvo())
		assert(s.celula()==Vector2i(7,11) and s.alvo()==Vector2i(7,12))
		for i in [0,2,1]:
			toque(m,Vector2(centro-102+i*34,248))
			assert(s.tool_idx==i)
			toque(m,Vector2(2*centro-40,230))
			for j in 24:
				m._process(0.1)
		assert(s.salvar(m.save_path))
		var novo := F.new()
		assert(novo.carregar(m.save_path)=="")
		var solo: Array = novo.para_dict()["solo"]
		print("REABERTURA ",avatar," ",solo)
		assert(solo.size()==1 and solo[0].slice(0,5)==[7,12,1,1,"nabo"])
		for player in m.find_children("*","AudioStreamPlayer",true,false):
			player.stop()
			player.stream=null
		await create_timer(0.32).timeout
		m.queue_free()
		await process_frame
	await create_timer(0.35).timeout
	print("TOQUE_CANTEIRO_MM46_OK")
	quit()
