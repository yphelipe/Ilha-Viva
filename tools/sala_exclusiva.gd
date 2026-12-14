extends "vistas_luz_broa.gd"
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
	a.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),p)

func prova(sd:Dictionary)->Image:
	var a:=Image.create(sd.w*16,sd.h*16,false,Image.FORMAT_RGBA8)
	var p:=carregar("ladrilho")
	var t:=carregar("parede")
	for setor in sd.alas:
		var z:Array=sd.alas[setor]
		var area:=Rect2i(z[0]*16,z[1]*16,(z[2]-z[0]+1)*16,(z[3]-z[1]+1)*16)
		var alt:=16 if setor=="salao" else 48
		var x:=area.position.x
		var y:=area.position.y-alt
		# Reservar o filete iluminado para a incidência das janelas.
		var opacos:=[0,2,3,4,7,8,9,11,12,13,14,16,17,18,19,21,22,23]
		for u in range(x,area.end.x,16):
			for v in range(area.position.y,area.end.y,16):
				var idx:int=opacos[hash(Vector2i(u,v))%opacos.size()]
				if Vector2i(u,v) in [Vector2i(48,80),Vector2i(64,64),Vector2i(192,80)]: idx=1
				a.blit_rect(p,Rect2i(idx%6*16,idx/6*16,16,16),Vector2i(u,v))
		pavimentar(a,t,Rect2i(x,y,area.size.x,alt),Vector2i(0,48-alt),Vector2i(96,alt))
		for borda in [y,area.end.y]:
			pavimentar(a,t,Rect2i(x-8,borda,area.size.x+16,6),Vector2i.ZERO,Vector2i(96,6))
		for lado in [x-8,area.end.x]:
			pavimentar(a,t,Rect2i(lado,y,8,area.end.y-y+6),Vector2i(0,0),Vector2i(8,6))
	for porta in sd.estrutura.portas_internas:
		for xy in porta.cells: pavimentar(a,p,Rect2i(xy[0]*16,xy[1]*16,16,16))
	for xy in sd.saida: pavimentar(a,p,Rect2i(xy[0]*16,xy[1]*16,16,16))
	por(a,"janela",54,61)
	por(a,"janela",198,61)
	por(a,"reserva",34,80)
	por(a,"forno",144,96)
	por(a,"preparo",200,80)
	por(a,"papeleira",160,172)
	por(a,"vitrine",184,192)
	return a

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://prova_sala.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	s.loc=ambiente
	s.pos=F._centro(POSICOES[ambiente])
	s.facing="cima"
	s.minute=720
	s.clima="sol"
	s.clima_forcado="sol"
	m._process(0)
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
		await RenderingServer.frame_post_draw
	var sala:Node=m.world._salas_nodes[ambiente]
	var sp:Sprite2D=sala.get_child(1)
	assert(sp.material==m.world.fornada.materiais[ambiente])
	var nova:=prova(s.lay.sala_dados(ambiente))
	assert(nova.get_size()==Vector2i(sp.texture.get_size()))
	sp.texture=ImageTexture.create_from_image(nova)
	m.world.fornada.boca.hide()
	for pose in ["dia","noite","entrada","balcao"]:
		s.pos=F._centro({"entrada":Vector2i(16,13),"balcao":Vector2i(11,12)}.get(pose,POSICOES[ambiente]))
		s.minute=1260 if pose=="noite" else 720
		for k in [1,2]:
			root.size=Vector2i(576,270)*k
			await process_frame
			m._process(0)
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await RenderingServer.frame_post_draw
			assert(m.hud.visible and m.touch.visible and sala.is_visible_in_tree() and s._pe_livre(s.pos))
			assert(not m.world.fornada.boca.is_visible_in_tree())
			var img:=root.get_texture().get_image()
			assert(img.save_png(saida.path_join("%s_%s_%dx.png"%[ambiente,pose,k]))==OK)
			print("SALA ",s.avatar," ",pose," ",s.pos," ",s.minute," ",k," ",s.contexto().get("rotulo",""))
	print("SALA_EXCLUSIVA_OK ",ambiente," ",s.avatar)
	await encerrar()
	quit()
