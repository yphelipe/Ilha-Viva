extends RefCounted
## Travessias sempre secas. Só a faixa de água ao norte recua.
const Art=preload("res://scripts/art.gd")
const Luzes=preload("res://scripts/world/luzes_locais.gd")
var baixio:Node2D
var barco:Sprite2D
var banca:Sprite2D
var terraco:Node2D
var luzes:Array[PointLight2D]=[]

func _peca(pai:Node2D,arte:String,xy:Vector2,recorte:=Rect2())->Sprite2D:
	var p:=Sprite2D.new()
	p.position=xy
	p.texture=Art.tex("sprites/"+arte)
	if recorte.has_area():
		p.region_enabled=true
		p.region_rect=recorte
	pai.add_child(p)
	return p

func _passarela(piso:Node2D,origem:Vector2,largura:int):
	var deck:=Node2D.new()
	deck.position=origem*16
	piso.add_child(deck)
	for i in range(largura*2):
		_peca(deck,"interior_casa_d",Vector2(4+i*8,8),Rect2(105+(i*13)%65,104+(i*7)%42,8,16))
	for y in [1,15]:
		for i in largura:
			_peca(deck,"cerca_h",Vector2(8+i*16,y),Rect2(1,0,2,16)).rotation=PI/2
		for x in [0,largura*8,largura*16]:
			_peca(deck,"cerca_h",Vector2(x,y-3),Rect2(0,0,4,9))

func montar(mundo:Node2D,piso:Node2D,objetos:Dictionary):
	if not objetos.has("banca_mares"):
		return
	banca=objetos.banca_mares.get_child(-1)
	_passarela(piso,Vector2(53,62),4)
	_passarela(piso,Vector2(50,66),6)
	baixio=Node2D.new()
	baixio.position=Vector2(59,61)*16
	piso.add_child(baixio)
	_peca(baixio,"pedra_c",Vector2(6,8))
	_peca(baixio,"pedra_c",Vector2(-13,11),Rect2(3,2,14,8)).flip_h=true
	_peca(baixio,"junco_b",Vector2(22,1))
	barco=_peca(piso,"barco_f1",baixio.position+Vector2(-15,-21))
	# Depois da primeira distribuição, o cais recebe um varal
	# de secagem sobre a água e uma canoa amarrada.
	terraco=Node2D.new()
	terraco.position=Vector2(70,66)*16
	piso.add_child(terraco)
	for x in [5,43]:
		_peca(terraco,"cerca_h",Vector2(x,5),Rect2(0,0,4,14))
	_peca(terraco,"rack_peixe_f1",Vector2(24,-5))
	_peca(terraco,"barco_f1",Vector2(16,32)).flip_h=true
	terraco.hide()
	for xy in [Vector2(54,62),Vector2(52,66),Vector2(59,61),Vector2(66,64),Vector2(74,60)]:
		var luz:=PointLight2D.new()
		luz.position=xy*16+Vector2(8,0)
		luz.texture=Luzes.textura()
		luz.texture_scale=0.86
		luz.color=Color(1.0,0.83,0.59)
		luz.enabled=false
		mundo.add_child(luz)
		luzes.append(luz)

func atualizar(s:Object,exterior:bool):
	if banca==null:
		return
	var visivel:bool=exterior and s.pos.y>42*16 and s.pos.x>26*16 and s.pos.x<108*16
	var forca:=Luzes.intensidade(int(s.minute)) if visivel else 0.0
	for luz in luzes:
		luz.enabled=forca>0
		if luz.enabled:
			luz.energy=0.46*forca
	if not visivel:
		return
	baixio.visible=not s.Mares.alta(s)
	barco.position=baixio.position+(Vector2(-24,-28) if baixio.visible else Vector2(-13,-11))
	terraco.visible=s.Mares.ciclos(s)>0
