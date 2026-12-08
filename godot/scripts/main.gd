extends Node
## Raiz do jogo: carrega a simulação, monta a visão/HUD/controles, roda o laço (movimento, relógio, ferramenta, salvamento).
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const Hud = preload("res://scripts/ui/hud.gd")
const Touch = preload("res://scripts/ui/touch.gd")
const Art = preload("res://scripts/art.gd")
var sim: RefCounted
var world: Node2D
var hud: CanvasLayer
var touch: CanvasLayer
var fonte: Font
var pausado: bool = false
var titulo: CanvasLayer
var acao_bloqueio: float = 0.0
var autosave_t: float = 0.0
var _loc_vista: String = ""

func _ready() -> void:
	fonte = _carregar_fonte()
	sim = FarmSim.new()
	world = WorldView.new()
	add_child(world)
	world.iniciar(sim)
	hud = Hud.new()
	add_child(hud)
	hud.iniciar(sim, fonte)
	touch = Touch.new()
	add_child(touch)
	touch.iniciar(fonte)
	touch.agir.connect(_agir)
	touch.trocar.connect(func() -> void: _trocar_ferramenta())
	if FileAccess.file_exists(FarmSim.SAVE_PATH) and not ("--novo" in OS.get_cmdline_user_args()) and not _modo_captura():
		_mostrar_titulo()
	get_tree().auto_accept_quit = false
	if "--qa" in OS.get_cmdline_user_args():
		var qa: Node = preload("res://scripts/tests/qa_play.gd").new()
		add_child(qa)
		qa.rodar.call_deferred(self)

func _modo_captura() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--qa"):
			return true
	return false

func _carregar_fonte() -> Font:
	if ResourceLoader.exists("res://art/fonts/fonte.ttf"):
		return load("res://art/fonts/fonte.ttf") as Font
	return ThemeDB.fallback_font

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if not _modo_captura():
			sim.salvar()
		if what == NOTIFICATION_WM_CLOSE_REQUEST:
			get_tree().quit()

# ---------------------------------------------------------------- título
func _mostrar_titulo() -> void:
	pausado = true
	titulo = CanvasLayer.new()
	titulo.layer = 50
	add_child(titulo)
	var fundo: ColorRect = ColorRect.new()
	fundo.color = Color(0.07, 0.09, 0.06, 0.78)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	titulo.add_child(fundo)
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.position = Vector2(-50, -30)
	box.add_theme_constant_override("separation", 6)
	fundo.add_child(box)
	for pr in [["Continuar", true], ["Novo jogo", false]]:
		var b: Button = Button.new()
		b.text = pr[0]
		b.custom_minimum_size = Vector2(100, 22)
		b.add_theme_font_override("font", fonte)
		b.add_theme_font_size_override("font_size", 8)
		var cont: bool = pr[1]
		b.pressed.connect(func() -> void:
			if cont:
				var r: String = sim.carregar()
				if r != "":
					hud.aviso("Save invalido: novo jogo", Vector2(180, 120))
			else:
				sim = FarmSim.new()
				world.sim = sim
				hud.sim = sim
				world.redesenhar()
			titulo.queue_free()
			pausado = false)
		box.add_child(b)

# ---------------------------------------------------------------- laço
func _entrada_dir() -> Vector2:
	var v: Vector2 = touch.vetor
	if v == Vector2.ZERO:
		v = Input.get_vector("mover_esq", "mover_dir", "mover_cima", "mover_baixo")
	return v

func _process(dt: float) -> void:
	if pausado:
		return
	if acao_bloqueio > 0.0:
		acao_bloqueio -= dt
	var v: Vector2 = _entrada_dir() if acao_bloqueio <= 0.0 else Vector2.ZERO
	var dia_antes: int = sim.day
	var se_moveu: bool = sim.mover(v, dt)
	world.marcar_andando(se_moveu)
	sim.avancar_minutos(dt * Defs.MIN_PER_SECOND)
	if sim.day != dia_antes:
		_novo_dia()
	if sim.loc != _loc_vista:
		_loc_vista = sim.loc
		world.mostrar_local(sim.loc)
	world.atualizar(dt)
	var ctx: Dictionary = sim.contexto()
	var tela: Vector2 = get_viewport().get_canvas_transform() * sim.pos
	hud.atualizar(ctx, tela)
	if Input.is_action_just_pressed("agir"):
		_agir()
	if Input.is_action_just_pressed("ferramenta_prox"):
		_trocar_ferramenta()

func _trocar_ferramenta() -> void:
	sim.next_tool()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and not pausado:
		var i: int = hud.slot_em(e.position)
		if i >= 0:
			sim.tool_idx = i
			get_viewport().set_input_as_handled()

func _agir() -> void:
	if pausado or acao_bloqueio > 0.0:
		return
	var r: Dictionary = sim.usar()
	var tela: Vector2 = get_viewport().get_canvas_transform() * sim.pos
	if r.ok:
		var anim: String = {"lavrar": "hoe", "regar": "water", "colher": "harvest"}.get(r.tipo, "")
		if anim != "":
			world.tocar_acao(anim)
			acao_bloqueio = 0.57
		hud.aviso(_texto_ok(String(r.tipo)), tela + Vector2(-14, -40))
		world.redesenhar()
		if String(r.tipo) == "dormir":
			_novo_dia()
	elif r.motivo != "nada_aqui":
		hud.aviso(_texto_erro(String(r.motivo)), tela + Vector2(-24, -40))

func _novo_dia() -> void:
	sim.salvar()
	world.redesenhar()
	hud.aviso("Dia %d - salvo" % sim.day, Vector2(190, 100))

func _texto_ok(t: String) -> String:
	return {"lavrar": "Lavrado", "regar": "Regado", "plantar": "Plantado", "colher": "+1 nabo", "encher": "Regador cheio", "ovos": "Ovos coletados", "remessa": "Despachado", "dormir": "Bom descanso"}.get(t, "ok")

func _texto_erro(m: String) -> String:
	return {"sem_energia": "Sem energia", "regador_vazio": "Regador vazio", "sem_sementes": "Sem sementes", "ainda_crescendo": "Ainda crescendo", "sem_ovos": "Sem ovos", "nada_para_despachar": "Nada a despachar", "regador_cheio": "Regador cheio"}.get(m, "Nao da")
