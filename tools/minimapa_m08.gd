extends SceneTree
## Rota já ativa. O teste de abrir, escolher e guiar está em mapa_m08.gd.
const Jogo := preload("res://scripts/main.gd")
const Farm := preload("res://scripts/sim/farm_sim.gd")
var jogo := Jogo.new()
var s: Farm
var antes := OS.get_environment("MINI_M08_BASE")=="1"
var verificados := 0
var pasta := OS.get_environment("MINI_M08")

func _init() -> void:
	call_deferred("rodar")

func tocar(p: Vector2) -> void:
	for pressionado in [true,false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.pressed = pressionado
		root.push_input(e, true)
	await process_frame
	await process_frame

func foto(nome: String) -> void:
	if pasta.is_empty() or DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	var imagem := root.get_texture().get_image()
	assert(imagem.get_size() == root.size)
	assert(imagem.save_png(pasta.path_join("%s_%d.png" % [nome, root.size.x]))==OK)

func conferir(tela: Vector2i) -> void:
	root.size = tela
	await process_frame
	await process_frame
	jogo.world.camera.reset_smoothing()
	jogo.world.camera.force_update_scroll()
	var hud := jogo.hud
	var pos: Vector2 = root.get_canvas_transform() * jogo.world.pos_visual(s.pos)
	s.guia.definir(s, "mercearia")
	jogo._process(0)
	assert(hud.lbl_guia.text.contains("Mercearia"))
	if antes:
		assert(not hud.has_method("tocou_mini"))
		await foto("guia")
		verificados += 1
		return
	var caixa: Rect2 = hud.minimapa.get_global_rect()
	var toque := caixa.get_center()
	assert(hud.tocou_mini(toque) and not hud.tocou_mini(caixa.position - Vector2.ONE))
	assert(Rect2(Vector2.ZERO,hud.raiz.size).encloses(caixa))
	for r in [jogo.touch.rect_mapa,jogo.touch.rect_menu,hud.painel_relogio.get_rect(),hud.lbl_guia.get_rect(),hud.lbl_obj.get_rect()]:
		assert(not caixa.intersects(r), str([caixa,r]))
	var carta: Control = hud._carta
	assert(carta.celula == s.celula() and carta.terreno == jogo.world._grama_tex)
	assert(carta.recorte.has_point(Vector2(s.celula())) and carta.caminho.size()>1)
	assert(carta.caminho[0] == carta._tela(s.celula()) and not carta.marcos.is_empty())
	await foto("guia")
	var salvo := s.para_dict().duplicate(true)
	await tocar(toque)
	assert(jogo.pausado and jogo.tela_aberta)
	var menu := jogo.get_child(-1)
	assert(menu.aba=="mapa" and menu.corpo.get_node("MapaIlha").previa.destino=="mercearia")
	await create_timer(0.25).timeout
	await tocar(menu.find_child("fechar",true,false).get_global_rect().get_center())
	assert(not jogo.pausado and s.para_dict()==salvo and s.guia.destino=="mercearia")
	# Um passo para leste e outro de volta pelo movimento com colisão real.
	var inicio := s.celula()
	var direcao := s.facing
	for rumo in [Vector2.RIGHT, Vector2.LEFT]:
		assert(s.mover(rumo, 0.25, 64))
		jogo._process(0)
		assert(carta.celula == s.celula() and carta.caminho[0] == carta._tela(s.celula()))
		if rumo == Vector2.RIGHT:
			assert(carta.celula == inicio + Vector2i.RIGHT)
			assert(carta.caminho[1] - carta.caminho[0] == Vector2.RIGHT * carta.ESCALA)
	assert(s.celula()==inicio)
	s.facing = direcao
	# A marca livre pode mudar duas vezes sobre os mesmos pés.
	for alvo in [inicio + Vector2i.RIGHT * 2, inicio + Vector2i.RIGHT * 3]:
		s.guia.marcar(s, alvo)
		hud.atualizar({}, pos)
		assert(carta.chegada and carta.caminho[-1] == carta._tela(alvo), str([inicio, alvo, s.lay.bloqueada(alvo), hud.lbl_guia.text, carta.caminho]))
	# O caixote à esquerda da varanda é sólido. Não prolongar o traço
	# anterior para simular um percurso onde o guia não tem passagem.
	var fechado := inicio + Vector2i.LEFT * 2
	assert(s.lay.bloqueada(fechado))
	s.guia.marcar(s, fechado)
	hud.atualizar({}, pos)
	assert(not carta.chegada and carta.caminho.size() == 1)
	hud.atualizar({}, toque)
	assert(not hud.tocou_mini(toque) and not hud.minimapa.visible)
	hud.atualizar({}, pos)
	assert(hud.tocou_mini(toque))
	hud.terreno = null
	hud.atualizar({}, pos)
	assert(not hud.tocou_mini(toque))
	hud.terreno = jogo.world._grama_tex
	s.guia.definir(s, "")
	hud.atualizar({}, pos)
	assert(not hud.tocou_mini(toque))
	verificados += 1
	print("MINIMAPA_M08 ", tela, " área=", caixa)

func rodar() -> void:
	seed(808)
	if not pasta.is_empty():
		assert(DirAccess.make_dir_recursive_absolute(pasta)==OK)
	s=Farm.nova_carreira_configurada(Farm.Perfis.criar("historia","classico",true))
	s.minute=610
	jogo.save_path="user://minimapa_m08_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(jogo.save_path) and s.salvar(jogo.save_path))
	root.add_child(jogo)
	jogo.set_process(false)
	await process_frame
	assert(jogo._escolher_titulo(true))
	s=jogo.sim
	await create_timer(0.65).timeout
	for tela in [Vector2i(480,270), Vector2i(585,270), Vector2i(1170,540)]:
		await conferir(tela)
	if verificados != 3:
		quit(1)
		return
	print("MINIMAPA_M08_BASE" if antes else "MINIMAPA_M08_OK")
	await preload("encerrar_m08.gd").liberar(jogo)
	quit()
