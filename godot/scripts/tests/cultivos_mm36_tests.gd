extends SceneTree
## Godot headless verifica as seis culturas na cena. Com vídeo, CULTIVOS_OUT
## também registra dois exemplos sazonais no canteiro inicial.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const World = preload("res://scripts/world/world_view.gd")
var s := F.new()
var w := World.new()
var falhas := 0
var pasta := OS.get_environment("CULTIVOS_OUT")

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, caso: String) -> void:
	if not ok:
		falhas += 1
		push_error(caso)

func mostrar() -> void:
	w.redesenhar()
	await process_frame
	await process_frame
	w.atualizar(0.16)
	await process_frame

func plantar(c: Vector2i, cu: String, idade: int) -> void:
	s.soil[c] = {"lavrado":true, "molhado":true, "cultura":cu, "idade":idade}

func estacao(dia: int, culturas: Array, nome: String) -> void:
	s.soil.clear()
	s.day = dia
	for i in culturas.size():
		var cu: String = culturas[i]
		exigir(s.planta_em_epoca(cu), nome + " " + cu)
		for y in 2:
			for x in 4:
				var c := Vector2i(6 + 6 * (i % 2) + x, 12 + 3 * (i / 2) + y)
				plantar(c, cu, int(D.CROPS[cu].dias) if i != 3 else y * 2)
	await mostrar()
	exigir(w.cultivos_nodes.size() == 32, "quatro lotes em " + nome)
	if not pasta.is_empty() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		exigir(root.get_texture().get_image().save_png(pasta.path_join(nome + ".png")) == OK, nome)

func pisos() -> void:
	var fonte := World.Art.tex("terrain/grass_dirt/uuuu")
	var inicial := fonte.get_image().get_data()
	var atlas := World.PisoRural.new()
	var trilha := atlas.tile("uuuu",false,0)
	var referencia := trilha.get_data()
	for giro in 4:
		for horta in [true,false]:
			atlas.tile("uuuu",horta,giro)
	exigir(fonte.get_image().get_data()==inicial, "a paleta não contamina o atlas original")
	exigir(trilha.get_data()==referencia, "as variantes são independentes")
	exigir(trilha.get_pixel(0,0).v>atlas.tile("uuuu",true,0).get_pixel(0,0).v+0.08,"trilha mais clara que o chão cultivável")
	var borda := World.Art.tex("terrain/grass_dirt/ulul").get_image()
	var nova := atlas.tile("ulul",false,0)
	for x in 16:
		for y in 16:
			var c := borda.get_pixel(x,y)
			if c.g>c.r:
				exigir(c==nova.get_pixel(x,y),"relva intacta")

func fontes() -> Dictionary:
	var dados := {}
	for familia in ["grass_dirt","lagoa","grama_b","grama_c"]:
		for quad in World.MateriaisTerreno.CHAVES:
			var chave: String = "terrain/"+familia+"/"+quad
			var tx := World.Art.tex(chave)
			if tx != null:
				dados[chave]=tx.get_image().get_data()
	return dados

func rodar() -> void:
	pisos()
	var originais := fontes()
	if not pasta.is_empty():
		exigir(DirAccess.make_dir_recursive_absolute(pasta) == OK, "diretório de capturas")
	root.add_child(w)
	s.pos = F._centro(Vector2i(10, 14))
	s.minute = 660
	s.clima_forcado = "sol"
	s.clima = "sol"
	w.iniciar(s)
	exigir(w.terreno.has_node("Quintal"), "a soleira e a entrada estão presentes")
	var primeira := w._compoe_grama(s.lay).get_image().get_data()
	var segunda := w._compoe_grama(s.lay).get_image().get_data()
	exigir(primeira == segunda, "recompor a mesma fazenda reproduz a textura")
	exigir(originais.size()==64 and fontes()==originais, "as 64 imagens de base continuam intactas")
	var aparencia := {}
	var raios := {}
	for fase in 4:
		for i in D.CROPS.size():
			var cu: String = D.CROPS.keys()[i]
			for x in 5:
				plantar(Vector2i(6 + x, 12 + i), cu, ceili(fase * D.CROPS[cu].dias / 3.0))
		var antes := s.soil.duplicate(true)
		await mostrar()
		exigir(s.soil == antes, "desenho não altera o cultivo")
		exigir(w.cultivos_nodes.size() == s.soil.size(), "todas as plantas visíveis")
		var lados := {}
		for c: Vector2i in s.soil:
			var no: Node2D = w.cultivos_nodes[c]
			var sp: Sprite2D = no.get_child(0)
			var sombra: Node2D = sp.get_node("Sombra")
			var cu: String = s.soil[c].cultura
			exigir(sp.texture == World.Art.tex(D.arte_estagio(cu, fase)) and sp.scale == Vector2.ONE, cu + " nativa")
			var pe := Vector2(c * D.TILE) + Vector2(8, 12)
			var linha := sp.texture.get_image().get_used_rect().end.y
			exigir(no.position == pe and sp.global_position.y + linha == pe.y, cu + " raiz apoiada")
			exigir(w.mundo.y_sort_enabled and not no.y_sort_enabled and sombra.show_behind_parent, "ordem da copa e sombra")
			exigir(sombra.global_position == pe + Vector2.UP and sombra.rx <= 8, "contato dentro do canteiro")
			if cu == "nabo":
				raios[fase] = sombra.rx
			if fase == 0:
				var grao := sp.texture.get_image().get_used_rect()
				exigir(grao.size.x <= D.TILE - 4 and grao.size.y <= 12, cu + " grão dentro do sulco")
				exigir(D.arte_estagio(cu, 0) != D.arte_estagio(cu, 1), cu + " broto distinto")
				aparencia[c] = [sp.flip_h, sp.self_modulate]
			exigir(aparencia[c] == [sp.flip_h, sp.self_modulate], "orientação estável ao crescer")
			lados[[cu, sp.flip_h]] = true
		exigir(lados.size() == 2 * D.CROPS.size(), "orientações distintas em cada fileira")
	exigir(raios[3] > raios[0], "sombra acompanha o crescimento do nabo")
	s.soil.clear()
	await mostrar()
	exigir(w.cultivos_nodes.is_empty(), "colheita remove corpo e sombra")
	await estacao(10, ["milho", "mandioca", "batata_doce", "nabo"], "primavera")
	for c: Vector2i in w.cultivos_nodes:
		if aparencia.has(c):
			var sp: Sprite2D = w.cultivos_nodes[c].get_child(0)
			exigir(aparencia[c] == [sp.flip_h, sp.self_modulate], "variação reproduzível ao recriar")
	await estacao(68, ["abobora", "tomate", "nabo", "nabo"], "outono")
	w.queue_free()
	await process_frame
	print("CULTIVOS_MM36_OK" if falhas == 0 else "CULTIVOS_MM36_FALHAS %d" % falhas)
	quit(0 if falhas == 0 else 1)
