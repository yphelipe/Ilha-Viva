extends RefCounted
## O lote se desloca da mesa até a praça. Nunca é uma pilha adicional.
const Art=preload("res://scripts/art.gd")
const Pecas=preload("res://scripts/world/mobiliario_vila.gd")
const Luzes=preload("res://scripts/world/luzes_locais.gd")
const Sombra=preload("res://scripts/world/sombra.gd")
const Frutos=preload("res://scripts/sim/frutos_vila.gd")
const Piso=preload("res://scripts/world/piso_rural.gd")
const PE:=Vector2(416,80)
var mesa:Node2D
var cesto:Node2D
var carga:Node2D
var lote:Array[Sprite2D]=[]
var lamparina:PointLight2D
var base:Sprite2D
var calibrador:Sprite2D

var capim:Node2D
var touceira:Node2D

static func _regiao(pai:Node2D,tx:Texture2D,x:int,y:int,r:=Rect2i())->Sprite2D:
	var p:=Sprite2D.new()
	p.texture=tx
	p.position=Vector2(x,y)
	p.centered=false
	if r.has_area():
		p.region_enabled=true
		p.region_rect=r
	pai.add_child(p)
	return p

func _bancada()->Texture2D:
	# Pernas e travessa da bancada da oficina, tampo de ripas de madeira.
	var tabua:=Pecas._fonte(Pecas.OFICINA)
	var out:=Image.create(36,18,false,Image.FORMAT_RGBA8)
	var vao:Array[Color]=[tabua.get_pixel(25,78)]
	Pecas._item(out,tabua,Rect2i(15,68,18,17),Vector2i(0,1),vao)
	Pecas._item(out,tabua,Rect2i(36,68,18,17),Vector2i(18,1),vao)
	var banco:=Pecas._fonte("sprites/banco_f1")
	out.blit_rect(banco,Rect2i(0,12,36,7),Vector2i.ZERO)
	out.blit_rect(banco,Rect2i(6,2,23,3),Vector2i(6,12))
	return ImageTexture.create_from_image(out)

static func cesta_em(pai:Node2D,frutas:Array[Sprite2D])->Node2D:
	var no:=Node2D.new()
	pai.add_child(no)
	var palha:=Art.tex("sprites/teo_int_cesto")
	var copa:=Art.tex("sprites/arvore_fruta_f1")
	_regiao(no,palha,0,2,Rect2i(0,7,19,12))
	var a:=_regiao(no,copa,4,1,Rect2i(17,0,5,5))
	var b:=_regiao(no,copa,10,0,Rect2i(21,23,5,5))
	frutas.assign([a,b])
	_regiao(no,palha,0,7,Rect2i(0,12,19,7))
	return no

func montar(w:Object,s:Object):
	if s.lay.objeto_em(Frutos.TRIAGEM)!="triagem_pomar":
		return
	mesa=Node2D.new()
	mesa.position=PE
	w.mundo.add_child(mesa)
	w.objetos_nodes.triagem_pomar=mesa
	mesa.add_child(Sombra.new(19.0,4.0,0.25))
	# O calibre fica preso atrás do tampo. Os dois pés acabam no tampo,
	# sem ocupar as casas de passagem ou encobrir as frutas.
	calibrador=_regiao(mesa,Art.tex("sprites/calibrador_mm49"),-16,-37)
	base=_regiao(mesa,_bancada(),-18,-18)
	# Peneira sobre a esquerda. O cesto de saída está à direita.
	var fibra:=Art.tex("sprites/teo_int_cesto")
	_regiao(mesa,fibra,-17,-21,Rect2i(1,9,16,9))
	capim=w.objetos_nodes.get("capim_p3")
	touceira=w.objetos_nodes.get("capim_p1")
	cesto=cesta_em(mesa,lote)
	cesto.position=Vector2(0,-26)
	carga=cesta_em(w.jogador,[])
	carga.visible=false
	lamparina=PointLight2D.new()
	lamparina.texture=Luzes.textura()
	lamparina.texture_scale=0.62
	lamparina.color=Color(1.0,0.81,0.53)
	lamparina.position=PE+Vector2(0,-8)
	w.mundo.add_child(lamparina)
	lamparina.enabled=false
	var piso:=Piso.new()
	var barro:={}
	for k in w._acabamentos().praca:
		barro[k]=piso.leito(k)
	var acesso:=[Vector2i(22,9),Vector2i(23,9),Vector2i(24,9),Vector2i(24,8),
		Vector2i(24,7),Vector2i(25,7),Vector2i(25,6),Vector2i(25,5),Vector2i(26,5),
		Vector2i(27,5),Vector2i(28,5),Vector2i(28,6),Vector2i(29,6),Vector2i(30,6)]
	w._servico._piso(w.terreno,barro,acesso,s.lay).self_modulate.a=0.68

func atualizar(s:Object,exterior:bool,acao:bool):
	if mesa==null:
		return
	if capim!=null:
		var distancia:Vector2=s.pos-Vector2(408,88)
		capim.modulate.a=0.26 if absf(distancia.x)<21 and absf(distancia.y)<20 else 1.0
	if touceira!=null and touceira.visible:
		var frente:Vector2=Vector2(376,112)-s.pos
		touceira.modulate.a=0.30 if frente.y>0 and frente.y<31 and absf(frente.x)<20 else 1.0
	var estado:=Frutos.estado(s)
	for p in lote:
		p.visible=estado=="mesa"
	cesto.visible=estado in ["mesa","vazio","vendido"]
	carga.visible=exterior and estado=="cesta" and not acao and s.tool_name()=="mao"
	carga.position=Vector2(-20 if s.facing=="esq" else 3,-14)
	carga.show_behind_parent=s.facing=="cima"
	var delta:Vector2=PE-s.pos
	mesa.modulate.a=0.46 if delta.y>0 and delta.y<30 and absf(delta.x)<21 else 1.0
	var intensidade:=Luzes.intensidade(int(s.minute)) if exterior and absf(delta.x)<560 and absf(delta.y)<340 else 0.0
	lamparina.enabled=intensidade>0
	lamparina.energy=0.5*intensidade
