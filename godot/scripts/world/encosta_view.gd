extends RefCounted
## Uma camada por estado. O relógio e a mochila vivem apenas na simulação.
const Art=preload("res://scripts/art.gd")
const V=preload("res://scripts/sim/baunilha.gd")
const Sombra=preload("res://scripts/world/sombra.gd")
var tutores:Array[Sprite2D]=[]
var flores:Array[Sprite2D]=[]
var frutos:Array[Sprite2D]=[]
var vagens:Array[Sprite2D]=[]
var verde:Sprite2D
var seca:Sprite2D
var trave:Sprite2D
var escaldada:Sprite2D
var abafada:Sprite2D
var maquinas:Array[Sprite2D]=[]

func peca(pai:Node2D,id:String,x:int,y:int,apoio:=false)->Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/oficio_encosta_"+id)
	sp.centered=false
	sp.offset=Vector2(-sp.texture.get_width()/2,-sp.texture.get_height())
	sp.position=Vector2(x,y)
	if apoio:
		var sombra:=Sombra.new(sp.texture.get_width()*0.5,4,0.35)
		sombra.position.y=-2
		sp.add_child(sombra)
	pai.add_child(sp)
	return sp

func detalhe(sp:Sprite2D,id:String):
	if id in ["tutor_poente","tutor_leste"]:
		var centro:=sp.texture.get_width()/2
		tutores.append(sp)
		# Floração dupla, ovário em formação, depois três vagens compridas.
		# O cacho fica no flanco iluminado, fora do eixo do chapéu.
		var base:=sp.texture.get_height()
		flores.append(peca(sp,"florada",centro+6,base-15))
		frutos.append(peca(sp,"pegamento",centro+8,base-12))
		vagens.append(peca(sp,"pendao",centro+8,base-10))
	elif id=="terreiro_cura":
		# A travessa nasce atrás da esteira. A barra e o produto ficam
		# acima dos dois chapéus sem alterar o pé de ordenação nem o toque.
		trave=peca(sp,"trave",16,1)
		trave.show_behind_parent=true
		verde=peca(sp,"frescas",16,-4)
		seca=peca(sp,"curadas",17,-3)

func orla(chao:Node2D,material:Material):
	# Contorno rasteiro sobre a grama, sem sólidos nem desvio da rota.
	for ponto in [Vector2i(1626,315),Vector2i(1837,365)]:
		peca(chao,"rebentos",ponto.x,ponto.y).material=material
	for ponto in [Vector2i(1655,330),Vector2i(1671,334),Vector2i(1736,337),
			Vector2i(1691,375),Vector2i(1716,384),Vector2i(1759,399)]:
		peca(chao,"hastes",ponto.x,ponto.y).material=material

func atualizar(s:Object):
	if s.loc=="fazenda" and is_instance_valid(verde):
		for i in tutores.size():
			var fase:=V.fase(s,i)
			flores[i].visible=fase=="flor"
			frutos[i].visible=fase=="polen"
			vagens[i].visible=fase=="verde"
			var d:Vector2=tutores[i].global_position+Vector2(tutores[i].texture.get_width()/2,tutores[i].texture.get_height())-s.pos
			tutores[i].modulate.a=0.38 if d.y>0 and d.y<66 and absf(d.x)<26 else 1.0
		var dia:int=s.prog.stats.get(V.SOL,0)
		var pe:Vector2=trave.global_position+Vector2(0,21)-s.pos
		trave.modulate.a=0.38 if pe.y>0 and pe.y<48 and absf(pe.x)<25 else 1.0
		for carga in [verde,seca]:
			carga.modulate.a=trave.modulate.a
		verde.visible=dia==s.day
		seca.visible=dia>0 and dia<s.day
	elif s.loc=="cura" and is_instance_valid(escaldada):
		escaldada.visible=s.prog.stats.has(V.TINA)
		abafada.visible=s.prog.stats.has(V.ARCA)
		for sp in maquinas:
			var d:Vector2=sp.position-s.pos
			sp.modulate.a=0.4 if d.y>0 and d.y<44 and absf(d.x)<24 else 1.0

func instalar(mundo:Node2D)->Array:
	maquinas=[peca(mundo,"escalda",104,96,true),peca(mundo,"arca",216,96,true)]
	escaldada=peca(maquinas[0],"verde",5,-23)
	abafada=peca(maquinas[1],"verde",-10,-9)
	return maquinas

func sala()->Image:
	var kit=preload("res://scripts/world/oficios_art.gd").new()
	kit.ambiente="encosta"
	var a:=Image.create(272,176,false,Image.FORMAT_RGBA8)
	var piso:Image=kit.carregar("piso")
	var parede:Image=kit.carregar("parede")
	var viga:Image=kit.carregar("viga")
	var travessa:=viga.duplicate() as Image
	travessa.rotate_90(CLOCKWISE)
	for r in [Rect2i(16,64,144,96),Rect2i(176,48,80,80)]:
		# Barro irregular na passagem, grandes fiadas secas na ala da arca.
		if r.position.x==16:
			var barro:Image=kit.carregar("piso_ceramico")
			kit.pavimentar(a,barro,Rect2i(16,64,144,43))
			# Desencontrar as juntas no limite do resguardo da tina.
			a.blit_rect(barro,Rect2i(36,0,28,53),Vector2i(16,107))
			kit.pavimentar(a,barro,Rect2i(44,107,116,53))
		else:
			kit.pavimentar(a,piso,r)
		kit.pavimentar(a,parede,Rect2i(r.position.x,r.position.y-46,r.size.x,46))
		for x in [r.position.x-11,r.end.x-2]:
			kit.pavimentar(a,viga,Rect2i(x,r.position.y-42,10,r.size.y+42),Vector2i(3,10),Vector2i(10,20))
			kit.por(a,"viga",x+5,r.position.y+1)
		kit.pavimentar(a,travessa,Rect2i(r.position.x-10,r.end.y,r.size.x+20,7),Vector2i(6,3),Vector2i(24,7))
	# Uma única base de barro poroso sob a tina de banho.
	kit.pavimentar(a,kit.carregar("arenito"),Rect2i(72,64,64,43),Vector2i(0,2))
	for c in [Vector2i(40,58),Vector2i(135,58),Vector2i(232,41)]:
		kit.por(a,"janela",c.x,c.y)
	kit.por(a,"feixes",81,51)
	kit.por(a,"peneira",196,41)
	kit.pavimentar(a,piso,Rect2i(158,96,20,16))
	kit.pavimentar(a,piso,Rect2i(96,160,16,16))
	for x in [88,112]:
		kit.pavimentar(a,viga,Rect2i(x,156,8,18),Vector2i(3,9),Vector2i(8,18))
	return a
