extends SceneTree
## Repetição com passos de 50 ms, do retorno à casa até o regador cheio.
const F = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm40_filme.json"
var m := Main.new()
var s = F.new()
var pasta := OS.get_environment("FILME")
var n := 0

func _init() -> void:
	call_deferred("rodar")

func quadros(q:int) -> void:
	for i in q:
		m._process(0.05)
		if pasta!="":
			await process_frame
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png(pasta.path_join("%04d.png"%n))==OK)
		n += 1

func andar(c:Vector2i) -> void:
	s.tool_idx = 3
	for tentativa in 6:
		m.trajeto.planejar(s,c)
		for i in 240:
			if m.trajeto.pontos.is_empty():
				break
			await quadros(1)
		if s.celula()==c:
			break
		await quadros(5)
	print(n," ",s.celula()," rumo ",c)
	if s.celula()!=c:
		quit(2)

func tocar(c:Vector2i) -> void:
	for pressionado in [true,false]:
		var e := InputEventScreenTouch.new()
		e.position = m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
		e.index = 1
		e.pressed = pressionado
		m.touch._input(e)
		await quadros(6 if pressionado else 18)

func rodar() -> void:
	s.day = 68
	s.minute = 675
	s.loc = "casa"
	s.pos = F._centro(s.lay.portal_sala("casa").entrada)
	s.facing = "baixo"
	s.alimentadas = 0
	s.water = 2
	s.avatar = "masculino"
	s.tool_idx = 3
	assert(s.salvar(SLOT))
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	s.clima_forcado = "sol"
	s.clima = "sol"
	await quadros(18)
	assert(not m.world.objetos_nodes["servico_quintal"].is_visible_in_tree())
	m.touch.vetor = Vector2.DOWN
	await quadros(15)
	m.touch.vetor = Vector2.ZERO
	await quadros(14)
	assert(s.loc=="fazenda")
	assert(m.world.objetos_nodes["servico_quintal"].is_visible_in_tree())
	await andar(Vector2i(18,10))
	await tocar(s.lay.PORTEIRA)
	assert(s.lay.porteira_aberta)
	await andar(Vector2i(19,8))
	s.facing = "cima"
	await quadros(8)
	m._agir()
	assert(m.hud.confirmacao.visible)
	await quadros(20)
	assert(s.alimentadas==2)
	await andar(Vector2i(27,4))
	s.facing = "cima"
	await quadros(10)
	assert(s.contexto().tipo=="colher_fruta")
	m._agir()
	assert(m.hud.confirmacao.visible)
	await quadros(24)
	assert(not s.fruta_disponivel("pomar1"))
	await andar(Vector2i(15,13))
	m._selecionar_ferramenta(0)
	await quadros(8)
	await tocar(Vector2i(14,13))
	assert(s.soil.has(Vector2i(14,13)))
	await andar(Vector2i(26,15))
	m._selecionar_ferramenta(1)
	await quadros(6)
	await tocar(Vector2i(27,15))
	assert(s.water==s.capacidade_agua())
	await quadros(12)
	print("FILME_OK quadros=",n)
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	quit()
