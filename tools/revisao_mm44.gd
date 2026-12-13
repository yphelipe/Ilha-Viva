extends "quintal_mm44.gd"
## Inspeção de Jarbas. Composição nativa em memória, sem exportar arte.
const FOLHAS := {
	"f0da95":"92a553", "ffcd77":"80a656", "d6b46b":"6c9450",
	"ed932c":"39654f", "aca94d":"588048"
}
const BARRO := {
	"66402e":"8a5e3f", "452821":"452821", "2c2327":"2c2327",
	"964a3c":"b08458", "702e2b":"964a3c"
}

func acervo(id:String) -> Image:
	var a:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets["sprites/"+id]
	assert(a.status=="candidato" and FileAccess.get_sha256(OS.get_environment("MM43_RAIZ").path_join(a.file))==a.sha256)
	return W.Art.tex("sprites/"+id).get_image()

func trocar(im:Image, area:Rect2i, mapa:Dictionary):
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var c:=im.get_pixel(x,y)
			if c.a>0 and mapa.has(c.to_html(false)):
				im.set_pixel(x,y,Color(mapa[c.to_html(false)]))

func suporte_safra(_original:Image) -> Image:
	# Excluir o ponto que já tinha exatamente a cor da fruta na MM43.
	return super.textura("copa_citrus").get_image()

func textura(nome:String) -> Texture2D:
	var original:=super.textura(nome)
	if etapa=="original":
		return original
	var im:=original.get_image()
	if nome=="copa_citrus":
		# A máscara de safra entra depois, mantendo o laranja só nos frutos.
		trocar(im,Rect2i(0,0,46,35),FOLHAS)
	else:
		var teto:=acervo("galinheiro_g8")
		trocar(teto,Rect2i(1,8,88,27),BARRO)
		im.blit_rect(teto,Rect2i(1,8,88,27),Vector2i(3,10))
		trocar(im,Rect2i(2,5,90,5),{"bd6f57":"8a5e3f","964a3c":"66402e"})
		# Duas cabeceiras com encaixe central, sem comprimir a textura.
		var madeira:=acervo("mov_rural_cocho")
		for x in [0,1]:
			im.blit_rect(madeira,Rect2i(29*x,0,16,7),Vector2i(31+16*x,62))
			im.blit_rect(madeira,Rect2i(29*x,16,16,4),Vector2i(31+16*x,69))
		trocar(im,Rect2i(31,69,32,4),{"ffcd77":"8a5e3f","f0da95":"b08458","d6b46b":"66402e","b08458":"452821"})
	return ImageTexture.create_from_image(im)

func fachada():
	super.fachada()
	var srv:=w._servico
	if etapa=="original":
		for parte in srv.cocho.get_children():
			parte.region_rect=Rect2(147,65,12,3)
		srv.racao_servida.self_modulate=Color(1.0,0.94,0.73)
		return
	var palha:=acervo("interior_celeiro_f1")
	var interior:=palha.get_region(Rect2i(142,65,28,4))
	var tx:=ImageTexture.create_from_image(interior)
	for parte in srv.cocho.get_children():
		parte.texture=tx
		parte.region_enabled=false
		parte.position=Vector2(-14,-12)
		parte.self_modulate=Color(1.26,1.07,0.62) if parte==srv.racao_servida else Color(0.19,0.15,0.14)
	# Viga e postes da baia existente sustentam a peça sem a grade.
	for parte in srv.abrigo.get_children():
		if parte is Sprite2D and parte.region_rect.size==Vector2(21,18):
			parte.hide()
	# Prolongamento da água com a mesma trama. Linha de junção, sombra
	# na viga e encontro dos pilares em y=97. Sem grade nem retalho.
	var g8:=acervo("galinheiro_g8")
	trocar(g8,Rect2i(1,8,88,27),BARRO)
	var t:=ImageTexture.create_from_image(g8)
	var teto:=srv._parte(srv.abrigo,t,Rect2i(1,18,38,16),Vector2(0,-47))
	teto.self_modulate=Color(0.91,0.86,0.83)
	srv._parte(srv.abrigo,t,Rect2i(6,33,38,2),Vector2(0,-31)).self_modulate=Color(0.65,0.59,0.53)
	var area:=Rect2(teto.global_position,teto.region_rect.size)
	assert(area.end.y==98 and not area.intersects(srv.porta_ovos) and not area.intersects(srv.rampa))

func rodar():
	pasta=OS.get_environment("MM44_OUT")
	root.content_scale_size=Vector2i(576,324)
	for modo in ["original","revisao"]:
		etapa=modo
		preparar()
		await foto("frutos")
		await conferir()
		w.queue_free()
		await process_frame
	for cena in ["frutos","vazio","servido","cheio","ampliado","chuva","noite","atras","colhido"]:
		par("original_"+cena,"revisao_"+cena,cena)
	par("revisao_frutos","revisao_sem_frutos","colheita")
	par("revisao_vazio","revisao_servido","racao")
	par("revisao_vazio20","revisao_servido20","racao20")
	par("original_sem_frutos","revisao_sem_frutos","folhas")
	for modo in ["original","revisao"]:
		assert(diferenca(modo,"frutos","sem_frutos",Rect2i(420,9,46,55))==120)
		for lado in ["","20"]:
			var n:=diferenca(modo,"vazio"+lado,"servido"+lado,Rect2i(303,115,32,12))
			print("COCHO_VISIVEL ",modo," ",lado," ",n)
			if modo=="revisao":
				assert(n>=40)
	print("REVISAO_MM44_OK")
	quit()

func foto(nome:String):
	if nome=="servido":
		s.pos=F._centro(Vector2i(20,8))
		await super.foto("servido20")
		s.pos=F._centro(Vector2i(19,8))
	await super.foto(nome)
	if nome=="colhido":
		s.pos=F._centro(Vector2i(18,10))
		s.facing="baixo"
		w.atualizar(0.1)
		await super.foto("sem_frutos")
		s.pos=F._centro(Vector2i(19,8))
		s.facing="cima"
		w.atualizar(0.1)
		await super.foto("vazio")
		s.pos=F._centro(Vector2i(20,8))
		await super.foto("vazio20")
	if nome=="ampliado":
		assert(w._servico.abrigo.visible)
		for x in range(18,22):
			var pe:=Vector2i(x,8)
			assert(not s.lay.bloqueada(pe))
			assert(s.lay.bloqueada(pe+Vector2i.UP)==(x!=18))
			var toque:Vector2=[Vector2(294,109),Vector2(311,121),Vector2(325,121),Vector2(342,121)][x-18]
			assert(w.manejo_sob_toque(toque,pe)==pe+Vector2i.UP)
		assert(s.bando.acesso==Vector2i(21,8))

func par(esquerda:String,direita:String,nome:String):
	var dupla:=Image.create(1152,324,false,Image.FORMAT_RGBA8)
	var x:=0
	for id in [esquerda,direita]:
		var im:=Image.load_from_file(pasta.path_join(id+"_1x.png"))
		assert(im.get_size()==Vector2i(576,324))
		im.convert(Image.FORMAT_RGBA8)
		dupla.blit_rect(im,Rect2i(0,0,576,324),Vector2i(x,0))
		x+=576
	assert(dupla.save_png(pasta.path_join("par_"+nome+".png"))==OK)


func diferenca(modo:String,a:String,b:String,area:Rect2i) -> int:
	var antes:=Image.load_from_file(pasta.path_join(modo+"_"+a+"_1x.png")).get_region(area)
	var depois:=Image.load_from_file(pasta.path_join(modo+"_"+b+"_1x.png")).get_region(area)
	var n:=0
	for x in area.size.x:
		for y in area.size.y:
			if antes.get_pixel(x,y)!=depois.get_pixel(x,y):
				n+=1
	return n
