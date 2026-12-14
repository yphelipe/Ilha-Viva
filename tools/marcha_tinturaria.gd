extends "rota_tinturaria.gd"
## Reabrir o mesmo slot do Android, sem editar posição, fases ou inventário.
func rodar():
	arquivo="user://faixa.json"
	assert(DirAccess.copy_absolute(OS.get_environment("SLOT_FAIXA"),ProjectSettings.globalize_path(arquivo))==OK)
	await continuar_slot()
	assert(s.loc=="tinturaria" and D.fase(s)==5)
	var w=m.world.tintura
	var faces:Dictionary={}
	var quadros_vistos:Dictionary={}
	var ms:Array[int]=[]
	var filmar:=OS.get_environment("MARCHA_OUT")
	if filmar!="": DirAccess.make_dir_recursive_absolute(filmar)
	for i in 180:
		var anterior:Vector2=s.kanto.pos
		var t:=Time.get_ticks_usec()
		await quadros(1)
		ms.append(Time.get_ticks_usec()-t)
		assert(w.atriz.is_visible_in_tree() and w.pose.texture!=null)
		assert(s.kanto.pos.distance_to(anterior)<=1.001 and s._pe_livre(s.pos))
		assert(not s._pe_livre(s.kanto.pos))
		if s.kanto.andando:
			faces[w.pose.flip_h]=true
			var quadro:int=w.passos.find(w.pose.texture)
			assert(quadro>=0)
			if not quadros_vistos.has(quadro):
				var util:Rect2i=w.pose.texture.get_image().get_used_rect()
				assert(util.size.y in [29,30] and util.end.y+w.pose.position.y==0)
				quadros_vistos[quadro]=true
		if filmar!="":
			await process_frame
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png(filmar.path_join("%03d.png"%i))==OK)
	assert(faces.size()==2 and quadros_vistos.size()==8)
	ms.sort()
	print("MARCHA_KANTO_OK 8/8 n=",ms.size()," p50_us=",ms[90]," p95_us=",ms[171]," medição de lógica sem espera por render")
	await encerrar()
	quit()
