extends RefCounted
## Originais dos ofícios na densidade nativa. Composição única ao entrar pela primeira vez.
const Art=preload("res://scripts/art.gd")
const ABERTURAS={
	"moinho":[[44,92],[151,43],[296,68]],
	"remendos":[[120,57],[240,61]],
	"teo":[[78,35],[206,45]],
	"trancado":[[48,60],[165,60],[288,43]],
	"secagem":[],
	"mercearia":[],
	"oficina":[[101,58],[362,44]]}
const PECAS={
	"moinho":[["sacos",42,112],["bica",311,96],["engrenagem",236,56]],
	"remendos":[["remendo",112,112],["cortica",40,80],["malha",239,112]],
	"mercearia":[["cafe",271,206],["peso",128,128],["colcha",383,79],["feijao",25,175],["tabua",120,79],["especiarias",230,80],["conservas",352,206],["caixa",291,157]],
	"teo":[["chapa",72,80],["lampiao",192,64],["agua",261,207],["nassa",119,52],["cartas",80,111],["leito",240,111],["leme",239,57],["candeia",216,72],["cabide",201,176],["nassa",128,204]],
	"oficina":[["encaixes",128,112],["torno",40,80],["cama",364,206],["copa",300,79],["orcamentos",216,80],["oleo",223,126],["painel",165,53],["aparas",25,142],["mesa_casa",360,96],["botija",312,206],["samambaia",383,126]],
	"secagem":[["reserva",39,80]],
	"trancado":[["tear",56,112],["cestos",184,80],["acabamento",280,66]]}
const POSTO={"moinho":Vector2(173,80),"teo":Vector2(80,86),"remendos":Vector2(112,80),"trancado":Vector2(56,88),"secagem":Vector2(165,87),"oficina":Vector2(120,88),"mercearia":Vector2(122,106)}

var fontes_novas:Dictionary={}
var ambiente:="padaria"

static func chave_sala(loc:String,peca:String)->String:
	var familia:="r92_" if loc in ["trancado","secagem"] else "oficio_"
	return "sprites/"+familia+loc+"_"+peca

func carregar(peca:String)->Image:
	if not fontes_novas.has(peca):
		var im:=Art.tex(chave_sala(ambiente,peca)).get_image()
		if im.is_compressed(): im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		fontes_novas[peca]=im
	return fontes_novas[peca]

func pavimentar(a:Image,i:Image,area:Rect2i,origem:=Vector2i.ZERO,tamanho:=Vector2i.ZERO):
	if tamanho==Vector2i.ZERO: tamanho=i.get_size()
	for y in range(0,area.size.y,tamanho.y):
		for x in range(0,area.size.x,tamanho.x):
			var delta:=Vector2i(x,y)
			a.blit_rect(i,Rect2i(origem,tamanho.min(area.size-delta)),area.position+delta)

func por(a:Image,peca:String,x:int,y:int):
	var im:=carregar(peca)
	# Um pano fosco recebe menos luz especular que a tigela à janela.
	# Preservar o alfa e as dobras, sem alterar a textura importada.
	if peca=="linho":
		im=im.duplicate() as Image
		im.adjust_bcs(0.81,1.06,1.0)
	var p:=Vector2i(x-im.get_width()/2,y-im.get_height())
	assert(Rect2i(Vector2i.ZERO,a.get_size()).encloses(Rect2i(p,im.get_size())))
	# A sombra só atenua a luz nos texels do piso sob a base opaca da peça.
	if peca not in ["janela","bandeira","leme","candeia","bascula","caixilho","brasa","broa","farinha","pas","linho"]:
		for u in im.get_width():
			var ponto:=im.get_height()-1
			while ponto>=0 and im.get_pixel(u,ponto).a==0: ponto-=1
			if ponto<im.get_height()-6: continue
			for v in range(1,5):
				var q:=p+Vector2i(u+1,ponto+v)
				if q.x>=a.get_width() or q.y>=a.get_height(): continue
				var cor:=a.get_pixelv(q)
				if cor.a>0:
					var k:float=[0.0,0.48,0.28,0.13,0.05][v]
					a.set_pixelv(q,cor*Color(1-k,1-k,1-k*0.8))
	a.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),p)

# O mesmo veio de madeira reaparece junto à soleira do lado de fora.
# As ombreiras ficam em ambos os lados da largura física, nunca na passagem.
func degrau(perfil:Image,w:int)->Image:
	var madeira:=perfil.duplicate() as Image
	madeira.rotate_90(CLOCKWISE)
	var h:=mini(7,madeira.get_height()-2)
	var bloco:=Image.create(w,h,false,Image.FORMAT_RGBA8)
	pavimentar(bloco,madeira,Rect2i(0,0,w,h),Vector2i(5,1),Vector2i(madeira.get_width()-10,h))
	return bloco

func saida(a:Image,sd:Dictionary,piso:Image,perfil:Image):
	var x:int=sd.saida[0][0]*16
	var y:int=sd.saida[0][1]*16
	var largura:int=16*sd.saida.size()
	pavimentar(a,piso,Rect2i(x,y,largura,16))
	var soleira:=degrau(perfil,largura)
	a.blend_rect(soleira,Rect2i(Vector2i.ZERO,soleira.get_size()),Vector2i(x,y+9))
	for lado in [x-6,x+largura]:
		pavimentar(a,perfil,Rect2i(lado,y,6,16),Vector2i(2,perfil.get_height()-17),Vector2i(6,16))

func entrada_externa(no:Node2D,obj:Dictionary):
	ambiente="teo" if obj.id=="casa_teo" else obj.id
	var porta:Array=[]
	for gatilho in obj.gatilhos:
		if gatilho.tipo=="sala:"+ambiente: porta.append(gatilho.dx)
	assert(not porta.is_empty())
	var perfil:=carregar("batente" if ambiente=="padaria" else "esteio")
	var t:=Sprite2D.new()
	t.name="Soleira"
	t.centered=false
	t.texture=ImageTexture.create_from_image(degrau(perfil,16*porta.size()))
	t.position=Vector2((obj.x+porta.min())*16,-1)
	no.add_child(t)

func padaria(sd:Dictionary,sem_moveis:bool)->Image:
	var a:=Image.create(sd.w*16,sd.h*16,false,Image.FORMAT_RGBA8)
	# Os dois originais são exclusivos desta padaria e têm 112 × 64 nativos.
	# Arenito retém as fiadas. O grés contribui apenas com o grão de superfície.
	var arenito:=carregar("arenito")
	var p:=arenito.duplicate() as Image
	var esmalte:=carregar("gres")
	assert(p.get_size()==esmalte.get_size())
	for j in p.get_height():
		for i in p.get_width():
			var base:=arenito.get_pixel(i,j)
			var cor:=base.lerp(esmalte.get_pixel(i,j),0.18)
			# Apenas o tom da argamassa. Trazer luz das duas faces vizinhas
			# sem apagar as juntas em T nem mexer na superfície da lajota.
			if base==arenito.get_pixel(0,0):
				var lado:=Vector2i.RIGHT if j%16 else Vector2i.DOWN
				var uv:=Vector2i(i,j)
				var tom:=Color(0,0,0,0)
				for sinal in [-1,1]:
					var q:=uv+lado*int(sinal)
					q=(q+arenito.get_size())%arenito.get_size()
					tom+=arenito.get_pixelv(q)*0.5
				cor=cor.lerp(tom,0.45)
			p.set_pixel(i,j,cor)
	var t:=carregar("lambril")
	var poste:=carregar("batente")
	var viga:=poste.duplicate() as Image
	viga.rotate_90(CLOCKWISE)
	# Retorno alto na parede de fundo do salão, longe do vão de serviço.
	pavimentar(a,t,Rect2i(231,112,73,48),Vector2i.ZERO,Vector2i(73,48))
	pavimentar(a,viga,Rect2i(225,112,87,7),Vector2i(8,2),Vector2i(36,7))
	for x in [224,304]:
		pavimentar(a,poste,Rect2i(x,112,8,48),Vector2i(2,7),Vector2i(8,39))
		a.blend_rect(poste,Rect2i(1,52,8,8),Vector2i(x,112))
	for setor in sd.alas:
		var z:Array=sd.alas[setor]
		var area:=Rect2i(z[0]*16,z[1]*16,(z[2]-z[0]+1)*16,(z[3]-z[1]+1)*16)
		var alt:=16 if setor=="salao" else 48
		var x:=area.position.x
		var y:=area.position.y-alt
		pavimentar(a,p,area)
		pavimentar(a,t,Rect2i(x,y,area.size.x,alt),Vector2i(0,48-alt),Vector2i(96,alt))
		# O recuo permite subir a alvenaria da direita sem tapar a cozinha.
		for borda in [y,area.end.y]:
			var largura:=88 if setor=="salao" and borda==y else area.size.x+16
			pavimentar(a,viga,Rect2i(x-8,borda,largura,8),Vector2i(8,2),Vector2i(36,8))
		for i in 4:
			for u in range(x,area.end.x):
				var cor:=a.get_pixel(u,area.position.y+i)
				a.set_pixel(u,area.position.y+i,cor.lerp(cor*Color(0.49,0.59,0.78),[0.8,0.5,0.26,0.10][i]))
		for lado in [x-8,area.end.x]:
			pavimentar(a,poste,Rect2i(lado,y,8,area.end.y-y+8),Vector2i(2,7),Vector2i(8,39))
			for canto in [y,area.end.y]:
				a.blend_rect(poste,Rect2i(1,52,8,8),Vector2i(lado,canto))
	# Requadro do vão e alizares do mesmo carvalho. Peitoril protege a base do vidro.
	for cx in [54,198]:
		for dx in [-22,18]:
			pavimentar(a,poste,Rect2i(cx+dx,23,4,40),Vector2i(2,8),Vector2i(4,40))
		for y in [22,59]:
			pavimentar(a,viga,Rect2i(cx-23,y,46,5),Vector2i(8,2),Vector2i(46,5))
	for porta in sd.estrutura.portas_internas:
		for xy in porta.cells: pavimentar(a,p,Rect2i(xy[0]*16,xy[1]*16,16,16))
	saida(a,sd,p,poste)
	por(a,"janela",54,61)
	por(a,"janela",198,61)
	if sem_moveis: return a
	por(a,"pas",102,61)
	por(a,"farinha",267,148)
	por(a,"reserva",34,80)
	por(a,"abobada",144,96)
	# Retirar a brasa fixa do recorte. Prolongar o próprio fundo escuro do forno.
	var forno:=carregar("abobada")
	a.blit_rect(forno,Rect2i(18,41,23,6),Vector2i(133,76))
	por(a,"preparo",200,80)
	por(a,"linho",198,81)
	# O fundo do cesto penetra três pixels no tampo e sombreia a aba.
	por(a,"aparador",162,178)
	por(a,"cestos",162,155)
	por(a,"expositor",184,192)
	return a


func fases()->Array[Texture2D]:
	var imagens:Array[Texture2D]=[]
	for nome in ["","brasa","broa"]:
		var fogo:=Image.create(36,24,false,Image.FORMAT_RGBA8)
		if nome!="": por(fogo,nome,18,23)
		imagens.append(ImageTexture.create_from_image(fogo))
	return imagens

# A área opaca da loja continua com 126 × 113. O beiral anterior é
# substituído sobre a própria moldura. Nada aqui muda a projeção da porta.
func venda(base:Texture2D)->Texture2D:
	ambiente="mercearia"
	var a:=base.get_image()
	if a.is_compressed(): a.decompress()
	a.convert(Image.FORMAT_RGBA8)
	assert(a.get_size()==Vector2i(126,113))
	# Continuar o vão por trás do recorte festonado, sem faixas azuis.
	var vao:=a.get_region(Rect2i(11,79,49,2))
	pavimentar(a,vao,Rect2i(11,69,49,10))
	for lugar in [["toldo",10,64],["portinhola",83,77],["pratos",47,17]]:
		var parte:=carregar(lugar[0])
		a.blend_rect(parte,Rect2i(Vector2i.ZERO,parte.get_size()),Vector2i(lugar[1],lugar[2]))
	return ImageTexture.create_from_image(a)

func secador(a:Image):
	por(a,"portico",168,112)

func montar(identificador:String,sd:Dictionary,sem_moveis:=false)->Image:
	ambiente=identificador
	if ambiente=="padaria": return padaria(sd,sem_moveis)
	var compacta:=not sd.has("alas")
	var alas:Dictionary=sd.get("alas",{})
	if compacta:
		# As plantas da vila desta revisão ainda não têm os dois anexos.
		alas={"vao":[1,4,13,8]} if ambiente=="oficina" else {"loja":[1,8,14,10],"estoque":[1,4,14,5]}
	var extensa:bool=alas.has("redes") or alas.has("familia") or alas.has("quarto")
	var a:=Image.create(sd.w*16,sd.h*16,false,Image.FORMAT_RGBA8)
	var piso:=carregar({"remendos":"conves","mercearia":"piso_ceramico"}.get(ambiente,"piso"))
	if ambiente=="oficina":
		var ardosia:=carregar("ardosia")
		assert(ardosia.get_size()==piso.get_size())
		piso=piso.duplicate() as Image
		for y in piso.get_height():
			for x in piso.get_width():
				piso.set_pixel(x,y,ardosia.get_pixel(x,y).lerp(piso.get_pixel(x,y),0.21))
	var parede:=carregar("parede")
	var perfil:=carregar("esteio")
	var eixo:int=(perfil.get_width()-7)/2
	var travessa:=perfil.duplicate() as Image
	travessa.rotate_90(CLOCKWISE)
	var l:int=perfil.get_height()-16
	assert(eixo>=0 and l>=10)
	for nome in alas:
		var z:Array=alas[nome]
		var r:=Rect2i(16*z[0],16*z[1],16*(z[2]+1-z[0]),16*(z[3]+1-z[1]))
		var alt:int=mini(parede.get_height(),mini(r.position.y,{"vento":16,"quarto":28,"redes":28,"galeria":28}.get(nome,48)))
		var base:=r.position-Vector2i(0,alt)
		var tamanho:=Vector2i(r.size.x,alt)
		# A parede da loja contém uma janela no centro. Manter uma por ala exterior.
		if ambiente=="mercearia":
			pavimentar(a,parede,Rect2i(base,tamanho),Vector2i(0,32-alt),Vector2i(35,alt))
			if nome in ["familia","estoque"]:
				var alvo:=Vector2i(base.x+(r.size.x-112)/2,base.y)
				if nome=="estoque": alvo.x+=22
				a.blit_rect(parede,Rect2i(0,32-alt,112,alt),alvo)
		else:
			pavimentar(a,parede,Rect2i(base,tamanho),Vector2i(0,parede.get_height()-alt),Vector2i(parede.get_width(),alt))
			if ambiente=="remendos" and nome=="baia":
				# Pé-direito para a bandeira sem mover o piso nem avançar no vão.
				base.y-=16
				alt+=16
				pavimentar(a,parede,Rect2i(base.x,base.y,r.size.x,16),Vector2i.ZERO,Vector2i(parede.get_width(),16))
		pavimentar(a,piso,r)
		# A luz cai no encontro do rodapé com o piso, mantendo os veios.
		for y in 4:
			for x in range(r.position.x,r.end.x):
				var ponto:=Vector2i(x,r.position.y+y)
				a.set_pixelv(ponto,a.get_pixelv(ponto).darkened([0.35,0.23,0.11,0.05][y]))
		for y in [base.y,r.end.y]:
			pavimentar(a,travessa,Rect2i(base.x-7,y,r.size.x+14,6),Vector2i(9,eixo),Vector2i(l,6))
		for x in [base.x-7,r.end.x]:
			pavimentar(a,perfil,Rect2i(x,base.y,7,alt+r.size.y+6),Vector2i(eixo,9),Vector2i(7,l))
			for y in [base.y,r.end.y-2]:
				a.blend_rect(perfil,Rect2i(eixo,perfil.get_height()-9,7,8),Vector2i(x,y))
	for porta in sd.get("estrutura",{}).get("portas_internas",[]):
		for xy in porta.cells:
			var t:=Vector2i(xy[0]*16,xy[1]*16)
			pavimentar(a,piso,Rect2i(t,Vector2i(16,16)),Vector2i(t.x%64,0),Vector2i(16,16))
	saida(a,sd,piso,perfil)
	if sem_moveis: return a
	for janela in ABERTURAS[ambiente]:
		if compacta and janela[0]>a.get_width(): continue
		var tipo:String={"moinho":"caixilho","oficina":"bascula"}.get(ambiente,"janela")
		if ambiente=="remendos" and janela[0]>192: tipo="bandeira"
		por(a,tipo,janela[0],janela[1])
	if ambiente=="mercearia":
		var mov:=carregar("peso")
		# Módulos do próprio expositor novo. A balança é única sobre 12 células sólidas.
		for x in [32,177]:
			a.blend_rect(mov,Rect2i(0,19,47,22),Vector2i(x,106))
		var estante:=carregar("estoque")
		a.blend_rect(estante,Rect2i(0,0,24,25),Vector2i(28,34))
		a.blend_rect(estante,Rect2i(64,0,24,25),Vector2i(185,34))
		if extensa: a.blend_rect(estante,Rect2i(30,0,28,25),Vector2i(330,118))
		if extensa: a.blend_rect(mov,Rect2i(0,20,48,21),Vector2i(288,43))
	if ambiente=="secagem": secador(a)
	if ambiente=="teo":
		# Vão de acesso ao galpão em (1,3), com batentes da sala de cartas.
		# Recortar o vão até a soleira real. A sombra interna vem do fundo da sala.
		a.fill_rect(Rect2i(16,11,16,35),Color.TRANSPARENT)
		var vao:=carregar("esteio")
		for lado in [10,32]:
			pavimentar(a,vao,Rect2i(lado,10,6,38),Vector2i(2,8),Vector2i(6,32))
		var patamar:=degrau(vao,16)
		a.blend_rect(patamar,Rect2i(0,0,16,7),Vector2i(16,46))
		pavimentar(a,parede,Rect2i(13,7,22,4),Vector2i(0,44),Vector2i(22,4))
	if ambiente=="moinho":
		# Suportes na parede do eixo e sombra sob os pés da máquina.
		for x in [222,244]:
			pavimentar(a,perfil,Rect2i(x,18,6,46),Vector2i(eixo,9),Vector2i(6,l))
		# Eixo superior fixo na parede. O prisma vertical desce até a moega.
		# Fica no plano do fundo, atrás do avatar, sem mudar o recorte do corpo.
		var eixo_alto:=carregar("arvore")
		a.blend_rect(eixo_alto,Rect2i(6,0,76,13),Vector2i(164,32))
		var acoplamento:=eixo_alto.get_region(Rect2i(14,2,25,9))
		acoplamento.rotate_90(CLOCKWISE)
		a.blend_rect(acoplamento,Rect2i(0,0,9,25),Vector2i(166,40))
		a.blend_rect(eixo_alto,Rect2i(5,0,12,13),Vector2i(164,32))
		for x in [150,184]:
			for u in 11:
				for v in 3:
					a.set_pixel(x+u,109+v,a.get_pixel(x+u,109+v).darkened(0.47-0.14*v))
	if ambiente=="mercearia" and not extensa:
		por(a,"conservas",224,173)
	for obj in PECAS[ambiente]:
		# Largura livre não implica que a planta inclua a parte residencial.
		if not extensa:
			if ambiente=="teo" and (obj[0] in ["lampiao","agua","cabide"] or obj[2]>180): continue
			if ambiente=="oficina" and obj[0] in ["cama","copa","mesa_casa","botija","samambaia"]: continue
			if ambiente=="mercearia" and obj[0] in ["cafe","colcha","conservas","caixa"]: continue
		if obj[1]>a.get_width() or obj[2]>a.get_height():
			assert(not extensa)
			continue
		var x:int=obj[1]
		if ambiente=="oficina" and compacta:
			if obj[0]=="orcamentos": x=201
			if obj[0]=="oleo": x=214
		por(a,obj[0],x,obj[2])
	if ambiente=="oficina":
		por(a,"plaina",129,87)
	return a

func maquina()->ImageTexture:
	var im:=carregar("tremonha")
	var rec:=Image.create(47,56,false,Image.FORMAT_RGBA8)
	rec.blit_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),Vector2i(0,56-im.get_height()))
	return ImageTexture.create_from_image(rec)

# A abertura de ventilação do depósito fica sobre a água baixa do telheiro.
# Recorte da primeira empena da folha, sem os outros dois estudos de vão.
static func telheiro(base:Texture2D)->Image:
	var telhado:=base.get_image()
	var mansarda:=Art.tex("sprites/oficio_rua_carpintaria").get_image()
	var placa:=Image.create(telhado.get_width(),telhado.get_height()+8,false,Image.FORMAT_RGBA8)
	telhado.convert(Image.FORMAT_RGBA8)
	mansarda.convert(Image.FORMAT_RGBA8)
	placa.blit_rect(telhado,Rect2i(Vector2i.ZERO,telhado.get_size()),Vector2i(0,8))
	placa.blend_rect(mansarda,Rect2i(0,0,38,37),Vector2i(6,0))
	return placa
