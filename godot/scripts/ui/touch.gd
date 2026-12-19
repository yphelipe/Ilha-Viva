extends CanvasLayer
## Controles táteis: direcional flutuante à esquerda, botão de ação (A) e trocar ferramenta (B) à direita. Também aceita mouse (touch emulado) para testes.
const Estilo = preload("res://scripts/ui/estilo.gd")
## O relógio reserva a mesma coluna que recebe os toques. Nunca separar o
## tamanho desenhado do alvo tátil, inclusive na tela expandida do Android.
const MARGEM := 4
const INTERVALO := 2
const ATALHO := Vector2(32, 20)
const COLUNA := MARGEM + ATALHO.x + INTERVALO
const ALTURA := 2 * ATALHO.y + INTERVALO
signal entrada_limpa
signal agir
signal trocar
signal selecionar(i: int)
signal menu
signal mapa
var seletor_slot: Callable
var toque_minimapa: Callable
signal fim_mira
var toque_solo: Callable
var dentro_da_mira: Callable
var _alvo_solo := Callable()
var _dedo_solo: int = -99
var _inicio_solo := Vector2.ZERO
var ativo: bool = true
var _pressoes: Dictionary = {}
const MOUSE_ID: int = -2
var vetor: Vector2 = Vector2.ZERO
var segurando_a: bool = false              # A mantido pressionado (duelo da linha de pesca)
var _idx_a: int = -99
var _dedo: int = -1
var _origem: Vector2 = Vector2.ZERO
var _atual: Vector2 = Vector2.ZERO
var ctl: Control
const RAIO: float = 26.0
var rect_a: Rect2
var rect_b: Rect2
var rect_menu: Rect2
var rect_mapa: Rect2
var _fonte: Font

func iniciar(f: Font) -> void:
	layer = 9
	_fonte = f
	ctl = Control.new()
	ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ctl)
	ctl.draw.connect(_desenha)
	ctl.resized.connect(ctl.queue_redraw)

func _layout() -> void:
	var vp: Vector2 = ctl.size
	rect_a = Rect2(vp.x - 62, vp.y - 62, 44, 44)
	rect_b = Rect2(vp.x - 100, vp.y - 36, 30, 30)
	rect_menu = Rect2(Vector2(vp.x - MARGEM - ATALHO.x, MARGEM), ATALHO)
	rect_mapa = Rect2(Vector2(rect_menu.position.x, rect_menu.end.y + INTERVALO), ATALHO)

## A origem do arrasto é registrada ao pressionar. O disco só se
## desloca depois que o toque curto deixar de apontar uma ação.
func centro_direcional() -> Vector2:
	if _dedo == -1 or (_dedo == _dedo_solo and _alvo_solo.is_valid()):
		return Vector2(52, ctl.size.y - 56)
	return _origem

func _desenha() -> void:
	_layout()
	var base: Color = Color(0.2, 0.12, 0.07, 0.45)
	var aro: Color = Color(0.98, 0.93, 0.78, 0.8)
	var c := centro_direcional()
	ctl.draw_circle(c, RAIO, base)
	ctl.draw_arc(c, RAIO, 0, TAU, 32, aro, 1.0)
	ctl.draw_circle(c + vetor * (RAIO * 0.6), 8.0, Color(0.98, 0.93, 0.78, 0.7))
	Estilo.desenha_slot(ctl, _fonte, rect_menu, {"sigla":"Menu"})
	Estilo.desenha_slot(ctl, _fonte, rect_mapa, {"sigla":"Mapa"})
	for pr in [[rect_a, "A"], [rect_b, "B"]]:
		var r: Rect2 = pr[0]
		var cc: Vector2 = r.get_center()
		ctl.draw_circle(cc, r.size.x * 0.5, base)
		ctl.draw_arc(cc, r.size.x * 0.5, 0, TAU, 24, aro, 1.0)
		ctl.draw_string(_fonte, cc + Vector2(-3, 4), pr[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, aro)

## O mesmo dedo não pode disparar dois comandos, nem botão e joystick.
func limpar_entrada() -> void:
	entrada_limpa.emit()
	_pressoes.clear()
	_alvo_solo = Callable()
	fim_mira.emit()
	_dedo_solo = -99
	_idx_a = -99
	segurando_a = false
	_dedo = -1
	vetor = Vector2.ZERO
	if is_instance_valid(ctl):
		ctl.queue_redraw()

func definir_ativo(valor: bool) -> void:
	ativo = valor
	limpar_entrada()
	set_process_input(valor)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		limpar_entrada()

## A tolerância ao tremor do dedo nunca deve alcançar o canteiro vizinho.
func _mantem_alvo(p: Vector2) -> bool:
	return p.distance_to(_inicio_solo) <= 4.0 and (not dentro_da_mira.is_valid() or dentro_da_mira.call(p))

func _input(e: InputEvent) -> void:
	if not ativo or not is_instance_valid(ctl):
		return
	_layout()
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.button_index != MOUSE_BUTTON_LEFT:
			return
		var p: Vector2 = e.position
		var idx: int = e.index if e is InputEventScreenTouch else MOUSE_ID
		if not e.pressed or e.canceled:
			var conhecido: bool = _pressoes.has(idx)
			_pressoes.erase(idx)
			if idx == _idx_a:
				_idx_a = -99
				segurando_a = false
			if idx == _dedo:
				_dedo = -1
				vetor = Vector2.ZERO
				ctl.queue_redraw()
			if idx == _dedo_solo:
				var usar := _alvo_solo
				var confirma: bool = not e.canceled and usar.is_valid() and _mantem_alvo(p)
				_dedo_solo = -99
				_alvo_solo = Callable()
				fim_mira.emit()
				if confirma:
					usar.call()
			if conhecido:
				get_viewport().set_input_as_handled()
			return
		if _pressoes.has(idx):
			get_viewport().set_input_as_handled()
			return
		if _dedo_solo != -99:
			_alvo_solo = Callable()
			fim_mira.emit()
		var slot: int = int(seletor_slot.call(p)) if seletor_slot.is_valid() else -1
		if slot >= 0:
			_pressoes[idx] = true
			selecionar.emit(slot)
		elif rect_a.has_point(p):
			_pressoes[idx] = true
			# Um único dedo possui A até soltar/cancelar. O segundo é consumido,
			# mas não rouba a pressão da pesca nem emite uma segunda ação.
			if _idx_a == -99:
				_idx_a = idx
				segurando_a = true
				agir.emit()
		elif rect_b.has_point(p):
			_pressoes[idx] = true
			trocar.emit()
		elif rect_mapa.has_point(p) or (toque_minimapa.is_valid() and toque_minimapa.call(p)):
			_pressoes[idx] = true
			mapa.emit()
		elif rect_menu.has_point(p):
			_pressoes[idx] = true
			menu.emit()
		else:
			# O toque curto só se confirma ao soltar. À esquerda o mesmo
			# gesto pode virar caminhada desde o primeiro arrasto.
			var direcional := p.x < ctl.size.x * 0.42 and _dedo == -1
			if toque_solo.is_valid() and _pressoes.is_empty() and p.distance_to(Vector2(52, ctl.size.y - 56)) > RAIO:
				_alvo_solo = toque_solo.call(p)
				if _alvo_solo.is_valid():
					_dedo_solo = idx
					_inicio_solo = p
			if direcional:
				_dedo = idx
				_origem = p
				_atual = p
				vetor = Vector2.ZERO
				ctl.queue_redraw()
			elif idx != _dedo_solo:
				return
			_pressoes[idx] = true
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var idx2: int = e.index if e is InputEventScreenDrag else MOUSE_ID
		if idx2 == _dedo_solo and _alvo_solo.is_valid() and not _mantem_alvo(e.position):
			_alvo_solo = Callable()
			fim_mira.emit()
		if idx2 == _dedo:
			_atual = e.position
			var d: Vector2 = _atual - _origem
			vetor = (d / RAIO).limit_length(1.0) if d.length() > 4.0 else Vector2.ZERO
			ctl.queue_redraw()
			get_viewport().set_input_as_handled()
