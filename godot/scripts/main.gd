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
var save_path: String = FarmSim.SAVE_PATH
var _sessao_pronta: bool = false
var _titulo_aviso: Label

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
	touch.trocar.connect(_trocar_ferramenta)
	touch.selecionar.connect(_selecionar_ferramenta)
	touch.seletor_slot = hud.slot_em
	if FileAccess.file_exists(save_path) and not ("--novo" in OS.get_cmdline_user_args()) and not _modo_captura():
		_mostrar_titulo()
	else:
		_sessao_pronta = true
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

func _salvar_sessao() -> bool:
	# No menu de escolha, a simulação inicial não representa a partida salva.
	if not _sessao_pronta or sim == null or _modo_captura():
		return false
	return sim.salvar(save_path)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		if is_instance_valid(touch):
			touch.limpar_entrada()
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_salvar_sessao()
		if what == NOTIFICATION_WM_CLOSE_REQUEST:
			get_tree().quit()

# ---------------------------------------------------------------- título
func _mostrar_titulo() -> void:
	pausado = true
	_sessao_pronta = false
	touch.definir_ativo(false)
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
		b.pressed.connect(func() -> void: _escolher_titulo(cont))
		b.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventScreenTouch and e.pressed and not e.canceled:
				b.accept_event()
				_escolher_titulo(cont))
		box.add_child(b)
	_titulo_aviso = Label.new()
	_titulo_aviso.add_theme_font_size_override("font_size", 8)
	box.add_child(_titulo_aviso)

func _escolher_titulo(continuar: bool) -> bool:
	if not pausado or not is_instance_valid(titulo):
		return false
	if continuar:
		var erro: String = sim.carregar(save_path)
		if erro != "":
			_titulo_aviso.text = "Save inválido. Nenhum dado foi apagado."
			return false
	else:
		sim = FarmSim.new()
		world.sim = sim
		hud.sim = sim
	# A carga também precisa atualizar solo, cultivos e local visível.
	world.redesenhar()
	_loc_vista = ""
	titulo.queue_free()
	pausado = false
	_sessao_pronta = true
	touch.definir_ativo(true)
	return true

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
	if not pausado and acao_bloqueio <= 0.0:
		sim.next_tool()

func _selecionar_ferramenta(i: int) -> void:
	if not pausado and acao_bloqueio <= 0.0 and i >= 0 and i < Defs.TOOLS.size():
		sim.tool_idx = i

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
		if String(r.tipo) == "catalogo":
			_abrir_catalogo()
			return
		hud.aviso(_texto_ok(String(r.tipo)), tela + Vector2(-14, -40))
		world.redesenhar()
		if String(r.tipo) == "dormir":
			_novo_dia()
	elif r.motivo != "nada_aqui":
		hud.aviso(_texto_erro(String(r.motivo)), tela + Vector2(-24, -40))

func _abrir_catalogo() -> void:
	pausado = true
	touch.limpar_entrada()
	touch.definir_ativo(false)
	var cat: CanvasLayer = preload("res://scripts/ui/catalogo.gd").new()
	add_child(cat)
	cat.abrir(sim, fonte)
	cat.fechado.connect(func() -> void:
		pausado = false
		touch.definir_ativo(true))

func _novo_dia() -> void:
	var salvo: bool = _salvar_sessao()
	world.redesenhar()
	var texto: String = "%s - %s" % [sim.data_texto(), String(hud.NOMES_CLIMA.get(sim.clima, ""))]
	if not _modo_captura():
		texto += " - salvo" if salvo else " - falha ao salvar"
	hud.aviso(texto, Vector2(190, 100))
	if not sim.ultima_entrega.is_empty():
		hud.aviso("Suas compras chegaram", Vector2(190, 118))
	if sim.perdas_estacao > 0:
		hud.aviso("Nova estação: %d cultura(s) perdida(s)" % sim.perdas_estacao, Vector2(160, 136))
	elif sim.dia_da_estacao() == Defs.DIAS_ESTACAO:
		hud.aviso("Último dia da estação", Vector2(190, 136))

func _texto_ok(t: String) -> String:
	return {"lavrar": "Lavrado", "regar": "Regado", "plantar": "Plantado", "colher": "+1 nabo", "encher": "Regador cheio", "ovos": "Ovos coletados", "remessa": "Despachado", "dormir": "Bom descanso", "alimentar": "Galinhas alimentadas"}.get(t, "ok")

func _texto_erro(m: String) -> String:
	return {"sem_energia": "Sem energia", "regador_vazio": "Regador vazio", "sem_sementes": "Sem sementes", "ainda_crescendo": "Ainda crescendo", "sem_ovos": "Sem ovos", "nada_para_despachar": "Nada a despachar", "regador_cheio": "Regador cheio", "solo_congelado": "Solo congelado", "fora_de_epoca": "Fora de época", "sem_racao": "Sem ração"}.get(m, "Nao da")
