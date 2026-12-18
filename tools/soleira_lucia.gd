extends "rota_tramas.gd"
## Começa na rua para isolar o gesto nas duas portas. A rota da vila cobre o caminho.
var antes:=OS.has_environment("HUD_ANTES")
var largura:=960
var contato:=0
var amostras:=0
var menor:=999.0

func foto_vista(nome:String):
	m._process(0)
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
		await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var t:Transform2D=m.world.get_global_transform_with_canvas()
	var l:Label=m.hud.lbl_ferramenta
	assert(l.visible and l.text=="Mão" and m.touch.visible and m.hud.visible)
	var vp:Vector2=m.hud.raiz.size
	assert(vp==Vector2(largura/2,270))
	assert(m.touch.rect_a==Rect2(vp.x-62,208,44,44))
	assert(m.touch.rect_b==Rect2(vp.x-100,234,30,30))
	assert(Rect2(Vector2.ZERO,vp).encloses(l.get_rect()))
	assert(not l.get_rect().intersects(m.hud._topo))
	var alvos:=[Rect2(t*s.pos-Vector2(10,30),Vector2(20,30))]
	if s.loc=="mercearia":
		for c in s.lay.salas.mercearia.saida:
			alvos.append(t*Rect2(c[0]*16,c[1]*16,16,16))
	else:
		if s.loc=="fazenda": alvos.append(t*Rect2(49*16,17*16,48,16))
	for r in alvos:
		if r.intersects(l.get_rect()):
			contato+=1
			assert(antes,str([nome,l.get_rect(),r]))
	var arquivo_png:="%d_%s.png"%[largura,nome]
	print("VISTA ",arquivo_png," ",s.loc," ",s.pos," ",s.minute," ",m.world.camera.get_screen_center_position()," rotulo=",l.get_rect())
	assert(root.get_texture().get_image().save_png(saida.path_join(arquivo_png))==OK)

func quadro_teo():
	var ator:Sprite2D=m.world._moradores.teo.sp
	assert(ator.is_visible_in_tree())
	var area:Rect2=Rect2(ator.texture.get_image().get_used_rect())
	area.position+=ator.get_rect().position
	area=ator.global_transform*area
	# O modelo antigo de nassa continua no catálogo, mas a sala montada
	# por AlasVila expõe outro cofo. Medir o nó em cena como para o ator.
	var cesto:=Rect2()
	for base in m.world._moveis_nodes.teo:
		var sp: Sprite2D = base.get_child(0)
		if not sp.texture.resource_path.ends_with("/cofo_redes_mm48.png") or base.position.y>=100: continue
		assert(sp.is_visible_in_tree() and sp.scale==Vector2.ONE)
		cesto=Rect2(sp.texture.get_image().get_used_rect())
		cesto.position+=sp.get_rect().position
		cesto=sp.global_transform*cesto
	assert(cesto.has_area() and cesto.end.y>=48 and cesto.end.y<=64)
	if area.position.x<cesto.end.x and area.end.x>cesto.position.x:
		menor=minf(menor,area.position.y-cesto.end.y)
		amostras+=1

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://entrada.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	for w in [960,1170]:
		largura=w
		root.size=Vector2i(w,540)
		await process_frame
		s.loc="fazenda"
		s.clima="chuva"
		s.clima_forcado="chuva"
		s.pos=F._centro(Vector2i(50,18))
		s.minute=720
		s.facing="cima"
		await quadros(6)
		await entrar("mercearia",10)
		await foto_vista("entrada")
		await eixo(Vector2.UP,8)
		await eixo(Vector2.DOWN,10)
		await foto_vista("saida")
		await rua()
		await foto_vista("rua")
		s.pos=F._centro(Vector2i(60,12))
		s.minute=539
		await quadros(6)
		await entrar("teo",7)
		await foto_vista("cesto")
		quadro_teo()
		s.minute=601
		var andou:=0
		for i in 48:
			m._process(0.05)
			quadro_teo()
			if s.vizinhos.residente("teo").andando:
				andou+=1
				if andou==5: await foto_vista("passo")
		assert(andou>=5,str(s.vizinhos.residente("teo")))
		await mirar()
		assert(s.contexto().tipo=="ler")
		await rua()
	assert(amostras>0 and (antes or menor>=3.0),str([amostras,menor]))
	print("SOLEIRA_OK ",s.avatar," contato=",contato," amostras=",amostras," folga=",menor)
	await encerrar()
	quit()
