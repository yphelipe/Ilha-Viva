extends Control
## Medidor funcional de necessidades/obras. Sem novo asset ilustrativo.
var title: String=""
var value: float=0.0
var good_high: bool=true
var progress_mode: bool=false

func _draw() -> void:
	var Kit=preload("res://scripts/ui_kit.gd")
	var f: Font=ThemeDB.fallback_font
	var v: float=clampf(value,0.0,1.0)
	draw_string(f,Vector2(2,13),title,HORIZONTAL_ALIGNMENT_LEFT,maxf(1,size.x-48),12,Kit.CREAM)
	draw_string(f,Vector2(size.x-44,13),"%d%%" % roundi(v*100.0),HORIZONTAL_ALIGNMENT_RIGHT,42,12,Kit.GOLD)
	var r: Rect2=Rect2(1,19,maxf(1,size.x-2),14)
	draw_rect(r,Color("#191710"),true)
	var q: float=v if good_high else 1.0-v
	var col: Color=Color("#c8a150") if progress_mode else (Kit.GOOD if q>=0.55 else (Kit.WARN if q>=0.3 else Kit.BAD))
	var inner: Rect2=r.grow(-2)
	var fill: float=floorf(inner.size.x*v)
	if fill>0.0:
		draw_rect(Rect2(inner.position,Vector2(fill,inner.size.y)),col.darkened(0.22),true)
		draw_rect(Rect2(inner.position,Vector2(fill,inner.size.y-3)),col,true)
		draw_rect(Rect2(inner.position,Vector2(fill,2)),col.lightened(0.22),true)
	draw_rect(r,Color("#b18a50"),false,1.0)
	for i in range(1,4):
		var x: float=roundf(r.position.x+r.size.x*float(i)/4.0)
		draw_line(Vector2(x,r.end.y-3),Vector2(x,r.end.y),Color("#e2c18a"),1.0)
