extends "rota_pesqueiro.gd"
## Cortes entre os dias 2, 7 e 8. Mesma partida e mesma câmera do jogo.
var filmando:=false
var quadro:=0
var meio:=0

func registrar():
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1170,540))
	assert(img.save_png(saida.path_join("f%05d.png"%quadro))==OK)
	quadro+=1

func quadros(q:int) -> void:
	if not filmando:
		await super.quadros(q)
		return
	for i in q:
		await super.quadros(1)
		meio+=1
		if meio%2==0: await registrar()

func comparar_hud(_nome:String):
	await quadros(12)

func pescar() -> void:
	filmando=s.day==2
	await super.pescar()
	filmando=false

func caminhar(c:Vector2i,toque:=false):
	if not filmando:
		await super.caminhar(c,toque)
		return
	m.world.camera.force_update_scroll()
	var ponto:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
	dedo(ponto,true)
	dedo(ponto,false)
	assert(not m.trajeto.pontos.is_empty())
	for i in 140:
		passo()
		await registrar()
		if m.trajeto.pontos.is_empty(): break
	assert(s.celula()==c)

func abrigo(servir:=false,retirar:=false):
	if servir or retirar:
		await trecho(PORTA)
		filmando=true
		await quadros(38)
	await super.abrigo(servir,retirar)
	filmando=false
	print("QUADROS ",s.day," ",quadro)
