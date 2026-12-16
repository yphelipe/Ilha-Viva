extends "rota_tramas.gd"
## Poses de comparação óptica. A caminhada completa é coberta pela rota da quadra.
func vista(id:String,local:String,pe:Vector2,hora:float,clima:String):
	s.loc=local
	s.pos=pe
	s.minute=hora
	s.facing="baixo"
	s.clima=clima
	s.clima_forcado=clima
	m._process(0)
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
		await RenderingServer.frame_post_draw
	for tamanho in [Vector2i(1170,540),Vector2i(585,270)]:
		root.size=tamanho
		await process_frame
		m._process(0)
		m.world.camera.reset_smoothing()
		m.world.camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		assert(s.pos==pe and s.loc==local and s.minute==hora and s.clima==clima)
		assert(s._pe_livre(pe) and m.touch.visible and m.hud.visible)
		var arquivo_png:="%s_%dx.png"%[id,tamanho.y/270]
		print("RUA ",arquivo_png," ",pe," ",hora," ",clima," ",m.world.camera.get_screen_center_position())
		var tela:=root.get_texture().get_image()
		assert(tela.get_size()==tamanho and tela.save_png(saida.path_join(arquivo_png))==OK)

func comprovar_venda():
	var w=m.world
	var loja:Sprite2D=w.objetos_nodes.mercearia.get_child(-1)
	assert(loja.is_visible_in_tree() and loja.texture.get_size()==Vector2(120,97))
	var q=w.quintais.quadra
	assert(q.veneziana.get_parent()==loja and q.sacaria.get_parent()==loja)
	assert(q.veneziana.visible==not s.lay.sala_aberta("mercearia",s.minute))
	# Fachada p21 (PixelLab): a veneziana e a sacaria sao filhos separados. O pixel da fachada nao leva mercadoria nem trava assada.
	var original:=preload("res://art/sprites/fachada_mercearia_p21.png").get_image()
	var montada:=loja.texture.get_image()
	original.convert(Image.FORMAT_RGBA8)
	montada.convert(Image.FORMAT_RGBA8)
	for y in 97:
		for x in 120:
			assert(montada.get_pixel(x,y)==original.get_pixel(x,y))
	for o in [["placa","catalogo",38,18],["placa_povoado","feirinha",41,19]]:
		var sp:Sprite2D=w.objetos_nodes[o[0]].get_child(-1)
		var cel:=Vector2i(o[2],o[3])
		assert(sp.is_visible_in_tree() and sp.texture.resource_path.ends_with("oficio_mercearia_"+o[1]+".png"))
		assert(sp.global_position.y+sp.texture.get_height()==16*(cel.y+1))
		assert(s.lay.bloqueada(cel))
		if o[0]=="placa": assert(s.lay.gatilho(cel).tipo=="catalogo")
		else: assert(s.lay.gatilho(cel).is_empty())

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://balanca.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	for clima in ["chuva","sol"]:
		await vista("loja_"+clima,"fazenda",F._centro(Vector2i(50,18)),732.25,clima)
		comprovar_venda()
	await vista("loja_fechada","fazenda",F._centro(Vector2i(50,18)),1260,"chuva")
	comprovar_venda()
	for hora in [720,1260]:
		await vista("quarto_"+str(hora),"teo",F._centro(Vector2i(4,7)),hora,"sol")
	# A composição não deve substituir o catálogo nem criar uma segunda loja.
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(38,19))
	s.facing="cima"
	s.minute=720
	m._process(0)
	await quadros(8)
	assert(s.contexto().tipo=="catalogo")
	m._agir()
	await quadros(4)
	assert(m.pausado)
	print("RUA_OK ",s.avatar)
	await encerrar()
	quit()
