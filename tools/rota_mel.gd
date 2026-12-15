extends "rota_broa.gd"
## O teste da broa cobre o plantio e a moagem. Aqui partimos de dois fubás.
const N=preload("res://scripts/sim/rotas_natureza.gd")

func comparar(nome:String):
	# A prova avança o relógio em passos fixos. O aviso do HUD usa tempo real.
	# Deixar a confirmação anterior sair antes de fotografar o próximo estado.
	if nome in ["favos","melaria","envase","broas"]:
		await create_timer(1.2).timeout
		await mirar()
	await comparar_hud(nome)

func manejar(op:String):
	await limite()
	var ctx:Dictionary=s.contexto()
	print("SERRA ",s.celula()," ",ctx)
	assert(ctx.get("op")==op,str(ctx))
	var item:String={"envasar":"mel_serra","favo":"favo_serra","colher_vagem":"vagem_verde","recolher":"baunilha"}.get(op,"")
	if item!="":
		var inv:Dictionary=s.inv.duplicate()
		var stats:Dictionary=s.prog.stats.duplicate()
		s.inv[item]=N.Tx.MAX_PILHA
		assert(not N.usar(s,ctx).ok and stats==s.prog.stats)
		s.inv=inv
	acao()
	acao()
	await quadros(12)
	assert(not N.usar(s,ctx).ok)
	reabrir()

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://serra_"+s.avatar+".json"
	s.inv.fuba=2
	assert(s.lay.sala_aberta("apiario",360) and not s.lay.sala_aberta("apiario",1320))
	assert(not N.validar({N.FILTRO:1},s.day))
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	await mapa("cume")
	await trecho(Vector2i(89,17))
	await trecho(Vector2i(88,15))
	await trecho(Vector2i(89,15))
	await manejar("vista")
	await comparar("mirante")
	await mapa("colmeias")
	for x in [89,92]:
		await trecho(Vector2i(x,12))
		await manejar("quadro")
		assert(N.fase(s,int(x==92))==1)
	var voo:Sprite2D=m.world.serra_view.abelhas[1]
	var origem:=voo.position
	await comparar("voo")
	assert(voo.visible and origem!=voo.position)
	s.clima_forcado="chuva"
	await dormir()
	await sair()
	for x in [89,92]:
		await trecho(Vector2i(x,12))
		assert(N.fase(s,int(x==92))==2)
		assert(not voo.visible and m.world.serra_view.favos[int(x==92)].visible)
		if x==89: await comparar("favos")
		await manejar("favo")
		assert(N.fase(s,int(x==92))==0)
	assert(s.inv.favo_serra==2)
	await mapa("apiario")
	await trecho(Vector2i(98,10))
	await comparar("melaria")
	await entrar("apiario",9)
	await eixo(Vector2.UP,6)
	await manejar("extrair")
	assert(B.estado(s,N.FILTRO)==1)
	assert(m.world.serra_view.filtro.is_visible_in_tree())
	await comparar("extracao")
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.RIGHT,12)
	await eixo(Vector2.UP,6)
	await aguardar(N.FILTRO)
	assert(m.world.serra_view.pote.is_visible_in_tree())
	await comparar("envase")
	if OS.has_environment("NATUREZA_SLOT"):
		conferir_save()
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("NATUREZA_SLOT"))==OK)
	await manejar("envasar")
	assert(s.inv.mel_serra==1)
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.LEFT,4)
	await rua()
	assert(s.celula().x==98)
	await trecho(Vector2i(58,28))
	await entrar("padaria",13)
	await eixo(Vector2.UP,10)
	await eixo(Vector2.LEFT,12)
	await eixo(Vector2.UP,5)
	await manejar("adoçar")
	assert(s.prog.stats.has(B.MEL) and not s.inv.get("mel_serra",0))
	await eixo(Vector2.DOWN,6)
	await eixo(Vector2.LEFT,9)
	await limite()
	await usar_broa("assar")
	await aguardar(B.FORNO)
	lotacao("broa")
	s.inv.broa=N.Tx.MAX_PILHA-1
	assert(not B.usar(s,s.contexto()).ok and s.inv.broa==N.Tx.MAX_PILHA-1)
	assert(s.prog.stats.has(B.MEL) and B.estado(s,B.FORNO)==2)
	s.inv.erase("broa")
	await comparar("broas")
	acao()
	acao()
	await quadros(12)
	assert(s.inv.broa==2 and not s.prog.stats.has(B.MEL) and not s.prog.stats.has(B.FORNO))
	reabrir()
	await eixo(Vector2.RIGHT,12)
	await eixo(Vector2.DOWN,10)
	await eixo(Vector2.RIGHT,16)
	await rua()
	await trecho(CASA)
	reabrir()
	assert(not N.validar({N.CAIXAS[0]:s.day+1,N.VISTA:1},s.day))
	print("SERRA_OK ",s.avatar," passos=",passos," broas=",s.inv.broa," ",s.hora_texto())
	await encerrar()
	quit()
