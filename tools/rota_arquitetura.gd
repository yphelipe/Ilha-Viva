extends "rota_cabo.gd"
## Percurso com inventário inicial. O planejador de toque só recebe pontos da tela.
func registrar():
	await create_timer(0.45).timeout
	await quadros(10)
	conferir_save()
	print("INTERIOR ",s.loc," ",s.celula()," ",s.hora_texto())
	await comparar(s.loc)
	if saida!="": m.world.fornada.sala(s.loc,s.lay.salas[s.loc],true).save_png(saida.path_join(s.loc+"_planta.png"))
	if saida!="":
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),saida.path_join(s.loc+".json"))==OK)

func passo():
	if s.loc=="fazenda":
		super.passo()
		return
	var pe:Vector2=s.pos
	m._process(0.10)
	assert(s._pe_livre(s.pos) and pe.distance_to(s.pos)<=7.001 and m.hud.visible)

func visitar(pontos:Array):
	for p in pontos:
		print("TOQUE ",s.loc," ",p)
		await caminhar(Vector2i(p[0],p[1]),true)
		conferir_save()

func rodar():
	arquivo="user://arquitetura.json"
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	if s.avatar.is_empty(): s.avatar="feminino"
	assert(s.avatar in ["feminino","masculino"])
	assert(s.gold==250 and s.salvar(arquivo))
	await continuar_slot()
	if s.loc=="casa": await sair()
	await trecho(Vector2i(50,18))
	esperar(481)
	await entrar("mercearia",8)
	await registrar()
	await eixo(Vector2.LEFT,4)
	await falar("lucia")
	await eixo(Vector2.RIGHT,7)
	await comprar("semente_nabo",90)
	await visitar([[14,9],[19,11],[14,9],[8,9],[1,8]])
	await mirar()
	assert(s.contexto().rotulo=="Acesso de serviço")
	m.trajeto.planejar(s,Vector2i(2,5))
	assert(m.trajeto.pontos.is_empty())
	await visitar([[8,9]])
	await rua()
	await trecho(Vector2i(60,12))
	await entrar("teo",7)
	await registrar()
	await mirar()
	assert(s.contexto().tipo=="ler")
	acao()
	await quadros(6)
	assert(m.hud.leitura.visible and "Galpão" in m.hud.leitura.text)
	assert(not m.hud.leitura.get_rect().intersects(m.hud._topo))
	await gravar("carta_teo")
	await eixo(Vector2.LEFT,1)
	m.trajeto.planejar(s,Vector2i(1,3))
	assert(m.trajeto.pontos.is_empty())
	await entrar("remendos",8)
	assert(not m.hud.leitura.visible)
	await registrar()
	analogico(Vector2.DOWN)
	for i in 44:
		await quadros(1)
		if s.loc=="teo": break
	soltar()
	await quadros(5)
	assert(s.loc=="teo" and s.celula().x==1)
	await eixo(Vector2.DOWN,7)
	await visitar([[8,7],[12,6],[9,7],[9,11],[13,11],[9,11],[9,7],[4,7]])
	await rua()
	await trecho(Vector2i(69,19))
	await entrar("oficina",7)
	await registrar()
	await eixo(Vector2.LEFT,8)
	await falar("bento")
	await eixo(Vector2.RIGHT,11)
	await visitar([[15,5],[20,6],[20,11],[20,6],[15,5],[11,7]])
	await rua()
	assert(s.gold==160 and s.inv.semente_nabo==17)
	if OS.has_environment("VILA_NOITE"):
		# A oficina fecha às 18h. Aguardar na próxima visita já no interior.
		await trecho(Vector2i(69,19))
		await entrar("oficina",7)
		esperar(1130)
		assert(s.vizinhos.residente("oficina").cell==Vector2i(20,5))
		conferir_save()
		await comparar("bento_noite")
		await rua()
		await trecho(Vector2i(60,12))
		esperar(1280)
		await entrar("teo",7)
		assert(s.vizinhos.residente("teo").cell==Vector2i(12,6))
		await comparar("teo_noite")
		await eixo(Vector2.LEFT,1)
		await entrar("remendos",8)
		await comparar("galpao_noite")
		analogico(Vector2.DOWN)
		for i in 44:
			await quadros(1)
			if s.loc=="teo": break
		soltar()
		assert(s.loc=="teo")
		await eixo(Vector2.DOWN,7)
		await visitar([[4,7]])
		await rua()
	print("ARQUITETURA_OK")
	await encerrar()
	quit()
