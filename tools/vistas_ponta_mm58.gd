extends "vistas_fazenda_mm49.gd"
## Comparação fora do jogo. Só a textura de um objeto muda.
const NOTAS = preload("res://scripts/sim/memorias_lugar.gd")
const PLACA := Vector2i(103,61)
const FOCO := Vector2(104*16,60*16)

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=7
	s.minute=600
	s.clima="sol"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.avatar=OS.get_environment("ROTA_AVATAR")
	s.pos=F._centro(PLACA+Vector2i.DOWN)
	s.facing="cima"
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	var grupo:Node2D=w.objetos_nodes.pc_placa_ponta
	var sp:Sprite2D=grupo.get_child(-1)
	var original:=sp.texture
	var pe:=sp.global_position+sp.get_rect().end-Vector2(original.get_width()*0.5,0)
	var arq:=OS.get_environment("PLACA58")
	var prefixo:String=s.avatar+"_"
	if not arq.is_empty():
		var img:=Image.load_from_file(arq)
		assert(img!=null and not img.is_empty())
		sp.texture=ImageTexture.create_from_image(img)
		sp.position+=Vector2(floori((original.get_width()-img.get_width())*0.5),original.get_height()-img.get_height())
		W._alinhar_sombra_cenario(sp)
		prefixo+="piloto_"
	else:
		prefixo+="base_"
	var fim:=sp.global_position+sp.get_rect().end-Vector2(sp.texture.get_width()*0.5,0)
	print("PLACA58 ",sp.texture.get_size()," pe=",pe," fim=",fim," sombra=",grupo.get_node("Sombra").global_position)
	assert(fim.distance_to(pe)<=0.51 and sp.scale==Vector2.ONE)
	assert(s.lay.bloqueada(PLACA))
	assert(w.objetos_nodes.pc_placa_mirante.get_child(-1).texture==original)
	assert(w.objetos_nodes.pc_placa_bosque.get_child(-1).texture==original)
	for lado in [Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT]:
		s.pos=F._centro(PLACA+lado)
		s.facing=F.Defs.DIRS.find_key(-lado)
		assert(s._pe_livre(s.pos) and s.alvo()==PLACA and s.contexto().tipo=="ler",str([lado,s.contexto()]))
		assert(s.usar().ok and NOTAS.ler(s.prog.stats,"pc_placa_ponta").get("dia")==7)
		if lado==Vector2i.DOWN or lado==Vector2i.UP:
			await foto(prefixo+("ler" if lado==Vector2i.DOWN else "passar"),FOCO)
	s.pos=F._centro(Vector2i(102,60))
	s.facing=F.Defs.DIRS.find_key(Vector2i.RIGHT)
	for tempo in ["sol","chuva","noite"]:
		s.clima="chuva" if tempo=="chuva" else "sol"
		s.minute=1210 if tempo=="noite" else 600
		await foto(prefixo+tempo,FOCO)
	w.queue_free()
	await process_frame
	print("PONTA58_OK ",prefixo)
	quit()
