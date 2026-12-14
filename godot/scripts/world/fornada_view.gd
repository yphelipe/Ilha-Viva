extends RefCounted
## Montagem sem reescala. As paredes, passagens e soleiras seguem o piso físico.
const Art=preload("res://scripts/art.gd")
const Broa=preload("res://scripts/sim/broa.gd")
const LOJA="interior_mercearia_f1"
const TEO="interior_teo_f1"
const OFICINA="interior_oficina_f1"
const BAKO="saleta_enseada_fibras"
const SECA="ventilado_enseada_fibras"
const REDES="abrigo_pescadores"
const GRAO="interior_celeiro_f1"
const PAO="icone32_bolinho_bagre"
var fontes:Dictionary={}
var boca:Sprite2D
var fases:Array[Texture2D]=[]
var saco:Sprite2D
var grao:Sprite2D
var moega:Sprite2D
var ocultacao:ShaderMaterial
const LUZ=preload("res://scripts/world/luz_oficios.gdshader")
const JANELAS={
	# Centro do vão, meia largura e alcance no piso. O último par é o posto de trabalho.
	"teo":[Vector4(109,28,18,88),Vector4(207,37,12,65),Vector2(72,67)],
	"remendos":[Vector4(43,38,15,74),Vector4(259,69,16,78),Vector2(98,82)],
	"trancado":[Vector4(58,39,20,90),Vector4(174,39,19,68),Vector4(285,20,17,60),Vector2(61,88)],
	"secagem":[Vector4(51,22,19,58),Vector4(175,22,20,60),Vector2(165,94)],
	"padaria":[Vector4(43,34,17,70),Vector4(193,32,12,85),Vector2(144,68)],
	"moinho":[Vector4(44,67,16,73),Vector4(151,20,20,84),Vector4(299,50,18,76),Vector2(173,80)]}
var materiais:Dictionary={}

func iluminar(loc:String,fundo:Sprite2D):
	if not JANELAS.has(loc): return
	var pontos:Array=JANELAS[loc]
	var material:=ShaderMaterial.new()
	material.shader=LUZ
	for i in 3:
		var vao:Vector4=pontos[i] if i<pontos.size()-1 else Vector4(-500,-500,1,50)
		material.set_shader_parameter(["abertura_a","abertura_b","abertura_c"][i],vao)
	material.set_shader_parameter("posto",pontos.back())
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

# Fragmentos de piso livre e rostos de parede dos próprios ambientes.
const MATERIAIS={
	LOJA:[45,124,112,32,14,8,109,50], GRAO:[61,100,96,29,90,14,80,48],
	TEO:[5,67,32,47,16,6,20,13], OFICINA:[32,110,112,32,113,7,64,48],
	BAKO:[20,70,128,40,16,10,207,48], SECA:[20,92,144,44,16,12,205,48],
	REDES:[20,74,128,48,16,13,207,46]}

func painel(a:Image,fonte:String,p:Rect2i,parede:=false):
	var m:Array=MATERIAIS[fonte]
	var k:=4 if parede else 0
	for y in range(0,p.size.y,m[k+3]):
		for x in range(0,p.size.x,m[k+2]):
			colar(a,fonte,m[k],m[k+1],mini(m[k+2],p.size.x-x),mini(m[k+3],p.size.y-y),p.position.x+x,p.position.y+y)

# Travessas e encaixes cortados de vigas prontas. Nas junções de alas
# os dois montantes ocupam só a faixa sólida de 16 px entre os pisos.
func faixa(a:Image,fonte:String,r:Rect2i,x:int,y:int,largura:int):
	for dx in range(0,largura,r.size.x):
		colar(a,fonte,r.position.x,r.position.y,mini(r.size.x,largura-dx),r.size.y,x+dx,y)

func pilar(a:Image,x:int,y:int,altura:int):
	for dy in range(0,altura,42):
		colar(a,GRAO,7,8,8,mini(42,altura-dy),x,y+dy)

func moldura(a:Image,area:Rect2i,alt:int):
	var x:=area.position.x
	var y:=area.position.y-alt
	var fim:=area.end.y
	var w:=area.size.x
	for pos in [x-8,area.end.x]:
		pilar(a,pos,y,fim-y)
	# Viga de topo, rodapé e face do corte inferior em planos diferentes.
	faixa(a,REDES,Rect2i(12,6,68,8),x-8,y,w+16)
	faixa(a,BAKO,Rect2i(45,57,44,6),x,area.position.y-6,w)
	faixa(a,REDES,Rect2i(12,6,68,8),x-8,fim,w+16)
	for pos in [x-8,area.end.x]:
		for py in [y,fim]:
			colar(a,GRAO,7,7,8,8,pos,py)

func passagem(a:Image,u:int,v:int,vertical:bool,saida:=false):
	# A soleira atravessa as duas guarnições. Os batentes não avançam no piso.
	if vertical:
		for x in [u-7,u+16]:
			if not saida: pilar(a,x,v,16)
		for dy in [0,8]: colar(a,GRAO,100,152,16,8,u,v+dy)
	else:
		for y in [v-5,v+16]: colar(a,REDES,12,6,16,5,u,y)
		colar(a,GRAO,100,144,16,16,u,v)
		for x in [u,u+13]: colar(a,LOJA,123,24,3,16,x,v)

func contato(a:Image,x:int,y:int,w:int):
	# Sombra curta já pintada sob o balcão da venda.
	faixa(a,LOJA,Rect2i(45,119,32,2),x,y,w)

func sala(loc:String,sd:Dictionary,sem_moveis:=false)->Image:
	if loc in ["teo","oficina","mercearia"]:
		return preload("res://scripts/world/alas_vila.gd").compor(self,loc,sd,sem_moveis)
	var a:=Image.create(int(sd.w)*16,int(sd.h)*16,false,Image.FORMAT_RGBA8)
	var material:String=sd.arte.trim_prefix("sprites/")
	for setor in sd.alas:
		var z:Array=sd.alas[setor]
		var area:=Rect2i(z[0]*16,z[1]*16,(z[2]-z[0]+1)*16,(z[3]-z[1]+1)*16)
		var topo:=area.position.y
		var alt:=16 if setor in ["salao","vento"] else mini(48,topo)
		var fonte:String={"cozinha":OFICINA,"despensa":GRAO,"roda":SECA,"nicho":BAKO}.get(setor,material)
		var x:=area.position.x
		var w:=area.size.x
		# Carvalho na carga e no ensaque. A faixa cinza segue o eixo de circulação.
		painel(a,fonte,area)
		if setor=="salao":
			painel(a,BAKO,area)
		if setor=="alcova":
			for dx in [0,40]: colar(a,"interior_casa_d",106,88,40,64,x+dx,topo)
		if loc=="moinho" and setor!="roda":
			var y:=112 if setor=="carga" else 96
			var inicio:=x+32 if setor=="carga" else x
			painel(a,SECA,Rect2i(inicio,y,w-32,16))
		if alt==16:
			faixa(a,REDES,Rect2i(16,48,64,16),x,topo-alt,w)
		elif fonte==SECA:
			var largura:=72 if w<144 else 144
			var sobra:=(w-largura)/2
			for borda in [x,area.end.x-sobra]:
				faixa(a,SECA,Rect2i(16,12,8,alt),borda,topo-alt,sobra)
			colar(a,SECA,18,12,largura,alt,x+sobra,topo-alt)
		elif setor=="cozinha":
			# Janela inteira à direita, em vez de duas cortadas pela chaminé.
			painel(a,TEO,Rect2i(x,topo-alt,w,alt),true)
			colar(a,OFICINA,119,7,48,48,x+75,topo-alt)
		elif setor=="baia":
			colar(a,REDES,135,13,96,46,x,topo-alt)
		elif setor=="nicho":
			colar(a,BAKO,21,9,64,48,x,topo-alt)
		elif setor=="alcova":
			painel(a,TEO,Rect2i(x,topo-alt,w,alt),true)
			colar(a,"interior_casa_d",105,10,47,39,177,24)
		else:
			painel(a,fonte,Rect2i(x,topo-alt,w,alt),true)
		moldura(a,area,alt)
		if setor=="cartas" and not sem_moveis:
			colar(a,TEO,4,9,134,58,16,8)
	for porta in sd.estrutura.portas_internas:
		for xy in porta.cells:
			passagem(a,xy[0]*16,xy[1]*16,"vento" in porta.liga or "salao" in porta.liga)
	for xy in sd.saida: passagem(a,xy[0]*16,xy[1]*16,true,true)
	if sem_moveis: return a
	match loc:
		"teo":
			# Prateleira de frascos na alcova e capa azul junto à cama.
			colar(a,LOJA,74,20,27,15,229,26)
			contato(a,46,105,53)
			colar(a,TEO,46,70,53,35,46,70)
			colar(a,TEO,140,34,33,70,223,42)
			contato(a,223,112,33)
		"remendos":
			colar(a,"malha_pendente_mm48",0,0,60,48,201,60)
			colar(a,"cofo_redes_mm48",0,0,28,30,250,81)
			contato(a,251,110,26)
			contato(a,72,110,80)
			# Ferramental da bancada, no pano de parede atrás da rede.
			colar(a,OFICINA,69,13,30,17,137,40)
			colar(a,OFICINA,163,10,26,30,196,57)
		"trancado":
			colar(a,"bancada_enseada_fibras",0,0,47,35,256,29)
			# Faixa de ráfia do próprio tear no frontal da área de aula.
			colar(a,"bancada_enseada_fibras",16,24,48,13,94,48)
			contato(a,257,63,46)
			contato(a,20,106,61)
		"secagem":
			colar(a,"tendal_enseada_fibras",0,0,68,42,24,28)
			# Venezianas abertas no corredor e suportes vazios no segundo setor.
			for x in [22,230]: colar(a,REDES,180,27,33,13,x,82)
			colar(a,"tendal_enseada_fibras",0,0,68,4,137,47)
			for x in [137,198]:
				colar(a,"tendal_enseada_fibras",0 if x==137 else 61,4,7,23,x,51)
			for pos in [24,85]: contato(a,pos,70,7)
			for pos in [134,195]: contato(a,pos,112,7)
		"padaria": padaria(a)
		"moinho":
			# Medidas de grão e sacaria ficam afastadas do eixo de passagem.
			colar(a,GRAO,162,59,24,31,50,68)
			colar(a,LOJA,9,148,26,30,19,82)
			colar(a,LOJA,82,20,30,15,167,28)
			contato(a,20,111,24)
			contato(a,147,110,51)
			# Cabeça do eixo da roda em madeira no pano junto ao rio.
			for pos in [225,243]: pilar(a,pos,19,45)
			for pos in [26,52]: colar(a,REDES,20,6,32,8,222,pos)
			colar(a,LOJA,129,92,13,11,232,35)
			contato(a,224,64,28)
			for pos in [289,310]:
				colar(a,LOJA,9,148,26,30,pos,66)
				contato(a,pos+1,95,24)
	return a

func padaria(a:Image):
	# Um barril baixo no nicho. A mesa conserva os dois pés e a espessura.
	colar(a,LOJA,34,37,58,18,18,38)
	colar(a,TEO,93,41,26,25,18,55)
	colar(a,TEO,42,6,12,25,104,25)
	colar(a,LOJA,135,35,21,20,149,24)
	contato(a,19,80,25)
	for parte in [0,1]:
		colar(a,OFICINA,79+58*parte,77,24,33,176+24*parte,47)
	colar(a,"icone32_fuba",0,0,18,23,187,36)
	contato(a,179,79,40)
	# Retorno junto à parede e tampo abaixo dos ombros. A boca do vão fica livre.
	colar(a,LOJA,37,93,31,26,144,152)
	colar(a,LOJA,37,93,64,27,144,165)
	colar(a,LOJA,82,93,17,27,208,165)
	colar(a,PAO,10,0,17,12,162,159)
	faixa(a,REDES,Rect2i(68,22,60,10),146,179,78)
	contato(a,145,191,79)
	# Alvenaria do fogão da casa, coifa e chaminé até o teto.
	for h in [24,40]: colar(a,"interior_casa_d",192,31,24,23,132,h)
	for x in [112,146]:
		colar(a,"interior_casa_d",206,129,30,21,x,54)
		colar(a,"interior_casa_d",206,129,30,21,x,74)
	contato(a,113,95,62)
	# O fogo fica acima da aba do chapéu nas quatro posições de uso.
	faixa(a,OFICINA,Rect2i(79,89,65,6),112,42,64)
	colar(a,"interior_casa_d",187,54,40,35,124,46)
	faixa(a,REDES,Rect2i(20,6,64,7),112,88,64)
	for i in range(3):
		var b:=Image.create(30,16,false,Image.FORMAT_RGBA8)
		colar(b,"mov_casad_lareira",0,0,30,16,0,0)
		if i!=1:
			for k in range(4): colar(b,"mov_casad_lareira",6,6,3,7,10+k*3,6)
		if i==2: colar(b,PAO,11,0,16,11,7,3)
		fases.append(ImageTexture.create_from_image(b))

func montar(no:Node2D,loc:String,mundo:Node2D)->Array:
	var ordenados:=[]
	if loc=="padaria":
		boca=Sprite2D.new()
		boca.position=Vector2(144,68)
		no.add_child(boca)
	if loc=="moinho":
		saco=Sprite2D.new()
		saco.position=Vector2(326,69)
		saco.texture=Art.tex("sprites/icone32_fuba")
		no.add_child(saco)
		# O topo da máquina deve encobrir os pés ao passar atrás dela.
		moega=Sprite2D.new()
		moega.name="Moega"
		ocultacao=ShaderMaterial.new()
		ocultacao.shader=LUZ
		ocultacao.set_shader_parameter("maquina",true)
		moega.material=ocultacao
		moega.texture=recorte(GRAO,Rect2i(175,12,47,56))
		moega.centered=false
		moega.offset=Vector2(0,-56)
		moega.position=Vector2(149,110)
		mundo.add_child(moega)
		ordenados.append(moega)
		grao=Sprite2D.new()
		grao.position=Vector2(24,-42)
		grao.texture=Art.tex("sprites/icone32_milho")
		moega.add_child(grao)
	return ordenados

func atualizar(s:Object,dt:float):
	if materiais.has(s.loc):
		var hora:=float(s.minute)
		var sol:=smoothstep(330.0,480.0,hora)*(1.0-smoothstep(1020.0,1240.0,hora))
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

