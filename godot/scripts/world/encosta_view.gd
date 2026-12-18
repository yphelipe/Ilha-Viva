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
var brasa:Texture2D
var fria:Texture2D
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
		if is_instance_valid(feixes):
			feixes.visible=s.prog.stats.has(V.ARCA) and s.prog.stats[V.ARCA]<s.day
		var dia:int=s.prog.stats.get(V.SOL,0)
		var pe:Vector2=trave.global_position+Vector2(0,21)-s.pos
		trave.modulate.a=0.38 if pe.y>0 and pe.y<48 and absf(pe.x)<25 else 1.0
		for carga in [verde,seca]:
			carga.modulate.a=trave.modulate.a
		verde.visible=dia==s.day
		seca.visible=dia>0 and dia<s.day
	elif s.loc=="cura" and is_instance_valid(escaldada):
		escaldada.visible=s.prog.stats.has(V.TINA)
		maquinas[0].texture=brasa if escaldada.visible else fria
		abafada.visible=s.prog.stats.has(V.ARCA)
		for sp in maquinas:
			var d:Vector2=sp.position-s.pos
			sp.modulate.a=0.4 if d.y>0 and d.y<44 and absf(d.x)<24 else 1.0

func instalar(mundo:Node2D)->Array:
	maquinas=[peca(mundo,"escalda",104,96,true),peca(mundo,"arca",216,96,true)]
	# A luz vem do próprio original PixelLab. Só o carvão perde a
	# incandescência fora do banho, sem alterar cobre, pés ou sombra.
	brasa=maquinas[0].texture
	var im:=brasa.get_image()
	if im.is_compressed(): im.decompress()
	for y in range(28,im.get_height()):
		for x in range(9,25):
			var c:=im.get_pixel(x,y)
			if c.a>0 and c.r8>108:
				im.set_pixel(x,y,Color(c.r*0.36,c.g*0.42,c.b*0.51,c.a))
	fria=ImageTexture.create_from_image(im)
	escaldada=peca(maquinas[0],"verde",5,-23)
	abafada=peca(maquinas[1],"verde",-10,-9)
	return maquinas

# Preparação local no cache do interior, antes das sombras e da iluminação.
# Preserva os degraus e a textura nativa, aproximando só os extremos da
# pedra do tom do barro. A faixa do vão herda peças da ala seca.
func resguardo(a:Image,kit:RefCounted):
	var pedra:Image=kit.carregar("arenito")
	for y in 43:
		for x in 64:
			var c:=pedra.get_pixel(x,y+2)
			var borda:=mini(mini(x,63-x),42-y)
			var tom:=c.lerp(Color("a46851"),0.62)
			var ponto:=Vector2i(72+x,64+y)
			if borda<4:
				tom=tom.lerp(a.get_pixelv(ponto),0.12*(4-borda))
			a.set_pixelv(ponto,tom)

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
	resguardo(a,kit)
	for c in [Vector2i(40,58),Vector2i(135,58),Vector2i(232,41)]:
		kit.por(a,"janela",c.x,c.y)
	kit.por(a,"feixes",81,51)
	kit.por(a,"peneira",196,41)
	# Encaixe em duas fiadas até a primeira junta do barro. Mesma fase
	# vertical do piso iniciado em (176,48), inclusive sob os batentes.
	a.blit_rect(piso,Rect2i(34,48,32,7),Vector2i(144,96))
	a.blit_rect(piso,Rect2i(42,55,24,9),Vector2i(152,103))
	kit.pavimentar(a,piso,Rect2i(96,160,16,16))
	for x in [88,112]:
		kit.pavimentar(a,viga,Rect2i(x,156,8,18),Vector2i(3,9),Vector2i(8,18))
	return a

var feixes:Sprite2D

func fachada(sp:Sprite2D):
	# Sob a água esquerda, separado da porta e da janela iluminada.
	feixes=peca(sp,"feixes",21,68)
