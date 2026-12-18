extends RefCounted
const Art=preload("res://scripts/art.gd")
const Sombra=preload("res://scripts/world/sombra.gd")
const Aves = preload("res://scripts/sim/aves.gd")
const POLEIRO := Aves.POLEIRO
const ALAS := Aves.ALAS
var saco:Sprite2D
var cocho:Sprite2D
var postura:Sprite2D
var extensoes:Array[Node2D]=[]
var impulso:=0.0
var ovos:=0.0
var animacao:Sprite2D

func sala()->Image:
	var kit=preload("res://scripts/world/oficios_art.gd").new()
	kit.ambiente="pesqueiro"
	var base:=Image.create(256,176,false,Image.FORMAT_RGBA8)
	var piso:Image=kit.carregar("conves")
	var parede:Image=kit.carregar("parede")
	var esteio:Image=kit.carregar("poleiro")
	kit.pavimentar(base,parede,Rect2i(16,0,224,48))
	for x in [88,156]:
		kit.por(base,"veneziana",x,39)
	for faixa in [Rect2i(16,48,224,80),Rect2i(48,128,160,32),Rect2i(112,160,16,16)]:
		# As pranchas continuam entre o salão e o recuo. Alternar a
		# origem por fiada quebra as colunas de nós a cada 48 pixels.
		for y in range(faixa.position.y,faixa.end.y,16):
			var fiada:=int(y/16)
			var x:int=faixa.position.x
			while x<faixa.end.x:
				var u:=posmod(x+fiada*17,piso.get_width())
				var w:=mini(piso.get_width()-u,faixa.end.x-x)
				base.blit_rect(piso,Rect2i(u,(fiada%3)*16,w,16),Vector2i(x,y))
				x+=w
		for x in [faixa.position.x-6,faixa.end.x]:
			kit.pavimentar(base,esteio,Rect2i(x,faixa.position.y,6,faixa.size.y),Vector2i(3,9),Vector2i(6,14))
	for x in [10,234]:
		kit.pavimentar(base,esteio,Rect2i(x,0,6,48),Vector2i(3,9),Vector2i(6,14))
	for t in [[10,128,38],[208,128,38],[42,160,70],[128,160,86]]:
		kit.pavimentar(base,parede,Rect2i(t[0],t[1],t[2],6),Vector2i(0,42),Vector2i(64,6))
	# Reforços da travessa entre os setores. Não projetam postes
	# fictícios sobre os 3 corredores livres da planta.
	for x in [60,122,182]:
		kit.pavimentar(base,esteio,Rect2i(x,4,5,43),Vector2i(3,9),Vector2i(5,14))
	for x in [16,76,136,196]:
		var largura:=mini(60,240-x)
		base.blend_rect(esteio,Rect2i(3,0,largura,7),Vector2i(x,0))
	# A faixa de 16 px termina exatamente na célula de transição.
	base.blit_rect(esteio,Rect2i(15,0,16,7),Vector2i(112,167))
	return base

func peca(pai:Node2D,id:String,x:int,y:int)->Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/oficio_pesqueiro_"+id)
	sp.centered=false
	sp.position=Vector2(x,y)
	sp.offset=Vector2(-floorf(sp.texture.get_width()/2.0),-sp.texture.get_height())
	pai.add_child(sp)
	return sp

func montar(mundo:Node2D)->Array:
	var nos:=[]
	for d in [["palhada",56,64],["poleiro",POLEIRO.x,POLEIRO.y],["graos",120,112]]:
		var no:=Node2D.new()
		no.position=Vector2(d[1],d[2])
		no.add_child(Sombra.new(21,3,0.32))
		var sp:=peca(no,d[0],0,0)
		if d[0]=="graos": cocho=sp
		if d[0]=="palhada": postura=peca(no,"postura",13,-5)
		mundo.add_child(no)
		nos.append(no)
	# Producao 15/12/2026: sacos de racao e barril de agua encostados na parede (mobiliario aprovado, bloqueiam celulas 5 e 7).
	for d in [["sprites/mov_loja_sacos",90,64],["sprites/mov_benef_barril",120,64]]:
		var dec:=Node2D.new()
		dec.position=Vector2(d[1],d[2])
		dec.add_child(Sombra.new(10,2,0.28))
		var spd:=Sprite2D.new()
		spd.texture=Art.tex(d[0])
		spd.centered=false
		spd.offset=Vector2(-floorf(spd.texture.get_width()/2.0),-spd.texture.get_height())
		dec.add_child(spd)
		mundo.add_child(dec)
		nos.append(dec)
	# A reserva fica sobre a travessa no topo do ninho. Nenhum objeto no chão livre.
	saco=peca(nos[0],"milheto",-14,-25)
	# Prateleiras adicionais no espaço vertical das baias, uma
	# por melhoria. Antes a segunda entrega não mudava o interior.
	for apoio in ALAS:
		var no:=Node2D.new()
		no.position=apoio
		var sp:=peca(no,"poleiro",0,0)
		# Suporte de parede: terminar os pés antes da travessa de baixo.
		sp.region_enabled=true
		sp.region_rect=Rect2(0,0,66,17)
		extensoes.append(sp)
		mundo.add_child(no)
		nos.append(no)
	animacao=peca(mundo,"postura",0,0)
	animacao.z_index=3
	animacao.hide()
	return nos

## Os quatro lugares de base ficam na travessa de baixo. Cada ampliação
## acrescenta duas vagas na respectiva ala, longe das janelas centrais.
static func apoio_poleiro(i:int)->Vector2:
	return Aves.apoio_poleiro(i)

func atualizar(s:Object,dt:float):
	impulso=maxf(0,impulso-dt)
	ovos=maxf(0,ovos-dt)
	if is_instance_valid(animacao):
		animacao.visible=ovos>0
		if ovos>0: animacao.position=s.pos.round()-Vector2(0,25+roundf((0.9-ovos)*16))
	if s.loc!="aviario" or not is_instance_valid(cocho): return
	saco.visible=s.inv.get("racao",0)>0
	postura.visible=s.ovos_prontos>0
	var servida:bool=s.alimentadas+s.pintos_alimentados>0
	cocho.region_enabled=not servida
	cocho.region_rect=Rect2(0,7,42,11)
	cocho.offset.y=-18 if servida else -11
	cocho.modulate.a=0.38 if absf(s.pos.x-120)<26 and s.pos.y<112 and s.pos.y>89 else 1.0
	for i in extensoes.size(): extensoes[i].visible=s.vagas_galinheiro>=6+i*2

## Recortes do original PixelLab 11×12. A passada depende da distância
## realmente andada. As duas últimas linhas são as patas. A que apoia
## permanece na cota dos pés mesmo quando o corpo baixa para bicar.
func animar(g:Dictionary,ave:Dictionary,pousada:bool,tempo:float):
	var corpo:Sprite2D=g.sp
	var patas:Sprite2D=g.patas
	var delta:float=g.anterior.distance_to(ave.pos)
	g.anterior=ave.pos
	# Não acumular viagens entre o pátio e o poleiro, nem continuar
	# sobre uma pata quando a rota parou diante de outro animal.
	var move:bool=not pousada and ave.estado=="andando" and delta>0.001 and delta<5
	if move:
		g.andou=fposmod(g.andou+delta,10.0)
	elif pousada or delta>=5 or ave.estado!="andando":
		g.andou=0.0
	var passo:=int(g.andou/2.5)%4
	var anda:bool=move and passo%2==1
	var bica:=not pousada and impulso>0 and sin(impulso*14.0+ave.id)>0
	corpo.region_enabled=anda or pousada or bica
	patas.visible=anda or bica
	if not anda:g.pata=-1
	if not corpo.region_enabled: return
	if pousada:
		# A respiração levanta a cabeça, mantendo a base sobre a madeira.
		var altura := 10 if sin(tempo*2.3+ave.id)>-0.85 else 11
		corpo.region_rect=Rect2(0,0,11,altura)
		corpo.position.y=-altura
		return
	corpo.region_rect=Rect2(0,0,11,10)
	patas.flip_h=corpo.flip_h
	var x:=3 if passo==1 else 7
	var largura:=2 if anda else 6
	if not anda: x=3
	patas.region_rect=Rect2(x,10,largura,2)
	patas.position=corpo.position+Vector2(11-x-largura if corpo.flip_h else x,10)
	if anda and not bica:
		# Apoiar a pata sobre a mesma coluna de solo durante o passo curto.
		if g.get("pata",-1)!=x:
			g.marca=g.no.position.x
		g.pata=x
		patas.position.x+=clampf(g.marca-g.no.position.x,-1,1)
	else:
		g.pata=-1
	if bica:
		corpo.position+=Vector2(-1 if corpo.flip_h else 1,1)

## A mesma silhueta da cena alimenta a prova de identidade. Sem redimensionar.
static func fachada(base:Texture2D)->Image:
	var kit=preload("res://scripts/world/oficios_art.gd").new()
	kit.ambiente="pesqueiro"
	var casa:Image=base.get_image()
	if casa.is_compressed(): casa.decompress()
	casa.convert(Image.FORMAT_RGBA8)
	var respiro:Image=kit.carregar("respiro")
	var porta:Image=kit.carregar("batente")
	var im:=Image.create(96,78,false,Image.FORMAT_RGBA8)
	im.blit_rect(casa,Rect2i(0,0,96,75),Vector2i(0,3))
	# Cumeeira com abertura vazada, cortada antes dos painéis da parte inferior.
	im.blend_rect(respiro,Rect2i(2,0,18,17),Vector2i(39,0))
	im.blend_rect(porta,Rect2i(0,0,22,34),Vector2i(13,44))
	return im
