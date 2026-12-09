extends CanvasLayer
## Chuva e neve desenhadas em pixels (tratamento do motor): gotas de 1x4 px inclinadas e flocos de 1-2 px com balanço. Acima da gradação, abaixo do HUD.
var modo: String = ""          # "" | "chuva" | "neve"
var _t: float = 0.0
var _no: Node2D
var mascara: Rect2 = Rect2()   # MM15-A: area coberta (tela) onde nao cai chuva/neve: o interior continuo tem teto

func _init() -> void:
	layer = 6
	_no = Node2D.new()
	_no.draw.connect(_desenha)
	add_child(_no)
	set_process(true)

func definir(m: String) -> void:
	modo = m if m in ["chuva", "neve"] else ""
	_no.visible = modo != ""

func _process(dt: float) -> void:
	if modo != "":
		_t += dt
		_no.queue_redraw()

func _desenha() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if modo == "chuva":
		for i in range(240):
			var x0: float = fposmod(float(i * 97 % 1013) / 1013.0 * (vp.x + 80.0) - 40.0, vp.x + 80.0)
			var v: float = 230.0 + float(i % 7) * 18.0
			var y: float = fposmod(float(i * 53 % 571) + _t * v, vp.y + 8.0) - 4.0
			var x: float = x0 - (y * 0.18)
			if mascara.has_point(Vector2(x, y)) or mascara.has_point(Vector2(x - 2.0, y + 6.0)):
				continue
			_no.draw_line(Vector2(round(x), round(y)), Vector2(round(x) - 2.0, round(y) + 6.0), Color(0.82, 0.91, 1.0, 0.7), 1.0)
	elif modo == "neve":
		for i in range(90):
			var v: float = 16.0 + float(i % 5) * 5.0
			var y: float = fposmod(float(i * 61 % 523) + _t * v, vp.y + 4.0) - 2.0
			var x: float = fposmod(float(i * 89 % 997) / 997.0 * vp.x + sin(_t * 0.8 + float(i)) * 6.0, vp.x)
			var s: float = 2.0 if i % 4 == 0 else 1.0
			if mascara.has_point(Vector2(x, y)):
				continue
			_no.draw_rect(Rect2(round(x), round(y), s, s), Color(1, 1, 1, 0.85))
