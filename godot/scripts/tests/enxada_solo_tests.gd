extends SceneTree
## Headless valida comandos e geometria. Com vídeo, mede os pixels do solo
## em uma cena isolada e registra o ciclo de cultivo da fazenda em ENXADA_OUT.
const Main = preload("res://scripts/main.gd")
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const Solo = preload("res://scripts/world/solo_canteiro.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const PATH := "user://qa_enxada_solo.json"
const C := Vector2i(8, 13)
var m: Node
var falhas := 0
var saida := OS.get_environment("ENXADA_OUT")

func _init() -> void:
	call_deferred("rodar")

func checar(ok: bool, nome: String) -> void:
	if not ok:
		falhas += 1
		push_error("FALHA: " + nome)

func ponto(c: Vector2i) -> Vector2:
	return m.world.get_global_transform_with_canvas() * (Vector2(c * D.TILE) + Vector2(8, 8))

func dedo(p: Vector2, pressionado: bool, cancelado := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 2
	e.position = p
	e.pressed = pressionado
	e.canceled = cancelado
	m.touch._input(e)

func tocar(p: Vector2) -> void:
	dedo(p, true)
	dedo(p, false)

func passar() -> void:
	for i in 45:
		m._process(1.0 / 60.0)
	checar(not m.world.acao_ativa(), "fim da ação")

func foto(nome: String) -> void:
	await process_frame
	await process_frame
	m.world.atualizar(0.16)
	await process_frame
	if saida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	checar(im.save_png(saida.path_join(nome + ".png")) == OK, "captura " + nome)

func posicionar(c: Vector2i) -> void:
	m.sim.pos = F._centro(c)
	m.sim.facing = "baixo"
	m._process(0.0)
	m.world.camera.force_update_scroll()

func verificar_cantos() -> void:
	# Todas as combinações de seco, úmido e intocado em torno de um vértice.
	for n in 81:
		var celulas := {}
		var codigo := n
		for i in 4:
			if codigo % 3:
				celulas[C - Solo.CANTOS[i]] = codigo % 3 == 2
			codigo = floori(codigo / 3.0)
		var bits: Vector2i = Solo.mascaras(celulas).get(C, Vector2i.ZERO)
		for i in 4:
			var posicao: Vector2i = C - Solo.CANTOS[i]
			for camada in 2:
				var esperado := celulas.has(posicao) and (camada == 0 or bool(celulas[posicao]))
				var chave := Solo.chave_canto(bits[camada], i)
				checar(bool(chave & (1 << i)) == esperado, "recorte no proprietário %d/%d" % [n, i])
				if esperado and (bits[camada] & ((1 << (i ^ 1)) | (1 << (i ^ 2)))) == 0:
					checar(chave == (1 << i), "diagonal independente %d/%d" % [n, i])

func pixel_solo() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var quadro := SubViewport.new()
	quadro.size = Vector2i(64, 64)
	quadro.world_2d = World2D.new()
	quadro.transparent_bg = true
	quadro.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(quadro)
	var solo := Solo.new()
	quadro.add_child(solo)
	var a := Vector2i(1, 1)
	var b := Vector2i(2, 2)
	var celulas := {a: false}
	var alvo := Rect2i(16, 16, 16, 16)
	var diagonal := Rect2i(32, 32, 16, 16)
	solo.sincronizar(celulas)
	await process_frame
	await RenderingServer.frame_post_draw
	var antes := quadro.get_texture().get_image()
	checar(antes.get_used_rect().has_area() and alvo.encloses(antes.get_used_rect()), "lavrar ocupa apenas o alvo")
	celulas[b] = false
	solo.sincronizar(celulas)
	solo.atualizar(0.16)
	await process_frame
	await RenderingServer.frame_post_draw
	var seco := quadro.get_texture().get_image()
	checar(seco.get_region(alvo).get_data() == antes.get_region(alvo).get_data(), "vizinho diagonal não redesenha o solo anterior")
	checar(seco.get_region(diagonal).get_used_rect().has_area(), "a segunda enxadada aparece")
	celulas[a] = true
	solo.sincronizar(celulas)
	solo.atualizar(0.16)
	await process_frame
	await RenderingServer.frame_post_draw
	var molhado := quadro.get_texture().get_image()
	checar(molhado.get_region(diagonal).get_data() == seco.get_region(diagonal).get_data(), "rega não se estende à diagonal")
	var escuros := 0
	var contorno := true
	for y in 64:
		for x in 64:
			var p := seco.get_pixel(x, y)
			var q := molhado.get_pixel(x, y)
			if p.a != q.a or (not alvo.has_point(Vector2i(x, y)) and p != q):
				contorno = false
			if q.get_luminance() < p.get_luminance():
				escuros += 1
	checar(contorno and escuros > 128, "umidade escurece a terra sem trocar a silhueta ou a vizinhança")
	quadro.queue_free()

func rodar() -> void:
	verificar_cantos()
	await pixel_solo()
	if not saida.is_empty():
		checar(DirAccess.make_dir_recursive_absolute(saida) == OK, "diretório das fotos")
	var inicial := F.new()
	checar(inicial.salvar(PATH), "save isolado")
	m = Main.new()
	m.save_path = PATH
	root.add_child(m)
	m.set_process(false)
	await process_frame
	checar(m._escolher_titulo(true), "continuar")
	var s: Object = m.sim
	s.clima_forcado = "sol"
	s.minute = 720
	s.tool_idx = 0
	posicionar(C + Vector2i.UP)
	await foto("antes")
	checar(m.world.mira_solo.visible and m.world.mira_solo.position == Vector2(C * 16), "mira no chão")
	var base: Texture2D = m.world._grama_tex
	var p := ponto(C)
	var energia: int = s.energy
	dedo(p, true)
	m.world.atualizar(0.01)
	checar(m.world.previa == C and m.world.mira_solo.position == Vector2(C*16), "alvo antes de soltar")
	var arrasto := InputEventScreenDrag.new()
	arrasto.index = 2
	arrasto.position = p + Vector2(13, 0)
	m.touch._input(arrasto)
	checar(m.world.previa.x<0,"arrasto remove a prévia")
	checar(m.touch.vetor.x > 0.0, "arrastar sobre a roça continua movendo")
	dedo(p, false)
	dedo(p, true)
	dedo(p, false, true)
	tocar(ponto(C + Vector2i.RIGHT))
	tocar(ponto(C + Vector2i.DOWN))
	checar(s.soil.is_empty() and not m.world.acao_ativa(), "cancelar, arrastar, diagonal e distante não lavram")
	dedo(p, true)
	m.touch._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	dedo(p, false)
	checar(s.soil.is_empty() and not m.world.acao_ativa(), "suspensão cancela um toque sobre o canteiro")
	s.energy = 0
	tocar(p)
	checar(s.soil.is_empty() and not m.world.acao_ativa() and s.energy == 0, "enxada sem energia não altera o chão")
	s.energy = energia
	s.facing = "esq"
	dedo(p,true)
	m._selecionar_ferramenta(1)
	dedo(p,false)
	checar(s.soil.is_empty() and not m.world.acao_ativa(), "troca antes de soltar")
	m._selecionar_ferramenta(0)
	var pe: Vector2 = s.pos
	tocar(p)
	checar(s.alvo() == C and m.world.acao_ativa() and s.energy == energia and not s.soil.has(C), "virar sem cobrar antes do contato")
	tocar(p)
	passar()
	await foto("lavrado")
	checar(s.soil.size() == 1 and s.log.count("lavrar") == 1 and s.energy == energia - s.custo_energia("lavrar"), "uma única enxadada")
	checar(s.pos == pe, "pés fixos durante o contato")
	var seco := {C: false}
	checar(m.world.solo_canteiro.vertices == Solo.mascaras(seco), "quatro cantos na terra seca")
	s.tool_idx = 2
	tocar(p)
	passar()
	await foto("plantado")
	var planta: Node2D = m.world.cultivos_nodes.get(C)
	checar(planta != null, "muda visível")
	if planta != null:
		var spr: Sprite2D = planta.get_child(0)
		checar(planta.position + spr.position - Apoio.deslocamento(spr.texture) == Vector2(C * 16) + Vector2(8, 12), "raiz dentro da célula")
	var agua: int = s.water
	s.tool_idx = 1
	tocar(p)
	passar()
	await foto("regado")
	checar(s.water == agua - 1 and m.world.solo_canteiro.vertices == Solo.mascaras({C: true}), "rega apenas da muda")
	tocar(p)
	checar(s.water == agua - 1 and not m.world.acao_ativa(), "rega repetida sem custo")
	for x in [1, 2]:
		var alvo := C + Vector2i(x, 0)
		posicionar(alvo + Vector2i.UP)
		s.tool_idx = 0
		tocar(ponto(alvo))
		passar()
		if x == 1:
			s.tool_idx = 1
			tocar(ponto(alvo))
			passar()
	await foto("fileira")
	var v: Dictionary = m.world.solo_canteiro.vertices
	checar(v.size() == 8 and v.get(C + Vector2i.RIGHT) == Vector2i(3, 3) and v.get(C + Vector2i(2, 0)) == Vector2i(3, 2), "fileira contínua com transição para seco")
	checar(m.world._grama_tex == base and s.soil.size() == 3, "chão original preservado")
	var copia := F.new()
	var resultado := copia.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
	checar(resultado == "" and copia.para_dict().solo == s.para_dict().solo and copia.para_dict().manejo_solo == s.para_dict().manejo_solo, "lavrar, semear e regar sobrevivem ao save")
	# Mão livre distingue consultar uma muda de colher um fruto.
	posicionar(C + Vector2i.LEFT)
	s.tool_idx = D.TOOLS.find("mao")
	s.inv.adubo = 1
	var quantidade: int = s.inv.get("nabo", 0)
	tocar(ponto(C))
	checar(s.alvo() == C and not m.world.acao_ativa() and s.inv.adubo == 1 and not s.soil[C].get("adubado", false), "toque não gasta adubo por engano")
	s.soil[C].idade = D.CROPS.nabo.dias
	m.world.redesenhar()
	m._process(0.0)
	await foto("maduro")
	tocar(ponto(C))
	checar(m.world.acao_ativa() and s.inv.get("nabo", 0) == quantidade, "aguarda o contato da colheita")
	tocar(ponto(C))
	passar()
	checar(s.inv.get("nabo", 0) == quantidade + 1 and s.soil[C].cultura == "" and s.soil[C].molhado, "colhe uma vez e mantém a umidade")
	await foto("colhido")
	var margem := Vector2i(27, 14)
	posicionar(margem)
	var agua_perto := ponto(margem + Vector2i.RIGHT)
	checar(not m._mirar_solo(agua_perto).is_valid(), "mão livre não pesca no toque de cultivo")
	s.tool_idx = D.TOOLS.find("regador")
	s.water = 0
	var pedido: Callable = m._mirar_solo(agua_perto)
	s.day += 1
	if pedido.is_valid():
		pedido.call()
	checar(pedido.is_valid() and s.water == 0, "a virada do dia cancela um toque pendente")
	tocar(agua_perto)
	checar(s.alvo() == margem + Vector2i.RIGHT and s.water == s.capacidade_agua(), "reabastece na margem por toque")
	s.water = 0
	s.day = D.DIAS_ESTACAO * 3 + 1
	tocar(agua_perto)
	checar(s.water == 0 and not m.world.acao_ativa(), "não coleta água através do gelo")
	posicionar(Vector2i(56, 20))
	tocar(ponto(Vector2i(56, 19)))
	checar(s.water == s.capacidade_agua() and s.facing == "cima", "poço disponível por toque no inverno")
	m.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	if falhas == 0:
		print("ENXADA_SOLO_OK")
	quit(1 if falhas else 0)
