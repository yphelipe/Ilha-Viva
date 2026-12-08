extends Button
## Slot de inventario: desenho em Estilo.desenha_slot; comportamento de Button (disabled/pressed/toque).
const Estilo = preload("res://scripts/ui/estilo.gd")
var fonte: Font
var dados: Dictionary = {}
var _hover: bool = false

func _init() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	for e in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(e, StyleBoxEmpty.new())
	mouse_entered.connect(func() -> void: _hover = true; queue_redraw())
	mouse_exited.connect(func() -> void: _hover = false; queue_redraw())

func mostrar(d: Dictionary) -> void:
	dados = d
	queue_redraw()

func _draw() -> void:
	var d: Dictionary = dados.duplicate()
	d["desab"] = disabled and not bool(d.get("vazio", false))
	d["hover"] = _hover
	Estilo.desenha_slot(self, fonte, Rect2(Vector2.ZERO, size), d)
