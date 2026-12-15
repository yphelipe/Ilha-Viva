extends "rota_pesqueiro.gd"
## Independência inversa. Sem iniciar a lavoura, abrir o portão ou comprar aves.
func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://so_pesca_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.5).timeout
	if s.loc=="casa": await sair()
	var sementes:int=s.inv.semente_nabo
	await trecho(DEQUE)
	s.facing="baixo"
	await quadros(8)
	assert(not s.pesca_liberada())
	acao()
	await quadros(10)
	await mapa_vara()
	var inicial:Vector2i=s.guia.marca
	for minuto in [590,790,970,1160]:
		esperar(minuto)
		await quadros(4)
		assert(s.guia.marca==s.Primeiros.local_teo(s))
		print("ONDE_TEO ",s.hora_texto()," ",s.guia.marca)
	assert(inicial!=s.guia.marca)
	await amanhece()
	await aprender()
	await trecho(DEQUE)
	s.facing="baixo"
	await quadros(8)
	assert(s.guia.caderno!="primeira_vara")
	await pescar()
	await vender({especie:1})
	assert(s.pedido_ativo().get("item")==especie)
	await segundo_lance()
	assert(s.inv.semente_nabo==sementes and s.galinhas==0 and s.inv.racao==0)
	print("SO_PESCA_OK ",s.avatar," ",s.gold," dia ",s.day)
	await encerrar()
	quit()
