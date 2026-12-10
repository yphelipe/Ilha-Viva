extends SceneTree
## MM17-INT | Engenharia modular de interiores (PILOTO candidato: mercearia 23x21): casca composta so por componentes, comodos separados por parede fisica,
## portas internas abertas (miolo transparente), pisos distintos por comodo, soleira, moveis independentes ancorados. NAO aprova arte.
const Art = preload("res://scripts/art.gd")
const SalaModular = preload("res://scripts/world/sala_modular.gd")
var falhas := 0

func ok(c: bool, m: String) -> void:
	if not c:
		falhas += 1
		print("FALHA: ", m)

func _init() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pilotos/mercearia_modular.json"))
	ok(String(doc.estado) == "piloto_candidato_nao_aprovado", "piloto precisa continuar marcado como candidato")
	var sd: Dictionary = doc.sala
	var im: Image = SalaModular.compor(sd, Art.tex)
	ok(im != null, "casca nao composta")
	if im == null:
		quit(1)
		return
	ok(im.get_size() == Vector2i(int(sd.w) * 16, int(sd.h) * 16), "tamanho da casca = grade x 16 px")
	var g: Array = sd.modular.grade
	# 1) cada celula de piso tem pixel opaco; vazio externo mantem a cor de vazio
	var vazias := 0
	for y in range(int(sd.h)):
		for x in range(int(sd.w)):
			var ch: String = String(g[y])[x]
			var c: Color = im.get_pixel(x * 16 + 8, y * 16 + 8)
			if ch == " ":
				ok(absf(c.r - SalaModular.COR_VAZIO.r) < 0.01 and absf(c.g - SalaModular.COR_VAZIO.g) < 0.01, "vazio externo coberto em %d,%d" % [x, y])
			else:
				ok(c.a > 0.99, "celula sem pixel opaco em %d,%d" % [x, y])
				vazias += 1
	# 2) pisos distintos entre loja e estoque (comodos com identidade propria)
	var loja: Color = im.get_pixel(2 * 16 + 4, 10 * 16 + 4)
	var est: Color = im.get_pixel(3 * 16 + 4, 3 * 16 + 4)
	ok(not loja.is_equal_approx(est), "piso da loja igual ao do estoque (mesma sala com skin diferente)")
	# 3) portas internas: celulas '+' nao podem ser pintadas como parede escura de vazio e a grade fisica deixa passar
	for p in doc.estrutura.portas_internas:
		for cel in p.cells:
			ok(String(sd.rows[int(cel[1])])[int(cel[0])] == "f", "porta interna %s precisa ser piso livre" % String(p.id))
	# 4) moveis independentes: todo sprite existe e a pegada nao e arte
	for m in sd.moveis:
		ok(Art.tex(String(m.sprite)) != null, "sprite de movel ausente: " + String(m.sprite))
	# 5) comodos separados: BFS sem atravessar portas internas isola cada comodo
	var portas := {}
	for p in doc.estrutura.portas_internas:
		for cel in p.cells:
			portas[Vector2i(int(cel[0]), int(cel[1]))] = true
	var comps := 0
	var visto := {}
	for y in range(int(sd.h)):
		for x in range(int(sd.w)):
			var v := Vector2i(x, y)
			if String(sd.rows[y])[x] != "f" or visto.has(v) or portas.has(v):
				continue
			comps += 1
			var fila: Array = [v]
			visto[v] = true
			while not fila.is_empty():
				var a: Vector2i = fila.pop_back()
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var b: Vector2i = a + d
					if b.x < 0 or b.y < 0 or b.x >= int(sd.w) or b.y >= int(sd.h) or visto.has(b) or portas.has(b) or String(sd.rows[b.y])[b.x] != "f":
						continue
					visto[b] = true
					fila.append(b)
	ok(comps == doc.estrutura.comodos.size(), "componentes fisicos (%d) != comodos declarados (%d)" % [comps, doc.estrutura.comodos.size()])
	print("sala_modular: celulas de piso=%d, comodos=%d, falhas=%d" % [vazias, comps, falhas])
	quit(1 if falhas > 0 else 0)
