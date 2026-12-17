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

func iluminar(loc:String,fundo:Sprite2D):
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
	if loc=="mercearia": pontos=[[109,62],[312,32]]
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

# Só a padaria usa esta montagem. O recorte, a porta (eixo x=85) e
# o apoio ficam no retângulo original de 118×98. Não cria novos sólidos.
var _padaria:Texture2D

func telhas(base:Texture2D)->Texture2D:
	if _padaria!=null: return _padaria
	var original:=base.get_image()
	if original.is_compressed(): original.decompress()
	original.convert(Image.FORMAT_RGBA8)
	var a:=Image.create(118,98,false,Image.FORMAT_RGBA8)
	# O mesmo reboco por trás do oitão e da vitrine. Fecha as frestas
	# transparentes pelas quais apareciam os passantes e o chão da praça.
	colar(a,"oficio_padaria_lambril",0,8,5,4,83,11)
	colar(a,"oficio_padaria_lambril",0,8,37,12,67,15)
	colar(a,"oficio_padaria_lambril",0,8,37,10,67,27)
	for x in [5,59]:
		colar(a,"oficio_padaria_lambril",0,8,54,18,x,49)
		colar(a,"oficio_padaria_lambril",0,8,54,19,x,67)
	a.blend_rect(original,Rect2i(0,0,118,98),Vector2i.ZERO)
	var frente:=a.duplicate() as Image
	# Cada trecho da cerâmica contém fiada e junta, sem repetir a
	# mesma faixa de reflexos nem cobrir a chaminé e a janela frontal.
	var canais:=[Vector2i(8,8),Vector2i(7,15),Vector2i(44,8),Vector2i(12,2),Vector2i(10,15)]
	for fiada in 9:
		var y:=15+3*fiada
		var x:=1
		var i:=fiada*3
		while x<117:
			var trecho:Vector2i=canais[i%canais.size()]
			var largura:=mini(5 if i%3==0 else 7,117-x)
			colar(a,"oficio_rua_ceramica",trecho.x,trecho.y,largura,3,x,y)
			x+=largura
			i+=1
	colar(a,"oficio_padaria_lambril",0,4,60,2,0,15)
	colar(a,"oficio_padaria_lambril",12,4,58,2,60,15)
	a.blit_rect(frente,Rect2i(8,15,12,11),Vector2i(8,15))
	for y in range(15,42):
		var raio:=ceili(0.62*y)+2
		a.blit_rect(frente,Rect2i(85-raio,y,2*raio+1,1),Vector2i(85-raio,y))
	# Testeira, encaixes e ombreiras da própria padaria. A base de
	# pedra fica contínua debaixo da vitrine até o vão da porta.
	for x in [3,62,105]:
		colar(a,"oficio_padaria_batente",2,20,9,39,x,49)
	colar(a,"oficio_padaria_lambril",0,0,60,6,0,43)
	colar(a,"oficio_padaria_lambril",12,0,58,6,60,43)
	colar(a,"oficio_padaria_expositor",0,13,26,7,11,85)
	colar(a,"oficio_padaria_expositor",50,13,26,7,37,85)
	_padaria=ImageTexture.create_from_image(a)
	return _padaria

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

# O moinho tem uma água opaca sem telhas e duas folhas lisas de carga.
# Assentar a telha verde da serra e a madeira do próprio moinho, a 1:1,
# somente nos planos chapados. Cumeeira, contorno e travessas ficam intactos.
func revestir_moinho(base:Texture2D)->Texture2D:
	var a:=base.get_image()
	var telha:=Art.tex("sprites/oficio_serra_melaria").get_image()
	var viga:=Art.tex("sprites/oficio_moinho_esteio").get_image()
	a.convert(Image.FORMAT_RGBA8)
	for y in range(5,39):
		for x in range(1,55):
			if a.get_pixel(x,y).to_rgba32()==0x322f34ff:
				a.set_pixel(x,y,telha.get_pixel(16+(x+4*(y/6))%16,16+y%12))
	for y in range(50,86):
		for x in range(41,77):
			if a.get_pixel(x,y).to_rgba32()==0x66402eff:
				a.set_pixel(x,y,viga.get_pixel(5+(x-41)%7,12+y-50))
	return ImageTexture.create_from_image(a)

func instalar_roda(fachada:Sprite2D):
	fachada.texture=revestir_moinho(fachada.texture)
	var centro:=Vector2(-17,fachada.texture.get_height()-23)
	var veio:=Sprite2D.new()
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
