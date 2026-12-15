extends "rota36.gd"
## Casos de borda isolados. O percurso sem reposicionar está em acessos36.
func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	arquivo="user://bordas.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	if s.loc=="casa": await sair()
	m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	for par in [[19,16],[24,57],[7,9]]:
		s.pos=F._centro(Vector2i(par[0],par[1]))
		print("INICIO ",s.pos," ",s._pe_livre(s.pos))
		await quadros(6)
		await comparar_hud("p%d"%par[0])
	for caso in [[24,57,-7],[24,57,7],[24,53,-7],[7,8,-7],[8,8,7]]:
		s.pos=F._centro(Vector2i(caso[0],caso[1]))+Vector2(caso[2],0)
		var inicio:Vector2=s.pos
		var livre:bool=s._pe_livre(inicio)
		if livre:
			for t in 16:
				s.mover(Vector2.DOWN if caso[1]==53 else Vector2.UP,0.08)
				if s.loc=="casa":break
		print("BORDA ",caso," livre=",livre," ",inicio," -> ",s.loc,s.pos)
		if s.loc=="casa": await sair()
	s.pos=F._centro(CASA)
	m.touch.vetor=Vector2.UP
	for t in 12:
		await quadros(1)
		if s.loc=="casa":break
	m.touch.vetor=Vector2.ZERO
	await quadros(8)
	await comparar_hud("cama")
	var p:Vector2=m.world.get_global_transform_with_canvas()*Vector2(56,72)
	dedo(p,true)
	dedo(p,false)
	await quadros(60)
	print("CAMA ",p," ",s.loc,s.pos,s.contexto().tipo," ",s.day)
	await encerrar()
	quit()
