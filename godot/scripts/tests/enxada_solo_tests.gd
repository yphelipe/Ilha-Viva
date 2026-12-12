extends SceneTree
## Headless valida comandos e geometria. Com vídeo, ENXADA_OUT recebe cinco PNGs.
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

func rodar() -> void:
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
	var arrasto := InputEventScreenDrag.new()
	arrasto.index = 2
	arrasto.position = p + Vector2(13, 0)
	m.touch._input(arrasto)
	checar(m.touch.vetor.x > 0.0, "arrastar sobre a roça continua movendo")
	dedo(p, false)
	dedo(p, true)
	dedo(p, false, true)
	tocar(ponto(C + Vector2i.RIGHT))
	tocar(ponto(C + Vector2i.DOWN))
	checar(s.soil.is_empty() and not m.world.acao_ativa(), "cancelar, arrastar, diagonal e distante não lavram")
	s.facing = "esq"
	tocar(p)
	checar(s.alvo() == C and m.world.acao_ativa() and s.energy == energia and not s.soil.has(C), "virar sem cobrar antes do contato")
	tocar(p)
	passar()
	await foto("lavrado")
	checar(s.soil.size() == 1 and s.log.count("lavrar") == 1 and s.energy == energia - s.custo_energia("lavrar"), "uma única enxadada")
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
	m.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	if falhas == 0:
		print("ENXADA_SOLO_OK")
	quit(1 if falhas else 0)
