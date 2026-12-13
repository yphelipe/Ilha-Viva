extends SceneTree
## Prova negativa de manejo. Usar um slot de teste sem sobrescrever uma carreira.
const F = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm42_acoes_descartavel.json"
var m := Main.new()
var s = F.new()
var testes := 0

func _init() -> void:
	call_deferred("rodar")

func preparar(pe: Vector2i) -> void:
	s.pos = F._centro(pe)
	s.facing = "baixo"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	m.trajeto.pontos.clear()
	m.world.atualizar(0.1)
	m.world.camera.force_update_scroll()
	await process_frame

func dedo(p: Vector2, inicio: bool, cancelar := false) -> void:
	var e := InputEventScreenTouch.new()
	e.position = m.world.get_global_transform_with_canvas() * p
	e.index = 0
	e.pressed = inicio
	e.canceled = cancelar
	m.touch._input(e)

func clique(p: Vector2) -> void:
	dedo(p,true)
	dedo(p,false)

func sem_gasto(antes: Dictionary) -> void:
	assert(s.inv == antes and s.alimentadas == 0 and s.fruta_disponivel("pomar1"))
	testes += 1

func rodar() -> void:
	s.day = 68
	s.minute = 675
	s.alimentadas = 0
	s.ovos_prontos = 1
	assert(s.salvar(SLOT))
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	var antes: Dictionary = s.inv.duplicate(true)
	var cocho := Vector2(319,122)
	var fruta := Vector2(440,31)
	# Uma porta não pode virar cocho ou chocadeira entre dois toques.
	var porta:=Vector2(294,109)
	await preparar(Vector2i(18,8))
	dedo(porta,true)
	dedo(porta,false,true)
	assert(s.ovos_prontos==1 and s.inv==antes)
	dedo(porta,true)
	s.pos=F._centro(Vector2i(18,9))
	dedo(porta,false)
	assert(s.ovos_prontos==1 and s.inv==antes)
	await preparar(Vector2i(18,8))
	clique(porta)
	assert(s.ovos_prontos==0 and s.inv.ovo==antes.ovo+1)
	clique(porta)
	assert(m.hud.confirmacao.text=="+1 ovo")
	assert(s.chocando.is_empty() and s.inv.ovo==antes.ovo+1 and s.inv.racao==antes.racao)
	await preparar(Vector2i(21,8))
	clique(Vector2(342,130))
	assert(s.facing=="cima" and s.inv.racao==antes.racao and s.alimentadas==0)
	assert(m.hud.confirmacao.text.begins_with("Abrigo"))
	s.inv.racao=0
	await preparar(Vector2i(19,8))
	clique(cocho)
	assert(s.alimentadas==0 and s.inv.racao==0)
	s.inv.racao=1
	clique(cocho)
	clique(cocho)
	assert(s.alimentadas==1 and s.inv.racao==0 and not m.world._servico.racao_servida.visible)
	s.inv.racao=antes.racao
	s.alimentadas=0
	s.ovos_prontos=1
	s.inv.ovo=antes.ovo
	assert(s.inv==antes)
	print("TOQUES_MM43_OK")
	await preparar(Vector2i(19,9))
	clique(cocho)
	sem_gasto(antes)
	await preparar(Vector2i(19,8))
	dedo(cocho,true)
	dedo(cocho,false,true)
	sem_gasto(antes)
	dedo(cocho,true)
	dedo(cocho + Vector2(18,0),false)
	sem_gasto(antes)
	dedo(cocho,true)
	m._selecionar_ferramenta(0)
	dedo(cocho,false)
	sem_gasto(antes)
	m._selecionar_ferramenta(3)
	dedo(cocho,true)
	m.touch.limpar_entrada()
	dedo(cocho,false)
	sem_gasto(antes)
	dedo(cocho,true)
	s.day += 1
	dedo(cocho,false)
	s.day -= 1
	sem_gasto(antes)
	await preparar(Vector2i(27,5))
	clique(fruta)
	sem_gasto(antes)
	await preparar(Vector2i(27,4))
	dedo(fruta,true)
	s.pos = F._centro(Vector2i(27,5))
	dedo(fruta,false)
	sem_gasto(antes)
	await preparar(Vector2i(20,8))
	clique(cocho)
	assert(s.alimentadas == 2 and s.ovos_prontos == 1)
	var gasto: int = antes.racao - s.inv.racao
	assert(gasto == F.Defs.RACAO_POR_GALINHA * 2)
	clique(cocho)
	assert(s.inv.racao == antes.racao - gasto and s.ovos_prontos == 1)
	await preparar(Vector2i(27,4))
	clique(fruta)
	assert(not s.fruta_disponivel("pomar1") and s.inv.laranja > 0)
	var total: int = s.inv.laranja
	clique(fruta)
	assert(s.inv.laranja == total)
	assert(m.trajeto.pontos.is_empty())
	assert(m.hud.confirmacao.text=="+%d laranjas" % (total-antes.get("laranja",0)))
	m._process(Main.INTERVALO_MANEJO+0.01)
	clique(fruta)
	assert(s.inv.laranja==total and m.hud.confirmacao.text==s.fruta_motivo("pomar1"))
	s.vagas_galinheiro+=2
	s.ovos_prontos=0
	s.inv.ovo=1
	await preparar(Vector2i(18,8))
	clique(porta)
	assert(s.contexto().tipo=="chocar" and s.chocando.is_empty())
	m.touch._layout()
	var a: Vector2=m.touch.rect_a.get_center()
	for i in 2:
		for pressionado in [true,false]:
			var evento:=InputEventScreenTouch.new()
			evento.position=a
			evento.pressed=pressionado
			m.touch._input(evento)
	assert(s.inv.ovo==0 and not s.chocando.is_empty())
	print("MANEJO_MM44_OK")
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream = null
	await create_timer(0.35).timeout
	m.queue_free()
	m = null
	s = null
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	print("TOQUES_MM42_OK cancelamentos=",testes," repeticoes=2")
	quit()
