extends "rota_baunilha.gd"
## Somente para comparar a luz. Restaura o clima da simulação antes de cada ação.
func comparar(nome:String):
	if nome not in ["tutores","polen","vagens","casa_cura","tina","arca","vazia","secando","curada"]: return
	await create_timer(1.35).timeout
	var clima:String=s.clima
	var pos:Vector2=s.pos
	for tempo in ["sol","chuva"]:
		s.clima=tempo
		await quadros(6)
		await comparar_hud(nome+"_"+tempo)
		assert(s.pos==pos)
		print("VISTA ",nome," ",tempo," ",s.pos," ",s.day," ",s.minute)
	s.clima=clima
	await quadros(4)

func manejar(op:String):
	if op=="estender":
		await mirar()
		await comparar("vazia")
	await super.manejar(op)
	if op=="polinizar" and s.celula().x==101:
		await comparar("polen")

func amanhecer():
	await dormir()
	await sair()

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://vistas_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	await encosta()
	print("VISTAS_CURA_OK ",s.avatar)
	await encerrar()
	quit()
