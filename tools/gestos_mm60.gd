extends "passeio_ponta_mm58.gd"
## Pontos lógicos do ensaio Android. Conferir o alvo de cada toque no Godot.
func alvo(nome:String, ponto:Vector2):
	await process_frame
	await create_timer(0.25).timeout
	var b:Button=m.find_child(nome,true,false)
	assert(b!=null and b.is_visible_in_tree(),nome)
	assert(b.get_global_rect().has_point(ponto),str([nome,ponto,b.get_global_rect()]))
	b.pressed.emit()

func rodar():
	assert(s.salvar("user://prova60.json"))
	m.save_path="user://prova60.json"
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await quadros(10)
	var x:=root.get_visible_rect().size.x/2.0
	m._abrir_menu()
	await alvo("aba_diario",Vector2(x-138,21))
	await alvo("abrir_colecoes",Vector2(x+164,43))
	await alvo("abrir_memorias",Vector2(x+70,44))
	await alvo("vigia_abrir",Vector2(x+78,44))
	await alvo("vigia_rota",Vector2(x-152,216))
	await quadros(6)
	assert(not m.pausado and s.guia.distancias.has(s.celula()))
	var w=m.world
	for id in w.Habitats.PLANTIO:
		var grupo:Node2D=w.objetos_nodes[id]
		var sp:Sprite2D=grupo.get_child(-1)
		assert(sp.get_meta("especie_visual")==w.Habitats.PLANTIO[id])
		if id.begins_with("mb_girassol_"):
			assert(id in w._flores_ids and sp.get_meta("tipo")=="girassol")
	print("GESTOS60_OK")
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
