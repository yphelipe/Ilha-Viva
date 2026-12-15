extends "rota_baunilha.gd"
## Carreiras independentes, inventário inicial. Sem atalhos entre as regiões.
const R=preload("res://scripts/sim/rota_mudas.gd")

func passo():
	if s.loc=="fazenda":
		super.passo()
		return
	var pe:Vector2=s.pos
	m._process(0.10)
	assert(s._pe_livre(s.pos) and pe.distance_to(s.pos)<=7.001 and m.hud.visible)

func tocar_posto(i:int,op:String):
	var sp:Sprite2D=m.world.rota.maquinas[s.loc][i]
	m.world.camera.force_update_scroll()
	var ponto:Vector2=sp.get_global_transform_with_canvas()*sp.get_rect().get_center()
	assert(sp.is_visible_in_tree())
	var ctx:Dictionary=s.contexto()
	assert(ctx.get("op")==op,str(ctx))
	print("POSTO ",s.loc," ",s.celula()," ",op," ",s.hora_texto())
	dedo(ponto,true)
	dedo(ponto,false)
	await quadros(15)
	assert(not N.usar(s,ctx).ok)
	reabrir()

func horta_nabo():
	await trecho(Vector2i(9,14))
	await mirar()
	var c:=Vector2i(9,13)
	if s.day==1:
		await ferramenta("enxada","lavrar")
		m._selecionar_ferramenta(F.Defs.TOOLS.find("sementes"))
		await quadros(4)
		assert(s.semente_sel=="nabo" and s.contexto().tipo=="plantar")
		acao()
		await quadros(18)
	assert(s.soil[c].cultura=="nabo")
	if s.day==5:
		await ferramenta("mao","colher")
		assert(s.inv.nabo==1)
	elif not s.soil[c].molhado:
		await ferramenta("regador","regar")
		assert(s.soil[c].molhado)
	m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	reabrir()

func estufa_rio():
	await trecho(Vector2i(14,56))
	await manejar("cortar")
	await trecho(PASSAGEM)
	await mirar()
	assert(s.contexto().tipo=="viveiro_abrir")
	acao()
	await quadros(14)
	await mapa("estufim")
	await trecho(Vector2i(30,59))
	await entrar("estufim",10)
	await caminhar(Vector2i(4,7),true)
	await limite()
	await tocar_posto(0,"estaquia")
	await caminhar(Vector2i(11,8),true)
	await caminhar(Vector2i(13,6),true)
	await limite()
	await tocar_posto(1,"irrigar")
	assert(s.prog.stats[R.REGA]==1)
	await comparar_hud("irrigada")
	await eixo(Vector2.DOWN,8)
	await eixo(Vector2.LEFT,8)
	await eixo(Vector2.DOWN,10)
	await rua()

func levar_muda():
	await trecho(Vector2i(30,59))
	await comparar_hud("chegada")
	await entrar("estufim",10)
	await eixo(Vector2.LEFT,4)
	await eixo(Vector2.UP,7)
	await limite()
	await comparar_hud("muda")
	var inv:Dictionary=s.inv.duplicate()
	s.inv.muda_salina=R.Tx.MAX_PILHA
	assert(not N.usar(s,s.contexto()).ok and s.prog.stats.has(R.REGA))
	s.inv=inv
	await manejar("enraizada")
	assert(s.inv.muda_salina==1 and not s.prog.stats.has(R.REGA))
	await caminhar(Vector2i(8,10),true)
	await rua()
	await mapa("entreposto")
	await trecho(Vector2i(82,16))
	await comparar_hud("balanca")
	await entrar("entreposto",9)
	await eixo(Vector2.UP,5)
	await limite()
	await tocar_posto(0,"pesar")
	assert(s.inv.get("muda_salina",0)==0 and s.prog.stats.has(R.PESO))
	await comparar_hud("pesada")
	await caminhar(Vector2i(15,8),true)
	await limite()
	assert(s.contexto().tipo=="ler")
	await caminhar(Vector2i(5,9),true)
	await rua()

func guardar_posto(nome:String):
	await quadros(6)
	m.world.camera.force_update_scroll()
	var sp:Sprite2D=m.world.rota.maquinas.entreposto[1]
	var centro:Vector2=sp.get_global_transform_with_canvas()*sp.get_rect().get_center()
	print("DESPACHO ",s.avatar," ",nome," ",s.celula()," ",centro," ",s.facing)
	conferir_save()
	if OS.has_environment("SLOTS36"):
		var base:=OS.get_environment("SLOTS36").path_join(s.avatar+"_"+nome)
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),base+".json")==OK)
		var file:=FileAccess.open(base+".xy",FileAccess.WRITE)
		file.store_line("%d %d"%[roundi(centro.x),roundi(centro.y)])
		file.close()

func despachar():
	await trecho(Vector2i(82,16))
	await entrar("entreposto",9)
	await guardar_posto("longe")
	var sp:Sprite2D=m.world.rota.maquinas.entreposto[1]
	var centro:=sp.get_global_transform_with_canvas()*sp.get_rect().get_center()
	var ouro:int=s.gold
	dedo(centro,true)
	dedo(centro,false)
	await quadros(6)
	assert(not m.trajeto.pontos.is_empty())
	analogico(Vector2.UP)
	await quadros(4)
	soltar()
	await quadros(4)
	assert(m.trajeto.pontos.is_empty() and s.inv.nabo==1 and s.gold==ouro)
	if s.celula()!=Vector2i(5,9): await caminhar(Vector2i(5,9),true)
	await rua()
	await entrar("entreposto",9)
	dedo(centro,true)
	dedo(centro,false)
	await quadros(78)
	assert(s.celula()==Vector2i(15,8) and s.contexto().get("op")=="expedir")
	assert(s.gold==ouro and s.inv.nabo==1 and s.prog.stats.has(R.PESO))
	await comparar_hud("aguarda")
	for x in [15,16,14]:
		if x!=15: await caminhar(Vector2i(x,8),true)
		await limite()
		await guardar_posto(str(x))
		var base:Dictionary=s.para_dict().duplicate(true)
		for via in ["A","toque"]:
			if via=="A":
				acao()
				acao()
			else:
				for i in 2:
					dedo(centro,true)
					dedo(centro,false)
			await quadros(18)
			assert(s.gold==ouro+R.PRECO and s.inv.get("nabo",0)==0 and s.prog.stats[R.ENVIO]==5)
			assert(not s.prog.stats.has(R.PESO) and m.trajeto.pontos.is_empty())
			reabrir()
			if x!=14 or via!="toque":
				assert(s.de_dict(base.duplicate(true))=="")
				await quadros(16)
	await comparar_hud("remessa")
	await eixo(Vector2.LEFT,5)
	await eixo(Vector2.DOWN,9)
	await rua()
	reabrir()

func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://rota36_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	for dia in range(1,6):
		assert(s.day==dia)
		await horta_nabo()
		match dia:
			1: await estufa_rio()
			2: await levar_muda()
			5: await despachar()
		assert(s.loc=="fazenda")
		await dormir()
		await sair()
	reabrir()
	assert(s.day==6 and s.prog.stats[R.ENVIO]==5)
	print("ROTA36_OK ",modo," ",s.avatar," ",s.gold," passos=",passos)
	await encerrar()
	quit()
