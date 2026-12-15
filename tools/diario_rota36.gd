extends "rota36.gd"
## Lê o arquivo de rota36 salvo pelo jogador no quinto dia, sem montar inventário.
func conferir_pista(id:String):
	m._abrir_menu("diario")
	await quadros(8)
	var menu=m.get_child(-1)
	var painel=menu.find_child("PistasEObjetivos",true,false)
	assert(painel!=null)
	var pista:Label
	for filho in painel.get_child(0).get_children():
		if filho is Label and filho.text.begins_with("Mudas · "): pista=filho
	assert(pista!=null and pista.is_visible_in_tree() and R.pista(s) in pista.text)
	print("PISTA ",id," ",root.size," ",pista.text," ",pista.get_global_rect()," ",painel.get_global_rect())
	assert(painel.get_global_rect().encloses(pista.get_global_rect()))
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(saida.path_join(id+".png"))==OK)
	menu.fechar_menu()
	await quadros(8)

func rodar():
	var avatar:=OS.get_environment("ROTA_AVATAR")
	arquivo="user://diario36.json"
	var orign:=OS.get_environment("SLOTS36").path_join(avatar+"_longe.json")
	assert(DirAccess.copy_absolute(orign,ProjectSettings.globalize_path(arquivo))==OK)
	await continuar_slot()
	assert(s.avatar==avatar and s.day==5 and s.prog.stats[R.PESO]==2)
	await conferir_pista("sala")
	await rua()
	reabrir()
	for tela in [Vector2i(1170,540),Vector2i(960,540),Vector2i(576,270)]:
		root.size=tela
		await process_frame
		await quadros(5)
		await conferir_pista("fora_"+str(tela.x))
	assert(s.gold==270 and s.inv.nabo==1 and s.prog.stats[R.PESO]==2)
	print("DIARIO36_OK ",avatar)
	await encerrar()
	quit()
