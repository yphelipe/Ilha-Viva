extends "rota_costa_mm60.gd"
## Carreira livre. O cenário de encomenda com saldo artificial é uma regressão separada.
var encomenda:=OS.has_environment("G2B_ENCOMENDA")
var filme:=false
var indice:=0

func caminhar(c:Vector2i, toque:=false):
	m.world.camera.force_update_scroll()
	if toque:
		var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
		assert(root.get_visible_rect().has_point(p))
		dedo(p,true)
		dedo(p,false)
		assert(not m.trajeto.pontos.is_empty(),str(p))
		toques+=1
	else:
		m.trajeto.planejar(s,c)
	for i in 140:
		passo()
		var q=m.world.quintais
		for id in q.VAOS:
			if q.VAOS[id].has_point(s.celula()):
				assert(largura_livre(id)==16*q.VAOS[id].size.x)
		if filme:
			await gravar("g2b_%04d"%indice)
			indice+=1
		if m.trajeto.pontos.is_empty(): break
	assert(s.celula()==c,str([s.celula(),c]))

func indicar(c:Vector2i,destino:String):
	await caminhar(c)
	await mirar()
	var alvo:Dictionary=s.contexto()
	assert(alvo.get("rota_quadra","")==destino,str(alvo))
	acao()
	await quadros(6)
	assert(s.guia.destino==destino and s.guia.distancias.has(c))
	conferir_placa(alvo.texto)
	await gravar("guia_"+destino)

func analogico(dir:Vector2):
	var origem:=Vector2(52,root.get_visible_rect().size.y-56)
	dedo(origem,true)
	var arrasto:=InputEventScreenDrag.new()
	arrasto.position=origem+dir*48
	m.touch._input(arrasto)
	assert(m.touch.vetor.is_equal_approx(dir))

func soltar(cancelar:=false):
	var fim:=InputEventScreenTouch.new()
	fim.canceled=cancelar
	fim.pressed=false
	m.touch._input(fim)
	assert(m.touch.vetor==Vector2.ZERO)

func entrar(local:String,linha:int):
	analogico(Vector2.UP)
	soltar(true)
	analogico(Vector2.UP)
	for i in 44:
		await quadros(1)
		if s.loc==local and s.celula().y==linha: break
	soltar()
	await quadros(4)
	assert(s.loc==local and s.celula().y==linha,str([s.loc,s.celula()]))

func rua():
	analogico(Vector2.DOWN)
	for i in 48:
		await quadros(1)
		if s.loc=="fazenda": break
	soltar()
	await quadros(8)
	assert(s.loc=="fazenda")
	conferir_save()

func falar(id:String):
	await mirar()
	assert(s.contexto().tipo=="conversar" and s._perto_do_morador(id),id)
	acao()
	await quadros(6)
	var tela=m.get_child(-1)
	assert(tela is Conversa and tela.id==id)
	tela.texto.visible_ratio=1
	await gravar(id)
	tela.fechar_menu()
	await process_frame
	await quadros(12)
	assert(not m.pausado)
	conferir_save()

func comprar(item:String,custo:int):
	await mirar()
	var antes:int=s.gold
	acao()
	await quadros(6)
	var botao:Button=m.find_child("item_"+item,true,false)
	assert(botao!=null and not botao.disabled and botao.is_visible_in_tree(),item)
	var catalogo=botao.get_parent().get_parent()
	assert(catalogo.modo==s.loc)
	botao.pressed.emit()
	if item=="ampliacao":
		assert(s.gold==antes)
		m.find_child("confirmar_reforma",true,false).pressed.emit()
	await quadros(12)
	assert(s.gold==antes-custo,str(s.gold))
	await gravar(item)
	catalogo.fechar_menu()
	await quadros(6)
	assert(not m.tela_aberta)

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	if encomenda: s.gold=690
	var inicial:int=s.gold
	print("SALDO_INICIAL ",inicial)
	var sementes:int=s.inv.get("semente_nabo",0)
	arquivo="user://quadra_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	await process_frame
	var continuar:Button=m.titulo.find_children("*","Button",true,false)[0]
	print("CONTINUAR_G2B ",continuar.get_global_rect(),root.get_visible_rect())
	assert(m._escolher_titulo(true))
	s=m.sim
	await quadros(8)
	if s.loc=="casa": await sair()
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(m.world.quintais.quadra.veneziana.visible and not m.world.quintais.quadra.sacaria.visible)
	assert(not s.lay.sala_aberta("oficina",419) and s.lay.sala_aberta("oficina",420))
	assert(s.lay.sala_aberta("oficina",1079) and not s.lay.sala_aberta("oficina",1080))
	await trecho(Vector2i(49,19))
	await caminhar(Vector2i(48,17),true)
	await indicar(Vector2i(52,14),"mercearia")
	await caminhar(Vector2i(50,18))
	esperar(481)
	assert(not m.world.quintais.quadra.veneziana.visible and m.world.quintais.quadra.sacaria.visible)
	await entrar("mercearia",8)
	await eixo(Vector2.LEFT,4)
	await falar("lucia")
	await eixo(Vector2.RIGHT,7)
	await comprar("semente_nabo",90)
	assert(s.inv.semente_nabo==sementes+5)
	await rua()
	await indicar(Vector2i(56,9),"teo")
	await caminhar(Vector2i(58,12))
	await caminhar(Vector2i(65,10))
	print("BARCO ",s.vizinhos.celula("teo"))
	await falar("teo")
	assert(s.day==1 and not s.pesca_liberada() and s.vizinhos.amizades.teo.falou_hoje)
	await caminhar(Vector2i(62,12))
	await caminhar(Vector2i(60,12),true)
	await entrar("teo",7)
	await mirar()
	assert(s.contexto().tipo=="ler")
	acao()
	await quadros(8)
	await gravar("mesa_teo")
	await rua()
	await caminhar(Vector2i(63,12))
	await caminhar(Vector2i(59,14))
	var pervinca=m.world.objetos_nodes.hibisco_v3.get_child(-1)
	assert(pervinca.modulate.a<0.5)
	await caminhar(Vector2i(57,15))
	assert(pervinca.modulate.a==1.0)
	await caminhar(Vector2i(60,19))
	await caminhar(Vector2i(65,18),true)
	await caminhar(Vector2i(73,11))
	var paiol=m.world.objetos_nodes.vlenha2.get_child(-1)
	assert(paiol.modulate.a<0.5)
	await gravar("oclusao")
	assert(m.world.objetos_nodes.v21_reserva_lenha.visible)
	await indicar(Vector2i(74,13),"oficina")
	assert(paiol.modulate.a==1.0)
	await caminhar(Vector2i(69,19))
	await entrar("oficina",7)
	await eixo(Vector2.LEFT,8)
	await falar("bento")
	await eixo(Vector2.RIGHT,11)
	await eixo(Vector2.UP,5)
	await eixo(Vector2.RIGHT,12)
	if encomenda:
		await comprar("ampliacao",600)
		assert(s.entregas.ampliacao==1)
	else:
		await mirar()
		acao()
		await quadros(6)
		var obra:Button=m.find_child("item_ampliacao",true,false)
		assert(obra!=null and obra.is_visible_in_tree() and obra.disabled and s.gold<600)
		obra.get_parent().get_parent().fechar_menu()
		await quadros(6)
		assert(not m.tela_aberta and s.gold==inicial-90)
	await eixo(Vector2.LEFT,11)
	await rua()
	assert(m.world.objetos_nodes.v21_reserva_lenha.visible==(not encomenda))
	await caminhar(Vector2i(54,23))
	await mirar()
	assert(s.contexto().tipo=="encontro")
	await indicar(Vector2i(52,18),"praca")
	await caminhar(Vector2i(60,19))
	await mirar()
	assert(s.contexto().tipo=="quadro")
	conferir_save()
	print("SALDO_PRACA ",s.gold," sementes ",s.inv.semente_nabo," encomenda ",encomenda)
	var copia:=F.new()
	assert(copia.carregar(arquivo)=="" and copia.gold==inicial-90-600*int(encomenda) and copia.entregas.get("ampliacao",0)==int(encomenda))
	assert(copia.vizinhos.amizades==s.vizinhos.amizades and copia.inv.semente_nabo==sementes+5)
	assert(copia.contexto().tipo=="quadro")
	if OS.has_environment("G2B_SLOT"):
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("G2B_SLOT"))==OK)
	acao()
	await quadros(5)
	assert(m.tela_aberta)
	await gravar("agenda")
	m.get_child(-1).fechar_menu()
	await process_frame
	await quadros(8)
	# Travessia exterior contínua após a compra. Sem elipses de interiores.
	filme=OS.has_environment("FILME_G2B")
	for ponto in [Vector2i(49,18),Vector2i(47,17),Vector2i(57,14),Vector2i(60,12),Vector2i(63,12),Vector2i(58,12),Vector2i(57,16),Vector2i(64,19),Vector2i(69,19),Vector2i(60,19)]:
		await caminhar(ponto,true)
	conferir_save()
	print("QUADRA_G2B_OK ",s.avatar," passos ",passos," toques ",toques," filme ",indice)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	quit()
