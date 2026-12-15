extends "rota_baunilha.gd"
## Registros fixos do exterior, isolados do ensaio de circulação.
func rodar():
	arquivo="user://rua36.json"
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.62).timeout
	if s.loc=="casa": await sair()
	var cenas={"vila":[60,19],"foz":[30,60],"entreposto":[82,16],"alto":[99,14],"margem":[24,59]}
	for nome in cenas:
		var c:Array=cenas[nome]
		s.pos=F._centro(Vector2i(c[0],c[1]))
		s.facing="cima"
		s.minute=610.0
		if nome=="alto": s.clima="chuva"
		else: s.clima="sol"
		print("VISTA ",nome," ",s.pos," ",s._pe_livre(s.pos))
		await quadros(20)
		m.world.camera.reset_smoothing()
		await comparar_hud(nome)
	print("VISTAS_OK")
	await encerrar()
	quit()
