extends "rota_baunilha.gd"
## Entre duas sessões do emulador, reabrir a partida salva pelo Android,
## caminhar de volta à fazenda, dormir e voltar ao terreiro pelo guia.
func rodar():
	arquivo="user://noite_cura.json"
	assert(DirAccess.copy_absolute(OS.get_environment("CURA_ENTRADA"),ProjectSettings.globalize_path(arquivo))==OK)
	await continuar_slot()
	await create_timer(0.55).timeout
	var dia:int=s.day
	var inv:Dictionary=s.inv.duplicate(true)
	var fase:String=Orquidea.ARCA if s.loc=="cura" else Orquidea.SOL
	assert(s.prog.stats.get(fase)==dia)
	if s.loc=="cura":
		assert(s.celula()==Vector2i(13,6))
		await eixo(Vector2.LEFT,6)
		await rua()
	else:
		assert(s.loc=="fazenda" and s.celula()==Vector2i(113,18))
	await dormir()
	await sair()
	await trecho(Vector2i(113,18))
	await mirar()
	var op:="estender" if fase==Orquidea.ARCA else "recolher"
	assert(s.contexto().get("op")==op and s.day==dia+1 and s.inv==inv and s.prog.stats.get(fase)==dia)
	conferir_save()
	assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("CURA_SAIDA"))==OK)
	print("NOITE_CURA_OK ",s.day," ",op," ",passos)
	await encerrar()
	quit()
