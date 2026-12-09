extends SceneTree
## MM10-2 | Mato alto: determinismo, limites e seguranca da mascara + arte completa do tileset. godot --headless --path godot -s res://scripts/tests/terreno_tests.gd
const WorldView = preload("res://scripts/world/world_view.gd")
const Layout = preload("res://scripts/sim/layout.gd")
const MateriaisTerreno = preload("res://scripts/world/materiais_terreno.gd")
var falhas: int = 0

func check(c: bool, m: String) -> void:
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	var L = Layout.carregar()
	var wv = WorldView.new()
	var m1: Dictionary = wv._mato_celulas(L)
	var m2: Dictionary = wv._mato_celulas(L)
	check(m1.size() == m2.size(), "mascara deterministica (mesmo tamanho)")
	for c in m1.keys():
		check(m2.has(c), "mascara deterministica %s" % str(c))
	var total: int = L.w * L.h
	check(m1.size() >= 40, "ha manchas de mato alto suficientes (%d)" % m1.size())
	check(m1.size() <= int(total * 0.2), "mato alto nao domina o mapa (%d de %d)" % [m1.size(), total])
	var ruim: int = 0
	for c in m1.keys():
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var q: Vector2i = c + Vector2i(dx, dy)
				if L.terreno(q) != "g" or L.bloqueada(q):
					ruim += 1
		if Vector2(c).distance_to(Vector2(L.spawn)) <= 4.0:
			ruim += 1
	check(ruim == 0, "mato so em gramado livre, longe de caminho/agua/lavoura/objetos/spawn (%d violacoes)" % ruim)
	# teste negativo: uma mascara que invade o caminho seria detectada pela mesma regra
	var caminho: Vector2i = Vector2i(-1, -1)
	for y in range(L.h):
		for x in range(L.w):
			if caminho.x < 0 and L.terreno(Vector2i(x, y)) == "p":
				caminho = Vector2i(x, y)
	check(L.terreno(caminho) != "g", "negativo: celula de caminho nao e gramado livre")
	check(not m1.has(caminho), "negativo: caminho nunca vira mato")
	# arte: 16 tiles do dual-grid
	for a in ["l", "u"]:
		for b in ["l", "u"]:
			for c in ["l", "u"]:
				for d in ["l", "u"]:
					var k: String = a + b + c + d
					check(ResourceLoader.exists("res://art/terrain/grama_c/%s.png" % k), "tile grama_c/%s existe" % k)
	# MM13-T: acabamento por finalidade, nao altera terreno logico/colisao.
	check(L.material_terreno(Vector2i(57,21)) == "praca" and L.terreno(Vector2i(57,21)) == "p", "praca possui classe visual propria, terreno p")
	check(L.material_terreno(Vector2i(75,16)) == "servico" and L.terreno(Vector2i(75,16)) == "p", "patio possui classe visual propria")
	check(L.material_terreno(Vector2i(3,18)) == "caminho", "trilha rural separada das superficies publicas")
	check(L.material_terreno(Vector2i(6,12)) == "f", "canteiro nao recebe pavimento")
	var classes: Dictionary = MateriaisTerreno.carregar()
	var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/materiais_terreno.json"))
	for id in cfg.familias:
		check(classes.has(id) == (cfg.familias[id].status == "candidato_em_cena"), "familia so ativa apos status e 16 tiles validos: " + String(id))
	# Fixture de teste, nao arte de jogo. Recorte preserva exatamente pixels de cima.
	var fixture: Image = Image.create(2,2,false,Image.FORMAT_RGBA8)
	fixture.fill(Color.GREEN)
	fixture.set_pixel(1,1,Color.RED)
	var inferior: Dictionary = {Color.GREEN.to_rgba32(): true}
	var recorte: Image = MateriaisTerreno.recortar(fixture,inferior)
	check(recorte.get_pixel(0,0).a == 0.0 and recorte.get_pixel(1,1) == Color.RED, "composicao preserva acabamento e torna base transparente")
	check(fixture.get_pixel(0,0) == Color.GREEN, "arquivo fonte nao e alterado")
	# Recomposta ao mudar expansao, inclusive apos cache ja preenchido.
	wv._mato_cache = m1.duplicate()
	wv._mato_cache[Vector2i(22,15)] = true
	L.aplicar_expansoes(2)
	wv._compoe_grama(L)
	check(L.terreno(Vector2i(22,15)) == "f" and not wv._mato_cache.has(Vector2i(22,15)), "nova roca invalida a mascara de mato antiga")
	wv.free()
	print("TERRENO_OK" if falhas == 0 else "TERRENO_FALHA %d" % falhas)
	quit(1 if falhas > 0 else 0)
