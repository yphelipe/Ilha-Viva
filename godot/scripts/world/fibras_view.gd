extends RefCounted
const Art=preload("res://scripts/art.gd")
var tabuleiro:Sprite2D
var guarda:Sprite2D

func ponte(mundo:Node2D):
	var tx:Texture2D=Art.tex("sprites/ponte_enseada_fibras")
	# Uma telha de apoio de cada lado. O peitoril do sul cobre os pés
	# quando se caminha junto à borda. O piso não participa do Y-sort.
	for frente in [false,true]:
		var sp:=Sprite2D.new()
		sp.texture=tx
		sp.centered=false
		sp.region_enabled=true
		sp.region_rect=Rect2(0,40,126,16) if frente else Rect2(0,0,126,40)
		sp.position=Vector2(91*16+1,41*16-9+(40 if frente else 0))
		sp.z_index=1 if frente else -1
		mundo.add_child(sp)
		if frente: guarda=sp
		else: tabuleiro=sp

func atualizar(s:Object,exterior:bool):
	guarda.visible=exterior
	tabuleiro.visible=exterior
