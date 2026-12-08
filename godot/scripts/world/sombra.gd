extends Node2D
## Sombra suave elíptica (iluminação, não é arte): desenhada sob objetos/personagens, atrás do dono.
var rx: float = 10.0
var ry: float = 4.0
var alfa: float = 0.2
func _init(rx_: float = 10.0, ry_: float = 4.0, a: float = 0.2) -> void:
	rx = rx_
	ry = ry_
	alfa = a
	show_behind_parent = true
func _draw() -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i in range(24):
		var t: float = TAU * float(i) / 24.0
		pts.append(Vector2(cos(t) * rx, sin(t) * ry).round())
	draw_colored_polygon(pts, Color(0.05, 0.08, 0.12, alfa))
	var pts2: PackedVector2Array = PackedVector2Array()
	for i in range(24):
		var t2: float = TAU * float(i) / 24.0
		pts2.append(Vector2(cos(t2) * (rx - 3), sin(t2) * (ry - 1.5)).round())
	draw_colored_polygon(pts2, Color(0.05, 0.08, 0.12, alfa))
