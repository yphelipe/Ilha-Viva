extends "rota_arquitetura.gd"
## Filma o percurso real de rota_arquitetura (rua, soleira, porta, interior, fala, compra, saida) pelas tres
## propriedades, com analogico e toque, e os moradores presentes. Mesmas asserts da rota.
## FILME_OUT=<pasta> ROTA_AVATAR=feminino|masculino ; prints FILME_ARQ_OK quadros=N
var qfilme:=0
var cont_filme:=0

func capturar():
	m.world.camera.force_update_scroll()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1170,540))
	assert(img.save_png(OS.get_environment("FILME_OUT").path_join("%05d.png"%qfilme))==OK)
	qfilme+=1

func quadros(q:int) -> void:
	for i in q:
		await super.quadros(1)
		cont_filme+=1
		if cont_filme%2==0: await capturar()

func rodar():
	DirAccess.make_dir_recursive_absolute(OS.get_environment("FILME_OUT"))
	await super.rodar()
	print("FILME_ARQ_OK quadros=",qfilme)
