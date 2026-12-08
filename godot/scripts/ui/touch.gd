extends CanvasLayer
## Controles táteis: direcional flutuante à esquerda, botão de ação (A) e trocar ferramenta (B) à direita. Também aceita mouse (touch emulado) para testes.
signal agir
signal trocar
var vetor: Vector2 = Vector2.ZERO
var _dedo: int = -1
var _origem: Vector2 = Vector2.ZERO
var _atual: Vector2 = Vector2.ZERO
var ctl: Control
const RAIO: float = 26.0
var rect_a: Rect2
var rect_b: Rect2
var _fonte: Font

func iniciar(f: Font) -> void:
	layer = 9
	_fonte = f
	ctl = Control.new()
	ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ctl)
	ctl.draw.connect(_desenha)
	ctl.resized.connect(ctl.queue_redraw)

func _layout() -> void:
	var vp: Vector2 = ctl.size
	rect_a = Rect2(vp.x - 62, vp.y - 62, 44, 44)
	rect_b = Rect2(vp.x - 100, vp.y - 36, 30, 30)

func _desenha() -> void:
	_layout()
	var base: Color = Color(0.2, 0.12, 0.07, 0.45)
	var aro: Color = Color(0.98, 0.93, 0.78, 0.8)
	var c: Vector2 = _origem if _dedo != -1 else Vector2(52, ctl.size.y - 56)
	ctl.draw_circle(c, RAIO, base)
	ctl.draw_arc(c, RAIO, 0, TAU, 32, aro, 1.0)
	ctl.draw_circle(c + vetor * (RAIO * 0.6), 8.0, Color(0.98, 0.93, 0.78, 0.7))
	for pr in [[rect_a, "A"], [rect_b, "B"]]:
		var r: Rect2 = pr[0]
		var cc: Vector2 = r.get_center()
		ctl.draw_circle(cc, r.size.x * 0.5, base)
		ctl.draw_arc(cc, r.size.x * 0.5, 0, TAU, 24, aro, 1.0)
		ctl.draw_string(_fonte, cc + Vector2(-3, 4), pr[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, aro)

func _input(e: InputEvent) -> void:
	_layout()
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		var p: Vector2 = e.position
		var pressed: bool = e.pressed
		var idx: int = e.index if e is InputEventScreenTouch else 0
		if pressed:
			if rect_a.grow(6).has_point(p):
				agir.emit()
				get_viewport().set_input_as_handled()
			elif rect_b.grow(6).has_point(p):
				trocar.emit()
				get_viewport().set_input_as_handled()
			elif p.x < ctl.size.x * 0.42 and _dedo == -1:
				_dedo = idx
				_origem = p
				_atual = p
		elif idx == _dedo:
			_dedo = -1
			vetor = Vector2.ZERO
			ctl.queue_redraw()
	elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and _dedo != -1:
		var idx2: int = e.index if e is InputEventScreenDrag else 0
		if idx2 == _dedo:
			_atual = e.position
			var d: Vector2 = _atual - _origem
			vetor = (d / RAIO).limit_length(1.0) if d.length() > 4.0 else Vector2.ZERO
			ctl.queue_redraw()
