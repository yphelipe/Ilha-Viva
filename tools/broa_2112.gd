extends "carreira_m10.gd"
## Comparação do estoque no mesmo cenário, com produtos de padaria e pesca.
func rodar():
	root.size=Vector2i(585,270)
	await criar()
	s.inv.broa=3
	s.inv.bolinho_bagre=2
	s.inv.fuba=4
	for hora in [610,1250]:
		s.minute=hora
		await passar(8)
		m._abrir_menu("mochila")
		await process_frame
		var tela=m.get_child(-1)
		await botao(tela.find_child("slot_broa",true,false))
		var dados:=preload("res://scripts/ui/itens_ui.gd").dados_slot("broa",3)
		assert(dados.icone and dados.icone.resource_path=="res://art/sprites/r21_broa.png")
		await create_timer(0.35).timeout
		assert(tela.sel_item=="broa")
		await registrar("broa"+str(hora))
		tela.fechar_menu()
		await passar(4)
		assert(s.inv.broa==3 and s.inv.bolinho_bagre==2 and s.inv.fuba==4)
	print("BROA_2112_OK ",avatar)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
