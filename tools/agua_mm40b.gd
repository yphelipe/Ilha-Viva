extends SceneTree
## Exercita a mesma textura do jogo em três profundidades e sob gelo.
## Sem janela valida os dados e as regras. Com OpenGL também mede pixels.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const Campo = preload("res://scripts/world/paisagem.gd")
const Estacao = preload("res://scripts/world/estacao.gd")
const Art = preload("res://scripts/art.gd")
var falhas := 0
var pasta := OS.get_environment("AGUA_OUT")

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		falhas += 1

func sonda() -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(80, 16)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	for i in 5:
		var tile := Sprite2D.new()
		tile.texture = Art.tex("terrain/lagoa/uuuu")
		tile.modulate = World.COR_AGUA
		tile.centered = false
		tile.position = Vector2(16*i, 0)
		var mat := ShaderMaterial.new()
		mat.shader = Estacao.material().shader
		mat.set_shader_parameter("estacao", 3 if i >= 3 else 0)
		mat.set_shader_parameter("dimensoes", Vector2(80,16))
		var luz := Image.create(1,1,false,Image.FORMAT_RGBA8)
		luz.fill(Color([0.16,0.32,0.5,0.5,0.5][i], 0.0, 0.5, 0.0 if i == 4 else 1.0))
		mat.set_shader_parameter("luz_local", ImageTexture.create_from_image(luz))
		tile.material = mat
		sv.add_child(tile)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var im := sv.get_texture().get_image()
	var amostras: Array[Color] = []
	for i in 5:
		amostras.append(im.get_pixel(i*16+8,8))
	print("AGUA_SONDA ",amostras)
	exigir(amostras[0].g > amostras[1].g + 0.035 and amostras[1].g > amostras[2].g + 0.035,"Leitura do raso, canal e poço")
	exigir(amostras[3].r > 0.55 and amostras[4].r < 0.45,"Gelo apenas na bacia fechada")
	exigir(absf(amostras[2].g-amostras[4].g)<0.012,"Água aberta no inverno")
	sv.queue_free()

func cena(w: Node, s: Object, id: String, pe: Vector2i, dia: int) -> void:
	s.pos = Farm._centro(pe)
	s.facing = "dir" if id == "lago" else "cima"
	s.day = dia
	s.minute = 600
	s.clima = "sol"
	w.foco_camera = s.pos
	w.atualizar(0.25)
	w.redesenhar()
	w.terreno.material.set_shader_parameter("reflexo",0.0)
	await process_frame
	await process_frame
	w.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var foto := root.get_texture().get_image()
	exigir(foto.get_size() == Vector2i(1152,648),"Resolução da câmera")
	var nome := "agua_%s_%d.png" % [id,dia]
	exigir(foto.save_png(pasta.path_join(nome)) == OK,nome)

func rodar() -> void:
	var s := Farm.new()
	var antes: Dictionary = s.para_dict().duplicate(true)
	var mapa := Campo.luz(s.lay)
	var niveis := {}
	for y in range(11,17):
		for x in range(27,37):
			if s.lay.terreno(Vector2i(x,y))=="w":
				var p := mapa.get_pixel(x,y)
				var n := roundi(p.r*6.0)
				niveis[n] = int(niveis.get(n,0))+1
				exigir(p.a == 1.0,"Lagoa congelável")
	print("AGUA_LAGOA ",niveis)
	exigir(niveis.has(1) and niveis.has(2) and niveis.has(3),"Três profundidades do quintal")
	exigir(s.para_dict()==antes,"Iluminação independente da partida")
	if DisplayServer.get_name()!="headless":
		await sonda()
		if pasta!="":
			exigir(DirAccess.make_dir_recursive_absolute(pasta)==OK,"Pasta de inspeção")
			root.content_scale_size = Vector2i(576,324)
			root.size = Vector2i(1152,648)
			var w := World.new()
			root.add_child(w)
			w.iniciar(s)
			var postos := {"campo":Vector2i(17,16),"lagoa":Vector2i(30,17),"lago":Vector2i(108,10),"fonte":Vector2i(66,9)}
			for id in postos:
				for dia in [68,91,113]:
					await cena(w,s,id,postos[id],dia)
			w.queue_free()
			await process_frame
	if falhas == 0:
		print("AGUA_MM40B_OK")
	quit(1 if falhas else 0)
