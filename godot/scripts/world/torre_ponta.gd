extends RefCounted
## Câmara da lanterna. A planta e a linha da soleira vêm da mesma malha
## usada para andar. O contorno facetado deixa a lente no eixo da torre.
const Art = preload("res://scripts/art.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const T := 16

static func _imagem(peca:String) -> Image:
	var i := Art.tex("sprites/torre_"+peca+"_1712").get_image()
	if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8)
	return i

static func sala(sd: Dictionary) -> Image:
	var im := Image.create(int(sd.w)*T,int(sd.h)*T,false,Image.FORMAT_RGBA8)
	var parede := _imagem("parede")
	var piso := _imagem("piso")
	im.blend_rect(parede,Rect2i(0,0,128,48),Vector2i(24,0))
	for j in range(3,sd.h):
		for i in range(1,sd.w-1):
			if sd.rows[j][i] != "f": continue
			var canto := Vector2i(i,j)*T
			im.blit_rect(piso,Rect2i(i%4*T,j%4*T,T,T),canto)
			# A mesma viga da janela arremata o recorte do casco e os
			# dois lados do batente. Não há degrau invisível na saída.
			if sd.rows[j][i-1] == "#":
				im.blend_rect(parede,Rect2i(0,8,9,T),canto-Vector2i(9,0))
			if sd.rows[j][i+1] == "#":
				im.blend_rect(parede,Rect2i(119,8,9,T),canto+Vector2i(T,0))
			if j>3 and sd.rows[j-1][i] == "#":
				im.blend_rect(parede,Rect2i(12,39,T,9),canto-Vector2i(0,9))
			if j<sd.h-1 and sd.rows[j+1][i] == "#":
				im.blend_rect(parede,Rect2i(12,0,T,6),canto+Vector2i(0,T))
	return im

static func instalar(mundo:Node2D) -> Array:
	var pecas := []
	for dados in [["lente",88,64], ["cartas",32,96]]:
		var sp := Sprite2D.new()
		sp.name = dados[0]
		sp.texture = Art.tex("sprites/torre_"+dados[0]+"_1712")
		sp.position = Vector2(dados[1],dados[2])
		sp.centered = false
		sp.offset = Vector2(-sp.texture.get_width()/2,-sp.texture.get_height())
		var sombra := Sombra.new(sp.texture.get_width()*0.43,3,0.29)
		sombra.position.y = -2
		sp.add_child(sombra)
		mundo.add_child(sp)
		pecas.append(sp)
	return pecas
