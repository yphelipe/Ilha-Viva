extends Control
## Barra de necessidade (M11): título, valor em %, cor pelo estado (verde/âmbar/vermelho conforme bom/ruim).
var title: String=""
var value: float=0.0
var good_high: bool=true

func _draw() -> void:
	var Kit=preload("res://scripts/ui_kit.gd")
	var f: Font=ThemeDB.fallback_font
	draw_string(f,Vector2(0,11),title,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Kit.CREAM)
	draw_string(f,Vector2(size.x-36,11),"%d%%" % roundi(value*100.0),HORIZONTAL_ALIGNMENT_RIGHT,36,11,Kit.MUTED)
	var r: Rect2=Rect2(0,16,size.x,9)
	draw_rect(r,Color(0,0,0,0.45),true)
	var q: float=value if good_high else 1.0-value
	var col: Color=Kit.GOOD if q>=0.55 else (Kit.WARN if q>=0.3 else Kit.BAD)
	draw_rect(Rect2(r.position,Vector2(r.size.x*value,r.size.y)),col,true)
	draw_rect(r,Color(Kit.GOLD.r,Kit.GOLD.g,Kit.GOLD.b,0.6),false,1.0)
