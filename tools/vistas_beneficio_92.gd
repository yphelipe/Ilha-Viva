extends "vistas_oito_ilha.gd"
## Dois estados controlados da reforma, com a mesma câmera. Teste econômico em qa_propriedade19.
func rodar():
	seed(1301)
	root.size=RESOLUCAO
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	slot="user://previa92.json"
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	assert(await posar(["ruina",46,9,"cima",MANHA]))
	var saldo:int=s.gold
	m._abrir_obra("reforma_cabana","")
	m.world.atualizar_previa()
	await create_timer(0.4).timeout
	var previa:Sprite2D=m.world._previa.get_node("sp")
	assert(previa.is_visible_in_tree() and previa.texture.resource_path.ends_with("r92_beneficio.png"))
	await registrar_vista("projeto")
	m.get_child(-1).fechar_menu()
	await process_frame
	assert(s.gold==saldo and s.previa_obra.is_empty())
	s.obras.reforma_cabana={"estado":"pronta","pedido":8,"pronta":10,"lote":""}
	assert(await posar(["entregue",46,9,"cima",MANHA]))
	await registrar_vista("entregue")
	assert(await posar(["balcao",46,10,"cima",MANHA]))
	assert(s.contexto().tipo=="beneficio",str(s.contexto()))
	tocar(m.touch.rect_a.get_center())
	await create_timer(0.4).timeout
	assert(m.pausado and m.get_child(-1).get_script()==preload("res://scripts/ui/beneficio_ui.gd"))
	await registrar_vista("balcao")
	m.get_child(-1).fechar_menu()
	await process_frame
	if video:
		filme=diretorio.path_join("quadros")
		assert(DirAccess.make_dir_recursive_absolute(filme)==OK)
	await passar(8)
	tocar(tela(Vector2i(46,8)))
	await passar(30)
	assert(s.loc=="beneficiamento",str([s.loc,s.celula()]))
	await registrar_vista("sala_dia")
	s.inv.milho=3
	var ouro:int=s.gold
	for c in [Vector2i(7,4),Vector2i(3,4)]:
		await aproximar(c)
		tocar(tela(c))
		await create_timer(0.25).timeout
		var menu=m.get_child(-1)
		assert(m.pausado and menu.get_script()==preload("res://scripts/ui/beneficio_ui.gd"))
		if c.x==3:
			await botao(menu.botoes.fuba)
			assert(s.beneficio.size()==1 and s.inv.get("milho",0)==0)
		menu.fechar_menu()
		await process_frame
		await passar(6)
	await registrar_vista("preparo")
	await aproximar(Vector2i(12,5))
	await recarregar(false)
	assert(s.beneficio.size()==1 and s.inv.get("milho",0)==0)
	s.minute=NOITE
	await passar(14)
	await registrar_vista("sala_noite")
	s.day=int(s.beneficio[0].pronto)
	s.minute=MANHA
	await passar(16)
	await registrar_vista("pronto")
	tocar(tela(Vector2i(12,5)))
	await passar(8)
	assert(s.beneficio.is_empty() and s.inv.get("fuba",0)==2)
	assert(not s.ObrasProp.ben_recolher(s).ok and s.gold==ouro)
	await recarregar(false)
	assert(s.beneficio.is_empty() and s.inv.get("fuba",0)==2)
	tocar(tela(Vector2i(7,10)))
	await passar(60)
	assert(s.loc=="fazenda" and s.celula()==Vector2i(46,10),str([s.loc,s.celula()]))
	print("SALA_92_OK ",avatar," ",recargas," ",frames)
	diario.close()
	await preload("encerrar_m08.gd").liberar(m)
	print("PREVIA_92_OK")
	quit()

func aproximar(c:Vector2i):
	tocar(tela(c))
	await passar(48)
	assert(s.celula()==c+Vector2i.DOWN and s._pe_livre(s.pos),str([s.loc,s.celula(),c]))
