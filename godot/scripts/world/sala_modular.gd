extends RefCounted
## MM17-INT | Monta a CASCA de uma sala (pisos por comodo, rostos de parede, divisorias, portas, soleira) a partir de COMPONENTES independentes
## (kits PixelLab em art/sprites/kit_*) e da grade da planta (`modular.grade`). Nao desenha nada: so cola pixels dos componentes (sem escalar,
## sem recolorir). A altura projetada da parede (32 px) e dada pela espessura de 2 celulas na planta; a PEGADA fisica continua sendo o '#'.
## Moveis NAO entram aqui: sao sprites independentes ordenados por Y com o jogador (world_view).
##
## grade (uma string por linha, 1 caractere por celula de 16 px): '#' parede fisica | ' ' vazio externo | letra = piso do comodo (pisos[letra])
##   '+' porta interna (piso = o do comodo vizinho de menor letra) | 'E' soleira exterior.
const T: int = 16
const COR_VAZIO: Color = Color(0.06, 0.045, 0.04, 1.0)

static func _chao(g: Array, x: int, y: int) -> bool:
	if y < 0 or y >= g.size():
		return false
	var r: String = g[y]
	if x < 0 or x >= r.length():
		return false
	var ch: String = r[x]
	return ch != "#" and ch != " "

static func _parede(g: Array, x: int, y: int) -> bool:
	if y < 0 or y >= g.size():
		return false
	var r: String = g[y]
	return x >= 0 and x < r.length() and r[x] == "#"

## Comodo (letra) que da o piso/parede de uma celula: a propria letra, ou a do vizinho de piso mais proximo (porta, soleira).
static func _letra(g: Array, x: int, y: int) -> String:
	var ch: String = String(g[y])[x]
	if ch != "+" and ch != "E" and ch != "#" and ch != " ":
		return ch
	var melhor: String = ""
	for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 2), Vector2i(0, -2)]:
		var nx: int = x + d.x
		var ny: int = y + d.y
		if ny < 0 or ny >= g.size() or nx < 0 or nx >= String(g[ny]).length():
			continue
		var c2: String = String(g[ny])[nx]
		if c2 != "+" and c2 != "E" and c2 != "#" and c2 != " " and (melhor == "" or c2 < melhor):
			melhor = c2
	return melhor

static func _img(tex_de: Callable, caminho: String) -> Image:
	var tx: Texture2D = tex_de.call(caminho)
	if tx == null:
		return null
	var im: Image = tx.get_image()
	if im.is_compressed():
		im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	return im

## Retorna a imagem da casca (largura*16 x altura*16) ou null se a sala nao for modular / faltar componente.
static func compor(sd: Dictionary, tex_de: Callable) -> Image:
	var mod: Dictionary = sd.get("modular", {})
	if mod.is_empty():
		return null
	var g: Array = mod.grade
	var w: int = int(sd.w)
	var h: int = int(sd.h)
	var out: Image = Image.create(w * T, h * T, false, Image.FORMAT_RGBA8)
	out.fill(COR_VAZIO)
	var cache: Dictionary = {}
	for k in ["pisos", "paredes", "portas", "laterais"]:
		for letra in mod.get(k, {}).keys():
			var cam: String = String(mod[k][letra])
			if not cache.has(cam):
				var im: Image = _img(tex_de, cam)
				if im == null:
					push_error("SalaModular: componente ausente " + cam)
					return null
				cache[cam] = im
	var sol: Image = _img(tex_de, String(mod.get("soleira", ""))) if String(mod.get("soleira", "")) != "" else null
	# 1) pisos (celulas de chao, inclusive portas e soleira): 32x32 repetido a partir do canto da celula 2x2 (periodo 2 celulas)
	for y in range(h):
		for x in range(w):
			if not _chao(g, x, y):
				continue
			var letra: String = _letra(g, x, y)
			var cam: String = String(mod.pisos.get(letra, ""))
			if cam == "":
				continue
			var src: Image = cache[cam]
			out.blit_rect(src, Rect2i((x % 2) * T, (y % 2) * T, T, T), Vector2i(x * T, y * T))
	# 2) paredes: rosto (metade alta/baixa) onde ha piso ao sul e parede ao lado; topo (metade alta do rosto) nas demais
	for y in range(h):
		for x in range(w):
			if not _parede(g, x, y):
				continue
			var letra: String = ""
			var tipo: String = "topo"
			var h_ao_lado: bool = _parede(g, x - 1, y) or _parede(g, x + 1, y)
			if _chao(g, x, y + 1) and h_ao_lado:
				tipo = "baixo"
				letra = _letra(g, x, y + 1)
			elif _parede(g, x, y + 1) and _chao(g, x, y + 2) and h_ao_lado:
				tipo = "alto"
				letra = _letra(g, x, y + 2)
			else:
				for d in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
					if _chao(g, x + d.x, y + d.y):
						letra = _letra(g, x + d.x, y + d.y)
						break
			var cam: String = String(mod.paredes.get(letra, ""))
			if cam == "" or not cache.has(cam):
				for k2 in mod.paredes.keys():
					cam = String(mod.paredes[k2])
					break
			var src: Image = cache[cam]
			var sx: int = (x % 2) * T
			var sy: int = T if tipo == "baixo" else 0
			# parede VERTICAL (empena/divisoria vista de lado): peca propria (viga vertical) quando o kit a tem; senao o topo do rosto
			if tipo == "topo" and not h_ao_lado and mod.get("laterais", {}).has(letra) and cache.has(String(mod.laterais[letra])):
				src = cache[String(mod.laterais[letra])]
				sy = (y % 2) * T
			out.blit_rect(src, Rect2i(sx, sy, T, T), Vector2i(x * T, y * T))
	# 3) portas internas em parede horizontal (2 de largura x 2 de profundidade): moldura 32x32 com o miolo transparente
	var vistos: Dictionary = {}
	for y in range(h):
		for x in range(w):
			if String(g[y])[x] != "+" or vistos.has(Vector2i(x, y)):
				continue
			var horizontal: bool = _parede(g, x - 1, y) or _parede(g, x + 1, y)
			if horizontal and String(g[y]).substr(x, 2) == "++" and y + 1 < h and String(g[y + 1]).substr(x, 2) == "++":
				for dy in range(2):
					for dx in range(2):
						vistos[Vector2i(x + dx, y + dy)] = true
				var letra: String = _letra(g, x, y + 2) if _chao(g, x, y + 2) else _letra(g, x, y)
				var cam: String = String(mod.get("portas", {}).get(letra, ""))
				if cam != "" and cache.has(cam):
					_cola_chaveada(out, cache[cam], Vector2i(x * T, y * T))
	# 4) soleira exterior: 32x16 sobre as duas celulas 'EE' da linha da porta (celulas isoladas: uma celula = metade)
	if sol != null:
		for y in range(h):
			for x in range(w):
				if String(g[y])[x] == "E" and (x == 0 or String(g[y])[x - 1] != "E"):
					var largura: int = 1
					while x + largura < w and String(g[y])[x + largura] == "E":
						largura += 1
					out.blit_rect(sol, Rect2i(2, 2, mini(largura * T, sol.get_width()) - 4, T - 4), Vector2i(x * T + 2, y * T + 2))
	return out

## Cola a moldura de porta; o MIOLO (regiao conexa da cor do pixel central, a partir da base) fica transparente para o piso aparecer.
static func _cola_chaveada(dst: Image, src: Image, pos: Vector2i) -> void:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var miolo: Dictionary = {}
	var cor0: Color = src.get_pixel(w / 2, h - 3)
	var fila: Array = [Vector2i(w / 2, h - 3)]
	miolo[fila[0]] = true
	while not fila.is_empty():
		var p: Vector2i = fila.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or miolo.has(q):
				continue
			var c: Color = src.get_pixel(q.x, q.y)
			if absf(c.r - cor0.r) < 0.05 and absf(c.g - cor0.g) < 0.05 and absf(c.b - cor0.b) < 0.05:
				miolo[q] = true
				fila.append(q)
	for yy in range(h):
		for xx in range(w):
			var c2: Color = src.get_pixel(xx, yy)
			if c2.a < 0.5 or miolo.has(Vector2i(xx, yy)):
				continue
			dst.set_pixel(pos.x + xx, pos.y + yy, c2)
