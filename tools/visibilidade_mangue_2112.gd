extends "vistas_oito_ilha.gd"
## Renderizar cada pose em ambos os extremos e no centro com e sem o animal.
## Uma copa à frente pode esconder uma animação mesmo com o nó visible.
func pixels_do_bicho(no:Sprite2D) -> int:
	var p:=Vector2i(no.get_global_transform_with_canvas().origin)-Vector2i(8,8)
	var recorte:=Rect2i(p,Vector2i(16,16))
	await process_frame
	await RenderingServer.frame_post_draw
	var visto:=root.get_texture().get_image().get_region(recorte)
	no.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	var fundo:=root.get_texture().get_image().get_region(recorte)
	no.show()
	var n:=0
	for y in 16:
		for x in 16:
			if visto.get_pixel(x,y)!=fundo.get_pixel(x,y):n+=1
	return n

func rodar():
	assert(DisplayServer.get_name()!="headless" and DisplayServer.window_get_size()==RESOLUCAO)
	seed(1301)
	root.size=RESOLUCAO
	slot="user://mangue_2112.json"
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	var margem=m.world.margens
	var poses:={}
	var menor:=256
	for h in [610,850,1250]:
		assert(await posar(["mangue",8,58,"cima",h]))
		assert(margem.raizes.visible==(h!=850) and margem.chama.visible==(h==610))
		await registrar_vista("mangue"+str(h))
		if h!=610:continue
		for t in [0.1,1.5,1.65,2.4,3.5,4.5,4.65,5.4]:
			margem.atualizar(s,t)
			poses[margem.chama.frame]=true
			var n:=await pixels_do_bicho(margem.chama)
			print("MANGUE_PIXELS ",t," ",margem.chama.position," ",n)
			menor=mini(n,menor)
	assert(poses.size()==4 and menor>65)
	if video:
		filme=diretorio.path_join("quadros")
		assert(DirAccess.make_dir_recursive_absolute(filme)==OK)
		assert(await posar(["mangue",8,58,"cima",610]))
		await passar(123)
		filme=""
	diario.close()
	await preload("encerrar_m08.gd").liberar(m)
	print("MANGUE_2112_OK ",avatar," poses=",poses.size()," pixels_min=",menor)
	quit()
