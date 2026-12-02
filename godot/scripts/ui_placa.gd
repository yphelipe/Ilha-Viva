extends Control
## M13 placa de madeira do título (código, sem arte nova): tábua com veios, pregos, cordas e leve balanço no vento; o texto fica gravado em dourado.
var title: String="ILHA VIVA"
var subtitle: String=""
var t: float=0.0
var reduce: bool=false

func _ready() -> void:
	custom_minimum_size=Vector2(440,118)
	pivot_offset=Vector2(custom_minimum_size.x*0.5,0)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	reduce=preload("res://scripts/ui_kit.gd").ambiente_reduce()

func _process(delta: float) -> void:
	if reduce:
		return
	t+=delta
	rotation=deg_to_rad(0.7*sin(t*0.9)+0.25*sin(t*2.3))
	queue_redraw()

func _draw() -> void:
	var Kit=preload("res://scripts/ui_kit.gd")
	var w: float=size.x
	var h: float=size.y
	var bx: float=18.0
	# ropes
	draw_line(Vector2(w*0.18,0),Vector2(w*0.18,22),Color("#8a7248"),3.0)
	draw_line(Vector2(w*0.82,0),Vector2(w*0.82,22),Color("#8a7248"),3.0)
	var board: Rect2=Rect2(Vector2(bx,22),Vector2(w-bx*2.0,h-32.0))
	draw_rect(Rect2(board.position+Vector2(3,4),board.size),Color(0,0,0,0.35),true)       # shadow
	draw_rect(board,Color("#5b3f25"),true)
	for i in range(6):                                                                         # planks
		var y: float=board.position.y+float(i)*board.size.y/6.0
		draw_rect(Rect2(board.position.x,y,board.size.x,board.size.y/6.0-1.0),Color("#6b4a2c") if i%2==0 else Color("#614327"),true)
		for g in range(7):                                                                     # grain
			var gx: float=board.position.x+10.0+fposmod(float(g)*71.0+float(i)*37.0,board.size.x-30.0)
			draw_line(Vector2(gx,y+4.0),Vector2(gx+26.0,y+4.0+fposmod(float(g*i),3.0)),Color(0.25,0.16,0.08,0.45),1.0)
	draw_rect(board,Kit.GOLD,false,2.0)
	for nx in [board.position.x+8.0,board.end.x-8.0]:
		for ny in [board.position.y+8.0,board.end.y-8.0]:
			draw_circle(Vector2(nx,ny),2.5,Color("#2a1f14"))
			draw_circle(Vector2(nx-0.8,ny-0.8),1.0,Color("#b9a27a"))
	var f: Font=ThemeDB.fallback_font
	var fs: int=50
	var tw: float=f.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var pos: Vector2=Vector2((w-tw)*0.5,board.position.y+board.size.y*0.55)
	draw_string(f,pos+Vector2(2,3),title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(0.12,0.07,0.03,0.8))
	draw_string(f,pos,title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("#f6dc9a"))
	draw_string(f,pos+Vector2(0,-1),title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(1,1,0.85,0.18))
	if subtitle!="":
		var sw: float=f.get_string_size(subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
		draw_string(f,Vector2((w-sw)*0.5,board.end.y-9.0),subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#e8d6a8"))
