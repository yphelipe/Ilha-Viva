extends RefCounted
const Art=preload("res://scripts/art.gd")
# O caminho sai pelo vão ao norte da oficina e pega o leito da estrada.
const RUMO=[Vector2i(62,11),Vector2i(65,11),Vector2i(68,11),Vector2i(69,10),
	Vector2i(73,10),Vector2i(74,11),Vector2i(74,13),Vector2i(75,14),
	Vector2i(75,17),Vector2i(76,19),Vector2i(79,19),Vector2i(82,19),
	Vector2i(85,18),Vector2i(88,19),Vector2i(90,21),Vector2i(90,23),
	Vector2i(91,25),Vector2i(92,26),Vector2i(93,27)]

static func trilha(base:Image,terra:Image):
	var areia:=Art.tex("terrain/coral_mm60/llll").get_image()
	var ruido:=FastNoiseLite.new()
	ruido.seed=344
	ruido.frequency=0.089
	# Recorta os dois materiais uma vez, na textura estática, sem nós por tile.
	for i in range(1,RUMO.size()):
		var a:Vector2i=RUMO[i-1]*16+Vector2i(8,8)
		var b:Vector2i=RUMO[i]*16+Vector2i(8,8)
		for y in range(mini(a.y,b.y)-14,mini(445,maxi(a.y,b.y)+15)):
			for x in range(a.x-14,b.x+15):
				var p:=Vector2(x,y)
				var d:=p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
				if d>14: continue
				var grano:=ruido.get_noise_2d(x,y)
				var peso:=clampf((9.0+grano*7.0-d)*0.27,0,1)
				if peso<=0: continue
				var arena:=clampf((x-1050.0)/530.0+grano*0.5,0.08,0.86)
				var tono:=terra.get_pixel(x%16,y%16).lerp(areia.get_pixel(x%16,y%16),arena)
				base.set_pixel(x,y,base.get_pixel(x,y).lerp(tono,peso))
	# Touceiras nas bordas já ocupadas. Juncos exclusivamente junto à água.
	for detalhe in [["graminea_duna_mm60",74,16],["pedra_c",80,21],
			["graminea_duna_mm60",86,22],["pedra_c",93,22],
			["graminea_duna_mm60",90,26],["junco_b",91,28],["junco_b",95,27]]:
		var img:=Art.tex("sprites/"+detalhe[0]).get_image()
		var pe:=Vector2i(detalhe[1],detalhe[2])*16+Vector2i(8,12)
		base.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),pe-Vector2i(img.get_width()/2,img.get_height()))

static func peca(no:Node2D,id:String,x:int,y:int):
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+id)
	sp.centered=false
	sp.position=Vector2(x,y)
	no.add_child(sp)

static func montar(no:Node2D,loc:String):
	if loc=="teo":
		peca(no,"vigia_pescadores",88,5)
		peca(no,"carta_pescadores",46,70)
		peca(no,"banco_pescadores",50,91)
	else:
		peca(no,"malha_pendente_mm48",22,34)
		peca(no,"cofo_redes_mm48",18,53)
		peca(no,"remendo_pescadores",67,77)
		peca(no,"boias_pescadores",83,14)
