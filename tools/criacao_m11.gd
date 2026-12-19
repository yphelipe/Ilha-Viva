extends "carreira_m10.gd"
## Ensaio dirigido: crédito de teste para lotar as oito posições e quatro
## rações. O controle de movimento e carinho é o mesmo da partida.
## ROTA_AVATAR=feminino|masculino, M11_OUT opcional a 585×270.
## godot --headless --path godot --resolution 585x270 -s ../tools/criacao_m11.gd

func abrigar():
	for i in 1000:
		s.tick_mundo(0.1)
		if not s.bando.portinhola_aberta(): break
	assert(s.bando.birds.size()==8 and s.bando.birds.all(func(a): return a.abrigada))
	await passar(8)

func imagem(id:String):
	if saida=="" or DisplayServer.get_name()=="headless": return
	assert(m.hud.visible and m.touch.visible and m.world.camera.zoom==Vector2.ONE)
	# Aguardar o fim da confirmação real do HUD, sem avançar o relógio da simulação.
	while m.hud.confirmacao.visible:
		await process_frame
	m._process(0.0)
	await registrar(id)

func alvo(id:int) -> Vector2:
	# Tocar no corpo em cena, sem usar a projeção de quem detecta o toque.
	var g:Dictionary=m.world._galinhas[id]
	assert(g.sp.is_visible_in_tree() and g.no.scale==Vector2.ONE)
	return g.no.get_global_transform_with_canvas()*Vector2(0,-5)

func acariciar(id:int):
	var antes:=s.aves.duplicate(true)
	var recursos:=[s.energy,s.gold,s.inv.duplicate(),s.alimentadas]
	tocar(alvo(id))
	for i in 140:
		await passar(1)
		if m.trajeto.pontos.is_empty(): break
	await passar(4)
	assert(m.trajeto.pontos.is_empty() and s.aves==antes,"aproximar sem executar")
	await frente()
	var ctx:=s.contexto()
	assert(ctx.ok and ctx.tipo=="carinho_ave" and ctx.ave==id,str([id,s.celula(),ctx]))
	assert(ctx.nome_ave==s.status_aves()[id].nome)
	assert(ctx.detalhe_hud.contains("alimentada" if s.status_aves()[id].alimentada else "falta ração"))
	if id in [0,4]: await imagem("antes_%d"%id)
	if id==5:
		tocar(tela(Vector2i(5,3)))
		await passar(2)
		assert(s.aves==antes,"o saco não aciona a ave da ala")
	var p:Vector2=alvo(id) if id%2==1 else m.touch.rect_a.get_center()
	tocar(p)
	tocar(p)
	await passar(18)
	assert(s.aves[id].vinculo==antes[id].vinculo+(4 if Farm.Aves.perfil(id)=="Sociável" else 3))
	assert(s.aves[id].ultimo_cuidado==s.day and not s.contexto().ok and not s.usar().ok)
	assert(s.bando.birds[id].estado=="descansando" and s.bando.birds[id].abrigada)
	for i in 8:
		if i!=id: assert(antes[i]==s.aves[i])
	assert([s.energy,s.gold,s.inv,s.alimentadas]==recursos)
	print("M11_AVE ",id," ",s.celula()," ",s.contexto().detalhe_hud)
	if id in [0,4]: await imagem("cuidado_%d"%id)

func crias_e_legado():
	var f:Farm=Farm.nova_carreira_configurada(Farm.Perfis.criar(modo,"classico",true))
	f.loc="aviario"
	f.facing="cima"
	f.tool_idx=Farm.Defs.TOOLS.find("mao")
	f.pintos=[Farm.Defs.DIAS_PINTO-1]
	f.chocando=[1]
	f.inv.racao=1
	f.pos=Farm._centro(Vector2i(3,4))
	assert(f.contexto().texto.contains("1 noite."))
	f.pos=Farm._centro(Vector2i(7,7))
	assert(f.contexto().tipo=="alimentar" and f.usar().ok and f.inv.racao==0)
	assert(f.contexto().texto.contains("1 noite com ração"))
	f.dormir(false)
	assert(f.galinhas==1 and f.pintos==[0] and f.aves==[Farm.Aves.nova(0)])
	f.loc="aviario"
	f.pos=Farm._centro(Vector2i(10,4))
	f.facing="cima"
	f.tool_idx=Farm.Defs.TOOLS.find("mao")
	assert(f.contexto().tipo=="ler" and not f.cuidar_ave(0).ok)
	f.minute=1200
	for i in 400:
		f.tick_mundo(0.1)
		if not f.bando.portinhola_aberta(): break
	assert(f.ave_no_alvo()==0 and not f.cuidar_ave(1).ok)
	f.tool_idx=Farm.Defs.TOOLS.find("enxada")
	assert(f.ave_no_alvo()==-1 and not f.cuidar_ave(0).ok)
	f.tool_idx=Farm.Defs.TOOLS.find("mao")
	f.pos=Farm._centro(Vector2i(10,5))
	assert(f.ave_no_alvo()==-1 and not f.cuidar_ave(0).ok)
	var antigo:=Farm.new()
	antigo.pintos=[Farm.Defs.DIAS_PINTO-1]
	var adultas:=antigo.galinhas
	antigo.dormir(false)
	assert(antigo.galinhas==adultas+1 and antigo.pintos.is_empty())
	print("M11_CRIAS alimentação, eclosão e crescimento legado sem carreira")

func conferir_terreiro(registros:Array):
	await andar(Vector2i(7,10),"fazenda",Vector2i(18,8))
	# Variar só o ambiente no mesmo dia para observar a saída do bando.
	s.minute=610
	s.clima="sol"
	await passar(100)
	var vistas:Dictionary={}
	for a in s.bando.birds:
		if a.abrigada: continue
		for direcao in Farm.Defs.DIRS:
			var pe:=Farm._centro(Farm.Bando.cell(a.pos)-Farm.Defs.DIRS[direcao])
			if not s._pe_livre(pe): continue
			s.pos=pe
			s.facing=direcao
			var ctx:=s.contexto()
			if ctx.tipo!="carinho_ave" or ctx.ave!=a.id: continue
			assert(not ctx.ok and ctx.nome_ave==Farm.Aves.NOMES[a.id])
			assert(ctx.detalhe_hud.contains("alimentada" if s.status_aves()[a.id].alimentada else "falta ração"))
			vistas[a.id]=true
			if vistas.size()==1:
				m._process(0.0)
				m.world.camera.reset_smoothing()
				m.world.camera.force_update_scroll()
				await imagem("terreiro")
				tocar(m.touch.rect_a.get_center())
			break
	assert(vistas.size()>=2 and s.aves==registros and s.alimentadas==4,str(vistas))
	print("M11_TERREIRO ",vistas.keys())
	s.dormir(false)
	assert(s.ovos_prontos==4)
	s.loc="aviario"
	s.pos=Farm._centro(Vector2i(3,4))
	s.facing="cima"
	await passar(12)
	assert(s.contexto().tipo=="ovos")
	var tinha:int=s.inv.get("ovo",0)
	tocar(m.touch.rect_a.get_center())
	tocar(m.touch.rect_a.get_center())
	await passar(18)
	assert(s.ovos_prontos==0 and s.inv.ovo==tinha+4)
	await imagem("ninho")
	await recarregar(false)
	assert(s.ovos_prontos==0 and s.inv.ovo==tinha+4 and not s.contexto().tipo=="ovos")
	print("M11_NINHO +4 uma única vez")

func rodar():
	crias_e_legado()
	assert(avatar in ["feminino","masculino"] and filme.is_empty())
	slot="user://poleiros_m11_%d.json"%OS.get_process_id()
	saida=OS.get_environment("M11_OUT")
	if saida!="": assert(DirAccess.make_dir_recursive_absolute(saida)==OK)
	s=Farm.nova_carreira_configurada(Farm.Perfis.criar(modo,"classico",true)) as Farm
	s.avatar=avatar
	s.gold=15000
	s.clima_forcado="sol"
	for capacidade in [4,6,8]:
		if capacidade>4:
			assert(s.comprar("ampliacao").ok)
			s.dormir(false)
		while s.galinhas<capacidade:
			assert(s.comprar("galinha").ok)
			s.dormir(false)
		assert(s.galinhas==capacidade and s.vagas_galinheiro==capacidade)
	s.inv.racao=4
	s.minute=1200
	s.loc="aviario"
	s.facing="cima"
	s.tool_idx=Farm.Defs.TOOLS.find("mao")
	s.pos=Farm._centro(Vector2i(7,9))
	assert(not FileAccess.file_exists(slot) and s.salvar(slot))
	await iniciar()
	assert(m._escolher_titulo(true))
	s=m.sim
	await abrigar()
	await andar(Vector2i(7,6),"aviario",Vector2i(7,7))
	tocar(tela(Vector2i(7,6)))
	await passar(23)
	assert(s.alimentadas==4 and s.inv.racao==0,str(s.alimentadas))
	for i in [0,1,4,5,6,2,3,7]:
		await acariciar(i)
	var registros:=s.aves.duplicate(true)
	await recarregar(false)
	await abrigar()
	assert(s.aves==registros and s.alimentadas==4)
	await imagem("recarga")
	assert(not s.cuidar_ave(7).ok and s.aves==registros)
	await conferir_terreiro(registros)
	print("M11_CRIACAO ",avatar," aves=",s.galinhas," passos=",andando," toques=",toques," recargas=",recargas)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
