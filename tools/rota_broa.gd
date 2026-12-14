extends "rota_cabo.gd"
const B=preload("res://scripts/sim/broa.gd")

func reabrir():
	conferir_save()
	var copia=F.new()
	assert(copia.carregar(arquivo)=="")
	assert(copia.gold==s.gold and copia._pe_livre(copia.pos))
	assert(s.de_dict(copia.para_dict())=="")
	assert(s._pe_livre(s.pos) and s.loc==copia.loc)

func usar_broa(id:String):
	var ctx:Dictionary=s.contexto()
	print("LOTE ",s.loc," ",s.celula()," ",ctx)
	assert(ctx.get("op")==id,str(ctx))
	var saldo:int=s.gold
	var produto:int=s.inv.get("broa",0)
	acao()
	acao()
	await quadros(12)
	assert(not B.usar(s,ctx).ok)
	assert(s.gold==saldo+(ctx.preco if id=="vender" else 0))
	assert(s.inv.get("broa",0)==produto+int(id=="tirar")-int(id=="vender"))
	reabrir()

func lotacao(id:String):
	var inventario:Dictionary=s.inv.duplicate(true)
	var antes:Dictionary=s.prog.stats.duplicate(true)
	s.inv[id]=2147483647
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo=="broa" and not B.usar(s,ctx).ok)
	assert(s.prog.stats==antes and s.inv[id]==2147483647)
	s.inv=inventario

func limite():
	var c:Vector2i=s.celula()
	analogico(Vector2.UP)
	await quadros(7)
	soltar()
	assert(s.celula()==c and s._pe_livre(s.pos))
	await mirar()

func aguardar(chave:String):
	for i in 280:
		if B.estado(s,chave)==2: break
		await quadros(1)
	assert(B.estado(s,chave)==2)
	await quadros(4)
	reabrir()

func tamanho_maquina()->Vector2:
	return Vector2(47,56)

func conferir_oclusao(maquina:Sprite2D,atras:bool):
	var mat:ShaderMaterial=maquina.material
	var centro:Vector2=mat.get_shader_parameter("corpo")
	if atras:
		assert(s.pos.y<maquina.position.y and s._pe_livre(s.pos))
		assert(centro.distance_to(s.pos-maquina.position+Vector2(0,42))<0.01)
		assert(centro.x>0 and centro.x<47 and centro.y>=0 and centro.y<56)
	else:
		assert(centro==Vector2(-100,-100))
	print("OCLUSAO ",s.avatar," ",s.pos," ",centro)

func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://broa_"+s.avatar+".json"
	# Fixture agrícola. A mochila não recebe milho, fubá, broa nem dinheiro de teste.
	for x in [9,10,11]:
		s.soil[Vector2i(x,13)]={"lavrado":true,"molhado":false,"cultura":"milho","idade":6,"adubado":false}
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.5).timeout
	if s.loc=="casa": await sair()
	for x in [9,10,11]:
		await trecho(Vector2i(x,14))
		await mirar()
		if x==9: await comparar("colheita")
		assert(s.contexto().tipo=="colher")
		acao()
		await quadros(18)
	assert(s.inv.get("milho",0)==3)
	await mapa("moinho")
	await trecho(Vector2i(75,8))
	var angulo:float=m.world.fornada.roda.rotation
	await comparar("moinho")
	assert(m.world.fornada.roda.rotation!=angulo)
	await entrar("moinho",9)
	await comparar("moega")
	await eixo(Vector2.UP,7)
	await eixo(Vector2.RIGHT,10)
	await limite()
	conferir_oclusao(m.world.mundo.get_node("Moega"),false)
	await usar_broa("moer")
	assert(B.estado(s,B.MOAGEM)==1 and not s.inv.get("milho",0))
	await comparar("moendo")
	await eixo(Vector2.RIGHT,14)
	await eixo(Vector2.UP,6)
	await eixo(Vector2.RIGHT,19)
	await aguardar(B.MOAGEM)
	await limite()
	lotacao("fuba")
	await comparar("sacos")
	await usar_broa("levar")
	assert(s.inv.get("fuba",0)==2)
	await eixo(Vector2.LEFT,14)
	await eixo(Vector2.UP,4)
	var maquina:Sprite2D=m.world.mundo.get_node("Moega")
	assert(maquina.visible and m.world.mundo.y_sort_enabled and maquina.texture.get_size()==tamanho_maquina())
	assert(m.world.jogador.get_parent()==maquina.get_parent() and maquina.z_index==m.world.jogador.z_index)
	await eixo(Vector2.LEFT,10)
	assert(s.pos.y<maquina.position.y and maquina.get_rect().has_point(maquina.to_local(m.world.jogador.global_position)))
	conferir_oclusao(maquina,true)
	if OS.has_environment("PROVAR_OCLUSAO"): await comparar("atras_moega")
	await eixo(Vector2.LEFT,8)
	assert(s.celula()==Vector2i(8,4))
	if OS.has_environment("PROVAR_OCLUSAO"):
		# Travessia completa nos dois sentidos, por entrada contínua.
		# Travar a máquina em primeiro plano não pode esconder o jogador.
		for lado in [Vector2.RIGHT,Vector2.LEFT]:
			var colunas:=[]
			analogico(lado)
			for i in 40:
				await quadros(1)
				assert(s.celula().y==4 and s._pe_livre(s.pos))
				if s.celula().x in [9,10,11] and not s.celula().x in colunas:
					colunas.append(s.celula().x)
				if (lado.x>0 and s.pos.x>=213) or (lado.x<0 and s.pos.x<=138): break
			soltar()
			assert(colunas==([9,10,11] if lado.x>0 else [11,10,9]))
			assert(s.celula().x==(13 if lado.x>0 else 8))
			print("TRAVESSIA_MOEGA ",s.avatar," ",colunas)
	await eixo(Vector2.DOWN,7)
	conferir_oclusao(maquina,false)
	await eixo(Vector2.LEFT,3)
	await rua()
	assert(not maquina.is_visible_in_tree())
	print("MOINHO_OK ",s.avatar)
	await mapa("padaria")
	await trecho(Vector2i(58,28))
	await comparar("padaria")
	await entrar("padaria",13)
	await comparar("sala")
	await eixo(Vector2.UP,10)
	await eixo(Vector2.LEFT,12)
	await eixo(Vector2.UP,6)
	await eixo(Vector2.LEFT,3)
	assert(s.celula()==Vector2i(3,6))
	await eixo(Vector2.RIGHT,9)
	await limite()
	await usar_broa("assar")
	assert(B.estado(s,B.FORNO)==1 and not s.inv.get("fuba",0))
	await comparar("aceso")
	await aguardar(B.FORNO)
	lotacao("broa")
	await comparar("pronto")
	if OS.has_environment("BROA_SLOT"):
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("BROA_SLOT"))==OK)
	await usar_broa("tirar")
	await eixo(Vector2.RIGHT,12)
	await eixo(Vector2.DOWN,10)
	await eixo(Vector2.RIGHT,16)
	await rua()
	print("PADARIA_OK ",s.avatar)
	await trecho(Vector2i(52,18))
	analogico(Vector2.RIGHT)
	await quadros(3)
	soltar()
	await quadros(8)
	await comparar("banca")
	await usar_broa("vender")
	assert(s.inv.get("broa",0)==0 and s.contexto().tipo!="broa")
	await comparar("venda")
	await trecho(CASA)
	reabrir()
	print("BROA_OK ",s.avatar," ",modo," ouro=",s.gold," passos=",passos)
	await encerrar()
	quit()
