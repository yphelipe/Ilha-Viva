extends "rota_arquitetura.gd"
## Filma o percurso real de rota_arquitetura (rua, soleira, porta, interior, fala, compra, saida) pelas tres
## propriedades, com analogico e toque, e os moradores presentes. Mesmas asserts da rota (ARQUITETURA_OK).
## FILME_OUT=<pasta dos quadros> COSTA_OUT=<pasta de apoio> ROTA_AVATAR=feminino|masculino ; imprime FILME_ARQ_OK quadros=N
## Cada passo do toque e cada 2 quadros do analogico viram um quadro; ffmpeg a 10 fps = tempo real da simulacao.
var qfilme:=0
var cont_filme:=0

func gravar(nome:String):
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if im.get_size()!=Vector2i(1170,540): return  # quadros antes do ajuste da janela da carreira
	assert(im.save_png(OS.get_environment("FILME_OUT").path_join("%05d.png"%qfilme))==OK)
	qfilme+=1

func quadros(q:int) -> void:
	for i in q:
		await super.quadros(1)
		cont_filme+=1
		if cont_filme%2==0: await gravar("analogico")

func rodar():
	DirAccess.make_dir_recursive_absolute(OS.get_environment("FILME_OUT"))
	filme=true
	await super.rodar()
	print("FILME_ARQ_OK quadros=",qfilme)
