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
		colar(a,PAO,11,0,16,11,83,56)
		return ImageTexture.create_from_image(a)
	var b:=Image.create(96,84,false,Image.FORMAT_RGBA8)
	# Alvenaria de pedra, travessa escura e porta dupla. Roda no bordo do rio.
	for x in [1,31,61,65]:
		colar(b,"interior_casa_d",206,129,30,21,x,63)
	for x in [1,31,61,65]:
		colar(b,"celeiro_f3",21,54,30,24,x,39)
	colar(b,"celeiro_f3",73,46,40,35,36,48)
	colar(b,"oficina_f1",26,0,96,42,0,0)
	colar(b,REDES,181,21,30,22,5,42)
	colar(b,"mov_loja_sacos",0,0,19,29,77,55)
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

func sala(loc:String,sd:Dictionary,sem_moveis:=false)->Image:
	var a:=Image.create(int(sd.w)*16,int(sd.h)*16,false,Image.FORMAT_RGBA8)
	var material:String=sd.arte.trim_prefix("sprites/")
	for setor in sd.alas:
		var z:Array=sd.alas[setor]
		var area:=Rect2i(z[0]*16,z[1]*16,(z[2]-z[0]+1)*16,(z[3]-z[1]+1)*16)
		var topo:=area.position.y
		var alt:=mini(48,topo)
		if setor in ["salao","vento"]: alt=16
		var fonte:String={"cozinha":OFICINA,"despensa":GRAO,"roda":SECA,"nicho":BAKO}.get(setor,material)
		painel(a,fonte,area)
		if alt==16:
			for x in range(area.position.x,area.end.x,16):
				colar(a,LOJA,39,93,16,16,x,topo-alt)
		elif fonte==SECA:
			# Centralizar o conjunto inteiro de janelas. Não cortar o caixilho no recuo.
			var largura:=72 if area.size.x<144 else 144
			var sobra:=(area.size.x-largura)/2
			for borda in [area.position.x,area.end.x-sobra]:
				for i in range(0,sobra,8):
					colar(a,SECA,16,12,mini(8,sobra-i),alt,borda+i,topo-alt)
			colar(a,SECA,18,12,largura,alt,area.position.x+sobra,topo-alt)
		else:
			painel(a,fonte,Rect2i(area.position.x,topo-alt,area.size.x,alt),true)
		for x in [area.position.x-6,area.end.x]:
			for j in range(topo-alt,area.end.y,48):
				colar(a,LOJA,123,6,6,mini(48,area.end.y-j),x,j)
		for x in range(area.position.x,area.end.x,16):
			colar(a,REDES,20,6,16,7,x,topo-alt)
			colar(a,"interior_casa_d",32,168,16,8,x,area.end.y)
	for porta in sd.estrutura.portas_internas:
		for xy in porta.cells:
			var u:=int(xy[0])*16
			var v:=int(xy[1])*16
			# Soleira de madeira em toda a largura livre. Guarnição do lado sólido.
			colar(a,GRAO,100,144,16,16,u,v)
			var vertical:bool="vento" in porta.liga or "salao" in porta.liga
			if vertical:
				for borda in [u-4,u+16]: colar(a,LOJA,123,6,4,16,borda,v)
			else:
				for borda in [v-4,v+16]: colar(a,REDES,20,6,16,4,u,borda)
	for xy in sd.saida:
		colar(a,GRAO,100,144,16,16,xy[0]*16,xy[1]*16)
	if sem_moveis: return a
	match loc:
		"teo":
			colar(a,TEO,4,4,134,63,4,0)
			colar(a,TEO,46,70,53,35,46,70)
			colar(a,TEO,140,34,33,70,223,42)
			colar(a,TEO,117,4,22,35,185,24)
		"remendos":
			colar(a,"malha_pendente_mm48",0,0,60,48,201,60)
			colar(a,"cofo_redes_mm48",0,0,28,30,250,81)
		"trancado":
			colar(a,"bancada_enseada_fibras",0,0,47,35,256,29)
		"secagem":
			colar(a,"tendal_enseada_fibras",0,0,68,42,24,28)
		"padaria": padaria(a)
		"moinho":
			colar(a,LOJA,206,132,42,44,14,69)
			colar(a,GRAO,175,12,47,56,149,54)
			colar(a,GRAO,18,32,32,49,17,58)
			colar(a,"mov_benef_prensa",0,11,39,31,217,31)
			for x in [286,308]: colar(a,LOJA,9,148,26,30,x,65)
	return a

func padaria(a:Image):
	colar(a,LOJA,206,132,42,44,15,36)
	colar(a,"mov_benef_mesa_preparo",0,0,49,46,175,34)
	colar(a,"icone32_fuba",0,0,18,23,184,26)
	for y in [140,155]: colar(a,LOJA,37,93,31,28,144,y)
	colar(a,LOJA,37,82,81,39,143,153)
	colar(a,PAO,10,0,17,12,162,151)
	colar(a,LOJA,102,82,24,17,199,153)
	colar(a,"mercearia_f1",36,1,56,31,116,49)
	colar(a,"mercearia_f1",18,12,56,10,116,69)
	colar(a,"mercearia_f1",28,0,37,17,126,32)
	colar(a,"casa_d",25,5,14,21,137,13)
	colar(a,"interior_oficina_f1",79,89,65,6,112,47)
	for i in range(3):
		colar(a,"interior_casa_d",206,129,30,21,112+17*i,74)
	for i in range(3):
		var b:=Image.create(30,16,false,Image.FORMAT_RGBA8)
		colar(b,"mov_casad_lareira",0,0,30,16,0,0)
		if i!=1:
			for k in range(4): colar(b,"mov_casad_lareira",6,6,3,7,10+k*3,6)
		if i==2: colar(b,PAO,11,0,16,11,7,3)
		fases.append(ImageTexture.create_from_image(b))

func montar(no:Node2D,loc:String):
	if loc=="padaria":
		boca=Sprite2D.new()
		boca.position=Vector2(133,80)
		no.add_child(boca)
	if loc=="moinho":
		saco=Sprite2D.new()
		saco.position=Vector2(326,74)
		saco.texture=Art.tex("sprites/icone32_fuba")
		no.add_child(saco)
		grao=Sprite2D.new()
		grao.position=Vector2(173,68)
		grao.texture=Art.tex("sprites/icone32_milho")
		no.add_child(grao)

func atualizar(s:Object,dt:float):
	if is_instance_valid(boca) and s.loc=="padaria":
		boca.texture=fases[Broa.estado(s,Broa.FORNO)]
	if is_instance_valid(saco) and s.loc=="moinho":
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

