extends RefCounted
## Piloto B: acostamentos organicos nas vias de terra do povoado.
## A arte PixelLab ja existente e aplicada somente aos ultimos pixels
## da borda de caminho. Malha de passos, portoes e save nao mudam.
const Art=preload("res://scripts/art.gd")
const Quintais=preload("res://scripts/world/quintais.gd")
const Quadra=preload("res://scripts/world/quadra_vila.gd")
const T:=16
const X0:=40
const X1:=79
const Y0:=8
const Y1:=24

static func rua(lay:Object,c:Vector2i)->bool:
	if c.x<X0 or c.x>=X1 or c.y<Y0 or c.y>=Y1:
		return false
	if lay.terreno(c)!="p" or c in Quadra.ACESSO_LOJA:
		return false
	# Praca de pedra e patios de servico possuem acabamento proprio.
	if lay.material_terreno(c)!="caminho" or not Quintais.piso(c).is_empty():
		return false
	return true

static func gramado(lay:Object,c:Vector2i)->bool:
	return c not in Quadra.ACESSO_LOJA and lay.terreno(c)=="g" and Quintais.piso(c).is_empty()

static func beiradas(lay:Object,c:Vector2i)->int:
	if not rua(lay,c):
		return 0
	var m:=0
	if gramado(lay,c+Vector2i.UP): m|=1
	if gramado(lay,c+Vector2i.RIGHT): m|=2
	if gramado(lay,c+Vector2i.DOWN): m|=4
	if gramado(lay,c+Vector2i.LEFT): m|=8
	return m

static func margem(m:int,xx:int,yy:int,g:int)->bool:
	# Maximo 3 px da borda, sem fechar o centro transitavel do tile.
	var t:=1+(g%3)
	return ((m&1)!=0 and yy<t) or ((m&2)!=0 and xx>=T-t) or ((m&4)!=0 and yy>=T-t) or ((m&8)!=0 and xx<t)

static func _grao(x:int,y:int)->int:
	var h:int=(x*374761393+y*668265263+31*1013904223)&0x7fffffff
	h=((h^(h>>13))*1274126177)&0x7fffffff
	return (h^(h>>16))&0x7fffffff

static func compor(lay:Object,base:Image)->int:
	if lay.w<80 or lay.h<26:
		return 0
	var fonte:Texture2D=Art.tex("terrain/grass_dirt/llll")
	if fonte==null:
		return 0
	var grama:Image=fonte.get_image()
	var alterados:=0
	for y in range(Y0,Y1):
		for x in range(X0,X1):
			var c:=Vector2i(x,y)
			var m:=beiradas(lay,c)
			if m==0:
				continue
			for yy in T:
				for xx in T:
					# Perturbacao controlada da borda, nao uma tinta aleatoria.
					var g:=_grao(x*7+xx,y*11+yy)
					if not margem(m,xx,yy,g):
						continue
					var p:=Vector2i(x*T+xx,y*T+yy)
					var cor:Color=grama.get_pixel((x+xx)%T,(y+yy)%T)
					if cor.a<0.99:
						continue
					base.set_pixelv(p,cor)
					alterados+=1
	return alterados
