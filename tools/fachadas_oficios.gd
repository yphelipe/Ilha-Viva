extends "rota_tramas.gd"
## Poses de comparação óptica. A caminhada completa é coberta pela rota da quadra.
const ARTE=preload("res://scripts/art.gd")
const PORTAS:={"moinho":Vector2i(75,7),"padaria":Vector2i(58,27),"apiario":Vector2i(98,9)}

func verificar_fachada(id:String,fachada:Sprite2D):
	var fonte:=ARTE.tex("sprites/"+id+"_1812")
	var original:=fonte.get_image()
	var esperado:=original.duplicate() as Image
	if id=="moinho":
		assert(fachada.texture==fonte)
	else:
		assert(fachada.texture==preload("res://scripts/world/encaixe_fachada.gd").montar(id,fonte))
		# Contrato independente do JSON de montagem. Só pode mudar
		# o topo da chaminé ou o trecho do respiradouro indicado aqui.
		if id=="padaria":
			esperado.blit_rect(original,Rect2i(7,0,14,18),Vector2i(7,10))
		else:
			esperado.blit_rect(original,Rect2i(31,5,28,8),Vector2i(31,1))
		assert(esperado.get_data()!=original.get_data(),id)
	var exibido:=fachada.texture.get_image()
	assert(exibido.get_size()==original.get_size() and exibido.get_data()==esperado.get_data(),id)
	assert(fachada.scale==Vector2.ONE and not fachada.flip_h and not fachada.flip_v and not fachada.region_enabled,id)
	var hash_rgba:=HashingContext.new()
	assert(hash_rgba.start(HashingContext.HASH_SHA256)==OK)
	assert(hash_rgba.update(exibido.get_data())==OK)
	print("FACHADA_RGBA ",id," ",exibido.get_size()," ",hash_rgba.finish().hex_encode())

func verificar_luzes(acesas:bool):
	for id in PORTAS:
		var ponto:Dictionary=m.world.varanda.pontos[id]
		assert(ponto.janela.is_visible_in_tree()==acesas and ponto.luz.is_visible_in_tree()==acesas,id)

func verificar_roda(moendo:bool):
	var maquina=m.world.fornada
	var roda:Sprite2D=maquina.roda
	var veio:Sprite2D=roda.get_parent().get_node("Veio")
	var alcance:Rect2=veio.global_transform*veio.get_rect()
	var angulo:=roda.rotation
	var velocidade:float=maquina.velocidade
	m.world.atualizar(0.05)
	# Centro do canal anterior. A roda gira, o eixo continua ligado
	# à escora do moinho e a borda inferior ainda alcança a água.
	assert(roda.global_position==Vector2(1134,89) and roda.rotation!=angulo)
	assert(alcance.has_point(roda.global_position) and alcance.end.x>roda.get_parent().global_position.x)
	assert(roda.global_position.y+roda.texture.get_height()*0.5==PORTAS.moinho.y*16+2)
	assert(maquina.velocidade>velocidade if moendo else maquina.velocidade<velocidade)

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
		# O X11 pode apresentar um quadro da resolução anterior após
		# redimensionar. Só salvar o buffer conferido na escala nativa.
		var tela:Image
		for tentativa in 6:
			root.size=tamanho
			await process_frame
			m._process(0)
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await RenderingServer.frame_post_draw
			tela=root.get_texture().get_image()
			if root.size==tamanho and tela.get_size()==tamanho: break
		assert(root.size==tamanho and tela.get_size()==tamanho,str([id,tela.get_size(),tamanho]))
		assert(s.pos==pe and s.loc==local and s.minute==hora and s.clima==clima)
		assert(s._pe_livre(pe) and m.touch.visible and m.hud.visible)
		var arquivo_png:="%s_%dx.png"%[id,tamanho.y/270]
		print("RUA ",arquivo_png," ",pe," ",hora," ",clima," ",m.world.camera.get_screen_center_position())
		assert(tela.save_png(saida.path_join(arquivo_png))==OK,arquivo_png)

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://balanca.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	for o in [["venda",50,18],["padaria",58,27],["moinho",75,7],["apiario",98,9],["oficina",69,18],["casa",60,11],["quarto",4,7]]:
		if OS.get_environment("PORTAS_CURTO")=="1" and o[0] not in ["quarto","moinho","padaria","apiario"]: continue
		for turno in ["sol","chuva","noite"]:
			await vista(o[0]+"_"+turno,"teo" if o[0]=="quarto" else "fazenda",F._centro(Vector2i(o[1],o[2])),1260 if turno=="noite" else 720,"chuva" if turno=="chuva" else "sol")
			if o[0] in PORTAS: verificar_luzes(turno=="noite")
	var q=m.world.quintais.quadra
	assert(m.world.fornada.candeia.visible)
	var receita=q.Broa
	await vista("postigo","fazenda",F._centro(Vector2i(58,27)),1320,"sol")
	verificar_luzes(false)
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
	verificar_roda(true)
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
	verificar_roda(false)
	s.prog.stats.erase(receita.MOAGEM)
	s.prog.stats.erase(receita.FORNO)
	m._process(0)
	assert(not q.fuba.visible and not q.medida.visible and not q.fornada.visible and not q.forno_aceso.visible)
	# Conferir também as peças ocultas no momento, que voltam ao iniciar
	# uma carga. O vão corresponde à coluna do gatilho e à altura do corpo.
	for id in PORTAS:
		var fachada:Sprite2D=q.corpo(m.world,id)
		var onde:Vector2i=PORTAS[id]
		verificar_fachada(id,fachada)
		# Os cinco pixels da pegada já estão fora da parede, mesmo
		# quando o PNG tem sete pixels transparentes abaixo do pé.
		s.pos=Vector2(onde*16)+Vector2(8,5)
		m._process(0)
		assert(s._pe_livre(s.pos) and fachada.modulate.a==1.0,id)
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
		if base==q.corpo(m.world,"apiario"):
			# Passagem livre entre o pandano e a ravenala.
			pe=F._centro(Vector2i(97,5))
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
		if base in [q.bancadas[2],q.bancadas[3],q.corpo(m.world,"apiario")]:
			assert(base.modulate.a<0.5)
			cruzamentos+=1
		else:
			assert(base.modulate.a==1.0)
		s.pos=F._centro(Vector2i(75,8))
		m._process(0)
		assert(base.modulate.a==1.0)
	assert(cruzamentos==3)
	print("FACHADAS_OK ",s.avatar)
	await encerrar()
	quit()
