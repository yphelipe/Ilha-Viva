extends "rota_cabo.gd"

func cruzar_ate(dir:Vector2,col:int):
	analogico(dir)
	for i in 70:
		await quadros(1)
		assert(s._pe_livre(s.pos))
		if (s.pos.x-col*16-8)*dir.x>=-1: break
	soltar()
	assert(s.celula().x==col,str(s.pos))
	await quadros(4)

func atravessar():
	await trecho(Vector2i(100,42))
	await cruzar_ate(Vector2.LEFT,95)
	for dir in [Vector2.UP,Vector2.DOWN]:
		analogico(dir)
		await quadros(18)
		soltar()
		assert(s.celula().y==(41 if dir.y<0 else 42) and s._pe_livre(s.pos),str(s.pos))
		var borda:Vector2=s.pos
		analogico(dir)
		await quadros(5)
		soltar()
		assert(s.pos==borda)
		print("LATERAL ",s.pos)
	assert(m.world.fibras.guarda.is_visible_in_tree())
	await comparar("ponte")
	conferir_save()
	var pe:Vector2=s.pos
	await encerrar()
	m=Main.new()
	await continuar_slot()
	assert(pe.distance_to(s.pos)<0.1)
	await cruzar_ate(Vector2.LEFT,90)
	await comparar("bifurcacao")
	await cruzar_ate(Vector2.RIGHT,100)
	assert(s.celula().x==100)
	print("PONTE_OK ",s.avatar)

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://fibras_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	if s.loc=="casa": await sair()
	await mapa("ponte_fibras")
	await atravessar()
	await trecho(Vector2i(89,42))
	await comparar("bifurcacao")
	await trecho(Vector2i(85,42))
	await entrar("secagem",8)
	await comparar("galpao")
	await rua()
	await trecho(Vector2i(73,48))
	await comparar("varanda")
	await entrar("trancado",8)
	await eixo(Vector2.UP,6)
	await comparar("bako")
	conferir_save()
	await encerrar()
	quit()
