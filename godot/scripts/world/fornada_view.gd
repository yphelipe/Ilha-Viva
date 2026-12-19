extends RefCounted
## Montagem sem reescala. As paredes, passagens e soleiras seguem o piso físico.
const Art=preload("res://scripts/art.gd")
const Broa=preload("res://scripts/sim/broa.gd")
const Oficios=preload("res://scripts/world/oficios_art.gd")
var boca:Sprite2D
var fases:Array[Texture2D]=[]
var saco:Sprite2D
var grao:Sprite2D
var moega:Sprite2D
var ocultacao:ShaderMaterial
const LUZ=preload("res://scripts/world/luz_oficios.gdshader")
var materiais:Dictionary={}
var candeia:Sprite2D

const Sombra = preload("res://scripts/world/sombra.gd")

func iluminar(loc:String,fundo:Sprite2D,moveis:Array=[]):
	var pontos:Array=Oficios.ABERTURAS.get(loc,[])
	var posto:Vector2=Oficios.POSTO.get(loc,Vector2(144,68))
	if loc=="farol":
		pontos=[[49,35],[126,35]]
		posto=Vector2(88,45)
	if loc=="aviario":
		pontos=[[88,40],[156,40]]
		posto=Vector2(120,92)
	if loc=="casa":
		pontos=[[128,40]]
		posto=Vector2(207,71)
	if loc=="estufim": pontos=[[50,73],[138,73],[230,43]]
	if loc=="entreposto": pontos=[[92,42],[197,92],[275,92]]
	if loc=="cura":
		pontos=[[40,58],[135,58],[232,41]]
		posto=Vector2(104,89)
	if loc=="apiario":
		pontos=[[42,43],[104,43],[168,76]]
		posto=Vector2(72,80)
	# Centros e peitoris medidos nas plantas ativas. A sala de cartas
	# tem uma rede e um fogão à esquerda, só há janela na alcova.
	if loc=="mercearia": pontos=[[114,51],[362,29]]
	if loc=="teo": pontos=[[228,40]]
	if loc=="oficina": pontos=[[124,42],[326,41]]
	if loc=="celeiro":
		pontos=[[120,43]]
		posto=Vector2(52,96)
	if loc=="estufa":
		pontos=[[42,51],[111,51],[180,51]]
		posto=Vector2(96,80)
	if loc=="tinturaria":
		pontos=[[48,50]]
		posto=Vector2(158,92)
	if loc=="secagem": pontos=[[64,39],[176,39]]
	if loc=="padaria": pontos=[[54,54],[198,54]]
	var material:=ShaderMaterial.new()
	material.shader=LUZ
	for i in 3:
		var vao:=Vector4(-500,-500,1,50)
		if i<pontos.size() and pontos[i][0]<fundo.texture.get_width():
			vao=Vector4(pontos[i][0],pontos[i][1]-14,15,72)
		if loc=="estufa": vao.z=34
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
	if loc in ["teo","oficina","mercearia","tinturaria"]:
		material.set_shader_parameter("camadas",true)
		for movel in moveis:
			var peca: Sprite2D = movel.get_child(0)
			peca.material=material
			# Apenas no apoio do pé do móvel. Os itens de balcão assentam
			# sobre o tampo já sombreado na textura, fora deste conjunto.
			if movel.position.y<96 and not peca.texture.resource_path.ends_with("/cofo_redes_mm48.png"): continue
			var largura:=peca.texture.get_width()
			var apoio:=Sombra.new(0.43*largura,2,0.10)
			apoio.position=Vector2(largura*0.5,peca.texture.get_height()-1)
			peca.add_child(apoio)
	fundo.material=material
	materiais[loc]=material

var fontes:Dictionary={}
func colar(dst:Image,nome:String,x:int,y:int,w:int,h:int,u:int,v:int):
	if not fontes.has(nome):
		# Nomes "terrain/..." leem direto os tiles PixelLab dos tilesets (piso e parede de ala), sem copia em sprites/.
		var img:=Art.tex(nome if nome.begins_with("terrain/") else "sprites/"+nome).get_image()
		if img.is_compressed(): img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		fontes[nome]=img
	dst.blend_rect(fontes[nome],Rect2i(x,y,w,h),Vector2i(u,v))

func recorte(origem:String,r:Rect2i)->Texture2D:
	var parte:=Image.create(r.size.x,r.size.y,false,Image.FORMAT_RGBA8)
	colar(parte,origem,r.position.x,r.position.y,r.size.x,r.size.y,0,0)
	return ImageTexture.create_from_image(parte)

func sala(loc:String,sd:Dictionary,sem_moveis:=false)->Image:
	if loc in ["teo","oficina","mercearia"]:
		return preload("res://scripts/world/alas_vila.gd").compor(self,loc,sd,sem_moveis)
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
		# O eixo gira em vazio, acelera ao moer e desacelera quando o lote termina.
		var carga:=Broa.estado(s,Broa.MOAGEM)==1
		velocidade=move_toward(velocidade,1.16 if carga else 0.48,dt*1.2)
		roda.rotation=fposmod(roda.rotation+dt*velocidade,TAU)

var velocidade:=0.48
var roda:Sprite2D

func instalar_roda(fachada:Sprite2D):
	# O eixo mantém o centro sobre o canal. A calha chega à escora
	# da esquerda em x16 e as pás mergulham 2 px abaixo do pé y93.
	var centro:=Vector2(-28,70)
	var veio:=Sprite2D.new()
	veio.name="Veio"
	veio.texture=Art.tex("sprites/oficio_rua_veio")
	veio.position=centro+Vector2(22,0)
	fachada.add_child(veio)
	# A sombra toca a lâmina de água e não gira junto com as pás.
	var apoio:=preload("res://scripts/world/sombra.gd").new(16,4,0.30)
	apoio.position=centro+Vector2(0,22)
	fachada.add_child(apoio)
	roda=Sprite2D.new()
	roda.name="Roda"
	roda.texture=Art.tex("sprites/oficio_rua_palhetas")
	roda.position=centro
	fachada.add_child(roda)
