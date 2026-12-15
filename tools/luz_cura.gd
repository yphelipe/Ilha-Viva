extends "rota_baunilha.gd"
## Dois estados reais, sem injetar vagens ou adiantar o relógio.
func amanhecer():
	await dormir()
	await sair()

func registrar(id:String):
	await create_timer(1.35).timeout
	await mirar()
	print("LUZ ",id," ",s.avatar," ",s.day," ",s.minute," ",s.clima," ",s.pos)
	await comparar_hud(id)

func comparar(nome:String):
	if nome=="tina": await registrar("antes_banho")
	if nome=="arca": await registrar("na_arca")

func manejar(op:String):
	await super.manejar(op)
	if op=="escaldar": await registrar("banho")
	if op=="abafar": await registrar("abafada")

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://tina_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	await encosta()
	await trecho(CASA)
	reabrir()
	assert(s.inv.baunilha==1)
	print("LUZ_OK ",s.avatar)
	await encerrar()
	quit()
