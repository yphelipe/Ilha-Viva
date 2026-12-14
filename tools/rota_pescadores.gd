extends "rota_cabo.gd"
const CASA_TEO:=Vector2i(60,12)
const ORLA:=Vector2i(93,27)

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://pescadores_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	if s.loc=="casa": await sair()
	await trecho(CASA_TEO)
	await comparar("fachada")
	await entrar("teo",7)
	await comparar("sala")
	await eixo(Vector2.LEFT,1)
	await entrar("remendos",8)
	await eixo(Vector2.UP,7)
	await comparar("galpao")
	conferir_save()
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
	for c in [Vector2i(65,11),Vector2i(75,14),Vector2i(82,19),Vector2i(90,23),ORLA]:
		await trecho(c)
		await comparar("via_"+str(c.x))
	await trecho(CASA_TEO)
	print("PESCADORES_OK ",s.avatar)
	await encerrar()
	quit()
