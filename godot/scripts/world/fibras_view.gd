extends RefCounted
const Art=preload("res://scripts/art.gd")
var tabuleiro:Sprite2D
var guarda:Sprite2D

func ponte(mundo:Node2D):
	var tx:Texture2D=Art.tex("sprites/ponte_enseada_fibras")
	# Uma telha de apoio de cada lado. O peitoril do sul cobre os pés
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
	guarda.visible=exterior
	if is_instance_valid(seco):
		seco.visible=false
		umido.visible=false
	if is_instance_valid(artesao):
		artesao.visible=s.loc=="trancado"
		artesao.position=Vector2(168,110)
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
		artesao=Node2D.new()
		artesao.visible=false
		mundo.add_child(artesao)
		artesao.add_child(Sombra.new(8,2.5,0.22))
		pose=peca(artesao,"bako",-11,-30)
