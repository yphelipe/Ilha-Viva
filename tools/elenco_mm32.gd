extends SceneTree
## Ensaio externo. As candidatas ficam fora dos recursos exportados.
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
var raiz := OS.get_environment("MM32_RAIZ")+"/"
var saida := OS.get_environment("MM32_OUT")+"/"
var s := F.new()
var w := World.new()
var cache := {}
var atores := []
var fichas: Array
var man: Dictionary

func _init():
	call_deferred("rodar")

func imagem(chave: String) -> Texture2D:
	if not cache.has(chave):
		var a: Dictionary = man[chave]
		assert(a.status!="rejeitado")
		var img := Image.load_from_file(raiz+a.file)
		assert(not img.is_empty())
		cache[chave] = ImageTexture.create_from_image(img)
	return cache[chave]

func foto(id: String):
	w.atualizar(0.1)
	await create_timer(0.30).timeout
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(saida+id+".png")==OK)

func pose(dir: String, quadro: int):
	for i in atores.size():
		var sp: Sprite2D = atores[i]
		var pre: String = fichas[i].prefixo
		var prefixo := pre+("/Idle_rotations_" if quadro<0 else "/anim_walk/")
		var chaves: Array = man.keys().filter(func(k): return k.begins_with(prefixo+dir+("" if quadro<0 else "_")))
		sp.flip_h = chaves.is_empty()
		if sp.flip_h:
			assert(dir in ["east","west"])
			var lado := "east" if dir=="west" else "west"
			chaves = man.keys().filter(func(k): return k.begins_with(prefixo+lado+("" if quadro<0 else "_")))
		chaves.sort()
		var chave: String = chaves[0 if quadro<0 else quadro%chaves.size()]
		sp.texture = imagem(chave)
		sp.offset = World.Apoio.deslocamento(sp.texture)
		var delta := Vector2.ZERO
		if quadro>=0:
			var rumo: Vector2 = {"east":Vector2.RIGHT,"west":Vector2.LEFT,"north":Vector2.UP,"south":Vector2.DOWN}[dir]
			delta = rumo*(quadro-3)*2
		sp.position = F._centro(Vector2i(47+2*i,20))+delta

func rodar():
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	fichas = JSON.parse_string(FileAccess.get_file_as_string(raiz+"tools/identidade_elenco.json")).atores
	man = JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	s.minute = 660
	s.clima = "sol"
	root.add_child(w)
	w.iniciar(s)
	w.foco_camera = F._centro(Vector2i(53,20))
	for f in fichas:
		var sp := Sprite2D.new()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.centered = false
		w.mundo.add_child(sp)
		atores.append(sp)
	for dir in ["south","east","north","west"]:
		pose(dir,-1)
		await foto("elenco_"+dir)
		for q in 9:
			pose(dir,q)
			await RenderingServer.frame_post_draw
			if q==4:
				await foto("passo_"+dir)
	for sp in atores:
		sp.queue_free()
	s.obras.reforma_cabana = {"estado":"pronta","lote":"","pedido":1,"pronta":4}
	s.pos = F._centro(Vector2i(45,10))
	w.foco_camera = s.pos
	await foto("cabana")
	# A expressão é ensaiada com o diálogo real, sem alterar o catálogo residente.
	s.pos = F._centro(Vector2i(50,19))
	w.foco_camera = s.pos
	var dlg := preload("res://scripts/ui/dialogo.gd").new()
	root.add_child(dlg)
	dlg.abrir(s,ThemeDB.fallback_font,"lucia")
	dlg.texto.text = F.Topicos.TOPICOS.votos_praca.lucia
	await create_timer(1.5).timeout
	await foto("lucia_atual")
	dlg.retrato.texture = imagem("candidatos/mm32/retrato_lucia_rindo_mm32")
	await foto("lucia_estudo")
	dlg.fechar_menu()
	await process_frame
	var painel := CanvasLayer.new()
	root.add_child(painel)
	var c := preload("res://scripts/ui/estilo.gd").painel(painel,Vector2(200,95),Vector2(80,80))
	var rosto := TextureRect.new()
	c.add_child(rosto)
	preload("res://scripts/ui/retratos.gd").configurar(rosto)
	rosto.position = Vector2(8,8)
	rosto.texture = imagem("candidatos/mm32/retrato_mialy_horta_mm32")
	await foto("mialy_estudo")
	painel.queue_free()
	print("ELENCO_OK ",atores.size()," pessoas")
	quit()
