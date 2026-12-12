extends SceneTree
## MM17-INT | Engenharia modular de interiores (PILOTOS candidatos: mercearia 23x21 e casa_inicial 16x14 com o kit extraido da casa_d): casca composta so por componentes, comodos separados por parede fisica,
## portas internas abertas (miolo transparente), pisos distintos por comodo, soleira, moveis independentes ancorados. NAO aprova arte.
const Art = preload("res://scripts/art.gd")
const SalaModular = preload("res://scripts/world/sala_modular.gd")
var falhas := 0

func ok(c: bool, m: String) -> void:
	if not c:
		falhas += 1
		print("FALHA: ", m)

func _init() -> void:
	# (arquivo, celula de piso do 1o comodo, celula de piso do 2o comodo): comodos com identidade propria nao podem ter o mesmo pixel de piso
	var total := 0
	_testar_rosto_alto()
	for cfg in [["mercearia_modular", Vector2i(2, 10), Vector2i(3, 3)], ["casa_casad_modular", Vector2i(2, 6), Vector2i(11, 14)]]:
		total += _piloto(String(cfg[0]), cfg[1], cfg[2])
	print("sala_modular TOTAL: celulas de piso=%d, falhas=%d" % [total, falhas])
	quit(1 if falhas > 0 else 0)

## Prova de altura real e pixels nativos: topo e rodape originais, sem vigas
## repetidas no miolo. Uma mutacao que volta a parede para 32px deve falhar.
func _testar_rosto_alto() -> void:
	var tx: Texture2D = Art.tex("sprites/kit_casad_rosto")
	if tx == null:
		ok(false, "kit de rosto ausente")
		return
	var src: Image = tx.get_image()
	if src.is_compressed():
		src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	var im: Image = SalaModular._rosto_alto(src)
	ok(im != null and im.get_size() == Vector2i(32, 64), "rosto de 64px nativos")
	if im == null or im.get_size() != Vector2i(32, 64):
		return
	var iguais: bool = true
	for y in range(64):
		var sy: int = y if y < 8 else (21 + y - 53 if y >= 53 else 8 + (y - 8) % 13)
		for x in range(32):
			if im.get_pixel(x, y) != src.get_pixel(x, sy):
				iguais = false
	ok(iguais, "todo pixel da parede de 64px vem do kit original; viga e rodape nao se repetem")

	var faixa := SalaModular._rosto_alto(src,2,16)
	ok(faixa.get_region(Rect2i(0,48,32,16)).get_data()==src.get_region(Rect2i(0,16,32,16)).get_data(),"rodapé próprio da zona")
	ok(faixa.get_region(Rect2i(0,16,32,14)).get_data()==src.get_region(Rect2i(0,2,32,14)).get_data(),"miolo sem rodapé")
	ok(SalaModular._rosto_alto(src,8,8)==null and SalaModular._rosto_alto(src,-1,8)==null and SalaModular._rosto_alto(src,2,33)==null,"faixa inválida")

func _piloto(arq: String, c1: Vector2i, c2: Vector2i) -> int:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pilotos/%s.json" % arq))
	ok(String(doc.estado) == "piloto_candidato_nao_aprovado", "piloto precisa continuar marcado como candidato")
	var sd: Dictionary = doc.sala
	var im: Image = SalaModular.compor(sd, Art.tex)
	ok(im != null, "casca nao composta")
	if im == null:
		return 0
	ok(im.get_size() == Vector2i(int(sd.w) * 16, int(sd.h) * 16), "tamanho da casca = grade x 16 px")
	if arq == "casa_casad_modular":
		ok(int(sd.modular.get("altura_parede", 0)) == 4 and int(sd.h) == 18, "casa: planta candidata de 4 celulas de parede")
		var face: Image = SalaModular._rosto_alto(SalaModular._img(Art.tex, "sprites/kit_casad_rosto"))
		# x=2 na parede de fundo da sala/cozinha; x=12 no fundo do quarto.
		# Verifica cada pixel real da parede, inclusive que a faixa do rodape
		# aparece somente junto ao piso. Nao aceita somente dimensao de PNG.
		if face != null:
			for ponto in [Vector2i(2, 0), Vector2i(12, 5)]:
				var igual: bool = true
				for yy in range(64):
					for xx in range(16):
						if im.get_pixel(ponto.x * 16 + xx, ponto.y * 16 + yy) != face.get_pixel(xx, yy):
							igual = false
				ok(igual, "parede real 64px sem rodape intermediario em " + str(ponto))
		var invalida: Dictionary = sd.duplicate(true)
		invalida.modular.altura_parede = 3
		ok(SalaModular.compor(invalida, Art.tex) == null, "altura nao suportada recusada")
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
	var dif := 0       # bloco 32x32 alinhado ao periodo do piso: os dois comodos nao podem ter o mesmo desenho de piso
	for yy in range(32):
		for xx in range(32):
			if im.get_pixel((c1.x & ~1) * 16 + xx, (c1.y & ~1) * 16 + yy) != im.get_pixel((c2.x & ~1) * 16 + xx, (c2.y & ~1) * 16 + yy):
				dif += 1
	ok(dif > 64, "%s: piso do comodo 1 igual ao do comodo 2 (mesma sala com skin diferente)" % arq)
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
	print("sala_modular %s: celulas de piso=%d, comodos=%d, falhas=%d" % [arq, vazias, comps, falhas])
	return vazias
