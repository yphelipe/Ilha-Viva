extends "rota_tramas.gd"
const H=preload("res://scripts/sim/florada.gd")
const MIRANTE:=Vector2i(110,56)
const ISTMO:=Vector2i(121,51)
var cruzou:=0
var foco:=false
var ultimo:=Vector2.ZERO

func passo():
	super.passo()
	if s.celula().y==51 and s.celula().x>=120: cruzou+=1
	if foco:
		m.world.camera.force_update_scroll()
		var centro:Vector2=m.world.camera.get_screen_center_position()
		assert(centro.x+root.get_visible_rect().size.x/2<=s.lay.w*16+1)
		if ultimo!=Vector2.ZERO: assert(centro.distance_to(ultimo)<9.0)
		ultimo=centro
		var p:Vector2=m.world.get_global_transform_with_canvas()*s.pos
		assert(root.get_visible_rect().grow(-14).has_point(p))

func mapa(id:String):
	m._abrir_menu("mapa")
	var ui=m.get_child(-1)
	var mapa_ui=ui.corpo.get_node("MapaIlha")
	await create_timer(0.3).timeout
	for iniciar in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.position=mapa_ui.tela(mapa_ui.alvos[id])
		ev.pressed=iniciar
		mapa_ui._gui_input(ev)
	assert(mapa_ui.previa.destino==id and not mapa_ui.selecionar.disabled)
	assert(Vector2i(mapa_ui.caminho[0])==s.celula() and Vector2i(mapa_ui.caminho[-1])==mapa_ui.alvos[id])
	print("MAPA_CABO ",id," passos=",mapa_ui.caminho.size()-1)
	await gravar("mapa_"+id)
	mapa_ui.selecionar.pressed.emit()
	await process_frame
	await quadros(10)
	assert(s.guia.destino==id)

func comparar(nome:String):
	await comparar_hud(nome)

func comparar_hud(nome:String):
	for n in [1,2]:
		root.size=Vector2i(576,270)*n
		await process_frame
		await quadros(6)
		m.world.camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==root.size and m.hud.visible and m.touch.visible)
		if saida!="": assert(im.save_png(saida.path_join(nome+"_"+str(n)+"x.png"))==OK)
	root.size=Vector2i(1170,540)
	await process_frame
	await quadros(5)
	ultimo=Vector2.ZERO

func agir_cabo(alvo:Vector2i,id:String):
	await trecho(alvo+Vector2i.DOWN)
	await mirar()
	var ctx:Dictionary=s.contexto()
	assert(ctx.get("acao")==id,str(ctx))
	await create_timer(1.1).timeout
	await quadros(4)
	assert(m.hud.rotulo_ctx.visible)
	await comparar(id)
	acao()
	acao()
	await quadros(8)
	assert(not H.usar(s,ctx).ok and m.hud.confirmacao.visible)
	conferir_save()
	print("FLORADA ",id," dia=",s.day," hora=",s.hora_texto()," ",s.celula())

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	var sul:bool=s.avatar=="feminino"
	var de:=H.SUL if sul else H.NORTE
	var para:=H.NORTE if sul else H.SUL
	arquivo="user://cabo_"+s.avatar+".json"
	assert(s.gold==250 and s.inv.get("flor",0)==0 and s.salvar(arquivo))
	await continuar_slot()
	assert(s.lay.mundo.destinos.size()==50)
	var rede:=GUIA.new()
	rede.marcar(s,CASA)
	preload("res://scripts/tests/malha_ilha.gd").conferir(s,rede.distancias)
	assert(not H.validar({H.POLEN:1,H.ORIGEM:3},1))
	assert(not H.validar({H.CRUZA:1},1))
	assert(not H.validar({H.COLHEITA:2,H.POLEN:4,H.ORIGEM:1},4))
	assert(H.validar({H.COLHEITA:2,H.POLEN:5,H.ORIGEM:1},5))
	if s.loc=="casa": await sair()
	await trecho(MIRANTE)
	await mapa("cabo")
	foco=true
	await trecho(Vector2i(118,56))
	await comparar("entrada")
	await trecho(Vector2i(121,54))
	conferir_save()
	if OS.has_environment("CABO_SLOT"):
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("CABO_SLOT"))==OK)
		print("CABO_SLOT_OK ",s.celula()," ",s.tool_name())
	await trecho(ISTMO)
	await trecho(Vector2i(120,51))
	m.touch.vetor=Vector2.LEFT
	for i in 6: passo()
	m.touch.vetor=Vector2.ZERO
	passo()
	assert(s.celula()==Vector2i(120,51) and s.lay.terreno(Vector2i(119,51))=="w")
	await trecho(H.SUL+Vector2i.DOWN)
	assert(s.guia.indicar(s).contains("Mão"))
	await agir_cabo(de,"polen")
	assert(s.guia.marca==para+Vector2i.DOWN)
	await agir_cabo(para,"cruzar")
	assert(s.contexto().acao=="botao" and cruzou>0)
	await encerrar()
	m=Main.new()
	await continuar_slot()
	ultimo=Vector2.ZERO
	assert(s.celula()==para+Vector2i.DOWN and s.contexto().acao=="botao")
	await mapa("mirante")
	cruzou=0
	await trecho(MIRANTE)
	assert(cruzou>0)
	foco=false
	await dormir()
	await sair()
	await trecho(MIRANTE)
	await agir_cabo(para,"colher")
	assert(s.inv.flor==1 and s.contexto().acao=="pausa")
	await trecho(MIRANTE)
	await trecho(CASA)
	conferir_save()
	assert(s.gold==270 and s.inv.flor==1 and s.inv.semente_nabo==12)
	print("CABO_OK ",s.avatar," dia=",s.day," ",s.hora_texto()," flor=",s.inv.flor)
	await encerrar()
	quit()
