extends Node
## Raiz do jogo: carrega a simulação, monta a visão/HUD/controles, roda o laço (movimento, relógio, ferramenta, salvamento).
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const Hud = preload("res://scripts/ui/hud.gd")
const Touch = preload("res://scripts/ui/touch.gd")
const Art = preload("res://scripts/art.gd")
const MenuJogo = preload("res://scripts/ui/menu_jogo.gd")
const Dialogo = preload("res://scripts/ui/dialogo.gd")
const Cozinha = preload("res://scripts/ui/cozinha.gd")
const PescaView = preload("res://scripts/ui/pesca_view.gd")
const AudioManager = preload("res://scripts/audio/audio_manager.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Criacao = preload("res://scripts/ui/criacao.gd")
const Historia = preload("res://scripts/ui/historia.gd")
const CenaView = preload("res://scripts/ui/cena_view.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const CFG_PATH: String = "user://config.json"
var trajeto := preload("res://scripts/sim/trajeto_toque.gd").new()
var sim: RefCounted
var world: Node2D
var hud: CanvasLayer
var touch: CanvasLayer
var fonte: Font
var pausado: bool = false
var titulo: CanvasLayer
var acao_bloqueio: float = 0.0
var _pendente: Dictionary = {}
# A porta muda de função logo após a coleta. Um toque repetido não
# deve iniciar a função seguinte, mas o jogador continua livre para andar.
const INTERVALO_MANEJO := 0.30
var _manejo_recente: Dictionary = {}
var autosave_t: float = 0.0
var _loc_vista: String = ""
var save_path: String = FarmSim.SAVE_PATH
var _sessao_pronta: bool = false
var _titulo_aviso: Label
var _fundo_titulo: TextureRect
var cena: CanvasLayer = null               # H1-C5: cena dirigida em andamento (o jogo fica congelado e nao salva)
var pesca: CanvasLayer = null            # mini-jogo ativo (bloqueia movimento; A fisga)
var tela_aberta: bool = false            # menu/dialogo/cozinha/catalogo abertos
var cfg: Dictionary = {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8}
var _log_visto: int = 0
var audio: Node
var _se_moveu: bool = false
var _avisos_missao: int = 0

func _ready() -> void:
	if OS.is_debug_build() and OS.has_feature("android"):
		_perfil = preload("res://scripts/perfil_quadro.gd").new()
	_registrar_atalhos_slots()
	fonte = _carregar_fonte()
	_carregar_cfg()
	sim = FarmSim.new()
	world = WorldView.new()
	add_child(world)
	world.iniciar(sim)
	world.contato.connect(_contato)
	audio = AudioManager.new()
	add_child(audio)
	audio.iniciar(cfg, sim.lay)
	Estilo.som_clique = Callable(audio, "clique")
	hud = Hud.new()
	add_child(hud)
	hud.iniciar(sim, fonte)
	touch = Touch.new()
	add_child(touch)
	touch.iniciar(fonte)
	touch.agir.connect(_agir)
	touch.trocar.connect(_trocar_ferramenta)
	touch.menu.connect(_abrir_menu)
	touch.mapa.connect(_abrir_menu.bind("mapa"))
	touch.selecionar.connect(_selecionar_ferramenta)
	touch.seletor_slot = hud.slot_em
	touch.toque_minimapa = hud.tocou_mini
	touch.toque_solo = _mirar_solo
	touch.dentro_da_mira = _mesma_celula
	touch.fim_mira.connect(func(): world.previa = Vector2i(-1,-1))
	touch.entrada_limpa.connect(func() -> void: trajeto.pontos.clear())
	if FileAccess.file_exists(save_path) and not ("--novo" in OS.get_cmdline_user_args()) and not _modo_captura():
		_mostrar_titulo()
	elif not _modo_captura() and not ("--novo" in OS.get_cmdline_user_args()):
		_comecar_carreira()        # primeira execucao (sem save): tambem recebe a abertura de nova carreira, nao o baseline
		_abrir_criacao()
	else:
		_sessao_pronta = true
	get_tree().auto_accept_quit = false
	# O APK exclui scripts/tests/*. preload() os tornava dependencias de compilacao
	# da cena principal mesmo sem argumentos QA. Carregar somente quando solicitado.
	if not OS.has_feature("android"):
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--qa-captura=") or a.begins_with("--qa-mover="):
				_iniciar_qa("res://scripts/tests/qa_captura.gd")
				break
		if "--qa" in OS.get_cmdline_user_args():
			_iniciar_qa("res://scripts/tests/qa_play.gd")
	if OS.has_feature("android") or "--boot-smoke" in OS.get_cmdline_user_args():
		print("ILHA_VIVA_BOOT_READY|", "titulo" if is_instance_valid(titulo) else "criacao")
		_confirmar_frame_boot.call_deferred()


func _iniciar_qa(caminho: String) -> void:
	if not ResourceLoader.exists(caminho):
		push_error("QA solicitado, script ausente: " + caminho)
		get_tree().quit(1)
		return
	var script: Script = load(caminho) as Script
	if script == null or not script.can_instantiate():
		push_error("QA nao pode ser carregado: " + caminho)
		get_tree().quit(1)
		return
	var teste: Node = script.new()
	add_child(teste)
	teste.rodar.call_deferred(self)


func _confirmar_frame_boot() -> void:
	# Somente Android ou smoke explicito. Nenhum save, input ou estado e alterado.
	await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		print("ILHA_VIVA_BOOT_HEADLESS")
		return
	await RenderingServer.frame_post_draw
	print("ILHA_VIVA_BOOT_FRAME")
	if _perfil != null:
		_perfil.titulo = is_instance_valid(titulo)
		# Intervalo entre quadros entregues pelo motor. Não é tempo isolado da GPU.
		var tempos: Array[float] = []
		var anterior := Time.get_ticks_usec()
		for i in 120:
			await RenderingServer.frame_post_draw
			var agora := Time.get_ticks_usec()
			tempos.append((agora-anterior)/1000.0)
			anterior = agora
		_perfil.titulo = false
		_perfil.publicar("titulo")
		tempos.sort()
		print("ILHA_VIVA_ANDROID_120 p50_ms=%.2f p95_ms=%.2f draws=%d" % [tempos[59],tempos[113],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	if "--boot-smoke" in OS.get_cmdline_user_args() and not OS.has_feature("android"):
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--boot-smoke-out="):
				var img: Image = get_viewport().get_texture().get_image()
				var err: int = img.save_png(arg.trim_prefix("--boot-smoke-out="))
				if err != OK:
					push_error("Falha ao salvar evidencia de boot: %s" % err)
					get_tree().quit(1)
					return
		get_tree().quit()


func _exit_tree() -> void:
	Estilo.som_clique = Callable()             # variavel estatica nao pode sobreviver ao no (corrompia a memoria no encerramento)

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
	if not _sessao_pronta or sim == null or _modo_captura() or cena != null:
		return false
	return sim.salvar(save_path)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_cancelar_acao()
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
	_fundo_titulo = preload("res://scripts/ui/fundo_titulo.gd").new()
	fundo.add_child(_fundo_titulo)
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
	_fundo_titulo.iniciar(box, world, hud, touch)

## MM16-E: a carreira nova usa a abertura Defs.INICIO_NOVA_CARREIRA (nunca altera um save carregado).
func _comecar_carreira() -> void:
	sim = FarmSim.nova_carreira(Defs.INICIO_NOVA_CARREIRA)
	world.sim = sim
	hud.sim = sim
	hud.limpar_manha()
	_log_visto = 0

func _escolher_titulo(continuar: bool) -> bool:
	if not pausado or not is_instance_valid(titulo):
		return false
	if continuar:
		var erro: String = sim.carregar(save_path)
		if erro != "":
			_titulo_aviso.text = "Save inválido. Nenhum dado foi apagado."
			return false
	else:
		_fundo_titulo.liberar()
		_comecar_carreira()
		titulo.queue_free()
		_abrir_criacao()
		return true
	_fundo_titulo.liberar()
	# A carga também precisa atualizar solo, cultivos e local visível.
	world.redesenhar()
	_loc_vista = ""
	titulo.queue_free()
	pausado = false
	_sessao_pronta = true
	touch.definir_ativo(true)
	if not sim.carreira.is_empty():
		_contar_historia("intro")
		if sim.prog.chegada_pendente():
			call_deferred("_tentar_chegada_pendente")
	return true

# ---------------------------------------------------------------- laço
func _entrada_dir() -> Vector2:
	var v: Vector2 = touch.vetor
	if v == Vector2.ZERO:
		v = Input.get_vector("mover_esq", "mover_dir", "mover_cima", "mover_baixo")
	return v

var _ultimo_cultivo_android:=""
var _perfil: RefCounted
var _marcha_ms: Array[float] = []
var _ultimo_passo_us := 0

func _medir_marcha(movendo: bool) -> void:
	var agora := Time.get_ticks_usec()
	if movendo:
		if _ultimo_passo_us > 0:
			_marcha_ms.append((agora - _ultimo_passo_us)/1000.0)
		_ultimo_passo_us = agora
	else:
		if _ultimo_passo_us>0 and sim.loc in ["fazenda","mercearia","casa","oficina"]:
			var pe: Vector2i = sim.celula()
			print("ILHA_VIVA_ANIMAL_PARADA ",sim.loc," ",pe.x," ",pe.y)
		if _ultimo_passo_us>0 and sim.loc=="fazenda":
			# Só no Android de depuração. A prova lê o fim da marcha,
			# sem escrever na posição, na mira ou na partida.
			print("ILHA_VIVA_PARADA t=%d y=%.3f alvo=%d,%d" % [agora,sim.pos.y,sim.alvo().x,sim.alvo().y])
		if _ultimo_passo_us>0 and sim.loc in ["cura","estufim","entreposto"] and trajeto.pontos.is_empty():
			print("ILHA_VIVA_CURA_PARADA " if sim.loc=="cura" else "ILHA_VIVA_MUDAS_PARADA ",sim.celula())
		_ultimo_passo_us = 0
	if not _marcha_ms.is_empty() and (not movendo or _marcha_ms.size() >= 120):
		_perfil.publicar("marcha")
		_marcha_ms.sort()
		var n := _marcha_ms.size()
		print("ILHA_VIVA_MARCHA n=%d p50_ms=%.2f p95_ms=%.2f draws=%d" % [n,_marcha_ms[ceili(n*0.5)-1],_marcha_ms[ceili(n*0.95)-1],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		_marcha_ms.clear()

func _process(dt: float) -> void:
	if _perfil != null:
		_perfil.iniciar()
	_avancar_quadro(dt)
	if _perfil != null:
		_perfil.terminar()

func _avancar_quadro(dt: float) -> void:
	if not _manejo_recente.is_empty():
		_manejo_recente.tempo -= dt
		if _manejo_recente.tempo <= 0.0:
			_manejo_recente.clear()
	if pausado or cena != null or pesca != null or acao_bloqueio > 0 or (sim.loc != "fazenda" and sim.loc not in trajeto.ALAS) or sim.tool_name() != "mao":
		trajeto.pontos.clear()
	if (pausado or (cena != null and is_instance_valid(cena))) and is_instance_valid(audio):
		audio.atualizar_abertura(dt, sim)
	if cena != null and is_instance_valid(cena):
		cena.atualizar(dt)
		world.atualizar(dt)
		return
	if pausado:
		world.atualizar_previa()          # H1: a previa da obra aparece no mundo enquanto a tela de obra pausa o jogo
		return
	if acao_bloqueio > 0.0 and not world.acao_ativa():
		_cancelar_acao()
	var v: Vector2 = _entrada_dir() if acao_bloqueio <= 0.0 and pesca == null else Vector2.ZERO
	var dia_antes: int = sim.day
	if OS.has_feature("android") and OS.is_debug_build() and sim.loc=="entreposto" and not trajeto.pontos.is_empty() and v!=Vector2.ZERO:
		print("ILHA_VIVA_MUDAS_CANCELAR ",sim.celula())
	var aproximando:=not trajeto.pontos.is_empty() and v==Vector2.ZERO
	var se_moveu: bool = trajeto.avancar(sim, v, dt)
	# Chegar pelo chão orienta a mão para o móvel; não existe fila de ações.
	if aproximando and trajeto.pontos.is_empty() and sim.loc=="casa" and sim.lay.sala_cama(sim.celula()+Vector2i.UP):
		sim.facing="cima"
	if aproximando and trajeto.pontos.is_empty() and sim.loc in sim.Natureza.R.SALAS:
		if not sim.Natureza.R.contexto(sim,sim.celula()+Vector2i.UP).is_empty():
			sim.facing="cima"
	_se_moveu = se_moveu
	if _perfil != null:
		_medir_marcha(se_moveu)
		if se_moveu:
			_perfil.fase = "marcha"
	world.marcar_andando(se_moveu)
	sim.avancar_minutos(dt * sim.minutos_por_segundo())
	sim.tick_mundo(dt)
	audio.atualizar(dt, sim, se_moveu)
	if sim.day != dia_antes:
		trajeto.pontos.clear()
		_novo_dia()
	if sim.loc != _loc_vista:
		if OS.has_feature("android") and OS.is_debug_build() and "entreposto" in [_loc_vista,sim.loc]:
			print("ILHA_VIVA_MUDAS_PORTA ",sim.loc)
		if _loc_vista in trajeto.ALAS:
			hud.fechar_leitura()
		_loc_vista = sim.loc
		world.mostrar_local(sim.loc)
		if OS.has_feature("android") and OS.is_debug_build():
			print("ILHA_VIVA_CENA ",sim.loc," ",sim.celula())
	world.atualizar(dt)
	if acao_bloqueio > 0.0:
		acao_bloqueio = maxf(0.0,acao_bloqueio-dt) if world.acao_ativa() else 0.0
	if not _ultimo_cultivo_android.is_empty() and acao_bloqueio<=0.0 and not world.acao_ativa():
		print("ILHA_VIVA_CULTIVO t=%d valor=%s" % [Time.get_ticks_usec(),_ultimo_cultivo_android])
		_ultimo_cultivo_android=""
	_eventos_do_log()
	_checar_cena_social(dt)
	var ctx: Dictionary = sim.contexto()
	if pesca == null and world.mira_solo.visible:
		var alvo_solo := Vector2i(world.mira_solo.position / Defs.TILE)
		ctx = hud.leitura_solo(alvo_solo, ctx)
	elif pesca == null and world.previa.x >= 0 and world.foco_camera == null:
		# O dedo tem prioridade sobre a frente do corpo, inclusive na recusa.
		ctx = {"tipo":"nada", "rotulo":_motivo_alcance(world.previa, sim.celula()), "ok":false}
	var tela: Vector2 = get_viewport().get_canvas_transform() * world.pos_visual(sim.pos)
	hud.terreno = world._grama_tex if pesca == null else null
	hud.atualizar(ctx if pesca==null else {}, tela)
	hud.ler_manha(dt, tela)
	if pesca != null:
		pesca.segurar(touch.segurando_a or Input.is_action_pressed("agir"))
	if Input.is_action_just_pressed("agir"):
		_agir()
	if Input.is_key_pressed(KEY_M) and not _mapa_antes:
		_abrir_menu("mapa")
	elif Input.is_key_pressed(KEY_ESCAPE) and not _esc_antes:
		_abrir_menu()
	_mapa_antes = Input.is_key_pressed(KEY_M)
	_esc_antes = Input.is_key_pressed(KEY_ESCAPE)
	# Os números impressos nos slots (1 a 7) também escolhem a ferramenta, como em qualquer jogo de fazenda no teclado.
	for i in Defs.TOOLS.size():
		if Input.is_action_just_pressed("slot_%d" % (i + 1)) and not tela_aberta and cena == null:
			_selecionar_ferramenta(i)
	if Input.is_action_just_pressed("ferramenta_prox"):
		_trocar_ferramenta()

var _mapa_antes: bool = false

## Teclas 1 a 7 = slots da barra. Registradas em código para não mexer no mapa de entrada do projeto.
func _registrar_atalhos_slots() -> void:
	for i in Defs.TOOLS.size():
		var nome := "slot_%d" % (i + 1)
		if not InputMap.has_action(nome):
			InputMap.add_action(nome)
			var ev := InputEventKey.new()
			ev.physical_keycode = (KEY_1 + i) as Key
			InputMap.action_add_event(nome, ev)
var _esc_antes: bool = false

func _trocar_ferramenta() -> void:
	if not pausado and acao_bloqueio <= 0.0:
		sim.next_tool()

func _selecionar_ferramenta(i: int) -> void:
	if not pausado and acao_bloqueio <= 0.0 and i >= 0 and i < Defs.TOOLS.size():
		if i == sim.tool_idx and Defs.TOOLS[i] == "sementes":
			var c: String = sim.proxima_semente()            # tocar de novo no slot de sementes alterna a cultura
			hud.retorno_campo("Sementes de %s" % String(Defs.CROPS[c].nome).to_lower())
		sim.tool_idx = i
		if OS.has_feature("android") and OS.is_debug_build():
			print("ILHA_VIVA_SLOT t=%d valor=%d" % [Time.get_ticks_usec(),i])

func _pode_mirar_solo() -> bool:
	return _sessao_pronta and not pausado and not tela_aberta and cena == null and pesca == null \
		and acao_bloqueio <= 0.0 and _entrada_dir() == Vector2.ZERO and sim.loc == "fazenda" \
		and sim.tool_name() in ["enxada", "sementes", "regador", "mao"]

func _alcanca_janela() -> bool:
	return _sessao_pronta and not pausado and not tela_aberta and cena==null and pesca==null and acao_bloqueio<=0.0 and _entrada_dir()==Vector2.ZERO and FarmSim.Janela.ao_alcance(sim)

func _tocar_janela(pe:Vector2i,dia:int) -> void:
	if _alcanca_janela() and sim.day==dia and sim.celula()==pe:
		sim.facing="cima"
		_agir()

# Frente de trabalho da planta física. Aproximar nunca enfileira produção.
func _tocar_producao(c:Vector2i,pe:Vector2i)->bool:
	var postos:Array=sim.Broa.PADARIA if sim.loc=="padaria" else sim.Broa.MOINHO
	for posto:Rect2i in postos:
		if not posto.has_point(c): continue
		if posto.has_point(pe+Vector2i.UP) and pe.y==posto.end.y:
			if trajeto.pontos.is_empty():
				sim.facing="cima"
				_agir()
		else:
			trajeto.planejar(sim,Vector2i(c.x,posto.end.y))
		return true
	return false

func _andar_na_sala(c:Vector2i,sala:String,origem:Vector2i,dia:int,pousada:int=-1):
	if _pode_andar_na_sala() and sim.loc==sala and sim.celula()==origem and sim.day==dia:
		if trajeto._porta(sim,c):
			trajeto.soleira(sim,c)
			return
		if sala in ["padaria","moinho"] and _tocar_producao(c,origem):
			return
		if sala=="beneficiamento":
			var bancada:Vector2i=sim.ObrasProp.alvo_bancada(c)
			if bancada.x>=0:
				var frente:=bancada+Vector2i.DOWN
				if origem==frente:
					trajeto.pontos.clear()
					sim.facing="cima"
					_agir()
				else: trajeto.planejar(sim,frente)
				return
		if sala=="aviario":
			if pousada>=0:
				if not sim.Aves.pousada(sim,pousada): return
				var frente:Vector2i = sim.Aves.POSTOS[pousada]+Vector2i.DOWN
				if origem!=frente:
					trajeto.planejar(sim,frente)
				elif trajeto.pontos.is_empty():
					sim.facing="cima"
					_agir()
				return
			for i in sim.Primeiros.SALA.objetos.size():
				var o:Dictionary=sim.Primeiros.SALA.objetos[i]
				if c.y in [o.y,o.y-1] and c.x>=o.x and c.x<o.x+o.bloqueia.size():
					var pe:=Vector2i(c.x,o.y+1)
					# Os sacos ficam sob a ala alta. Tocá-los não acaricia a ave acima.
					if o.id=="sacos":
						if origem!=pe: trajeto.planejar(sim,pe)
					elif o.id=="poleiro" and origem!=pe:
						trajeto.planejar(sim,pe)
					elif origem.y==pe.y and origem.x>=o.x and origem.x<o.x+o.bloqueia.size():
						trajeto.pontos.clear()
						sim.facing="cima"
						_agir()
					else: trajeto.planejar(sim,pe)
					return
		if sala=="casa":
			if sim.lay.ala_despensa() and c.x in range(16,20) and c.y in [3,4]:
				if origem.y == 5 and origem.x in range(16,20):
					trajeto.pontos.clear()
					sim.facing="cima"
					_agir()
				else:
					trajeto.planejar(sim,Vector2i(c.x,5))
				return
			if sim.lay.sala_cama(c) or sim.lay.sala_cama(c+Vector2i.DOWN):
				# Mirar a colcha só orienta os pés. Dormir exige A.
				if sim.lay.sala_cama(origem+Vector2i.UP):
					trajeto.pontos.clear()
					sim.facing="cima"
					return
				c=Vector2i(c.x,int(sim.lay.interior.cama_pe[1]))
		trajeto.planejar(sim,c)

func _pode_andar_na_sala()->bool:
	return _sessao_pronta and not pausado and not tela_aberta and cena==null and pesca==null and acao_bloqueio<=0.0 and _entrada_dir()==Vector2.ZERO and sim.loc in trajeto.ALAS and sim.tool_name()=="mao"

func _cura_livre()->bool:
	return _sessao_pronta and sim.loc in ["cura","estufim","entreposto"] and not pausado and not tela_aberta and cena==null and pesca==null \
		and acao_bloqueio<=0 and _entrada_dir()==Vector2.ZERO and sim.tool_name()=="mao"

func _tocar_cura(destino:Vector2i,movel:bool,dia:int,origem:Vector2i,local:String):
	if sim.loc!=local or not _cura_livre() or sim.day!=dia or sim.celula()!=origem: return
	if movel and origem==destino:
		if sim.loc in sim.Natureza.R.SALAS and not trajeto.pontos.is_empty(): return
		trajeto.pontos.clear()
		sim.facing="cima"
		_agir()
	elif not movel and sim.lay.sala_saida(destino,local):
		trajeto.soleira(sim,destino)
	else:
		trajeto.planejar(sim,destino)

func _mesma_celula(p: Vector2) -> bool:
	# Portas, máquinas e copas continuam usando os próprios limites.
	if world.previa.x < 0:
		return true
	var local := world.get_global_transform_with_canvas().affine_inverse() * p
	return Rect2(Vector2(world.previa * Defs.TILE), Vector2.ONE * Defs.TILE).has_point(local)

func _mirar_solo(p: Vector2) -> Callable:
	if _cura_livre():
		var pos:=world.get_global_transform_with_canvas().affine_inverse()*p
		# Um toque à distância só aproxima. A ação exige novo gesto junto
		# à peça. Usar a textura da máquina, sem ampliar o alvo na parede.
		var maquinas:Array=world.encosta_view.maquinas if sim.loc=="cura" else world.rota.maquinas.get(sim.loc,[])
		for maquina in maquinas:
			if maquina.get_rect().has_point(maquina.to_local(world.to_global(pos))):
				var frente:=Vector2i(int(maquina.position.x/Defs.TILE),int(maquina.position.y/Defs.TILE))
				# Conferir a linha inteira da frente na própria planta.
				var pe:Vector2i=sim.celula()
				if sim.loc in sim.Natureza.R.SALAS and pe.y==frente.y:
					if not sim.Natureza.R.contexto(sim,pe+Vector2i.UP).is_empty():
						frente=pe
				return _tocar_cura.bind(frente,true,sim.day,pe,sim.loc)
		return _tocar_cura.bind(Vector2i((pos/Defs.TILE).floor()),false,sim.day,sim.celula(),sim.loc)
	if _sessao_pronta and sim.loc=="casa" and _alcanca_janela():
		var ponto := world.get_global_transform_with_canvas().affine_inverse()*p
		if Rect2(106,10,44,40).has_point(ponto):
			return _tocar_janela.bind(sim.celula(),sim.day)
	if _pode_andar_na_sala():
		var ponto:=world.get_global_transform_with_canvas().affine_inverse()*p
		var ave:int = sim.Aves.sob_toque(sim,ponto) if sim.loc=="aviario" else -1
		return _andar_na_sala.bind(Vector2i((ponto/Defs.TILE).floor()),sim.loc,sim.celula(),sim.day,ave)
	if not _pode_mirar_solo():
		return Callable()
	# Coordenada visual exata da grade. O deslocamento dos pés só vale para o jogador.
	var local := world.get_global_transform_with_canvas().affine_inverse() * p
	var c := Vector2i((local / Defs.TILE).floor())
	if sim.tool_name()=="mao":
		c = world.porta_celeiro_sob_toque(local,c)
		if c.x in [45,46] and c.y in [7,8] and sim.lay.ativo("cabana"):
			return _ir_ate.bind(Vector2i(c.x,9),sim.day)
	# A parte alta da porta é a entrada. A soleira mantém a coleta.
	if sim.tool_name()=="mao" and c==Vector2i(18,6) and (local.y<108.0 or sim.celula()!=Vector2i(18,8)):
		return _ir_ate.bind(Vector2i(18,7),sim.day)
	if sim.tool_name()=="mao" and trajeto._porta(sim,c) and c!=Vector2i(18,7):
		return _ir_ate.bind(c,sim.day)
	if sim.tool_name() == "mao" and c == sim.lay.PORTEIRA and Defs.DIRS.values().has(c-sim.celula()):
		return _abrir_porteira.bind(sim.celula(),sim.day)
	# A mão alcança a arte do objeto vizinho. A copa pode ficar várias
	# células acima do tronco. A posição física continua sendo a dos pés.
	if sim.tool_name() == "mao":
		# Cada extremidade responde apenas pelo quadrado de atendimento
		# em frente. A cozinha conserva o centro e o pomar conserva as copas.
		var pe:Vector2i=sim.celula()
		var frente:=pe+Vector2i.UP
		if c in [Vector2i(103,10),Vector2i(104,10),Vector2i(105,10),Vector2i(107,3)] and Defs.DIRS.values().has(c-pe):
			return _manejar_perto.bind(c,pe,sim.day)
		if ((c in sim.Oficio.CANTEIROS or c==sim.Tramas.COSTA) and not sim.Oficio.contexto(sim,c).is_empty() or c in sim.Florada.PES or c in sim.Restinga.PLANTAS) and Defs.DIRS.values().has(c-pe):
			return _manejar_perto.bind(c,pe,sim.day)
		if c==sim.Florada.PLACA and Defs.DIRS.values().has(c-pe):
			return _manejar_perto.bind(c,pe,sim.day)
		if c in sim.Tramas.PLANTAS and Defs.DIRS.values().has(c-pe) and sim.Tramas.fase(sim)!="fim":
			return _manejar_perto.bind(c,pe,sim.day,int(sim.Mares.alta(sim)))
		if frente==sim.Vigia.POSTO and abs(c.x-frente.x)<=1 and c.y in [frente.y,frente.y-1]:
			return _tocar_vigia.bind(pe,sim.day,sim.get_instance_id(),sim.Vigia.fase(sim),sim.Mares.alta(sim))
		if frente==sim.Irrigacao.BICA and sim.prog.nivel_mel("irrigacao")>0 and c in [frente,frente+Vector2i.UP]:
			return _tocar_bomba.bind(pe,sim.day,sim.get_instance_id(),int(sim.irrigacao.agua))
		if c in [sim.Secador.ESQ,sim.Secador.DIR] and pe==c+Vector2i.UP:
			return _tocar_secador.bind(c,sim.day,sim.get_instance_id(),sim.Secador.estado(sim),sim.Secador.ciclos(sim))
		# O corpo pode cobrir a base. A parte alta aceita o mesmo gesto,
		# sem ampliar o alcance físico nem tomar a leitura da esquerda.
		if frente in sim.Queijaria.POSTOS and (c in [frente,frente+Vector2i.UP] or (frente==sim.Queijaria.PRENSA and world.oficios.toque_fuso(p))):
			if sim.lay.objeto_em(frente)==sim.Queijaria.POSTOS[frente] and sim.lay.gatilho(frente).is_empty():
				return _tocar_queijaria.bind(frente,sim.day,sim.get_instance_id(),sim.Queijaria.estado(sim),int(sim.prog.stats.get(sim.Queijaria.TOTAL,0)))
		if frente in [sim.Frutos.TRIAGEM,sim.Frutos.CESTA,sim.Frutos.BANCA,sim.Frutos.PEDIDO]:
			if c.x==frente.x and c.y in [frente.y-1,frente.y]:
				return _manejar_perto.bind(frente,pe,sim.day)
		if c.x in range(85,91) and c.y in range(60,63) and sim.celula()==Vector2i(c.x,63):
			return _manejar_perto.bind(Vector2i(c.x,62),sim.celula(),sim.day)
		if c in [sim.Mares.BAIXIO,sim.Mares.BANCA,sim.Mares.MESA] and Defs.DIRS.values().has(c-sim.celula()):
			return _manejar_perto.bind(c,sim.celula(),sim.day,int(sim.Mares.alta(sim)))
		if c in [Vector2i(37,57),Vector2i(27,64),Vector2i(33,64)] and Defs.DIRS.values().has(c-sim.celula()):
			return _manejar_perto.bind(c,sim.celula(),sim.day)
		var alvo: Vector2i = world.manejo_sob_toque(local, sim.celula())
		if alvo != sim.celula():
			return _manejar_perto.bind(alvo, sim.celula(), sim.day)
	if not sim.alvo_agricola(c):
		if sim.tool_name() == "mao" and sim.lay.terreno(c) in ["g","p","f"] and not sim.lay.bloqueada(c):
			return _ir_ate.bind(c,sim.day)
		if sim.tool_name() != "mao" and (sim.lay.terreno(c) == "f" or Defs.DIRS.values().has(c - sim.celula())):
			hud.limpar_recusa_alcance()
			world.previa = c
			return _explicar_alcance.bind(c, sim.tool_idx, sim.celula())
		return Callable()
	hud.limpar_recusa_alcance()
	world.previa = c
	return _usar_solo.bind(c, sim.tool_idx, sim.celula(), sim.day, sim.get_instance_id())

func _explicar_alcance(c: Vector2i, ferramenta: int, pe: Vector2i) -> void:
	if not _pode_mirar_solo() or sim.tool_idx != ferramenta or sim.celula() != pe:
		return
	hud.retorno_campo(_motivo_alcance(c, pe), true)

func _motivo_alcance(c: Vector2i, pe: Vector2i) -> String:
	if not Defs.DIRS.values().has(c - pe):
		return "Fique ao lado do canteiro, sem diagonal"
	return "Espaço ocupado" if sim.lay.bloqueada(c) else "Use a terra marrom da roça"

func _manejo_protegido(alvo: Vector2i) -> bool:
	return not _manejo_recente.is_empty() \
			and _manejo_recente.sim == sim.get_instance_id() and _manejo_recente.dia == sim.day \
			and _manejo_recente.local == sim.loc and _manejo_recente.alvo == alvo

func _tocar_vigia(pe:Vector2i,dia:int,origem:int,fase:String,alta:bool)->void:
	if sim.get_instance_id()!=origem or sim.Vigia.fase(sim)!=fase or sim.Mares.alta(sim)!=alta:
		return
	_manejar_perto(sim.Vigia.POSTO,pe,dia)

func _tocar_bomba(pe:Vector2i,dia:int,origem:int,agua:int)->void:
	if sim.get_instance_id()!=origem or sim.irrigacao.agua!=agua:
		return
	_manejar_perto(sim.Irrigacao.BICA,pe,dia)

func _tocar_secador(alvo:Vector2i, dia:int, origem:int, fase:String, lotes:int) -> void:
	# Uma coleta seguida de outro toque pendente não pode gastar mais insumos.
	if sim.get_instance_id()!=origem or sim.Secador.estado(sim)!=fase or sim.Secador.ciclos(sim)!=lotes:
		return
	_manejar_perto(alvo,alvo+Vector2i.UP,dia)

func _tocar_queijaria(alvo:Vector2i, dia:int, origem:int, fase:String, lotes:int) -> void:
	if sim.get_instance_id()!=origem or sim.Queijaria.estado(sim)!=fase or int(sim.prog.stats.get(sim.Queijaria.TOTAL,0))!=lotes:
		return
	_manejar_perto(alvo,alvo+Vector2i.DOWN,dia)

func _manejar_perto(alvo: Vector2i, origem: Vector2i, dia: int, mare: int = -1) -> void:
	if mare >= 0 and mare != int(sim.Mares.alta(sim)):
		return
	if not _pode_mirar_solo() or sim.tool_name() != "mao" or sim.celula() != origem or sim.day != dia:
		return
	if not Defs.DIRS.values().has(alvo - origem):
		return
	trajeto.pontos.clear()
	sim.facing = Defs.DIRS.find_key(alvo - origem)
	var ctx: Dictionary = sim.contexto()
	if _manejo_protegido(alvo):
		return
	# O contexto pode mudar enquanto o dedo estiver na tela. Não disparar
	# a ação de outro alvo ou pagar uma segunda vez.
	if (ctx.tipo in ["placa_istmo","bilhete_kanto","falar_kanto","falar_bako","broa","natureza","reparo","fibras","tinturaria","oficio_flores","florada", "restinga", "trama","bombear"] or String(ctx.tipo).begins_with("viveiro_") or String(ctx.tipo).begins_with("mares_") or String(ctx.tipo).begins_with("redes_") or String(ctx.tipo).begins_with("vigia_") or String(ctx.tipo).begins_with("frutos_") or String(ctx.tipo).begins_with("secador_") or String(ctx.tipo).begins_with("queijaria_") or (ctx.tipo=="pescar" and alvo==sim.Mares.BAIXIO)) and sim.alvo()==alvo:
		_agir()
	elif alvo==Vector2i(18,7):
		if ctx.tipo=="ovos":
			_agir()
		else:
			hud.retorno_campo("Ninho vazio · ração no cocho")
	elif alvo==Vector2i(21,7):
		var dentro:=0
		for ave in sim.bando.birds:
			if ave.abrigada:
				dentro+=1
		hud.retorno_campo("Abrigo · %d de %d galinhas dentro" % [dentro,sim.galinhas])
	elif ctx.tipo == "alimentar" and alvo in [Vector2i(19,7), Vector2i(20,7)]:
		_agir()
	elif ctx.tipo == "colher_fruta" and ctx.fruta == sim.lay.fruta_em(alvo):
		_agir()
	elif ctx.tipo == "fruta_info" and sim.alvo() == alvo:
		hud.retorno_campo(ctx.rotulo)

func _abrir_porteira(origem: Vector2i, dia: int) -> void:
	if _pode_mirar_solo() and sim.tool_name()=="mao" and sim.celula()==origem and sim.day==dia:
		sim.facing = Defs.DIRS.find_key(sim.lay.PORTEIRA-origem)
		_agir()

func _ir_ate(c: Vector2i, dia: int) -> void:
	if _pode_mirar_solo() and sim.day == dia:
		if trajeto._porta(sim,c):
			trajeto.soleira(sim,c)
		else:
			trajeto.planejar(sim,c)

func _usar_solo(c: Vector2i, ferramenta: int, origem: Vector2i, dia: int, partida: int) -> void:
	if not _pode_mirar_solo() or partida != sim.get_instance_id() or sim.celula() != origem or ferramenta != sim.tool_idx or dia != sim.day or not sim.alvo_agricola(c):
		return
	sim.facing = Defs.DIRS.find_key(c - origem)
	var ctx: Dictionary = sim.contexto()
	if ctx.tipo in ["lavrar", "plantar", "regar", "colher", "encher", "gelo"]:
		_agir()
		return
	# O toque na muda não consome adubo, nem aciona pessoas, animais ou serviços.
	if ctx.tipo != "nada":
		var msg := "Use A para adubar" if ctx.tipo == "adubar" else "Espaço ocupado"
		hud.retorno_campo(msg)
		return
	hud.retorno_campo(_dica_solo(c, ctx))

## Motivo curto quando a ferramenta não pode agir na célula à frente. Vale para
## o toque na célula e para A/Espaço: sem isso o jogador não sabe se errou o
## alvo, a ferramenta ou o tipo de chão.
func _dica_solo(c: Vector2i, ctx: Dictionary) -> String:
	var estado: Dictionary = sim.soil.get(c, {})
	var dica := "Use a enxada primeiro"
	if estado.get("lavrado", false):
		dica = "Solo já lavrado" if sim.tool_name() == "enxada" else "Já está plantado"
		if sim.tool_name() == "regador":
			dica = ctx.rotulo if ctx.rotulo != "" else "Solo já úmido"
	elif sim.tool_name() == "regador":
		dica = "Nada para regar aqui"
	elif sim.tool_name() == "enxada":
		dica = "Só a terra marrom da roça pode ser lavrada" if sim.lay.terreno(c) != "f" else "Espaço ocupado"
	return dica

func _agir() -> void:
	trajeto.pontos.clear()
	if pausado or acao_bloqueio > 0.0:
		return
	if pesca != null:
		pesca.apertar()
		return
	var ctx: Dictionary = sim.contexto()
	if ctx.tipo=="ler" and (sim.loc in ["aviario","padaria","moinho","apiario","cura","estufim","entreposto"] or sim.Natureza.alvo(sim.alvo())) and _manejo_protegido(sim.alvo()): return
	if (ctx.tipo in ["bilhete_kanto","falar_kanto","falar_bako","broa","natureza","reparo","fibras","tinturaria","oficio_flores","florada", "restinga", "trama", "bombear", "alimentar", "chocar", "ovos", "colher_fruta", "fruta_info"] or String(ctx.tipo).begins_with("viveiro_") or String(ctx.tipo).begins_with("mares_") or String(ctx.tipo).begins_with("redes_") or String(ctx.tipo).begins_with("vigia_") or String(ctx.tipo).begins_with("frutos_") or String(ctx.tipo).begins_with("secador_") or String(ctx.tipo).begins_with("queijaria_") or ctx.tipo=="pescar") and _manejo_protegido(sim.alvo()):
		return
	var anim: String = {"lavrar":"hoe","regar":"water","colher":"harvest","horta_regar":"water","horta_colher":"harvest"}.get(ctx.tipo,"")
	if ctx.tipo == "coletar_recurso":
		anim = {"machado":"chop","picareta":"mine","foice":"scythe"}.get(sim.tool_name(),"")
	if anim != "" and ctx.ok and sim.energy >= sim.custo_energia(ctx.tipo):
		var duracao: float = world.tocar_acao(anim)
		if world.acao_ativa():
			_pendente = _alvo_acao(ctx,anim)
			acao_bloqueio = duracao
			return
	if ctx.tipo == "nada" and ctx.rotulo == "" and sim.loc == "fazenda" and sim.tool_name() in ["enxada", "sementes", "regador"]:
		hud.retorno_campo(_dica_solo(sim.alvo(), ctx))
		return
	_aplicar(ctx)

func _alvo_acao(ctx: Dictionary, anim: String) -> Dictionary:
	return {"sim":sim.get_instance_id(),"dia":sim.day,"loc":sim.loc,"pos":sim.pos,
		"alvo":sim.alvo(),"direcao":sim.facing,"ferramenta":sim.tool_idx,
		"tipo":ctx.tipo,"recurso":ctx.get("recurso",""),"cultura":ctx.get("cultura_colhida",""),"anim":anim}

func _cancelar_acao() -> void:
	_pendente = {}
	acao_bloqueio = 0.0
	if is_instance_valid(world):
		world.interromper_acao()

func _contato(anim: String) -> void:
	if _pendente.is_empty():
		return
	var pedido := _pendente
	_pendente = {}
	var ctx: Dictionary = sim.contexto()
	if pausado or cena != null or pedido != _alvo_acao(ctx,anim):
		return
	_aplicar(ctx)

const RETORNO_CAMPO := ["broa","natureza","reparo","fibras","tinturaria","oficio_flores","florada", "restinga", "trama", "bombear", "viveiro_abrir", "viveiro_plantar", "viveiro_levar", "viveiro_entregar", "viveiro_info", "lavrar", "plantar", "regar", "colher", "encher", "gelo", "porteira", "alimentar", "ovos", "chocar", "colher_fruta", "carinho_ave"]

func _aplicar(ctx: Dictionary) -> void:
	# Múltiplas bancadas prontas podem ser gerenciadas; um lote mantém coleta rápida.
	if ctx.get("tipo","")=="ben_recolher" and ctx.get("ok",false) and sim.beneficio.size()>1:
		_abrir_beneficio(true)
		return
	var adultas: int=sim.alimentadas
	var crias: int=sim.pintos_alimentados
	var ovos: int = sim.ovos_prontos
	var laranjas: int = sim.inv.get("laranja", 0)
	var r: Dictionary = sim.usar()
	if OS.has_feature("android") and OS.is_debug_build() and r.ok and r.tipo in ["lavrar","plantar","regar"]:
		_ultimo_cultivo_android=r.tipo
	if r.ok and (r.tipo in ["broa","natureza","reparo","fibras","tinturaria","oficio_flores","florada", "restinga", "trama", "bombear", "ovos", "alimentar", "chocar", "colher_fruta"] or String(r.tipo).begins_with("viveiro_") or String(r.tipo).begins_with("mares_") or String(r.tipo).begins_with("redes_") or String(r.tipo).begins_with("vigia_") or String(r.tipo).begins_with("frutos_") or String(r.tipo).begins_with("secador_") or String(r.tipo).begins_with("queijaria_")):
		_manejo_recente = {"sim":sim.get_instance_id(), "dia":sim.day, "local":sim.loc,
			"alvo":sim.alvo(), "tempo":INTERVALO_MANEJO}
	if r.ok and r.tipo=="bombear":
		world.oficios.jato()
	if r.ok and r.tipo in ["lavrar","plantar","regar","colher"]:
		world.gesto_horta.confirmar(world.mundo,sim,ctx)
	if r.ok and r.tipo in ["lavrar","colher","regar"]:
		world.confirmar_golpe(sim.alvo())
	if not r.ok and r.get("tipo","")=="ben_recolher" and r.get("motivo","")=="limite_quantidade":
		_abrir_beneficio(true)
		return
	var tela: Vector2 = get_viewport().get_canvas_transform() * world.pos_visual(sim.pos)
	if r.ok:
		if r.tipo=="janela":
			var painel := preload("res://scripts/ui/janela_ui.gd").new()
			_abrir_tela(painel)
			painel.abrir(sim,fonte)
			painel.mudou.connect(func(som:String) -> void:
				world.janela.atualizar(sim,0.0)
				audio.tocar(som,-9.0)
				if not _salvar_sessao():
					painel.aviso_save())
			return
		if String(r.tipo) == "catalogo":
			_abrir_catalogo("mercearia" if sim.loc == "mercearia" else "geral")
			return
		if String(r.tipo) == "oficina":
			_abrir_catalogo("oficina")
			return
		if String(r.tipo) == "lar":
			_abrir_menu("reformas" if r.get("obras",false) else "lar")
			return
		if String(r.tipo) == "encontro":
			var cena := preload("res://scripts/ui/encontro_ui.gd").new()
			_abrir_tela(cena)
			cena.mudou.connect(func(som: String) -> void:
				audio.tocar(som,-9.0)
				_salvar_sessao())
			cena.abrir(sim,fonte,world.camera)
			return
		if String(r.tipo) == "mesa_praca":
			var mesa := preload("res://scripts/ui/mesa_praca_ui.gd").new()
			_abrir_tela(mesa)
			mesa.abrir(sim,fonte)
			return
		if r.has("rota_quadra"):
			hud.ler_placa(r.texto)
			return
		if String(r.tipo) == "quadro":
			_abrir_quadro()
			return
		if String(r.tipo) == "remessa":
			_abrir_remessa()
			return
		if String(r.tipo) == "despensa":
			_abrir_despensa()
			return
		if String(r.tipo) == "obra":
			_abrir_obra(String(ctx.projeto), String(ctx.lote))
			return
		if String(r.tipo) == "beneficio":
			_abrir_beneficio()
			return
		if String(r.tipo) == "estufa":
			_abrir_estufa()
			return
		if String(r.tipo) == "conversar":
			_abrir_dialogo(String(ctx.morador))
			return
		if r.tipo in ["falar_kanto","falar_bako"]:
			_abrir_dialogo("bako" if r.tipo=="falar_bako" else "kanto")
			return
		if r.tipo in ["placa_istmo","bilhete_kanto"]:
			hud.ler_placa(r.texto)
			return
		if String(r.tipo) in ["ler","observar_ria","medida","conhecer_vale","recuperar_margem"]:
			return                       # o texto chega como evento "aviso:" (micro-historia ambiental)
		if String(r.tipo) == "cozinhar":
			_abrir_cozinha()
			return
		if String(r.tipo) == "pescar":
			_iniciar_pesca()
			return
		var msg: String = r.get("msg",_texto_ok(String(r.tipo)))
		if r.tipo=="porteira":
			msg = "Porteira aberta" if sim.lay.porteira_aberta else "Porteira fechada"
		elif String(r.tipo) == "carinho_ave":
			msg = "%s · vínculo fortalecido" % String(ctx.nome_ave)
		elif r.tipo == "ovos":
			msg = "+1 ovo" if ovos == 1 else "+%d ovos" % ovos
			world.aviario.ovos=0.9
		elif r.tipo == "colher_fruta":
			msg = "+%d laranjas" % (int(sim.inv.laranja) - laranjas)
		elif r.tipo=="alimentar":
			msg="Ração · %d galinhas e %d pintinhos" % [sim.alimentadas-adultas,sim.pintos_alimentados-crias]
			world.aviario.impulso=1.8
		elif r.tipo=="alimentar_zebu":
			msg=ctx.nome_zebu+" · ração servida"
		elif r.tipo=="escovar_zebu":
			msg=ctx.nome_zebu+" · escovação concluída"
		elif String(r.tipo) == "colher":
			msg = "+1 " + String(Defs.CROPS[String(ctx.cultura_colhida)].nome).to_lower()
		if r.tipo in RETORNO_CAMPO or String(r.tipo).begins_with("mares_") or String(r.tipo).begins_with("redes_") or String(r.tipo).begins_with("vigia_") or String(r.tipo).begins_with("frutos_") or String(r.tipo).begins_with("secador_") or String(r.tipo).begins_with("queijaria_"):
			hud.retorno_campo(msg)
		elif r.tipo != "dormir":
			hud.aviso(msg, tela + Vector2(-14, -40))
		world.redesenhar()
		if String(r.tipo) == "dormir":
			_novo_dia()
	elif r.motivo in ["lagoa_quieta","lagoa_vazia"]:
		hud.retorno_campo(sim.descanso_pesca(sim.lay.habitat(sim.alvo())))
	elif r.motivo=="sem_vara":
		sim.prog.stats[sim.Primeiros.PISTA]=sim.day
		if sim.guia.destino=="": sim.Primeiros.guiar(sim)
		hud.retorno_campo(sim.Primeiros.onde(sim)+" · Mapa")
	elif r.motivo != "nada_aqui":
		audio.tocar("nao", -6.0, false)
		var erro := String(ctx.rotulo) if ctx.tipo in ["gelo","bombear","porteira","viveiro_info","mares_info","redes_info","vigia_info","frutos_info","secador_info","queijaria_info"] or String(r.motivo) == "composteira_ocupada" else _texto_erro(String(r.motivo))
		if ctx.tipo in ["ovos","alimentar"] and sim.galinhas+sim.pintos.size()==0:
			erro=sim.Primeiros.aves(sim)
		if ctx.tipo in RETORNO_CAMPO or ctx.tipo=="vigia_info" or String(ctx.tipo).begins_with("secador_") or String(ctx.tipo).begins_with("queijaria_"):
			hud.retorno_campo(erro)
		else:
			hud.aviso(erro, tela + Vector2(-24, -40))

## Tela de nova fazenda: o jogo so comeca (e so salva) depois de confirmar nomes validos.
func _abrir_criacao() -> void:
	pausado = true
	_sessao_pronta = false
	touch.definir_ativo(false)
	var c: CanvasLayer = Criacao.new()
	add_child(c)
	c.abrir(fonte, sim.nome, sim.fazenda, world.textura_previa(), sim.roupa)
	c.concluido.connect(func(n: String, f: String) -> void:
		var nova: RefCounted = FarmSim.nova_carreira_configurada(c.perfil)
		if nova == null:
			return
		sim = nova
		world.sim = sim
		hud.sim = sim
		_log_visto = 0
		sim.nome = n
		sim.fazenda = f
		sim.roupa = c.roupa
		sim.avatar = c.avatar
		world.redesenhar()
		_loc_vista = ""
		pausado = false
		_sessao_pronta = true
		touch.definir_ativo(true)
		_salvar_sessao()
		_contar_historia("intro")
		if OS.has_feature("android") and OS.is_debug_build():
			RenderingServer.frame_post_draw.connect(_confirmar_criacao, CONNECT_ONE_SHOT))

func _confirmar_criacao() -> void:
	if _sessao_pronta and not pausado and not tela_aberta and cena == null:
		print("ILHA_VIVA_PAINEL t=%d valor=fazenda"%Time.get_ticks_usec())

func _abrir_tela(tela: CanvasLayer) -> void:
	hud.fechar_leitura()
	hud.rotulo_ctx.visible = false              # o rotulo de contexto nao fica flutuando sobre a tela aberta
	pausado = true
	tela_aberta = true
	touch.limpar_entrada()
	touch.definir_ativo(false)
	add_child(tela)
	tela.fechado.connect(func() -> void:
		pausado = false
		tela_aberta = false
		touch.definir_ativo(true)
		world.redesenhar())

## Exibe uma cena de historia uma unica vez (marco salvo em progresso.historia_vista).
func _contar_historia(marco: String) -> void:
	if marco in sim.prog.historia_vista:
		return
	_mostrar_historia(marco)

func _mostrar_historia(marco: String) -> void:
	var chave: String = "intro_recuperacao" if marco == "intro" and sim.inicio != "classico" else marco
	if _modo_captura() or not Progresso.HISTORIAS.has(chave):
		return
	if marco != "intro":
		if not sim.prog.historia_pendente(marco):
			return
		# Persiste o efeito e a apresentação pendente ANTES de abrir o diálogo.
		# Se a escrita falhar, a sessão continua utilizável, sem prometer recuperação.
		if not _salvar_sessao():
			hud.aviso("Falha ao salvar. Tente salvar pelo menu.", Vector2(150, 70))
	var pags: Array = []
	for p in Progresso.paginas_historia(sim, chave):
		pags.append({"quem": p.quem, "texto": String(p.texto).replace("{nome}", sim.nome).replace("{fazenda}", sim.fazenda)})
	var h: CanvasLayer = Historia.new()
	_abrir_tela(h)
	var prologo: bool = marco == "intro" and Progresso.Origens.guiada(sim)
	if prologo:
		var hud_antes: bool = hud.visible
		var toque_antes: bool = touch.visible
		hud.hide()
		touch.hide()
		h.fechado.connect(func() -> void:
			hud.visible = hud_antes
			touch.visible = toque_antes)
	h.abrir(fonte, pags, marco == "intro", world if prologo else null)
	# A carta nao tem recompensa; concluir ou pular marca uma unica vez.
	# Se o app fechar antes disso, o save configurado reabre a carta.
	if marco == "intro":
		h.fechado.connect(func() -> void:
			if not marco in sim.prog.historia_vista:
				sim.prog.historia_vista.append(marco)
			if not sim.cena_vista("chegada_teo"):
				sim.prog.stats[Progresso.CHEGADA_PENDENTE] = 1
			_salvar_sessao()
			call_deferred("_tentar_chegada_pendente"))
	else:
		# O efeito econômico já ocorreu na simulação. Encerrar só confirma a apresentação.
		h.fechado.connect(func() -> void:
			sim.prog.concluir_historia(marco)
			_salvar_sessao())

## Se o app fechou durante a chegada, recomeça do save anterior à encenação,
## nunca das coordenadas temporárias do ator. Intro pulada não cria o marcador.
func _tentar_chegada_pendente() -> bool:
	if _modo_captura() or not _sessao_pronta or pausado or tela_aberta or pesca != null or cena != null or acao_bloqueio > 0.0:
		return false
	if not sim.prog.chegada_pendente() or sim.loc != "fazenda":
		return false
	return tocar_cena("chegada_teo") == ""

var _t_social: float = 0.0

## H1: acontecimentos sociais disparados pelo mundo (ex.: Lucia na praca depois do expediente). 1x por segundo; nunca durante pesca, acao ou captura de QA.
func _checar_cena_social(dt: float) -> void:
	_t_social += dt
	if _t_social < 1.0:
		return
	_t_social = 0.0
	if cena != null or pausado or pesca != null or acao_bloqueio > 0.0 or _modo_captura():
		return
	if _tentar_chegada_pendente():
		return
	var id: String = sim.cena_social_pronta()
	if id != "":
		tocar_cena(id)

## H1-C5: toca uma cena dirigida (uma vez por partida; "" = iniciou ou ja vista, senao o motivo). O jogo congela enquanto ela roda.
func tocar_cena(id: String, forcar: bool = false) -> String:
	if cena != null or sim == null:
		return "ja ha cena"
	if sim.cena_vista(id) and not forcar:
		return "ja vista"
	var dados: Dictionary = CenaView.carregar(id)
	if dados.is_empty():
		return "cena inexistente"
	var c: CanvasLayer = CenaView.new()
	add_child(c)
	var erro: String = c.iniciar(sim, world, fonte, dados)
	if erro != "":
		c.queue_free()
		return erro
	cena = c
	c.fala_iniciada.connect(func(_ator: String) -> void: audio.tocar("fala", -9.0))
	pausado = true
	hud.rotulo_ctx.visible = false
	touch.limpar_entrada()
	touch.definir_ativo(false)
	hud.visible = false            # cinema: sem hotbar/relogio/joystick por cima da cena
	touch.visible = false
	c.fechado.connect(func(_pulada: bool) -> void:
		cena = null
		pausado = false
		hud.visible = true
		touch.visible = true
		touch.definir_ativo(true)
		world.redesenhar()
		_salvar_sessao())
	return ""

func _abrir_quadro() -> void:
	var q: CanvasLayer = preload("res://scripts/ui/quadro_povoado.gd").new()
	_abrir_tela(q)
	q.abrir(sim, fonte)
	if OS.has_feature("android") and OS.is_debug_build():
		print("ILHA_VIVA_QUADRO ",sim.celula()," ",sim.avatar)
	q.salvar_pedido.connect(func() -> void:
		if not _salvar_sessao():
			q.falha_save())

func _abrir_catalogo(modo: String = "geral") -> void:
	var cat: CanvasLayer = preload("res://scripts/ui/catalogo.gd").new()
	_abrir_tela(cat)
	cat.comprado.connect(func() -> void:
		hud.atualizar({},get_viewport().get_canvas_transform()*world.pos_visual(sim.pos)))
	cat.salvar_animal = _salvar_sessao
	cat.abrir(sim, fonte, modo)

func _abrir_remessa() -> void:
	var caixa: CanvasLayer = preload("res://scripts/ui/remessa.gd").new()
	_abrir_tela(caixa)
	caixa.abrir(sim, fonte)

func _abrir_obra(pid: String, lt: String) -> void:
	var o: CanvasLayer = preload("res://scripts/ui/obra_ui.gd").new()
	_abrir_tela(o)
	o.salvar = _salvar_sessao
	o.abrir(sim, fonte, pid, lt)

func _abrir_estufa() -> void:
	var e: CanvasLayer = preload("res://scripts/ui/estufa_ui.gd").new()
	_abrir_tela(e)
	_guardar_hud(e)
	e.abrir(sim, fonte)

func _abrir_beneficio(gerenciar: bool = false) -> void:
	var b: CanvasLayer = preload("res://scripts/ui/beneficio_ui.gd").new()
	_abrir_tela(b)
	b.abrir(sim, fonte)
	b.salvar_pedido.connect(func() -> void:
		if not _salvar_sessao():
			b.status.text="Falha ao salvar. Salve pelo menu.")
	if gerenciar:
		b._gerenciar()

## Nas telas largas, partes do relógio e dos controles de campo ficavam
## atrás do painel, com aparência de atalhos ainda ativos.
func _guardar_hud(tela:CanvasLayer)->void:
	var mostrava_hud:bool=hud.visible
	var mostrava_toque:bool=touch.visible
	hud.hide()
	touch.hide()
	tela.fechado.connect(func()->void:
		hud.visible=mostrava_hud
		touch.visible=mostrava_toque)

func _abrir_despensa() -> void:
	var arm: CanvasLayer = preload("res://scripts/ui/despensa.gd").new()
	_abrir_tela(arm)
	_guardar_hud(arm)
	arm.abrir(sim, fonte)

func _abrir_menu(pagina: String = "") -> void:
	if pausado or pesca != null or not _sessao_pronta or (pagina == "mapa" and acao_bloqueio > 0.0):
		return
	var m: CanvasLayer = MenuJogo.new()
	_abrir_tela(m)
	_guardar_hud(m)
	m.mapa_base = world._grama_tex
	m.gravar_caminhos = _salvar_sessao
	m.abrir(sim, fonte, cfg)
	if pagina=="" and sim.guia.caderno in ["vola","tovo"] and sim.Circuitos.perto(sim,sim.guia.destino):
		pagina=sim.guia.caderno
		sim.guia.caderno=""
	elif pagina=="" and sim.guia.caderno=="cancoes" and preload("res://scripts/sim/cancoes_ilha.gd").perto(sim,sim.guia.destino):
		pagina="cancoes"
		sim.guia.caderno=""
	if pagina!="":
		m._ir(pagina)
	m.volume_mudou.connect(_ao_mudar_volume)
	m.ouvir_cancao.connect(func(id: String) -> void:
		if not audio.selecionar_canto(id, sim):
			m.set_deferred("_tocando_cancao", "")
			m.call_deferred("_ir", "cancoes")
			m.status.set_deferred("text", "Não foi possível tocar esta canção."))
	m.fechado.connect(audio.fechar_cancioneiro)
	m.salvar_pedido.connect(func() -> void:
		if not _salvar_sessao():
			m.status.text = "Falha ao salvar. Tente novamente."
		elif m.aba not in ["vola","tovo"]:
			m.status.text = "Jogo salvo.")
	m.titulo_pedido.connect(func() -> void:
		if _salvar_sessao():
			get_tree().reload_current_scene()
		else:
			m.status.text = "Falha ao salvar. Partida preservada.")

func _abrir_dialogo(id: String) -> void:
	var d: CanvasLayer = Dialogo.new()
	_abrir_tela(d)
	d.abrir(sim, fonte, id)
	d.partilhou.connect(func() -> void:
		audio.tocar("fala",-9.0)
		if not _salvar_sessao():
			d.texto.text="Falha ao salvar. Tente salvar pelo menu.")
	d.familia.connect(func() -> void: call_deferred("_abrir_menu","lar"))
	d.loja.connect(func(modo: String) -> void: call_deferred("_abrir_catalogo", modo))

func _abrir_cozinha() -> void:
	var c: CanvasLayer = Cozinha.new()
	_abrir_tela(c)
	c.abrir(sim, fonte)

func _iniciar_pesca() -> void:
	var c: Vector2i = sim.alvo()
	var alvo: Vector2 = Vector2(c.x * Defs.TILE + Defs.TILE * 0.5, c.y * Defs.TILE + Defs.TILE * 0.5)
	# Projetar a cortiça para a água aberta quando há espaço para a linha.
	var rumo:Vector2i=c-sim.celula()
	if sim.lay.terreno(c+rumo)=="w" and sim.lay.habitat(c+rumo)==sim.lay.habitat(c):
		alvo+=Vector2(rumo*Defs.TILE)
	pesca = PescaView.new()
	add_child(pesca)
	pesca.abrir(sim, fonte, alvo)
	pesca.terminou.connect(_fim_pesca)
	pesca.mordeu.connect(func() -> void: audio.tocar("pesca_mordida"))

func _fim_pesca(res: Dictionary) -> void:
	pesca = null
	if res.ok:
		hud.retorno_campo("+1 %s" % String(Defs.ITENS[res.peixe].nome).to_lower())
	else:
		audio.tocar("pesca_escapou")

func _ao_mudar_volume(bus: String, valor: float) -> void:
	audio.definir_volume(bus, valor)
	_salvar_cfg()

func _carregar_cfg() -> void:
	if not FileAccess.file_exists(CFG_PATH):
		return
	var f: FileAccess = FileAccess.open(CFG_PATH, FileAccess.READ)
	var j: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if j is Dictionary:
		for k in cfg.keys():
			if j.has(k) and (j[k] is float or j[k] is int):
				cfg[k] = clampf(float(j[k]), 0.0, 1.0)

func _salvar_cfg() -> void:
	var f: FileAccess = FileAccess.open(CFG_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(cfg))

## Eventos da simulacao viram avisos na tela (subiu de nivel, nasceu pintinho...); o log e aparado para nao crescer sem limite.
func _eventos_do_log() -> void:
	var tela: Vector2 = get_viewport().get_canvas_transform() * world.pos_visual(sim.pos)
	while _log_visto < sim.log.size():
		var e: String = String(sim.log[_log_visto])
		_log_visto += 1
		audio.evento(e)
		if e.begins_with("nivel_"):
			hud.aviso("Perícia subiu: %s" % e.substr(6), tela + Vector2(-30, -52))
		elif e.begins_with("missao:") and sim.historia_guiada():
			var m: Dictionary = Progresso.missao(e.substr(7))
			hud.aviso("Objetivo cumprido: %s" % Progresso.titulo_missao(sim,m), Vector2(150, 70 + 14 * _avisos_missao))
			_avisos_missao = (_avisos_missao + 1) % 3
		elif e.begins_with("aviso:"):
			# Cartas e descrições longas usam a área que já evita o corpo e o relógio.
			if sim.loc in trajeto.ALAS and e.substr(6).length() > 32:
				hud.ler_placa(e.substr(6))
			else:
				hud.aviso(e.substr(6), tela + Vector2(-60, -52))
		elif e == "pinto_nasceu":
			hud.recado("Um pintinho nasceu!")
		elif e == "pinto_cresceu":
			hud.recado("Um pintinho cresceu")
		elif e == "crias_sem_racao":
			hud.recado("Crias sem ração: crescimento pausado")
		elif e == "gado_sem_racao":
			hud.recado("Zebus sem ração: bem-estar diminuiu")
		elif e == "correio_novo":
			hud.recado("Nova correspondência no Diário")
	if not _modo_captura() and not pausado and not tela_aberta and pesca == null and cena == null and acao_bloqueio <= 0.0:
		if not _tentar_chegada_pendente():
			var pendente: String = sim.prog.proxima_historia()
			if pendente != "":
				_mostrar_historia(pendente)
	if sim.log.size() > 400:
		sim.log = sim.log.slice(-100)
		_log_visto = sim.log.size()

func _novo_dia() -> void:
	_cancelar_acao()
	var salvo: bool = _salvar_sessao()
	world.redesenhar()
	var texto: String = "%s - %s" % [sim.data_texto(), String(hud.NOMES_CLIMA.get(sim.clima, ""))]
	if not _modo_captura():
		texto += " - salvo" if salvo else " - falha ao salvar"
	hud.limpar_manha()
	hud.recado(texto)
	# Avisos de conclusão coexistem no mesmo amanhecer. A consulta
	# permanente fica nas rotas, inclusive depois de carregar a partida.
	var prontos:=PackedStringArray()
	if sim.Queijaria.estado(sim)=="pronto" and sim.day==sim.prog.stats[sim.Queijaria.INICIO]+sim.Queijaria.NOITES:
		prontos.append("Queijo pronto na prensa")
	if sim.Secador.estado(sim)=="pronto" and sim.day==sim.prog.stats[sim.Secador.DATA]+1:
		prontos.append("Secador · "+sim.Secador.RECEITAS[sim.Secador.receita(sim)].produto)
	for noticia in prontos:
		hud.recado(noticia)
	var seco := 0
	var pronto := 0
	for i in 2:
		match FarmSim.Janela.estado(sim,i):
			"seco": seco = i + 1
			"pronto": pronto = i + 1
	if pronto > 0 and seco > 0:
		hud.recado("Janela · colha no vaso %d e regue o vaso %d." % [pronto, seco])
	elif pronto > 0:
		hud.recado("Há sementes na janela de casa.")
	elif seco > 0:
		hud.recado("Hora de regar na janela de casa.")
	var recebidos: Dictionary = sim.ultima_entrega
	var aves := int(recebidos.get("galinha",0))
	var zebus := int(recebidos.get("zebu",0))
	if aves > 0:
		hud.recado("Galinha no terreiro · leve ração" if aves == 1 else "%d galinhas no terreiro · leve ração" % aves)
	if zebus > 0:
		hud.recado("Zebu na campina leste" if zebus == 1 else "%d zebus na campina leste" % zebus)
	var obras := 0
	for id in FarmSim.REFORMAS:
		if recebidos.has(id):
			var area: String = id.substr(4)
			var nivel: int = sim.prog.nivel_mel(area)
			var deg: Dictionary = Defs.MELHORIAS[area].niveis[nivel]
			hud.recado("%s · %s" % [deg.nome, "pratos +%d%%" % deg.prato if area == "cozinha" else "sono tarde %d%%" % deg.sono])
			obras += 1
	if recebidos.size() > int(aves > 0) + int(zebus > 0) + obras:
		hud.recado("Suas compras chegaram")
	if sim.perdas_estacao > 0:
		hud.recado("Nova estação: %d cultura(s) perdida(s)" % sim.perdas_estacao)
	elif sim.dia_da_estacao() == Defs.DIAS_ESTACAO:
		hud.recado("Último dia da estação")
	var feira: Dictionary = sim.feira_do_dia()
	if not feira.is_empty():
		hud.recado("%s: +%d%% em %s" % [feira.nome, int(feira.bonus), feira.premia])

func _texto_ok(t: String) -> String:
	return {"folhas": "+1 resíduo vegetal", "lavrar": "Lavrado", "regar": "Regado", "plantar": "Plantado", "colher": "+1 nabo", "encher": "Regador cheio", "ovos": "Ovos coletados", "remessa": "Despachado", "dormir": "Bom descanso", "alimentar": "Galinhas alimentadas", "colher_flor": "+flor", "colher_fruta": "+laranjas", "chocar": "Ovo no ninho", "iniciar_composto": "Compostagem iniciada", "recolher_adubo": "Adubo recolhido", "coletar_recurso": "Material recolhido", "silo": "Silo abastecido", "ben_recolher": "Recolhido", "estufa_colher": "Colhido da estufa", "alimentar_zebu": "Zebu alimentada", "escovar_zebu": "Escovada", "ordenhar_zebu": "Leite ordenhado"}.get(t, "ok")

func _texto_erro(m: String) -> String:
	return {"sem_flor":"Traga 1 flor silvestre","horta_adubo":"Traga 1 adubo na mochila","lago_congelado":"Gelo fino! Use a fonte da vila", "residuos_cheios":"Use a composteira primeiro", "limite_quantidade": "Libere espaço na mochila", "sem_energia": "Sem energia", "sem_madeira": "Faltam madeiras", "regador_vazio": "Água insuficiente", "sem_sementes": "Sem sementes", "ainda_crescendo": "Ainda crescendo", "sem_ovos": "Sem ovos", "nada_para_despachar": "Nada a despachar", "regador_cheio": "Regador cheio", "solo_congelado": "Solo congelado", "fora_de_epoca": "Fora de época", "sem_racao": "Sem ração", "sem_leite": "Ainda sem leite", "ja_cuidada": "Já recebeu carinho hoje", "composteira_ocupada": "Composteira em uso", "loja_fechada": "Atendimento fechado", "obra_em_curso": "Obra em andamento", "silo_cheio": "Silo cheio", "longe_do_silo": "Chegue mais perto do silo", "ferramenta_necessaria": "Falta a ferramenta certa"}.get(m, "Nao da")
