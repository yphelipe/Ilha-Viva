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

## Terra compactada pelas cargas, com a curva gasta na saída da oficina.
## Só controla a cobertura do atlas de serviço sobre a rua já assada.
static func carga(tile:Image,v:Vector2i,ruido:FastNoiseLite)->Image:
	var im:Image=tile.duplicate()
	for y in T:
		for x in T:
			var cor:=tile.get_pixel(x,y)
			if cor.a==0: continue
			var p:=Vector2(v*T+Vector2i(x-8,y-8))
			var f:=ruido.get_noise_2dv(p)
			var g:=ruido.get_noise_2dv(p*3.1)
			var eixo:=1213.0+3.0*sin(p.y*0.09)
			var trecho:=Vector2(eixo,clampf(p.y,221,299))
			var curva:=Vector2(clampf(p.x,1164,1201),317.0+3*sin(p.x*0.16))
			var cotovelo:=Geometry2D.get_closest_point_to_segment(p,Vector2(eixo,299),Vector2(1201,317))
			var d:=minf(p.distance_to(curva),minf(p.distance_to(trecho),p.distance_to(cotovelo)))
			var borda:=d+f*8.5+g*3.5
			var peso:=1.0-smoothstep(3,17,borda)
			cor.a*=clampf((0.42+g*0.19+f*0.21)*peso,0,0.66)
			im.set_pixel(x,y,cor)
	return im
