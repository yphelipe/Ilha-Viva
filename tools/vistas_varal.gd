extends "rota_fibras.gd"
## Fotografar estados que a caminhada e as ações reais atingiram.
## Só fixar hora e clima no quadro. Não conceder fibras nem adiantar o dia.
func comparar(nome:String):
	await super.comparar(nome)
	if nome not in ["vazio","umido","pronto"]: return
	var estado:int={"vazio":B.PENDURAR,"umido":B.MOLHADA,"pronto":B.RETIRAR}[nome]
	assert(s.loc=="secagem" and B.fase(s)==estado)
	var original:=[s.minute,s.clima,s.clima_forcado,root.size,s.pos,s.day]
	root.size=Vector2i(576,270)
	await process_frame
	s.clima="sol"
	s.clima_forcado="sol"
	for hora in [720,1260]:
		s.minute=hora
		m._process(0)
		m.world.camera.reset_smoothing()
		m.world.camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		var f=m.world.fibras
		assert(f.umido.is_visible_in_tree()==(estado==B.MOLHADA))
		assert(f.seco.is_visible_in_tree()==(estado==B.RETIRAR))
		assert(m.hud.visible and m.touch.visible and s.minute==hora and s.pos==original[4])
		assert(s.day==original[5] and B.fase(s)==estado and s._pe_livre(s.pos))
		var nome_png:="varal_%s_%s.png"%[nome,"dia" if hora==720 else "noite"]
		assert(root.get_texture().get_image().save_png(saida.path_join(nome_png))==OK)
		print("VARAL ",nome_png," ",s.day," ",s.minute," ",s.pos," ",m.world.camera.get_screen_center_position())
	s.minute=original[0]
	s.clima=original[1]
	s.clima_forcado=original[2]
	root.size=original[3]
	await process_frame
	m._process(0)
	conferir_save()
