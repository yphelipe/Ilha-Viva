extends SceneTree
## Dia de outono, com passos de 50 ms, da cozinha à primeira manhã seguinte.
const F = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm40_filme.json"
var m := Main.new()
var s = F.new()
var pasta := OS.get_environment("FILME")
var n := 0
var fotos := OS.get_environment("AGUA_OUT")
var cocho_gravado := false

func _init() -> void:
	call_deferred("rodar")

func cocho_servido() -> bool:
	return s.alimentadas == 2 and s.racao_pendente_aves() == 0 and s.celula() == Vector2i(19,8) and m.hud.rotulo_ctx.visible and m.hud.rotulo_ctx.text.begins_with("Cocho · bando alimentado") and m.world._servico.racao_servida.is_visible_in_tree()

func aviso_visivel() -> bool:
	return m.hud.confirmacao.visible and m.hud.confirmacao.text == "Ração · 2 galinhas e 0 pintinhos" and m.hud.confirmacao.modulate.a > 0.5

func no_cocho() -> bool:
	return fotos != "" and not cocho_gravado and cocho_servido() and aviso_visivel()

func quadros(q:int) -> void:
	for i in q:
		m._process(0.05)
		if pasta!="" or (no_cocho()):
			await process_frame
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			if pasta!="":
				assert(im.save_png(pasta.path_join("%04d.png"%n))==OK)
			if no_cocho():
				assert(im.save_png(fotos.path_join("cocho.png"))==OK)
				cocho_gravado = true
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

func tocar(c:Vector2i, ajuste := Vector2.ZERO) -> void:
	for pressionado in [true,false]:
		var e := InputEventScreenTouch.new()
		e.position = m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8)+ajuste)
		e.index = 1
		e.pressed = pressionado
		m.touch._input(e)
		if c == Vector2i(19,7) and not pressionado:
			assert(aviso_visivel())
		await quadros(6 if pressionado else 18)

func rodar() -> void:
	s.day = 68
	s.minute = 675
	s.loc = "casa"
	s.pos = F._centro(s.lay.portal_sala("casa").entrada)
	s.facing = "baixo"
	s.alimentadas = 0
	s.ovos_prontos = 1
	s.water = 2
	s.avatar = "feminino" if OS.get_environment("ROTA_AVATAR") == "feminino" else "masculino"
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
	for no in m.world._servico.fixas:
		assert(not no.is_visible_in_tree())
	m.touch.vetor = Vector2.DOWN
	await quadros(15)
	m.touch.vetor = Vector2.ZERO
	await quadros(14)
	assert(s.loc=="fazenda")
	for no in m.world._servico.fixas:
		assert(no.is_visible_in_tree())
	await andar(Vector2i(18,10))
	await tocar(s.lay.PORTEIRA)
	assert(s.lay.porteira_aberta)
	await andar(Vector2i(19,8))
	s.facing = "cima"
	await quadros(8)
	var estoque: int = s.inv.racao
	# A confirmação expira em tempo real, inclusive enquanto se gravam os PNGs.
	s.facing = "baixo"
	await tocar(Vector2i(19,7))
	assert(cocho_servido() and s.inv.racao == estoque - 2 * F.Defs.RACAO_POR_GALINHA)
	assert(fotos == "" or cocho_gravado)
	print("COCHO_MM41_OK ",m.hud.confirmacao.text," / ",m.hud.rotulo_ctx.text)
	await andar(Vector2i(18,8))
	s.facing = "baixo"
	var na_mochila: int=s.inv.get("ovo",0)
	await tocar(Vector2i(18,7),Vector2(0,-10))
	assert(s.inv.ovo==na_mochila+1 and s.ovos_prontos==0)
	await tocar(Vector2i(18,7),Vector2(0,-10))
	assert(s.inv.ovo==na_mochila+1 and s.chocando.is_empty())
	print("OVOS_MM43_OK ",s.avatar)
	await andar(Vector2i(27,4))
	s.facing = "cima"
	await quadros(10)
	assert(s.contexto().tipo=="colher_fruta")
	var laranjas: int = s.inv.get("laranja",0)
	s.facing = "baixo"
	await tocar(Vector2i(27,3), Vector2(0,-25))
	assert(not s.fruta_disponivel("pomar1") and s.inv.get("laranja",0) > laranjas)
	await andar(Vector2i(15,13))
	m._selecionar_ferramenta(0)
	await quadros(8)
	await tocar(Vector2i(14,13))
	var alvo := Vector2i(14,13)
	assert(s.soil.has(alvo) and s.soil[alvo].lavrado)
	var sementes: int = s.inv.semente_nabo
	m._selecionar_ferramenta(2)
	await tocar(alvo)
	assert(s.soil[alvo].cultura == "nabo" and s.inv.semente_nabo == sementes - 1)
	m._selecionar_ferramenta(1)
	await tocar(alvo)
	assert(s.soil[alvo].molhado and s.water == 1)
	await tocar(alvo)
	assert(s.water == 1 and s.soil.size() == 1)
	await andar(Vector2i(26,15))
	m._selecionar_ferramenta(1)
	await quadros(6)
	await tocar(Vector2i(27,15))
	assert(s.water==s.capacidade_agua())
	await quadros(12)
	assert(s.salvar(SLOT))
	var volta := F.new()
	assert(volta.carregar(SLOT) == "")
	assert(volta.avatar == s.avatar and volta.soil[alvo].molhado and volta.soil[alvo].cultura == "nabo")
	assert(volta.inv == s.inv and volta.water == s.water and volta.alimentadas == 2)
	assert(not volta.fruta_disponivel("pomar1") and volta.lay.porteira_aberta)
	print("RETOMADA_MM42_OK ", volta.avatar, " dia=", volta.day, " agua=", volta.water)
	await andar(Vector2i(7,9))
	m.touch.vetor = Vector2.UP
	for i in 30:
		await quadros(1)
		if s.loc == "casa":
			break
	assert(s.loc == "casa")
	print("SOLEIRA ",s.pos," ",s.celula())
	for i in 40:
		if s.pos.y <= 105.5:
			break
		await quadros(1)
	m.touch.vetor = Vector2.LEFT
	for i in 30:
		if s.pos.x <= 88.5:
			break
		await quadros(1)
	m.touch.vetor = Vector2.UP
	await quadros(1)
	m.touch.vetor = Vector2.ZERO
	await quadros(5)
	print("CAMA ",s.pos," ",s.celula()," ",s.contexto())
	assert(s.contexto().tipo == "dormir")
	var ovos: int = s.ovos_prontos
	m._agir()
	await quadros(20)
	var manha := F.new()
	assert(manha.carregar(SLOT) == "" and manha.day == 69)
	assert(manha.avatar == s.avatar and manha.soil[alvo].idade == 1)
	assert(manha.ovos_prontos == ovos + 2 and manha.alimentadas == 0)
	assert(manha.inv == volta.inv and not manha.fruta_disponivel("pomar1"))
	print("AMANHECER_MM42_OK ",manha.avatar," dia=",manha.day," ovos=",manha.ovos_prontos)
	print("FILME_OK quadros=",n)
	# Nada daqui em diante entra na filmagem. A simulação já parou.
	# Sem os intervalos entre capturas, o último som ainda está em fila.
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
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
