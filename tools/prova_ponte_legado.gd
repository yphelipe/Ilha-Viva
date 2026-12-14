extends "rota_cabo.gd"
func rodar():
	arquivo="user://legado_fibras.json"
	var base:bool=OS.has_environment("GERAR_LEGADO")
	var arquivo_slot:=OS.get_environment("SLOT_LEGADO")
	if base:
		s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
		s.avatar="masculino"
		assert(s.salvar(arquivo))
		await continuar_slot()
		if s.loc=="casa": await sair()
		await trecho(Vector2i(100,42))
		await quadros(12)
		conferir_save()
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),arquivo_slot)==OK)
		print("ANTERIOR_OK ",s.pos," ",s.minute)
		await encerrar()
		m=Main.new()
	else:
		assert(DirAccess.copy_absolute(arquivo_slot,ProjectSettings.globalize_path(arquivo))==OK)
	await continuar_slot()
	assert(s.celula()==Vector2i(100,42) and s.avatar=="masculino")
	await comparar("antes" if base else "depois")
	if not base:
		pasta=OS.get_environment("PONTE_OUT")
		n=0
		await quadros(12)
		for lado in [Vector2.LEFT,Vector2.RIGHT]:
			analogico(lado)
			for i in 100:
				await quadros(1)
				assert(s._pe_livre(s.pos))
				if (lado.x<0 and s.celula().x==85) or (lado.x>0 and s.celula().x==101): break
			soltar()
			await quadros(14)
			assert(s.celula().x==(85 if lado.x<0 else 101))
		conferir_save()
		print("LEGADO_OK ",n," ",s.celula())
	await encerrar()
	quit()
