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
	diario.close()
	await preload("encerrar_m08.gd").liberar(m)
	print("PREVIA_92_OK")
	quit()
