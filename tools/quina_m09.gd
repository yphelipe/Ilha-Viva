extends "res://scripts/tests/enxada_solo_tests.gd"
## Registro comparativo da quina a 1× com HUD. M09_BASE=1 só em d45bd058.
func apontar(p: Vector2, baixo: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 2
	e.position = p
	e.pressed = baixo
	root.push_input(e, true)

func rodar() -> void:
	seed(909)
	root.size = Vector2i(585,270)
	var a := OS.get_environment("ROTA_AVATAR")
	var s := F.nova_carreira_configurada(F.Perfis.criar("vida_livre" if a=="masculino" else "historia","classico",true))
	s.avatar = a
	m = Main.new()
	m.save_path = "user://toque_m09_quadros_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	s.clima_forcado = "sol"
	s.minute = 660
	s.tool_idx = 0
	posicionar(C + Vector2i.UP)
	s.facing = "dir"
	m._process(0)
	await create_timer(0.6).timeout
	await foto(a+"_repouso")
	var p := ponto(C)
	var inicio := p + Vector2(7, -7)
	var fim := p + Vector2(9, -9)
	var energia: int = s.energy
	apontar(inicio, true)
	m._process(0)
	assert(m.world.previa==C)
	await foto(a+"_pressionado")
	apontar(fim,false)
	passar()
	await foto(a+"_soltura")
	var base := OS.get_environment("M09_BASE") == "1"
	print("DESLIZE_M09 ",a," local=",C," pe=",s.celula()," tela=",inicio,"->",fim," energia=",energia,"->",s.energy," lavrado=",s.soil.keys())
	assert(s.soil.has(C)==base and s.energy==energia-(4 if base else 0))
	await preload("encerrar_m08.gd").liberar(m)
	quit(int(falhas>0))
