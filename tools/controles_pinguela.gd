extends "carreira_m10.gd"
## O ensaio começa com um save de teste junto à gruta. A partir da
## restauração, só os controles movem o avatar. Atravessa, salva sobre
## a ponte, volta e repete pelo outro controle, na janela de 585×270.
## XDG_DATA_HOME=$(mktemp -d) ROTA_AVATAR=feminino M10_OUT=/tmp/prova \
## godot --path godot --resolution 585x270 --fixed-fps 20 -s "$PWD/tools/controles_pinguela.gd"
const IDA_VOLTA := [Vector2i(107,5),Vector2i(112,5),Vector2i(116,5),Vector2i(116,3),
		Vector2i(116,5),Vector2i(112,5),Vector2i(107,5),Vector2i(107,4)]

func rodar() -> void:
	assert(avatar in ["feminino","masculino"] and filme.is_empty())
	root.size = Vector2i(585,270)
	slot = "user://cume_%d.json" % OS.get_process_id()
	s = Farm.nova_carreira_configurada(Farm.Perfis.criar(modo,"classico",true))
	s.avatar = avatar
	s.loc = "fazenda"
	s.pos = Farm._centro(Vector2i(107,4))
	s.facing = "cima"
	s.tool_idx = Farm.Defs.TOOLS.find("mao")
	s.day = 11
	s.minute = 610
	s.clima = "sol"
	s.clima_forcado = "sol"
	assert(s._pe_livre(s.pos) and not FileAccess.file_exists(slot) and s.salvar(slot))
	await iniciar()
	assert(m._escolher_titulo(true))
	s = m.sim
	await passar(16)
	assert(s.celula()==Vector2i(107,4) and s.loc=="fazenda")
	if not saida.is_empty():
		assert(DisplayServer.get_name()!="headless")
		assert(DirAccess.make_dir_recursive_absolute(saida)==OK)
	for controle in ["toque","analogico"]:
		for i in IDA_VOLTA.size():
			var c: Vector2i = IDA_VOLTA[i]
			if controle == "toque":
				await andar(c,"fazenda",c)
			else:
				await ate(c)
			assert(s.celula()==c and s._pe_livre(s.pos) and s.loc=="fazenda" and not m.pausado)
			print("PINGUELA ",avatar," ",controle," ",c," ",s.hora_texto())
			if i==1:
				assert(m.world.camera.zoom==Vector2.ONE and m.hud.visible and m.touch.visible)
				await registrar("pinguela_%s_%s" % [avatar,controle])
				await recarregar(false)
				assert(s.celula()==c and s._pe_livre(s.pos))
	assert(recargas==2 and s.celula()==Vector2i(107,4))
	await preload("encerrar_m08.gd").liberar(m)
	print("PINGUELA_OK ",avatar," ",modo," recargas=",recargas)
	quit()
