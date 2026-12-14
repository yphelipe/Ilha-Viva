extends "rota_oficio.gd"
const D=F.Tinturaria
const PORTA:=Vector2i(101,42)

# O vínculo vem das texturas das instâncias visíveis, sem carregar imagens externas.
var movimento:Dictionary={}

func comparar(nome:String):
	await super.comparar(nome)
	var grupo:Node=m.world.objetos_nodes.tinturaria if s.loc=="fazenda" else m.world._salas_nodes.tinturaria
	var caminhos:Array[String]=[]
	for sp in grupo.find_children("*","Sprite2D",true,false):
		if sp.is_visible_in_tree() and sp.texture!=null:
			var textura:Texture2D=sp.texture
			if textura is AtlasTexture: textura=textura.atlas
			var recurso:String=textura.resource_path
			if recurso.begins_with("res://art/") and recurso not in caminhos:
				caminhos.append(recurso)
	if s.loc=="tinturaria":
		var pose:Sprite2D=m.world.tintura.pose
		assert(pose.is_visible_in_tree() and pose.texture!=null)
		caminhos.append(pose.texture.resource_path)
		if nome.begins_with("kanto"):
			var retrato:TextureRect=m.get_child(-1).retrato
			assert(retrato.is_visible_in_tree())
			caminhos.append(retrato.texture.resource_path)
	assert(not caminhos.is_empty(),nome)
	print("TEXTURAS_CABO ",nome," ",JSON.stringify(caminhos))

func bancada(x:int):
	if x!=s.celula().x: await eixo(Vector2.LEFT if x<s.celula().x else Vector2.RIGHT,x)
	if x==5: await eixo(Vector2.UP,6)
	await mirar()
	assert(s.lay.sala_bloqueada(s.alvo(),s.loc))

func operar(x:int,f:int):
	await bancada(x)
	var ctx:Dictionary=s.contexto()
	assert(ctx.get("etapa")==f,str(ctx))
	await create_timer(1.15).timeout
	await quadros(5)
	assert(m.hud.rotulo_ctx.visible)
	await comparar("fase"+str(f))
	if f==5 and OS.has_environment("TINTURA_SLOT"):
		assert(s.salvar(arquivo))
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("TINTURA_SLOT"))==OK)
	acao()
	acao()
	await quadros(10)
	assert(not D.usar(s,ctx).ok and m.hud.confirmacao.visible)
	conferir_save()
	print("TINTURA ",s.day," ",f," -> ",D.fase(s)," ",s.hora_texto())

func voltar():
	if s.celula().x!=6: await eixo(Vector2.LEFT if s.celula().x>6 else Vector2.RIGHT,6)
	await rua()
	assert(s.celula().distance_to(PORTA)<2)
	await dormir()
	await sair()

func quadros(q:int) -> void:
	for i in q:
		var direcao:Vector2=m.touch.vetor
		await super.quadros(1)
		if s.loc=="tinturaria" and s.kanto.andando and m.world.tintura.pose!=null:
			var pose:Sprite2D=m.world.tintura.pose
			if pose.is_visible_in_tree() and pose.texture!=null:
				movimento[pose.texture.resource_path]=true
		if m.pausado and m.get_child(-1) is Main.Historia:
			var narrativa=m.get_child(-1)
			for pagina in 24:
				if not m.pausado: break
				narrativa.avancar()
			await process_frame
			m.touch.vetor=direcao

func visitar_kanto():
	await eixo(Vector2.RIGHT,15)
	assert(s.celula()==Vector2i(15,8))
	await eixo(Vector2.UP,7)
	await mirar()
	var antes:Vector2=s.kanto.pos
	for i in 240:
		if s.contexto().tipo=="falar_kanto" and absf(antes.x-s.kanto.pos.x)>1.0: break
		await quadros(1)
	assert(s.contexto().tipo=="falar_kanto")
	assert(not s._pe_livre(s.kanto.pos))
	acao()
	await quadros(6)
	var tela=m.get_child(-1)
	assert(tela is Conversa and tela.id=="kanto" and tela.retrato.texture!=null)
	assert(tela.texto.text==D.fala(s))
	tela.texto.visible_ratio=1
	await comparar("kanto"+str(D.fase(s)))
	tela.fechar_menu()
	await quadros(8)
	assert(not m.pausado)
	conferir_save()
	await eixo(Vector2.DOWN,8)
	await eixo(Vector2.LEFT,10)
	print("KANTO_OK ",s.avatar," ",s.carreira.modo," ",D.fase(s))

func rodar():
	var inicio_ms:=Time.get_ticks_msec()
	s=F.nova_carreira_configurada(F.Perfis.criar(OS.get_environment("TINTA_MODO") if OS.has_environment("TINTA_MODO") else "vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://tintura_"+s.avatar+".json"
	assert(s.gold==250 and s.inv.semente_nabo==12 and s.salvar(arquivo))
	await continuar_slot()
	if s.loc=="casa": await sair()
	var rede:=GUIA.new()
	rede.marcar(s,PORTA)
	print("ALCANCE ",rede.distancias.size())
	await trecho(Vector2i(15,19))
	await mirar()
	assert(s.contexto().tipo=="colher_flor")
	acao()
	await quadros(10)
	assert(s.inv.flor==1)
	await mapa("tinturaria")
	await trecho(PORTA)
	await comparar("fachada")
	await entrar("tinturaria",8)
	await operar(2,0)
	await encerrar()
	m=Main.new()
	await continuar_slot()
	assert(s.loc=="tinturaria" and D.fase(s)==1)
	await mirar()
	assert(s.contexto().tipo=="bilhete_kanto")
	acao()
	await create_timer(0.5).timeout
	await quadros(12)
	assert(m.hud.leitura.visible and not m.hud.rotulo_ctx.visible)
	await comparar("muda")
	await voltar()
	await trecho(PORTA)
	await entrar("tinturaria",8)
	await operar(2,2)
	await operar(5,3)
	await eixo(Vector2.DOWN,8)
	await operar(10,4)
	await visitar_kanto()
	var saldo:int=s.gold
	await operar(12,5)
	assert(s.inv.semente_nabo==14 and s.inv.get("flor",0)==0 and s.gold==saldo)
	await visitar_kanto()
	await eixo(Vector2.LEFT,6)
	await rua()
	esperar(1110)
	await quadros(10)
	await comparar("noite")
	await dormir()
	await sair()
	await trecho(PORTA)
	await entrar("tinturaria",8)
	await bancada(2)
	assert(D.fase(s)==0 and not s.usar().ok and D.fase(s)==0)
	await voltar()
	print("MARCHA_KANTO ",JSON.stringify(movimento.keys()))
	for i in 8:
		assert(movimento.has("res://art/sprites/kanto_east_%02d_tinturaria_cabo.png"%i))
	print("TINTURA_QA_MS ",Time.get_ticks_msec()-inicio_ms," quadros de controle ",n)
	print("TINTURA_OK ",s.avatar," ",s.day," ",s.hora_texto()," ",s.inv)
	await encerrar()
	quit()
