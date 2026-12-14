extends "vistas_luz_broa.gd"
## Dois formatos lógicos da mesma partida. Foto do controle histórico só por opção.
var controle:=OS.has_environment("HUD_ANTES")
var total:=0

func conferir(nome:String,livre:bool):
	if not livre:
		print("INTERSECAO ",nome)
		assert(controle,nome)
	total+=1

func foto_hud(id:String,c:Vector2i,nome:String):
	s.loc=id
	s.pos=F._centro(c)
	s.facing="cima"
	s.minute=720
	s.clima="sol"
	m._process(0)
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
		await RenderingServer.frame_post_draw
	for w in [960,1170]:
		root.size=Vector2i(w,540)
		await process_frame
		m.world.camera.reset_smoothing()
		m.world.camera.force_update_scroll()
		m._process(0)
		m.touch._layout()
		await RenderingServer.frame_post_draw
		assert(m.hud.visible and m.touch.visible and s.minute==720 and s.celula()==c)
		var vp:Vector2=m.hud.raiz.size
		assert(vp==Vector2(w/2,270))
		var tela:=Rect2(Vector2.ZERO,vp)
		assert(m.touch.rect_a==Rect2(vp.x-62,208,44,44))
		assert(m.touch.rect_b==Rect2(vp.x-100,234,30,30))
		var t:Transform2D=m.world.get_global_transform_with_canvas()
		var corpo:=Rect2(t*s.pos-Vector2(10,30),Vector2(20,30))
		var areas:=[corpo]
		for porta in s.lay.salas[id].saida:
			areas.append(t*Rect2(porta[0]*16,porta[1]*16,16,16))
		if id=="padaria":
			areas.append(t*Rect2(144,152,81,40))
			areas.append(t*Rect2(112,42,64,54))
			areas.append(t*Rect2(144,224,160,8))
			areas.append(t*Rect2(96,96,128,48))
		if id=="moinho": areas.append(t*Rect2(149,54,47,56))
		if nome=="padaria":
			assert(m.hud.rotulo_ctx.visible and m.hud.rotulo_ctx.text=="Forno frio")
		for tufo in m.world.margem_lagoa.tufos:
			conferir(nome+" junco",not tufo.is_visible_in_tree())
		if m.hud.leitura.visible:
			conferir(nome+" leitura",m.hud.leitura.get_line_count()==m.hud.leitura.get_visible_line_count())
		var limites:=[m.touch.rect_a,m.touch.rect_b,m.hud._topo]
		for j in F.Defs.TOOLS.size():
			var alvo:Rect2=m.hud._rect_slot(j,vp)
			assert(m.hud.slot_em(alvo.get_center())==j)
			if j==s.tool_idx: alvo.position.y-=3
			limites.append(alvo)
		for l in [m.hud.lbl_ferramenta,m.hud.rotulo_ctx,m.hud.confirmacao,m.hud.leitura]:
			if not l.visible: continue
			conferir(nome+" texto",tela.encloses(l.get_rect()))
			for r in limites:
				conferir(nome+" rótulos",not l.get_rect().intersects(r))
			limites.append(l.get_rect())
		for zona:Rect2 in areas:
			conferir(nome+" limite",tela.encloses(zona))
			for r in limites:
				conferir(nome+" "+str([zona,r]),not zona.intersects(r))
		var imagem:=root.get_texture().get_image()
		assert(imagem.get_size()==root.size)
		assert(imagem.save_png(saida.path_join("%s_%d.png"%[nome,w]))==OK)
		print("HUD ",nome," ",w," ",s.hora_texto()," ",s.clima," ",s.pos," ",m.touch.rect_a.size," ",m.touch.rect_b.size)

func rodar():
	assert(saida!="")
	seed(80)
	s.avatar="feminino"
	arquivo="user://hud_oficios.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	for id in POSICOES: await foto_hud(id,POSICOES[id],id)
	await foto_hud("padaria",Vector2i(16,13),"entrada")
	await foto_hud("padaria",Vector2i(11,12),"balcao")
	m.hud.ler_placa("Passe pelo vão. Asse 2 fubás e venda na lateral oeste da feira.")
	await foto_hud("padaria",Vector2i(11,12),"receita")
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(7,9))
	m._process(0.0)
	assert(m.world.camera.offset==Vector2.ZERO)
	for tufo in m.world.margem_lagoa.tufos: assert(tufo.is_visible_in_tree())
	print("HUD_OFICIOS ",total," historico=",controle)
	await encerrar()
	quit()
