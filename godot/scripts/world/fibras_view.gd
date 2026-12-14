extends RefCounted
const Art=preload("res://scripts/art.gd")
var tabuleiro:Sprite2D
var guarda:Sprite2D
var faixa:Sprite2D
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
	if is_instance_valid(seco):
		seco.visible=f==F.RETIRAR
		umido.visible=f==F.MOLHADA
	if is_instance_valid(artesao):
		artesao.visible=s.loc=="trancado"
		artesao.position=s.bako.pos.round()
		faixa.visible=f==F.TROCAR
	tabuleiro.visible=exterior

const Sombra=preload("res://scripts/world/sombra.gd")
var artesao:Node2D
var pose:Sprite2D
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

func montar(no:Node2D,mundo:Node2D,loc:String):
	if loc=="secagem":
		for x in [134,195]:
			peca(no,"tendal",x,70,Rect2(0 if x==134 else 61,0,7,42))
		peca(no,"tendal",141,70,Rect2(7,0,54,4))
		seco=peca(no,"tendal",134,70)
		umido=peca(no,"molho",146,75)
		peca(no,"cessia",18,46)
	else:
		peca(no,"bancada",17,72)
		peca(no,"cessia",163,46)
		faixa=peca(no,"faixa",34,69)
		artesao=Node2D.new()
		artesao.visible=false
		mundo.add_child(artesao)
		artesao.add_child(Sombra.new(8,2.5,0.22))
		pose=peca(artesao,"bako",-11,-30)

func fachada(sp:Sprite2D,id:String):
	if id=="secagem":
		peca(sp,"cobertura",1,-11)
		peca(sp,"veneziana",1,35,Rect2(0,0,10,32))
		peca(sp,"veneziana",108,35,Rect2(21,0,11,32))
	else:
		peca(sp,"alpendre",1,44)
		peca(sp,"palhoca",0,-4)
		peca(sp,"cessia",65,52)
