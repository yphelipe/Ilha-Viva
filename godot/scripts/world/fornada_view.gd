extends RefCounted
## Montagem sem reescala. As paredes, passagens e soleiras seguem o piso físico.
const Art=preload("res://scripts/art.gd")
const Broa=preload("res://scripts/sim/broa.gd")
const Oficios=preload("res://scripts/world/oficios_art.gd")
const REDES="abrigo_pescadores"
const PAO="icone32_bolinho_bagre"
var fontes:Dictionary={}
var boca:Sprite2D
var fases:Array[Texture2D]=[]
var saco:Sprite2D
var grao:Sprite2D
var moega:Sprite2D
var ocultacao:ShaderMaterial
const LUZ=preload("res://scripts/world/luz_oficios.gdshader")
var materiais:Dictionary={}
var candeia:Sprite2D

func iluminar(loc:String,fundo:Sprite2D):
	var pontos:Array=Oficios.ABERTURAS.get(loc,[])
	var posto:Vector2=Oficios.POSTO.get(loc,Vector2(144,68))
	if loc=="mercearia": pontos=[[150,61]]
	if loc=="secagem": pontos=[[72,44],[184,44]]
	if loc=="padaria": pontos=[[54,54],[198,54]]
	var material:=ShaderMaterial.new()
	material.shader=LUZ
	for i in 3:
		var vao:=Vector4(-500,-500,1,50)
		if i<pontos.size() and pontos[i][0]<fundo.texture.get_width():
			vao=Vector4(pontos[i][0],pontos[i][1]-14,15,72)
		if loc=="padaria" and i==1: vao=Vector4(198,40,14,74)
		material.set_shader_parameter(["abertura_a","abertura_b","abertura_c"][i],vao)
	material.set_shader_parameter("posto",posto)
	if loc=="teo":
		candeia=Sprite2D.new()
		candeia.texture=Art.tex("sprites/oficio_rua_luzeiro")
		candeia.centered=false
		candeia.position=Vector2(210,47)
		candeia.visible=false
		fundo.add_child(candeia)
	fundo.material=material
	materiais[loc]=material

func colar(dst:Image,nome:String,x:int,y:int,w:int,h:int,u:int,v:int):
	if not fontes.has(nome):
		var img:=Art.tex("sprites/"+nome).get_image()
		if img.is_compressed(): img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		fontes[nome]=img
	dst.blend_rect(fontes[nome],Rect2i(x,y,w,h),Vector2i(u,v))

func fachada(id:String)->Texture2D:
	if id=="padaria":
		var a:=Image.create(122,108,false,Image.FORMAT_RGBA8)
		colar(a,"mercearia_f1",0,0,122,95,0,13)
		colar(a,"casa_d",12,17,104,34,9,14)
		colar(a,"casa_d",12,17,8,34,1,14)
		colar(a,"casa_d",108,17,8,34,113,14)
		colar(a,"casa_d",25,5,14,21,30,1)
		# A saia de lambris retoma o azul da cobertura da vitrine.
		for x in [16,39]:
			colar(a,REDES,64,35,23,6,x,95)
		colar(a,PAO,11,0,16,11,83,56)
		return ImageTexture.create_from_image(a)
	var b:=Image.create(96,84,false,Image.FORMAT_RGBA8)
	# Alvenaria de pedra, travessa escura e porta dupla. Roda no bordo do rio.
	for x in [1,31,61,65]:
		colar(b,"interior_casa_d",206,129,30,21,x,63)
	for x in [1,31,61,65]:
		colar(b,REDES,68,24,30,24,x,39)
	colar(b,"celeiro_f3",73,46,40,35,36,48)
	colar(b,"oficina_f1",26,0,96,42,0,0)
	colar(b,REDES,181,21,30,22,5,42)
	colar(b,REDES,181,21,9,22,76,42)
	colar(b,REDES,202,21,9,22,85,42)
	return ImageTexture.create_from_image(b)

func sala(loc:String,sd:Dictionary,sem_moveis:=false)->Image:
	var arte=Oficios.new()
	var imagem:=arte.montar(loc,sd,sem_moveis)
	if loc=="padaria" and not sem_moveis: fases=arte.fases()
	return imagem

func montar(no:Node2D,loc:String,mundo:Node2D)->Array:
	var ordenados:=[]
	if loc=="padaria":
		boca=Sprite2D.new()
		boca.position=Vector2(144,70)
		no.add_child(boca)
	if loc=="moinho":
		saco=Sprite2D.new()
		saco.position=Vector2(312,88)
		saco.texture=Art.tex("sprites/oficio_moinho_sacos")
		no.add_child(saco)
		# O topo da máquina deve encobrir os pés ao passar atrás dela.
		moega=Sprite2D.new()
		moega.name="Moega"
		ocultacao=ShaderMaterial.new()
		ocultacao.shader=LUZ
		ocultacao.set_shader_parameter("maquina",true)
		moega.material=ocultacao
		var arte=Oficios.new()
		arte.ambiente="moinho"
		moega.texture=arte.maquina()
		moega.centered=false
		moega.offset=Vector2(0,-56)
		moega.position=Vector2(149,110)
		mundo.add_child(moega)
		ordenados.append(moega)
		grao=Sprite2D.new()
		grao.position=Vector2(24,-46)
		grao.texture=Art.tex("sprites/oficio_moinho_medida")
		moega.add_child(grao)
	return ordenados

func atualizar(s:Object,dt:float):
	if materiais.has(s.loc):
		var hora:=float(s.minute)
		var sol:=smoothstep(330.0,480.0,hora)*(1.0-smoothstep(1020.0,1240.0,hora))
		if s.loc=="teo":
			# A passagem acompanha o relógio e também vale após recarregar.
			var acesa:=1.0-smoothstep(340.0,415.0,hora)*(1.0-smoothstep(1070.0,1150.0,hora))
			materiais[s.loc].set_shader_parameter("candeia",acesa)
			candeia.visible=acesa>0
			candeia.modulate=Color(1.35,1.21,1.0,acesa)
		if s.clima!="sol": sol*=0.64
		var chama:bool=s.loc=="padaria" and Broa.estado(s,Broa.FORNO)==1
		materiais[s.loc].set_shader_parameter("sol",sol)
		if s.loc=="moinho": ocultacao.set_shader_parameter("sol",sol)
		materiais[s.loc].set_shader_parameter("calor",0.65 if chama else 0.0)
	if is_instance_valid(boca) and s.loc=="padaria":
		boca.texture=fases[Broa.estado(s,Broa.FORNO)]
	if is_instance_valid(saco) and s.loc=="moinho":
		# Atrás da máquina, deixar ver a pessoa sem perder o volume dela.
		# Restaurar a opacidade já na lateral, inclusive após uma recarga.
		var d:Vector2=s.pos-moega.position
		var faixa_x:=smoothstep(-9.0,3.0,d.x)*(1.0-smoothstep(44.0,56.0,d.x))
		var oculto:=faixa_x*smoothstep(-61.0,-52.0,d.y) if d.y<0 else 0.0
		var centro:=d+Vector2(0,42) if d.y<0 else Vector2(-100,-100)
		ocultacao.set_shader_parameter("corpo",centro)
		grao.modulate.a=1.0-0.85*oculto
		var lote:=Broa.estado(s,Broa.MOAGEM)
		saco.visible=lote==2
		grao.visible=lote==1
	if is_instance_valid(roda) and s.loc=="fazenda":
		roda.rotation=fposmod(roda.rotation+dt*0.48,TAU)

var roda:Node2D

func recorte(origem:String,r:Rect2i)->Texture2D:
	var parte:=Image.create(r.size.x,r.size.y,false,Image.FORMAT_RGBA8)
	colar(parte,origem,r.position.x,r.position.y,r.size.x,r.size.y,0,0)
	return ImageTexture.create_from_image(parte)

func eixo(pai:Node,tx:Texture2D,raio:float,angulo:float):
	var p:=Sprite2D.new()
	p.texture=tx
	p.rotation=angulo
	p.position=Vector2.UP.rotated(angulo)*raio
	pai.add_child(p)

func instalar_roda(fachada:Sprite2D):
	roda=Node2D.new()
	roda.position=Vector2(-2,fachada.texture.get_height()-22)
	fachada.add_child(roda)
	var viga:=recorte("interior_celeiro_f1",Rect2i(51,15,5,23))
	var aro:=recorte("interior_oficina_f1",Rect2i(80,88,13,5))
	var pa:=recorte("interior_mercearia_f1",Rect2i(44,93,11,6))
	for i in 8:
		eixo(roda,viga,10,TAU*i/8.0)
	for i in 12:
		eixo(roda,aro,20,TAU*(i+0.5)/12.0)
		eixo(roda,pa,23,TAU*i/12.0)
	eixo(roda,recorte("interior_mercearia_f1",Rect2i(129,92,13,11)),0,0)

