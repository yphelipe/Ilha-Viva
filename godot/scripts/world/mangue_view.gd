extends RefCounted
## Os bancos estão nas ilhas do layout. Raízes nascem na água e não
## ocupam a largura da passarela. Todos os apoios são medidos pelo pé.
const Art=preload("res://scripts/art.gd")
const N=preload("res://scripts/sim/rotas_natureza.gd")
var plantas:Array[Sprite2D]=[]
var bancos:Array[Sprite2D]=[]
var copas:Array[Sprite2D]=[]
var rizoforas:Array[Sprite2D]=[]
var caranguejo:Sprite2D
var estacas:Array[Sprite2D]=[]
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

func encontro(chao:Node2D,x:int,y:int):
	# Fundo da estaca submerso na cheia. O topo e a cota do piso não mudam.
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/oficio_encosta_esteio")
	sp.centered=false
	sp.position=Vector2(x-4,y-22)
	sp.region_enabled=true
	sp.region_rect=Rect2(0,0,8,22)
	var sombra:=preload("res://scripts/world/sombra.gd").new(9,3,0.38)
	sombra.position=Vector2(5,21)
	sp.add_child(sombra)
	chao.add_child(sp)
	estacas.append(sp)

# Pistas de areia entre os quatro tabuleiros. Usar a máscara de terra e
# retirar a junta de relva apenas na água que toca um desembarque.
func trilha(terra:Dictionary,lay:Object,borda:Dictionary):
	for c in [Vector2i(19,52),Vector2i(19,53),Vector2i(18,53),Vector2i(17,54),
			Vector2i(15,57),Vector2i(14,57),Vector2i(14,56),Vector2i(13,56),
			Vector2i(13,57),Vector2i(12,57),Vector2i(10,57),Vector2i(10,56),
			Vector2i(9,56),Vector2i(9,57),Vector2i(8,57),Vector2i(8,58),
			Vector2i(8,61),Vector2i(7,61),Vector2i(7,62),Vector2i(6,62),Vector2i(6,61)]:
		if lay.terreno(c)!="g" or lay.bloqueada(c): continue
		terra[c]=true
		for canto in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
			borda[c+canto]=true

func montar(w:Object):
	var chao:Node2D=w.terreno
	var mundo:Node2D=w.mundo
	# Tabuleiro com encontros apoiados em terra nas duas pontas.
	for c in [Vector2i(184,928),Vector2i(280,928),Vector2i(136,993),Vector2i(295,886)]:
		var base:=preload("res://scripts/world/sombra.gd").new(27 if c.y==928 else 20,6,0.34)
		base.position=c
		chao.add_child(base)
	var curva: bool = w.sim.lay.salas.has("farol") and Art.existe("sprites/passadico_1712")
	for pos in [Vector2i(18,56),Vector2i(8,60)]:
		if curva and pos.x==8:
			continue # o passadiço sul é uma peça inteira apoiada sobre o canal
		var piso:=plantar(chao,"passarela",pos.x*16,pos.y*16+8)
		piso.offset=Vector2(-26,-12)
		piso.rotation=PI/2
		var bordo:=plantar(chao,"passarela",pos.x*16+11,pos.y*16+8)
		bordo.offset=piso.offset
		bordo.rotation=PI/2
	plantar(chao,"passarela",17*16+8,58*16)
	plantar(chao,"passarela",11*16+8,58*16)
	for c in [Vector2i(161,933),Vector2i(205,933),Vector2i(258,933),Vector2i(306,933),
			Vector2i(279,891),Vector2i(307,891),Vector2i(119,956),Vector2i(120,997),Vector2i(146,997)]:
		if curva and c.x<150:
			continue
		encontro(chao,c.x,c.y)
	for xy in [Vector2i(270,897),Vector2i(188,923),Vector2i(149,969)]:
		if curva and xy.x==149:
			continue
		plantar(mundo,"pontal",xy.x,xy.y)
	for xy in [Vector2i(80,935),Vector2i(192,989),Vector2i(61,1069),Vector2i(192,894),Vector2i(259,963)]:
		var arvore:=plantar(mundo,"rizofora",xy.x,xy.y)
		copas.append(arvore)
		if xy.y in [935,989,963]:
			rizoforas.append(arvore)
	for xy in [Vector2i(47,978),Vector2i(153,891),Vector2i(167,1052),Vector2i(219,960)]:
		copas.append(plantar(mundo,"toiceira",xy.x,xy.y))
	# Arbustos salinos na borda oposta à coleta. As raízes ficam na água,
	# as moitas só avançam na grama. A areia de chegada permanece livre.
	for c in [Vector2i(84,1017),Vector2i(319,868)]:
		var moita:=Sprite2D.new()
		moita.texture=Art.tex("sprites/moita_salina_mm48")
		moita.centered=false
		moita.position=c-Vector2i(16,28)
		moita.flip_h=c.x%2==0
		chao.add_child(moita)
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
	for e in estacas:
		e.region_rect.size.y=19 if cheia else 22
		e.get_child(0).position.y=e.region_rect.size.y-1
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
