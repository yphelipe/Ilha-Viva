extends SceneTree
## Mesmo traçado em 13c1382 e no cais. A rota longa até a casa fica em rota_mm48.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
var pasta:=OS.get_environment("PASSAGEM_REDES")

func _init():
	call_deferred("rodar")

func rodar():
	root.content_scale_size=Vector2i(576,324)
	for avatar in ["feminino","masculino"]:
		await atravessar(avatar)
	print("PASSAGEM_REDES_MM48_OK")
	quit()

func andar(s:Object,w:Object,alvo:Vector2i)->int:
	var d:Vector2i=alvo-s.celula()
	assert(d.x*d.y==0)
	var total:=absi(d.x)+absi(d.y)
	for passo in total:
		for i in 8:
			s.tick_mundo(1.0/32)
			s.mover(Vector2(d.sign()),1.0/32,64.0)
			assert(s._pe_livre(s.pos))
			w.atualizar(1.0/32)
	assert(s.pos==F._centro(alvo))
	return total

func foto(s:Object,w:Object,nome:String):
	for zoom in [1,2]:
		root.size=Vector2i(576,324)*zoom
		await process_frame
		w.atualizar(0.1)
		w.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==root.size)
		assert(im.save_png(pasta.path_join("%s_%s_%dx.png"%[s.avatar,nome,zoom]))==OK)

func atravessar(avatar:String):
	var s:=F.new()
	s.avatar=avatar
	s.day=15
	s.minute=640
	s.clima="sol"
	s.prog.stats.redes_obra=12
	s.prog.stats.redes_inicio=14
	s.prog.stats.redes_peixe=1
	s.pos=F._centro(Vector2i(84,63))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	var w:=W.new()
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	w.foco_camera=Vector2(88*16,990)
	w.atualizar(0.25)
	w.redesenhar()
	var n:=0
	var poste:Sprite2D=w.objetos_nodes.moirao_redes
	var moita:Sprite2D=w.objetos_nodes.redes_samambaia_92_64.get_child(-1)
	assert(moita.texture.get_size()==Vector2(32,28) and moita.scale==Vector2.ONE)
	assert(poste.texture.get_size()==Vector2(21,34) and poste.scale==Vector2.ONE)
	assert(poste.position.x+11<85*16 and s.lay.terreno(F.cell_of(poste.position))=="w")
	assert(moita.position==Vector2(92*16-8,-28))
	assert(s.lay.terreno(Vector2i(84,66))=="w")
	assert(s.lay.objeto_em(Vector2i(92,64))=="redes_samambaia_92_64")
	assert(not s.lay.bloqueada(Vector2i(92,64)))
	n+=andar(s,w,Vector2i(84,65))
	assert(poste.modulate.a==1.0)
	await foto(s,w,"amarra")
	n+=andar(s,w,Vector2i(84,63))
	n+=andar(s,w,Vector2i(88,63))
	s.facing="cima"
	assert(s.contexto().tipo=="redes_info")
	await foto(s,w,"bancada")
	n+=andar(s,w,Vector2i(92,63))
	await foto(s,w,"moita")
	n+=andar(s,w,Vector2i(92,64))
	assert(moita.modulate.a<0.5)
	await foto(s,w,"folhas")
	n+=andar(s,w,Vector2i(92,63))
	for alvo in [Vector2i(93,63),Vector2i(93,65),Vector2i(91,65),Vector2i(91,63),Vector2i(84,63)]:
		n+=andar(s,w,alvo)
	assert(n==28 and s.Redes.lote(s)=="pronto")
	print("PASSAGEM_REDES ",avatar," passos=",n," amostras=",n*8)
	w.queue_free()
	await process_frame
