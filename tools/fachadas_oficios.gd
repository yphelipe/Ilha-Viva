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

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://balanca.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	for o in [["venda",50,18],["padaria",58,27],["moinho",75,7],["oficina",69,18],["casa",60,11],["quarto",4,7]]:
		if OS.get_environment("PORTAS_CURTO")=="1" and o[0] not in ["quarto","moinho","padaria"]: continue
		for turno in ["sol","chuva","noite"]:
			await vista(o[0]+"_"+turno,"teo" if o[0]=="quarto" else "fazenda",F._centro(Vector2i(o[1],o[2])),1260 if turno=="noite" else 720,"chuva" if turno=="chuva" else "sol")
	var q=m.world.quintais.quadra
	assert(m.world.fornada.candeia.visible)
	var receita=q.Broa
	await vista("postigo","fazenda",F._centro(Vector2i(58,27)),1320,"sol")
	assert(q.postigo.visible and not q.fornada.visible and not q.ferramentas.visible)
	assert(not q.forno_aceso.visible and not q.medida.visible and not q.fuba.visible)
	s.prog.stats[receita.FORNO]=s.day*1440+745
	await vista("assando","fazenda",F._centro(Vector2i(58,27)),720,"sol")
	assert(not q.postigo.visible and not q.fornada.visible and q.forno_aceso.visible)
	s.prog.stats[receita.FORNO]=s.day*1440+720
	await vista("fornada","fazenda",F._centro(Vector2i(58,27)),720,"sol")
	assert(not q.postigo.visible and q.fornada.visible and q.ferramentas.visible and not q.forno_aceso.visible)
	s.prog.stats[receita.MOAGEM]=s.day*1440+765
	await vista("giro","fazenda",F._centro(Vector2i(75,7)),755,"sol")
	assert(not q.fuba.visible and q.medida.visible)
	if OS.get_environment("RODA_FILME")=="1":
		var pasta:=saida.path_join("filme")
		DirAccess.make_dir_recursive_absolute(pasta)
		for i in 120:
			var angulo:float=m.world.fornada.roda.rotation
			m.world.atualizar(0.05)
			await RenderingServer.frame_post_draw
			assert(angulo!=m.world.fornada.roda.rotation and m.touch.visible and m.hud.visible)
			assert(root.get_texture().get_image().save_png(pasta.path_join("%04d.png"%i))==OK)
	await vista("descarga","fazenda",F._centro(Vector2i(75,7)),765,"sol")
	assert(q.fuba.visible and not q.medida.visible)
	s.prog.stats.erase(receita.MOAGEM)
	s.prog.stats.erase(receita.FORNO)
	m._process(0)
	assert(not q.fuba.visible and not q.medida.visible and not q.fornada.visible and not q.forno_aceso.visible)
	# Conferir também as peças ocultas no momento, que voltam ao iniciar
	# uma carga. O vão corresponde à coluna do gatilho e à altura do corpo.
	for id in ["moinho","padaria"]:
		var fachada:Sprite2D=q.corpo(m.world,id)
		var onde:=Vector2i(75,7) if id=="moinho" else Vector2i(58,27)
		assert(s.lay.gatilho(onde).tipo=="sala:"+id)
		var porta:=Rect2(Vector2(onde*16)-Vector2(0,30),Vector2(16,30))
		for parte in fachada.find_children("*","Sprite2D",true,false):
			if parte.name in ["Vidro","LuzDaEntrada"]: continue
			var desenho:Rect2=parte.global_transform*parte.get_rect()
			assert(not desenho.intersects(porta),str([id,parte,desenho,porta]))
	var cruzamentos:=0
	for base in q.bancadas:
		var pos:Vector2=base.position+base.get_parent().position
		var y:int=roundi((pos.y+base.texture.get_height())/16)-4
		var pe:=F._centro(Vector2i(roundi((pos.x+base.texture.get_width()/2)/16),y))
		if base==q.bancadas[0] or base==q.bancadas[1]:
			pe.x=F._centro(Vector2i(60 if base==q.bancadas[0] else 68,y)).x
			# A empena de Teo atinge seis fiadas em x59. Sobre a porta (x60)
			# a encosta do telhado deixa cinco sólidas. Verificar as duas.
			if base==q.bancadas[0]:
				for j in 6:
					assert(not s._pe_livre(pe+Vector2(-16,16*(j-2))))
				assert(s._pe_livre(pe+Vector2(0,-32)))
			for j in range(1 if base==q.bancadas[0] else 0,6):
				assert(not s._pe_livre(pe+Vector2(0,16*(j-2))))
			pe.y-=48
		assert(s._pe_livre(pe),str(pe))
		s.pos=pe
		m._process(0)
		if base in [q.bancadas[2],q.bancadas[3]]:
			assert(base.modulate.a<0.5)
			cruzamentos+=1
		else:
			assert(base.modulate.a==1.0)
		s.pos=F._centro(Vector2i(75,8))
		m._process(0)
		assert(base.modulate.a==1.0)
	assert(cruzamentos==2)
	print("FACHADAS_OK ",s.avatar)
	await encerrar()
	quit()
