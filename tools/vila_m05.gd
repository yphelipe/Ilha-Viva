extends "rota_m04.gd"
## M05 | Eventos de tela no Godot. Três visitas com reentrada e recarga.
## Não posiciona jogador, morador nem relógio. A espera também é em ticks.
const LOJA := Vector2i(50,18)
const CASA_TEO := Vector2i(60,12)
const OFICINA := Vector2i(69,19)
var entradas := 0
var saidas := 0
var junto_teo := 0

func contato_compartilhado():
	# Contato reproduzido na rua de trás da mercearia, sem mudar a partida.
	var inicio:=Vector2(768,174)
	var pe:=Peg.humano(inicio + Vector2(10,0))
	var celulas:=Peg.celulas(pe)
	var npc=s.vizinhos
	assert(not npc._livre_exterior(inicio+Vector2.LEFT,celulas))
	assert(npc._afastando_do_jogador(inicio,inicio+Vector2.LEFT,celulas,pe))
	assert(not npc._afastando_do_jogador(inicio,inicio+Vector2.RIGHT,celulas,pe))
	assert(not npc._afastando_do_jogador(inicio,inicio+Vector2.UP,celulas,pe))
	# Uma segunda reserva na mesma célula deve continuar valendo.
	assert(not npc._afastando_do_jogador(inicio,inicio+Vector2.LEFT,celulas+celulas,pe))
	assert(celulas==Peg.celulas(pe))
	print("M05_CONTATO_OK ",celulas)

func tick() -> void:
	super.tick()
	if s.loc=="fazenda" and s.vizinhos.presente("teo") and s.vizinhos.celula("teo")==s.celula():
		junto_teo+=1
	assert(s._pe_livre(s.pos), "contato indevido " + str([s.loc,s.celula(),s.pos]))

func ate(minutos:int):
	for i in 4200:
		if s.minute>=minutos: return
		tick()
	assert(false,"relógio parado")

func mirar():
	# Só vira o avatar com o analógico, sem atribuir a direção no save.
	stick(Vector2.UP)
	tick()
	largar_stick()
	quadros_m04(5)
	assert(s.facing=="cima")

func lenha():
	var pilha:=Vector2i(62,17)
	assert(m.world.objetos_nodes.v21_reserva_lenha.visible)
	assert(s.lay.bloqueada(pilha) and not s._pe_livre(s._centro(pilha)))
	for lado in [Vector2i.LEFT,Vector2i.RIGHT]:
		var ao_lado:Vector2i=pilha+lado
		await ir(ao_lado)
		assert(s._pe_livre(s.pos))
		stick(-Vector2(lado))
		quadros_m04(10)
		largar_stick()
		assert(s.celula()==ao_lado and s._pe_livre(s.pos))
		var pe:Vector2=s.pos
		stick(Vector2(lado))
		quadros_m04(2)
		largar_stick()
		assert((s.pos-pe).dot(Vector2(lado))>5.0 and s._pe_livre(s.pos))
		print("M05_LENHA ",ao_lado," bloqueada=",pilha)

func gravar(id:String):
	if saida!="": await super.gravar(id)

func registrar(id:String):
	if saida=="": return
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	assert(m.hud.visible and m.touch.visible)
	var im:=root.get_texture().get_image()
	assert(im.save_png(saida.path_join(id+".png"))==OK)

func interior(c:Vector2i):
	if s.celula()==c: return
	if controle=="toque":
		assert(tocar_chao(c),str(["toque no piso",s.loc,s.celula(),c]))
		for i in 130:
			tick()
			if m.trajeto.pontos.is_empty(): break
	else:
		for i in 100:
			var delta:Vector2=s._centro(c)-s.pos
			if delta.length()<=1.9:break
			stick(delta)
			tick()
		largar_stick()
	quadros_m04(4)
	assert(s.celula()==c and m.trajeto.pontos.is_empty(),str(["piso",s.loc,s.celula(),c]))

func cruzar(local:String,indo:bool):
	var portal:Dictionary=s.lay.portal_sala(local)
	var anexo:bool=local=="remendos"
	if anexo:
		var sd:Dictionary=s.lay.sala_dados(local)
		portal={"entrada":Vector2i(sd.spawn[0],sd.spawn[1]),"retorno":Vector2i(sd.fora[0],sd.fora[1])}
	var esperado:Vector2i=portal.entrada if indo else portal.retorno
	var origem:Vector2i=portal.retorno if indo else portal.entrada
	assert(s.celula()==origem,str([s.celula(),origem]))
	var dir:=Vector2i.UP if indo else Vector2i.DOWN
	var proxima:=local if indo else ("teo" if anexo else "fazenda")
	if controle=="analogico":
		stick(dir)
	else:
		assert(tocar_chao(origem+dir),str(["toque na soleira",s.loc,s.celula(),origem+dir]))
	for i in 60:
		tick()
		if s.loc==proxima: break
	if controle=="analogico": largar_stick()
	quadros_m04(10)
	assert(s.loc==proxima and s.celula()==esperado, str(["porta",local,indo,s.loc,s.celula(),esperado]))
	assert(m.trajeto.pontos.is_empty() and not m.pausado)
	if indo: entradas+=1
	else: saidas+=1
	print("M05_PORTA ",local," ",s.hora_texto()," ",s.loc," ",s.celula()," ",s.vizinhos.residente(s.loc))

func repetir(local:String):
	await cruzar(local,false)
	await recarregar(local)
	await cruzar(local,true)
	await cruzar(local,false)

func desistir(item:String,indisponivel:bool):
	await mirar()
	var ouro:int=s.gold
	var inv:Dictionary=s.inv.duplicate(true)
	acao()
	await quadros(6)
	var botao:Button=m.find_child("item_"+item,true,false)
	assert(botao and botao.is_visible_in_tree() and botao.disabled==indisponivel)
	botao.get_parent().get_parent().fechar_menu()
	await process_frame
	await quadros(6)
	assert(not m.tela_aberta and s.gold==ouro and s.inv==inv)
	print("M05_DESISTIR ",s.loc," ",item," ",s.gold)

func rodar():
	assert(controle in ["analogico","toque"])
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"])
	arquivo="user://vila_m05_%s_%s.json"%[s.avatar,controle]
	assert(s.salvar(arquivo))
	await continuar_slot()
	contato_compartilhado()
	if s.loc=="casa": await sair()
	var inicio:Vector2i=s.celula()
	var saldo:int=s.gold
	var nabos:int=s.inv.semente_nabo
	await cancelar_e_retomar(LOJA)
	ate(481)
	await registrar("lucia_rua")
	await cruzar("mercearia",true)
	await interior(Vector2i(8,8))
	await interior(Vector2i(4,8))
	await falar("lucia")
	await interior(Vector2i(7,8))
	await registrar("lucia_balcao")
	await desistir("semente_nabo",false)
	await comprar("semente_nabo",90)
	assert(s.gold==saldo-90 and s.inv.semente_nabo==nabos+5)
	await interior(Vector2i(8,10))
	await repetir("mercearia")
	await lenha()
	await ir(OFICINA)
	ate(570)
	assert(m.world.objetos_nodes.v21_reserva_lenha.visible)
	await registrar("bento_rua")
	await cruzar("oficina",true)
	await interior(Vector2i(11,7))
	await interior(Vector2i(8,7))
	await falar("bento")
	await interior(Vector2i(11,7))
	await interior(Vector2i(11,5))
	await interior(Vector2i(12,5))
	await registrar("bento_bancada")
	await desistir("ampliacao",true)
	await interior(Vector2i(11,5))
	await interior(Vector2i(11,8))
	await repetir("oficina")
	await ir(Vector2i(59,12))
	ate(749)
	print("M05_TEO_PARTIDA ",s.hora_texto()," ",s.vizinhos.celula("teo"))
	var saiu_de:Vector2i=s.vizinhos.celula("teo")
	for i in 900:
		if s.vizinhos.celula("teo")==Vector2i(61,12):break
		tick()
	assert(saiu_de!=Vector2i(61,12) and s.vizinhos.celula("teo")==Vector2i(61,12))
	assert(s.minute>=750 and s.minute<840)
	print("M05_TEO_CHEGADA ",s.hora_texto()," ",s.vizinhos.celula("teo"))
	await ir(Vector2i(61,13))
	await falar("teo")
	assert(not s.pesca_liberada() and s.vizinhos.amizades.teo.falou_hoje)
	await ir(CASA_TEO)
	await registrar("teo_rua")
	await cruzar("teo",true)
	assert(s.vizinhos.residente("teo").is_empty())
	await mirar()
	assert(s.contexto().tipo=="ler")
	acao()
	await quadros(8)
	await registrar("teo_mesa")
	await repetir("teo")
	ate(841)
	for i in 90:
		if s.vizinhos.celula("teo")!=Vector2i(61,12): break
		tick()
	assert(s.vizinhos.celula("teo")!=Vector2i(61,12))
	print("M05_TEO_SAIDA ",s.hora_texto()," ",s.vizinhos.celula("teo"))
	# Agora com Teo a caminho da lagoa, entrar no anexo e salvar na bancada.
	await cruzar("teo",true)
	await interior(Vector2i(1,7))
	await interior(Vector2i(1,4))
	await cruzar("remendos",true)
	await interior(Vector2i(7,7))
	await mirar()
	assert(s.contexto().rotulo=="Bancada de redes")
	acao()
	await quadros(8)
	await registrar("teo_galpao")
	await recarregar("remendos")
	assert(s.loc=="remendos" and s.contexto().rotulo=="Bancada de redes")
	await interior(Vector2i(7,8))
	await cruzar("remendos",false)
	await interior(Vector2i(1,7))
	await interior(Vector2i(4,7))
	await cruzar("teo",false)
	await ir(inicio)
	await recarregar("volta")
	assert(s.vizinhos.amizades.bento.falou_hoje and s.vizinhos.amizades.lucia.falou_hoje)
	assert(s.gold==saldo-90 and s.inv.semente_nabo==nabos+5)
	assert(entradas==8 and saidas==8 and met.recargas==5 and met.bloqueios.is_empty())
	print("VILA_M05_OK ",s.avatar," ",controle," entradas=",entradas," saidas=",saidas," recargas=",met.recargas," ouro=",s.gold," sementes=",s.inv.semente_nabo," quadros_celula_teo=",junto_teo," medicao=",met)
	await encerrar()
	quit()
