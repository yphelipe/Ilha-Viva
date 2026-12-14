extends RefCounted
## Os bancos estão nas ilhas do layout. Raízes nascem na água e não
## ocupam a largura da passarela. Todos os apoios são medidos pelo pé.
const Art=preload("res://scripts/art.gd")
const N=preload("res://scripts/sim/rotas_natureza.gd")
var plantas:Array[Sprite2D]=[]
var bancos:Array[Sprite2D]=[]
var copas:Array[Sprite2D]=[]
var caranguejo:Sprite2D
var tempo:=0.0

static func plantar(pai:Node2D,id:String,x:int,y:int)->Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/oficio_mangue_"+id)
	sp.centered=false
	sp.offset=Vector2(-sp.texture.get_width()/2,-sp.texture.get_height())
	sp.position=Vector2(x,y)
	if id in ["rizofora","toiceira","chama","pontal"]:
		var sombra:=preload("res://scripts/world/sombra.gd").new(sp.texture.get_width()*0.46,3,0.34)
		sombra.position.y=-2
		sp.add_child(sombra)
	pai.add_child(sp)
	return sp

func montar(w:Object):
	var chao:Node2D=w.terreno
	var mundo:Node2D=w.mundo
	# Tabuleiro com encontros apoiados em terra nas duas pontas.
	for pos in [Vector2i(18,56),Vector2i(8,60)]:
		var piso:=plantar(chao,"passarela",pos.x*16,pos.y*16+8)
		piso.offset=Vector2(-26,-12)
		piso.rotation=PI/2
		var bordo:=plantar(chao,"passarela",pos.x*16+11,pos.y*16+8)
		bordo.offset=piso.offset
		bordo.rotation=PI/2
	plantar(chao,"passarela",17*16+8,58*16)
	plantar(chao,"passarela",11*16+8,58*16)
	for xy in [Vector2i(270,897),Vector2i(188,923),Vector2i(149,969)]:
		plantar(mundo,"pontal",xy.x,xy.y)
	for xy in [Vector2i(80,935),Vector2i(192,989),Vector2i(61,1069),Vector2i(192,894),Vector2i(259,963)]:
		copas.append(plantar(mundo,"rizofora",xy.x,xy.y))
	for xy in [Vector2i(47,978),Vector2i(153,891),Vector2i(167,1052),Vector2i(219,960)]:
		copas.append(plantar(mundo,"toiceira",xy.x,xy.y))
	for c in N.RAMOS:
		bancos.append(plantar(chao,"lodo",c.x*16+8,c.y*16+18))
		var broto:=plantar(mundo,"suculenta",c.x*16+8,c.y*16+12)
		broto.region_enabled=true
		broto.region_rect=Rect2(0,0,18,16)
		broto.offset.y=-16
		plantas.append(broto)
	caranguejo=plantar(mundo,"chama",78,995)

func atualizar(s:Object,delta:float):
	if not is_instance_valid(caranguejo): return
	var cheia:bool=s.Mares.alta(s)
	for i in plantas.size():
		plantas[i].visible=not cheia and N.livre(s,i)
		bancos[i].visible=not cheia
	for copa in copas:
		var d:Vector2=copa.position-s.pos
		copa.modulate.a=0.35 if d.y>=0 and d.y<copa.texture.get_height() and absf(d.x)<28 else 1.0
	# O chama-maré sai da toca na vazante. Aproximação interrompe
	# a busca lateral e o faz recuar para o abrigo das raízes.
	tempo=fmod(tempo+delta,9.0)
	var passo:=clampf((tempo-1.0)/2.0,0,1)-clampf((tempo-5.0)/2.0,0,1)
	var fuga:bool=s.pos.distance_to(Vector2(94,996))<40
	var alvo:=Vector2(65 if fuga or cheia else 84+passo*33,1002 if cheia else 996)
	var x:=caranguejo.position.x
	caranguejo.position=caranguejo.position.move_toward(alvo,delta*(46.0 if fuga else 21.0))
	if x!=caranguejo.position.x: caranguejo.flip_h=x>caranguejo.position.x
	caranguejo.visible=not cheia and s.minute<1200
