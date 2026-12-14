extends RefCounted
## Apenas inspeção. Lê candidatos externos ao pacote e troca o fundo no nó real da sala.
var fontes_novas:Dictionary={}
var ambiente:="padaria"

func carregar(peca:String)->Image:
	if not fontes_novas.has(peca):
		var caminho:=ProjectSettings.globalize_path("res://").path_join("../art_candidatos/oficios_exclusivos/oficio_%s_%s.png"%[ambiente,peca]).simplify_path()
		var im:=Image.load_from_file(caminho)
		assert(im!=null and not im.is_empty(),peca)
		im.convert(Image.FORMAT_RGBA8)
		fontes_novas[peca]=im
		print("FONTE ",peca," ",im.get_size()," ",FileAccess.get_sha256(caminho))
	return fontes_novas[peca]

func pavimentar(a:Image,i:Image,area:Rect2i,origem:=Vector2i.ZERO,tamanho:=Vector2i.ZERO):
	if tamanho==Vector2i.ZERO: tamanho=i.get_size()
	for y in range(0,area.size.y,tamanho.y):
		for x in range(0,area.size.x,tamanho.x):
			var delta:=Vector2i(x,y)
			a.blit_rect(i,Rect2i(origem,tamanho.min(area.size-delta)),area.position+delta)

func por(a:Image,peca:String,x:int,y:int):
	var im:=carregar(peca)
	var p:=Vector2i(x-im.get_width()/2,y-im.get_height())
	assert(Rect2i(Vector2i.ZERO,a.get_size()).encloses(Rect2i(p,im.get_size())))
	# A sombra só atenua a luz nos texels do piso sob a base opaca da peça.
	if peca not in ["janela","brasa","broa"]:
		for u in im.get_width():
			var ponto:=im.get_height()-1
			while ponto>=0 and im.get_pixel(u,ponto).a==0: ponto-=1
			if ponto<im.get_height()-6: continue
			for v in range(1,4):
				var q:=p+Vector2i(u+1,ponto+v)
				var cor:=a.get_pixelv(q)
				if cor.a>0: a.set_pixelv(q,cor.darkened([0.0,0.34,0.19,0.08][v]))
	a.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),p)

func prova(sd:Dictionary)->Image:
	var a:=Image.create(sd.w*16,sd.h*16,false,Image.FORMAT_RGBA8)
	var p:=carregar("lajota")
	var t:=carregar("parede")
	var poste:=carregar("batente")
	var viga:=poste.duplicate() as Image
	viga.rotate_90(CLOCKWISE)
	for setor in sd.alas:
		var z:Array=sd.alas[setor]
		var area:=Rect2i(z[0]*16,z[1]*16,(z[2]-z[0]+1)*16,(z[3]-z[1]+1)*16)
		var alt:=16 if setor=="salao" else 48
		var x:=area.position.x
		var y:=area.position.y-alt
		pavimentar(a,p,area)
		pavimentar(a,t,Rect2i(x,y,area.size.x,alt),Vector2i(0,48-alt),Vector2i(96,alt))
		for borda in [y,area.end.y]:
			pavimentar(a,viga,Rect2i(x-8,borda,area.size.x+16,6),Vector2i(8,2),Vector2i(36,6))
		for lado in [x-8,area.end.x]:
			pavimentar(a,poste,Rect2i(lado,y,8,area.end.y-y+6),Vector2i(2,7),Vector2i(8,39))
			for canto in [y,area.end.y-2]:
				a.blend_rect(poste,Rect2i(1,52,8,8),Vector2i(lado,canto))
	for porta in sd.estrutura.portas_internas:
		for xy in porta.cells: pavimentar(a,p,Rect2i(xy[0]*16,xy[1]*16,16,16))
	for xy in sd.saida: pavimentar(a,p,Rect2i(xy[0]*16,xy[1]*16,16,16))
	por(a,"janela",54,61)
	por(a,"janela",198,61)
	por(a,"reserva",34,80)
	por(a,"abobada",144,96)
	# Retirar a brasa fixa do recorte. Prolongar o próprio fundo escuro do forno.
	var forno:=carregar("abobada")
	a.blit_rect(forno,Rect2i(18,41,23,6),Vector2i(133,76))
	por(a,"preparo",200,80)
	por(a,"papeleira",160,174)
	por(a,"expositor",184,192)
	return a


func instalar(m,s):
	var sala:Node=m.world._salas_nodes[ambiente]
	var sp:Sprite2D=sala.get_child(1)
	var f=m.world.fornada
	assert(sp.material==f.materiais[ambiente])
	var nova:=prova(s.lay.sala_dados(ambiente))
	assert(nova.get_size()==Vector2i(sp.texture.get_size()))
	sp.texture=ImageTexture.create_from_image(nova)
	sp.material.set_shader_parameter("abertura_a",Vector4(54,40,15,72))
	sp.material.set_shader_parameter("abertura_b",Vector4(198,40,14,74))
	f.fases.clear()
	for nome in ["","brasa","broa"]:
		var fogo:=Image.create(36,24,false,Image.FORMAT_RGBA8)
		if nome!="": por(fogo,nome,18,23)
		f.fases.append(ImageTexture.create_from_image(fogo))
	f.boca.position=Vector2(144,70)
	assert(fontes_novas.size()==11)
