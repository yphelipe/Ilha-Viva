extends Node2D
## Sombra suave elíptica (iluminação, não é arte): desenhada sob objetos/personagens, atrás do dono.
var rx: float = 10.0
var ry: float = 4.0
var alfa: float = 0.2
var unida:=false
var _malha:ArrayMesh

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
	var pts2: PackedVector2Array = PackedVector2Array()
	for i in range(24):
		var t2: float = TAU * float(i) / 24.0
		pts2.append(Vector2(cos(t2) * (rx - 3), sin(t2) * (ry - 1.5)).round())
	var cor:=Color(0.05,0.08,0.12,alfa)
	if unida:
		# Os dois contornos mantêm a sobreposição e a ordem no pé da planta.
		# Uma única submissão. Não fundir sombras de objetos com Y distinto.
		var fora:=Geometry2D.triangulate_polygon(pts)
		var dentro:=Geometry2D.triangulate_polygon(pts2)
		if not fora.is_empty() and not dentro.is_empty():
			var dados:=[]
			dados.resize(Mesh.ARRAY_MAX)
			for j in dentro: fora.append(pts.size()+j)
			dados[Mesh.ARRAY_INDEX]=fora
			dados[Mesh.ARRAY_VERTEX]=pts+pts2
			_malha=ArrayMesh.new()
			_malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,dados)
			draw_mesh(_malha,null,Transform2D.IDENTITY,cor)
			return
	draw_colored_polygon(pts,cor)
	draw_colored_polygon(pts2,cor)
