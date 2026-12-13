extends RefCounted
## Acervo já em cena. O nó usa a linha dos pés, inclusive ao trocar de etapa.
const Brisa=preload("res://scripts/world/brisa.gd")
var brisa:=Brisa.new()
const Art=preload("res://scripts/art.gd")
const Luzes=preload("res://scripts/world/luzes_locais.gd")
const Sombra=preload("res://scripts/world/sombra.gd")
const Redes=preload("res://scripts/sim/casa_redes.gd")
var base:Node2D
var luz:PointLight2D
var anterior:=""
var moita:Sprite2D
var amarra:Sprite2D

func montar(mundo:Node2D,objetos:Dictionary,s:Object):
	if s.lay.terreno(Redes.ALVO)=="w":
		return
	# A samambaia já é transitável. Manter a identidade do objeto de
	# terreno e sua sombra, substituindo só o sprite dessa ocorrência.
	moita=objetos.redes_samambaia_92_64.get_child(-1)
	moita.texture=Art.tex("sprites/moita_salina_mm48")
	moita.material=null
	moita.modulate=Color.WHITE
	moita.flip_h=false
	moita.position=Vector2(92*16-8,-28)
	# Pé na água a oeste da venda, sem criar célula sólida em terra.
	amarra=Sprite2D.new()
	amarra.texture=Art.tex("sprites/moirao_amarra_mm48")
	amarra.centered=false
	amarra.offset=Vector2(-10,-34)
	amarra.position=Vector2(83*16+8,66*16-2)
	mundo.add_child(amarra)
	objetos["moirao_redes"]=amarra
	base=Node2D.new()
	base.position=Vector2(Redes.ALVO+Vector2i.DOWN)*16
	mundo.add_child(base)
	objetos["casa_redes"]=base
	luz=PointLight2D.new()
	luz.position=base.position+Vector2(6,-18)
	luz.texture=Luzes.textura()
	luz.texture_scale=1.1
	luz.color=Color(1,0.83,0.63)
	luz.enabled=false
	mundo.add_child(luz)

func _por(arte:String,x:int,y:int,parte:=Rect2())->Sprite2D:
	var p:=Sprite2D.new()
	p.texture=Art.tex("sprites/"+arte)
	p.centered=false
	p.position=Vector2(x,y)
	if parte.has_area():
		p.region_enabled=true
		p.region_rect=parte
	base.add_child(p)
	return p

func _montar(fase:String,lote:String,racao:bool):
	brisa.partes.clear()
	for filho in base.get_children():
		base.remove_child(filho)
		filho.queue_free()
	var sombra:=Sombra.new(48,8,0.22)
	sombra.position.y=-5
	base.add_child(sombra)
	if fase=="terreno":
		for y in [-48,-14]:
			for x in [-47,43]:
				_por("cerca_h",x,y,Rect2(0,0,4,14))
		for x in [-45,-15,15]:
			_por("cerca_h",x,-48)
		_por("placa_a",-3,-29)
		_por("lenha_f1",-39,-24)
		return
	for y in range(-17,-8,8):
		for i in 6:
			_por("interior_casa_d",-48+i*16,y,Rect2(105+(i*13)%65,104+((i+y)*7+300)%42,16,8))
	for x in [-47,39]:
		_por("oficina_f1",x,-48,Rect2(3,39,8,48))
	_por("oficina_f1",-48,-49,Rect2(1,37,96,7))
	if fase=="obra":
		_por("lenha_f1",-34,-27)
		_por("banco_f1",0,-29)
		_por("lenha_f1",9,-39)
		return
	brisa.montar(_por("malha_pendente_mm48",1,-43),true)
	# O cavalete vazio conserva apenas os pés e o travessão.
	if lote=="vazio":
		for x in [0,42]:
			_por("rack_peixe_f1",x-43,-40,Rect2(x,0,6,36))
		_por("rack_peixe_f1",-37,-34,Rect2(6,6,36,3))
	else:
		_por("rack_peixe_f1",-43,-40)
	_por("cofo_redes_mm48",-48,-28)
	_por("teo_int_mesa",-5,-27)
	if lote=="pronto":
		_por("teo_int_cesto",-26,-19)
	if fase=="ampliando":
		_por("lenha_f1",22,-23)
	if fase=="ampliada":
		for x in [26,43]:
			_por("cerca_h",x,-30,Rect2(0,0,4,16))
		_por("oficina_f1",24,-33,Rect2(16,69,25,6))
		_por("teo_int_cesto",27,-19)
		if racao:
			_por("icone32_racao",28,-26)

	_por("fibra_redes_mm48",-46,-56)

func atualizar(s:Object,exterior:bool,dt:=0.0):
	if base==null:
		return
	var perto:bool=exterior and s.pos.x>54*16 and s.pos.y>38*16
	var intensidade:=Luzes.intensidade(int(s.minute)) if perto else 0.0
	luz.enabled=intensidade>0
	if not perto:
		return
	# O poste e a vegetação cedem somente se cobrirem o protagonista.
	_ceder(amarra,amarra.position-s.pos,14)
	_ceder(moita,Vector2(92*16+8,65*16)-s.pos,18)
	var fase:=Redes.estado(s)
	var lote:=Redes.lote(s)
	var racao:=Redes.sobras(s)>0
	var chave:=fase+lote+str(racao)
	if chave!=anterior:
		anterior=chave
		_montar(fase,lote,racao)
	brisa.avancar(dt,s.clima)
	luz.energy=intensidade*(0.34 if fase=="terreno" else 0.64)
	var atras:Vector2=s.pos-base.position
	base.modulate.a=0.42 if absf(atras.x)<56 and atras.y< -45 and atras.y> -57 else 1.0

func _ceder(detalhe:Sprite2D,delta:Vector2,largura:int):
	var cobre:=absf(delta.x)<largura and delta.y>=0 and delta.y<detalhe.texture.get_height()+2
	detalhe.modulate.a=0.36 if cobre else 1.0
