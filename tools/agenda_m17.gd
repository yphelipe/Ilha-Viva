extends "carreira_m10.gd"
## Fotografias de leitura com estado controlado. A marcha e as compras
## são verificadas por rotas independentes em partidas novas.
func rodar():
	root.size=Vector2i(585,270)
	await criar()
	await ferramenta("mao")
	s.day=61
	s.clima="sol"
	s.prog.missoes_ok=["chegada","lavrar","plantar","regar"]
	s.galinhas=1
	s.ovos_prontos=1
	s.pos=Farm._centro(Vector2i(18,8))
	s.facing="cima"
	m.world.redesenhar()
	m.world.camera.reset_smoothing()
	for hora in [610,1250]:
		s.minute=hora
		await passar(8)
		await registrar("ovo"+str(hora))
		var saldo:int=s.gold
		m._abrir_menu("amigos")
		await process_frame
		await create_timer(0.35).timeout
		var tela=m.get_child(-1)
		assert(tela.aba=="amigos")
		await registrar("amigos"+str(hora))
		assert(m.hud.lbl_obj.text==("Recolher ovo 0/1" if s.historia_guiada() else ""),m.hud.lbl_obj.text)
		for id in ["lucia","teo","bento"]:
			for prefixo in ["perfil_","data_"]:
				var l:Label=tela.find_child(prefixo+id,true,false)
				assert(l and l.is_visible_in_tree())
				var largura:float=l.get_theme_font("font").get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
				assert(largura<=312,str([id,l.text,largura]))
		assert(tela.find_child("data_lucia",true,false).text.contains("Aniversário hoje"))
		tela.fechar_menu()
		await passar(6)
		assert(s.gold==saldo and s.ovos_prontos==1)
	print("M17_AGENDA_OK ",avatar)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
