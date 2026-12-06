extends SceneTree
## PF-37: apresentação modal, barreira de eventos e gesto interrompido.
## Usa o HUD, o loop de integração e a física reais, sem carregar a paisagem.
## godot --headless --audio-driver Dummy --path godot -s res://scripts/tests/modal_ui_tests.gd
const Menu=preload("res://scripts/campaign_menu.gd")
const Player=preload("res://scripts/player.gd")
const Prefs=preload("res://scripts/prefs.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const S=preload("res://scripts/tests/scenarios.gd")

class TestVale extends "res://scripts/vale.gd":
	func _ready() -> void:
		set_process(false)
	# Somente o cenário e os serviços externos à interface são substituídos.
	# _process, _build_ui, _update_hud e _sync_world_modal são os de produção.
	func _sync_fauna() -> void: pass
	func _update_room() -> void: pass
	func _update_oclusao(_delta: float) -> void: pass
	func _update_water(_delta: float) -> void: pass
	func _update_solo(_delta: float) -> void: pass
	func _update_light() -> void: pass
	func _step_residents(_delta: float) -> void: pass
	func _visitors_tick(_delta: float) -> void: pass
	func _discover_landmarks(_delta: float) -> void: pass
	func _update_inspector() -> void: pass
	func _update_audio_ctx(_delta: float) -> void: pass
	func _update_wind() -> void: pass
	func _refresh_world_visuals(_force: bool) -> void: pass
	func _on_new_day(_events: Array) -> void:
		autosave_day=sim.day()

class TestCamp extends "res://scripts/campaign_scene.gd":
	var performed: int=0
	func refresh() -> void: pass
	func actions_here() -> Array:
		return [{"kind":"delivery","label":"Receber entrega"},{"kind":"wood","label":"Coletar madeira","index":0},{"kind":"fish","label":"Pescar"}]
	func perform(action: Dictionary) -> void:
		if str(action.kind)=="cancel_work":
			super.perform(action)
			return
		performed+=1

class TestCutscene extends Node:
	var running: bool=true

var checks: int=0
var failures: Array=[]
var underlay_hits: int=0

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures.append(message)
		push_error("FALHA: "+message)

func touch_at(id: int,pos: Vector2,down: bool) -> void:
	var ev=InputEventScreenTouch.new()
	ev.index=id
	ev.position=pos
	ev.pressed=down
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func drag_to(id: int,pos: Vector2) -> void:
	var ev=InputEventScreenDrag.new()
	ev.index=id
	ev.position=pos
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func click_at(pos: Vector2) -> void:
	for down in [true,false]:
		var ev=InputEventMouseButton.new()
		ev.button_index=MOUSE_BUTTON_LEFT
		ev.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
		ev.position=pos
		ev.global_position=pos
		ev.pressed=down
		Input.parse_input_event(ev)
		Input.flush_buffered_events()

func backdrop_fills(menu,width: int,context: String) -> void:
	var backdrop=menu.get_node_or_null("ModalBackdrop")
	check(backdrop is ColorRect,context+": fundo modal existe")
	if backdrop is ColorRect:
		var rect: Rect2=backdrop.get_global_rect()
		check(rect.position.is_equal_approx(Vector2.ZERO) and rect.size.is_equal_approx(Vector2(width,360)),context+": cobre todo o viewport, inclusive durante a animação")

func wait_hidden(menu) -> void:
	var deadline: int=Time.get_ticks_msec()+1000
	while menu.visible and Time.get_ticks_msec()<deadline:
		await process_frame
	check(not menu.visible,"fechamento termina dentro de um segundo")

func collect_repair_wood(vale) -> void:
	# Coleta real inicializa também o balanço de madeira usado no cancelamento.
	for attempt in range(40):
		if Campaign.qty(vale.sim.camp(),"madeira")>=6.0:
			return
		var chosen: int=0
		var available: float=0.0
		for i in range(vale.sim.state.farm.world.cells.size()):
			var wood: float=float(vale.sim.state.farm.world.cells[i].soil.get("woodC",0.0))
			if wood>available:
				available=wood
				chosen=i
		vale.sim.collect_wood(chosen)

func make_fixture(width: int):
	var vale=TestVale.new()
	root.add_child(vale)
	vale.sim=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	vale.autosave_day=vale.sim.day()
	vale.hero=Player.new()
	# Física real, sem importar quadros de animação para esta fixture.
	var directions: Dictionary={}
	for dir in ["up","down","left","right"]:
		directions[dir]=[{"id":"fixture","cyc":104.0}]
	vale.hero.atlas={"idle":directions,"walk":directions,"run":directions}
	vale.add_child(vale.hero)
	vale.hero.set_physics_process(false)
	vale.beds=Node2D.new()
	vale.add_child(vale.beds)
	vale._build_ui()
	vale.camps=TestCamp.new()
	vale.camps.vale=vale
	# Sondas fora do grupo ocultável: provam que o fundo absorve eventos,
	# independentemente da regra que esconde os controles do mundo.
	for x in [0,width-12]:
		var probe=Button.new()
		probe.position=Vector2(x,200)
		probe.size=Vector2(12,40)
		probe.focus_mode=Control.FOCUS_NONE
		probe.pressed.connect(func(): underlay_hits+=1)
		vale.ui_layer.add_child(probe)
	vale.menu=Menu.new()
	vale.ui_layer.add_child(vale.menu)
	vale.menu.setup(vale,vale.camps)
	vale.menu.tab="shop"
	vale.menu.set_process(false)
	vale.menu.visibility_changed.connect(vale._sync_world_modal)
	vale.menu_button.visible=true
	vale.money_label.visible=true
	vale._update_hud()
	# O primeiro update preenche os textos; o quadro seguinte mede as molduras.
	vale._process(1.0/60.0)
	return vale

func run_width(width: int) -> void:
	root.size=Vector2i(width,360)
	await process_frame
	var vale=make_fixture(width)
	await process_frame
	var menu=vale.menu
	var touch=vale.touch
	var hero=vale.hero
	var camps=vale.camps
	var prefix: String="%dx360: " % width
	var lay: Dictionary=Prefs.layout(touch.get_viewport_rect().size)
	check(touch.get_viewport_rect().size.is_equal_approx(Vector2(width,360)),prefix+"viewport real da fixture")
	check(vale.world_hud.is_visible_in_tree() and not touch.blocked and not hero.frozen,prefix+"jogo começa com seus controles disponíveis")
	check(not vale.info.visible and vale.hud_panels[vale.status].is_visible_in_tree(),prefix+"visibilidades individuais e moldura inicial preservadas")
	touch_at(11,lay.stick,true)
	drag_to(11,lay.stick+Vector2(32,0))
	touch_at(12,lay.run,true)
	check(touch.axis.x>0.5 and touch.running,prefix+"gesto de movimento e corrida realmente ativo antes de abrir")
	hero._physics_process(0.1)
	check(hero.velocity.length()>0.0,prefix+"jogador já está em movimento")
	menu.toggle(true)
	check(menu.visible and touch.blocked and not vale.world_hud.is_visible_in_tree(),prefix+"abrir retira HUD e controles do mundo")
	check(not vale.hud_panels[vale.status].is_visible_in_tree(),prefix+"moldura acompanha o HUD oculto")
	check(hero.frozen and hero.velocity==Vector2.ZERO,prefix+"abertura imobiliza sem deslizamento residual")
	check(touch.axis==Vector2.ZERO and not touch.running and touch.move_id==-1 and touch.run_id==-1,prefix+"abertura descarta o gesto já pressionado")
	backdrop_fills(menu,width,prefix+"abertura")
	await process_frame
	backdrop_fills(menu,width,prefix+"animação em andamento")
	underlay_hits=0
	click_at(Vector2(6,220))
	click_at(Vector2(width-6,220))
	check(underlay_hits==0 and menu.visible,prefix+"cliques nas duas laterais não atravessam nem fecham o menu")
	var performed_before: int=camps.performed
	touch_at(21,lay.act,true)
	touch_at(21,lay.act,false)
	touch_at(22,lay.tool,true)
	touch_at(22,lay.tool,false)
	vale._on_action()
	vale._on_tool()
	check(camps.performed==performed_before,prefix+"toque e comandos do mundo não executam ações sob o modal")
	var minute_before: float=vale.sim.state.minute
	vale._process(0.25)
	check(not paused and float(vale.sim.state.minute)>minute_before,prefix+"loop real continua o relógio sob o menu")
	check(not vale.world_hud.is_visible_in_tree() and not vale.hud_panels[vale.status].is_visible_in_tree(),prefix+"atualização do HUD não reexibe textos nem molduras")
	var position_before: Vector2=hero.position
	Input.action_press("ui_right")
	hero._physics_process(0.1)
	Input.action_release("ui_right")
	check(hero.position.is_equal_approx(position_before),prefix+"teclado não move o jogador sob o modal")
	# O término real de uma obra escrevia frozen=false no mesmo quadro.
	camps.working=true
	hero.velocity=Vector2(40,0)
	vale._process(0.01)
	check(not camps.working and hero.frozen and hero.velocity==Vector2.ZERO,prefix+"fim da obra não devolve movimento enquanto o menu continua aberto")
	# Cancelar pelo botão ocorre entre quadros; não pode depender do próximo
	# _process para voltar a bloquear a física do herói.
	collect_repair_wood(vale)
	check(vale.sim.repair("galinheiro").ok,prefix+"fixture inicia reforma com madeira coletada")
	camps.working=true
	menu._tab("works")
	var cancel: Button=null
	for button in menu.body.find_children("*","Button",true,false):
		if button.text=="Cancelar obra atual":
			cancel=button
			break
	check(cancel!=null,prefix+"cancelamento disponível no botão real da obra")
	if cancel!=null:
		cancel.pressed.emit()
	check(vale.sim.camp().work==null and not camps.working,prefix+"callback real cancela a obra")
	check(menu.visible and hero.frozen and touch.blocked,prefix+"cancelar mantém o bloqueio imediatamente, antes do próximo quadro")
	position_before=hero.position
	Input.action_press("ui_right")
	hero._physics_process(1.0/60.0)
	Input.action_release("ui_right")
	check(hero.position.is_equal_approx(position_before),prefix+"passo físico após cancelar não move o herói sob o menu")
	vale._sync_world_modal()
	menu.toggle(false)
	check(menu.visible and touch.blocked and hero.frozen and not vale.world_hud.is_visible_in_tree(),prefix+"fechamento mantém o bloqueio durante o fade")
	touch_at(31,lay.stick,true)
	drag_to(31,lay.stick+Vector2(40,0))
	check(touch.axis==Vector2.ZERO and touch.move_id==-1,prefix+"dedo iniciado durante o fechamento não arma movimento")
	backdrop_fills(menu,width,prefix+"fechamento")
	await wait_hidden(menu)
	check(vale.world_hud.is_visible_in_tree() and not touch.blocked and not hero.frozen,prefix+"fechamento completo restaura controles e movimento")
	check(not vale.info.visible and vale.hud_panels[vale.status].is_visible_in_tree(),prefix+"restauração conserva os estados individuais do HUD")
	drag_to(11,lay.stick+Vector2(40,0))
	drag_to(31,lay.stick+Vector2(40,0))
	check(touch.axis==Vector2.ZERO and not touch.running,prefix+"arrastar dedos antigos após fechar não retoma o gesto")
	touch_at(11,lay.stick,false)
	touch_at(12,lay.run,false)
	touch_at(31,lay.stick,false)
	touch_at(41,lay.stick,true)
	drag_to(41,lay.stick+Vector2(32,0))
	position_before=hero.position
	hero._physics_process(0.1)
	check(touch.axis.x>0.5 and hero.position.x>position_before.x,prefix+"um gesto novo volta a mover o jogador")
	touch_at(41,lay.stick,false)
	touch_at(42,lay.act,true)
	touch_at(42,lay.act,false)
	check(camps.performed==performed_before+1,prefix+"ação volta a responder após fechar")
	# Reabrir cancela o fechamento pendente do Kit, sem liberar o mundo.
	menu.toggle(true)
	menu.toggle(false)
	menu.toggle(true)
	await create_timer(0.2).timeout
	check(menu.visible and touch.blocked and not vale.world_hud.is_visible_in_tree(),prefix+"reabertura durante fade mantém um único estado modal")
	backdrop_fills(menu,width,prefix+"menu reaberto")
	var resized_width: int=780 if width==640 else 640
	root.size=Vector2i(resized_width,360)
	await process_frame
	backdrop_fills(menu,resized_width,prefix+"viewport redimensionado com menu aberto")
	check(menu.size.is_equal_approx(Vector2(640,360)) and is_equal_approx(menu.position.x,(resized_width-640)*0.5),prefix+"redimensionar preserva o painel de 640 e sua centralização")
	root.size=Vector2i(width,360)
	await process_frame
	# Fechar também precisa preservar os outros donos do bloqueio.
	vale.smoke=true
	camps.working=true
	menu.toggle(false)
	check(hero.frozen,prefix+"fechar não destrava uma obra em curso")
	camps.working=false
	hero.frozen=false
	menu.toggle(true)
	camps.sleeping=true
	menu.toggle(false)
	check(hero.frozen and touch.blocked and not vale.world_hud.is_visible_in_tree(),prefix+"sono mantém bloqueio e apresentação ao fechar")
	camps.sleeping=false
	hero.frozen=false
	vale._sync_world_modal()
	menu.toggle(true)
	vale.cutscene=TestCutscene.new()
	vale.add_child(vale.cutscene)
	hero.cinematic=true
	menu.toggle(false)
	check(hero.frozen and touch.blocked and not vale.world_hud.is_visible_in_tree(),prefix+"cinemática mantém bloqueio e apresentação ao fechar")
	vale.cutscene.running=false
	hero.cinematic=false
	hero.frozen=false
	vale._sync_world_modal()
	check(not touch.blocked and vale.world_hud.is_visible_in_tree(),prefix+"fim dos bloqueios externos devolve o HUD")
	# O botão real continua no painel e acessível nas duas larguras.
	menu.toggle(true)
	await process_frame
	var close: Button=menu.tabs.get_child(menu.tabs.get_child_count()-1)
	click_at(close.get_global_rect().get_center())
	check(not menu.visible and not touch.blocked,prefix+"botão Fechar recebe o clique e restaura o mundo")
	vale.queue_free()
	await process_frame
	await process_frame

func _init() -> void:
	await process_frame
	for width in [640,780]:
		await run_width(width)
	print("PF37_MODAL_UI "+JSON.stringify({"checks":checks,"failures":failures.size()}))
	if failures.is_empty():
		print("PF37_MODAL_UI_OK")
	quit(0 if failures.is_empty() else 1)
