extends "rota_cabo.gd"
const CASA_TEO:=Vector2i(60,12)
const ORLA:=Vector2i(93,27)
const Rede=preload("res://scripts/sim/pescadores.gd")

func reabrir():
	conferir_save()
	var local:String=s.loc
	var antes:int=Rede.fase(s)
	var ouro:int=s.gold
	await encerrar()
	m=Main.new()
	await continuar_slot()
	await create_timer(0.65).timeout
	assert(s.loc==local and antes==Rede.fase(s) and s._pe_livre(s.pos) and s.gold==ouro)

func conversar_rede(etapa:int):
	await mirar()
	assert(s.contexto().tipo=="conversar" and s._perto_do_morador("teo"))
	acao()
	await quadros(5)
	var tela=m.get_child(-1)
	assert(tela is Conversa and tela.id=="teo")
	assert(tela.opcoes.has_node("pedido"))
	var botao=tela.opcoes.get_node_or_null("rede_teo")
	if etapa==Rede.FEITO:
		assert(botao==null)
	else:
		assert(botao and not botao.disabled)
		botao.pressed.emit()
		assert(botao.disabled and Rede.fase(s)==etapa+1)
		assert(Rede.falar(s,etapa)=="")
		await create_timer(0.4).timeout
		tela.texto.visible_ratio=1
		await comparar("fala_"+str(etapa))
	tela.fechar_menu()
	await process_frame
	await quadros(3)
	conferir_save()

func operar(etapa:int):
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo=="reparo" and ctx.etapa==etapa,str(ctx))
	acao()
	acao()
	await quadros(10)
	assert(Rede.fase(s)==etapa+1 and not Rede.usar(s,ctx).ok,str([etapa,s.contexto()]))
	conferir_save()

func rodar():
	assert(Rede.validar({}))
	for i in range(1,7): assert(Rede.validar({Rede.CHAVE:i}))
	for invalido in [-1,0,1.5,7,null,true,"2"]:
		assert(not Rede.validar({Rede.CHAVE:invalido}))
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://pescadores_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.65).timeout
	if s.loc=="casa": await sair()
	await trecho(CASA_TEO)
	await comparar("fachada")
	await caminhar(Vector2i(65,10),true)
	esperar(481)
	await conversar_rede(Rede.CONVITE)
	await caminhar(Vector2i(62,12))
	await caminhar(CASA_TEO,true)
	await entrar("teo",7)
	await mirar()
	await comparar("sala")
	await operar(Rede.CARTA)
	m._abrir_menu("diario")
	await quadros(4)
	var menu=m.get_child(-1)
	assert(menu.corpo.find_children("*","Label",true,false).any(func(l): return Rede.PASSOS[Rede.RECOLHER] in l.text))
	await gravar("diario_rede")
	menu.fechar_menu()
	await quadros(5)
	await rua()
	for c in [Vector2i(65,11),Vector2i(68,11),Vector2i(73,10),Vector2i(75,14),Vector2i(82,19),Vector2i(90,23),ORLA]:
		await trecho(c)
		await comparar("via_"+str(c.x))
	assert(m.world.rede_teo.visible)
	analogico(Vector2.DOWN)
	await quadros(5)
	soltar()
	assert(s.celula()==ORLA and s._pe_livre(s.pos))
	await operar(Rede.RECOLHER)
	assert(not m.world.rede_teo.visible)
	await reabrir()
	assert(not m.world.rede_teo.visible)
	await trecho(CASA_TEO)
	await entrar("teo",7)
	await eixo(Vector2.LEFT,1)
	await entrar("remendos",8)
	await eixo(Vector2.LEFT,2)
	await eixo(Vector2.UP,5)
	await mirar()
	await operar(Rede.CORDA)
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.RIGHT,7)
	analogico(Vector2.UP)
	await quadros(8)
	soltar()
	await mirar()
	assert(s.celula()==Vector2i(7,7) and s._pe_livre(s.pos))
	await reabrir()
	await comparar("galpao")
	if OS.has_environment("REDE_SLOT"):
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("REDE_SLOT"))==OK)
	await operar(Rede.REMENDAR)
	await reabrir()
	analogico(Vector2.DOWN)
	for i in 44:
		await quadros(1)
		if s.loc=="teo": break
	soltar()
	await quadros(5)
	assert(s.loc=="teo" and s.celula().x==1)
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.RIGHT,4)
	await rua()
	assert(s.celula()==CASA_TEO and s.vizinhos.celula("teo")==Vector2i(61,12))
	print("TEO_VOLTA ",s.vizinhos.celula("teo"),s.hora_texto())
	await trecho(s.vizinhos.celula("teo")+Vector2i.DOWN)
	var ouro:int=s.gold
	await conversar_rede(Rede.ENTREGA)
	await reabrir()
	await conversar_rede(Rede.FEITO)
	assert(s.gold==ouro+Rede.PAGA and Rede.fase(s)==Rede.FEITO)
	print("PESCADORES_OK ",s.avatar," 45")
	await encerrar()
	quit()

# Prova com instâncias visíveis na tela. Não basta que o arquivo exista no APK.
func comparar(nome:String):
	await super.comparar(nome)
	var presentes:Array[String]=[]
	for classe in ["Sprite2D","TextureRect"]:
		for node in m.find_children("*",classe,true,false):
			if not node.is_visible_in_tree() or node.texture==null: continue
			var caminho:String=node.texture.resource_path
			if not caminho.ends_with("_pescadores.png"): continue
			var local:Rect2=node.get_rect() if classe=="Sprite2D" else Rect2(Vector2.ZERO,node.size)
			var tela:Rect2=node.get_global_transform_with_canvas()*local
			if root.get_visible_rect().intersects(tela) and caminho not in presentes:
				presentes.append(caminho)
	preload("prova_piso_pixel.gd").registrar(m,s,root.get_visible_rect(),presentes,"_pescadores.png")
	print("PESCADORES_VISTA ",nome," ",JSON.stringify(presentes))
