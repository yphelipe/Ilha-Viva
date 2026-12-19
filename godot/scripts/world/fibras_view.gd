extends RefCounted
const Art=preload("res://scripts/art.gd")
var tabuleiro:Sprite2D
var guarda:Sprite2D
var faixa:Sprite2D
var faixa_rua:Sprite2D
var varal_rua:Sprite2D
var varal_pronto:Sprite2D
var veneziana:Sprite2D
var sombra:Node2D
const F=preload("res://scripts/sim/fibras.gd")

func ponte(mundo:Node2D):
	sombra=Sombra.new(59,5,0.27)
	sombra.position=Vector2(95*16,43*16+13)
	sombra.z_index=-2
	mundo.add_child(sombra)
	var tx:Texture2D=Art.tex("sprites/ponte_enseada_fibras")
	# Um tile de apoio de cada lado. O peitoril do sul cobre os pés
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
	if guarda==null: return
	sombra.visible=exterior
	guarda.visible=exterior
	var f:=F.fase(s)
	if is_instance_valid(junco):
		var cortado:bool=s.day-int(s.prog.stats.get("fibra_corte",-5))<2
		junco.texture=Art.tex("sprites/"+("broto" if cortado else "junco")+"_enseada_fibras")
		junco.position=Vector2(80*16+8-junco.texture.get_width()/2,-junco.texture.get_height())
	if is_instance_valid(varal_rua):
		varal_rua.visible=f==F.MOLHADA
		varal_pronto.visible=f==F.RETIRAR
		veneziana.visible=not (varal_rua.visible or varal_pronto.visible)
	if is_instance_valid(faixa_rua):
		faixa_rua.visible=f==F.TROCAR
	if is_instance_valid(seco):
		seco.visible=f==F.RETIRAR
		umido.visible=f==F.MOLHADA
	if is_instance_valid(artesao):
		artesao.visible=s.loc=="trancado"
		if artesao.visible: animar_bako(s)
		faixa.visible=f==F.TROCAR
	tabuleiro.visible=exterior

const Sombra=preload("res://scripts/world/sombra.gd")
var artesao:Node2D
var pose:Sprite2D
var poses:Dictionary={}
var passos:Array[Texture2D]=[]
var seco:Sprite2D
var umido:Sprite2D
var junco:Sprite2D

func peca(no:Node2D,id:String,x:int,y:int,area:=Rect2())->Sprite2D:
	var sp:=Sprite2D.new()
	sp.centered=false
	sp.texture=Art.tex("sprites/"+id+"_enseada_fibras")
	if area.has_area():
		sp.region_enabled=true
		sp.region_rect=area
	sp.position=Vector2(x,y)
	no.add_child(sp)
	return sp

func exposicao(no:Node2D,id:String,centro:int,alto:int,recorte:=Rect2())->Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/oficio_"+id)
	sp.centered=false
	var largura:=sp.texture.get_width()
	if recorte.has_area():
		sp.region_enabled=true
		sp.region_rect=recorte
		largura=int(recorte.size.x)
	sp.position=Vector2(centro-largura/2,alto)
	no.add_child(sp)
	return sp

func montar(no:Node2D,mundo:Node2D,loc:String):
	if loc=="secagem":
		seco=exposicao(no,"secagem_seca",168,63)
		umido=exposicao(no,"secagem_umida",168,63)
	else:
		faixa=exposicao(no,"trancado_faixa",56,77)
		artesao=Node2D.new()
		artesao.visible=false
		mundo.add_child(artesao)
		artesao.add_child(Sombra.new(8,2.5,0.22))
		pose=peca(artesao,"bako",-11,-30)
		poses.south=pose.texture
		for dir in ["north","west","east"]:
			poses[dir]=Art.tex("sprites/bako_"+dir+"_enseada_fibras")
		passos.clear()
		# Os quadros 2, 3, 7 e 8 excedem os 30 px úteis.
		for i in [0,1,4,5,6]:
			passos.append(Art.tex("sprites/bako_west_%02d_enseada_fibras"%i))

func animar_bako(s:Object):
	var b=s.bako
	artesao.position=b.pos.round()
	pose.flip_h=false
	if b.andando:
		# O alvo já mudou no instante em que chegou à ponta da bancada.
		pose.flip_h=b.pos.x==b.direita or (b.pos.x!=b.esquerda and b.alvo>b.pos.x)
		pose.texture=passos[int(b.distancia/3.0)%passos.size()]
		pose.position=Vector2(-20,-32)
		return
	# Confere os cestos, recebe quem chega e olha para o próximo posto
	# antes de partir. A direção frontal preserva o corpo original aprovado.
	var lado:="north" if b.pos.x==b.direita else "south"
	if b.pos.distance_to(s.pos)<30:
		var delta:Vector2=s.pos-b.pos
		if absf(delta.y)>=absf(delta.x):
			lado="south" if delta.y>=0 else "north"
		else:
			lado="east" if delta.x>=0 else "west"
	elif b.espera<0.4:
		lado="east" if b.alvo>b.pos.x else "west"
	pose.texture=poses[lado]
	pose.position=Vector2(-11,-30) if lado=="south" else Vector2(-16,-31)

func fachada(sp:Sprite2D,id:String):
	if id=="secagem":
		# A fachada incluía fibra amarela fixa inclusive antes de colher.
		# O próprio fundo da baia central limpa o varal. Os dois feixes
		# da esquerda acompanham o lote e a veneziana protege o lado leste.
		peca(sp,"galpao",12,37,Rect2(46,37,27,31))
		peca(sp,"veneziana",1,35,Rect2(0,0,10,32))
		veneziana=peca(sp,"veneziana",7,35)
		peca(sp,"veneziana",79,35)
		varal_rua=exposicao(sp,"secagem_umida",26,34,Rect2(0,0,33,29))
		varal_pronto=exposicao(sp,"secagem_seca",26,34,Rect2(0,0,29,26))
		peca(sp,"cobertura",1,-11)
	else:
		peca(sp,"alpendre",1,44)
		peca(sp,"palhoca",0,-4)
		peca(sp,"cessia",65,52)
		faixa_rua=exposicao(sp,"trancado_faixa",42,43)
