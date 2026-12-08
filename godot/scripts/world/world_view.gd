extends Node2D
## Visão da fazenda: terreno por grade dupla (tileset Wang PixelLab), solo/cultivos, objetos ordenados por Y, jogador, câmera e luz do dia.
## Só LÊ a simulação (FarmSim); a entrada e o relógio ficam em main.gd.
const Defs = preload("res://scripts/sim/defs.gd")
const Art = preload("res://scripts/art.gd")
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const T: int = 16
var sim: Object
var terreno: Node2D
var mundo: Node2D                 # filhos ordenados por Y (objetos, jogador, animais)
var jogador: Sprite2D
var camera: Camera2D
var luz: CanvasModulate
var objetos_nodes: Dictionary = {}
var _frame_t: float = 0.0
var _andando: bool = false
var _anim_acao: String = ""
var _anim_t: float = 0.0
var animais: Array = []

# tipo de objeto -> {arte, ancora: "pe" (centro-base da célula) | "canto" (canto inferior esquerdo da célula base)}
const SPRITES := {
	"casa": {"arte": "sprites/casa_d", "ancora": "canto"},
	"galinheiro": {"arte": "sprites/galinheiro_a", "ancora": "canto"},
	"caixa": {"arte": "sprites/caixa_a", "ancora": "canto"},
	"arvore": {"arte": "sprites/arvore_a", "ancora": "pe"},
	"arbusto": {"arte": "sprites/arbusto_a", "ancora": "pe"},
	"pedra": {"arte": "sprites/pedra_a", "ancora": "pe"},
	"flor": {"arte": "sprites/flor_a", "ancora": "pe"},
	"placa": {"arte": "sprites/placa_a", "ancora": "pe"},
}

func iniciar(s: Object) -> void:
	sim = s
	y_sort_enabled = false
	terreno = Node2D.new()
	terreno.z_index = -10
	terreno.draw.connect(_desenha_terreno)
	add_child(terreno)
	mundo = Node2D.new()
	mundo.y_sort_enabled = true
	add_child(mundo)
	for o in sim.lay.objects:
		var spec: Dictionary = SPRITES.get(String(o.tipo), {})
		if spec.is_empty():
			continue
		var tx: Texture2D = Art.tex(String(spec.arte))
		if tx == null:
			continue
		var sp: Sprite2D = Sprite2D.new()
		sp.texture = tx
		sp.centered = false
		var w: int = tx.get_width()
		var h: int = tx.get_height()
		var base_y: float = float((int(o.y) + 1) * T)
		if spec.ancora == "pe":
			sp.position = Vector2(float(int(o.x) * T) + T * 0.5 - w * 0.5, base_y - h)
		else:
			sp.position = Vector2(float(int(o.x) * T), base_y - h)
		sp.y_sort_enabled = true
		sp.position = sp.position.round()
		# a ordenação usa a base do sprite: origem de ordenação = (0, altura) relativo ao nó
		sp.set_meta("tipo", String(o.tipo))
		var no: Node2D = Node2D.new()
		no.position = Vector2(0, base_y - (T * 0.3 if o.tipo in ["flor"] else 0.0))
		no.y_sort_enabled = true
		sp.position -= no.position
		no.add_child(sp)
		mundo.add_child(no)
		objetos_nodes[String(o.id)] = no
	jogador = Sprite2D.new()
	jogador.centered = false
	mundo.add_child(jogador)
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = sim.lay.w * T
	camera.limit_bottom = sim.lay.h * T
	camera.position_smoothing_enabled = false
	add_child(camera)
	camera.make_current()
	luz = CanvasModulate.new()
	add_child(luz)
	atualizar(0.0)

func _chave_tile(t: Dictionary, i: int, j: int, upper: Callable) -> String:
	var k: String = ""
	for c in [Vector2i(i - 1, j - 1), Vector2i(i, j - 1), Vector2i(i - 1, j), Vector2i(i, j)]:
		k += "u" if upper.call(c) else "l"
	return k

func _desenha_terreno() -> void:
	if sim == null:
		return
	var L = sim.lay
	var variantes: Array = ["terrain/grass_dirt/llll"]
	var vt: Array = []
	for v in variantes:
		var tx: Texture2D = Art.tex(v)
		if tx != null:
			vt.append(tx)
	for y in range(L.h):
		for x in range(L.w):
			if vt.is_empty():
				break
			var hsh: int = (x * 73856093) ^ (y * 19349663)
			var pick: int = (hsh & 0xffff) % 11
			var tx2: Texture2D = vt[0] if pick < 8 or vt.size() == 1 else vt[1 + (pick % (vt.size() - 1))]
			terreno.draw_texture(tx2, Vector2(x * T, y * T))
	var dirt: Callable = func(c: Vector2i) -> bool:
		var t: String = L.terreno(c)
		return t == "p"
	var agua: Callable = func(c: Vector2i) -> bool: return L.terreno(c) == "w"
	for j in range(L.h + 1):
		for i in range(L.w + 1):
			var kd: String = _chave_tile({}, i, j, dirt)
			if kd != "llll":
				var td: Texture2D = Art.tex("terrain/grass_dirt/" + kd)
				if td != null:
					terreno.draw_texture(td, Vector2(i * T - T / 2, j * T - T / 2))
			var kw: String = _chave_tile({}, i, j, agua)
			if kw != "llll":
				var tw: Texture2D = Art.tex("terrain/lagoa/" + kw)
				if tw != null:
					terreno.draw_texture(tw, Vector2(i * T - T / 2, j * T - T / 2))
	# solo lavrado / molhado (dual-grid, tilesets PixelLab solo_seco / solo_molhado) e cultivos
	var lav: Callable = func(c: Vector2i) -> bool:
		return sim.soil.has(c) and bool(sim.soil[c].lavrado)
	var mol: Callable = func(c: Vector2i) -> bool:
		return sim.soil.has(c) and bool(sim.soil[c].lavrado) and bool(sim.soil[c].molhado)
	for j in range(L.h + 1):
		for i in range(L.w + 1):
			var ks: String = _chave_tile({}, i, j, lav)
			if ks != "llll":
				var ts: Texture2D = Art.tex("terrain/solo_seco/" + ks)
				if ts != null:
					terreno.draw_texture(ts, Vector2(i * T - T / 2, j * T - T / 2))
	var tmo: Texture2D = Art.tex("terrain/solo_molhado/uuuu")
	for c in sim.soil.keys():
		if mol.call(c) and tmo != null:
			terreno.draw_texture(tmo, Vector2(c.x * T, c.y * T))
	for c in sim.soil.keys():
		var s: Dictionary = sim.soil[c]
		var cu: String = String(s.cultura)
		if cu != "":
			var dias: int = int(Defs.CROPS[cu].dias)
			var est: int = mini(int(s.idade) * 3 / dias, 3) if int(s.idade) < dias else 3
			var tc: Texture2D = Art.tex("sprites/cultura_%s_%d" % [cu, est])
			if tc != null:
				terreno.draw_texture(tc, Vector2(c.x * T, c.y * T))

func _tex_jogador(estado: String, dir: String, t: float) -> Texture2D:
	var d: String = {"baixo": "south", "cima": "north", "esq": "west", "dir": "east"}[dir]
	if estado == "walk":
		var n: int = 9
		var f: int = int(t * 10.0) % n
		var tx: Texture2D = Art.tex("characters/fazendeira_b/anim_walk/%s_%02d" % [d, f])
		if tx != null:
			return tx
	elif estado != "":
		var n2: int = 8
		var f2: int = mini(int(t * 14.0), n2 - 1)
		var tx2: Texture2D = Art.tex("characters/fazendeira_b/anim_%s/%s_%02d" % [estado, d, f2])
		if tx2 != null:
			return tx2
	return Art.tex("characters/fazendeira_b/Idle_rotations_%s" % d)

## Toca a animação de ferramenta ("hoe"/"water"/"harvest"); termina sozinha.
func tocar_acao(nome: String) -> void:
	_anim_acao = nome
	_anim_t = 0.0

func acao_ativa() -> bool:
	return _anim_acao != ""

func atualizar(dt: float) -> void:
	if sim == null:
		return
	_frame_t += dt
	if _anim_acao != "":
		_anim_t += dt
		if _anim_t > 8.0 / 14.0:
			_anim_acao = ""
	var estado: String = _anim_acao if _anim_acao != "" else ("walk" if _andando else "")
	var tx: Texture2D = _tex_jogador(estado, sim.facing, _anim_t if _anim_acao != "" else _frame_t)
	jogador.texture = tx
	if tx != null:
		jogador.offset = Vector2(-tx.get_width() * 0.5, -tx.get_height() + 2).round()
	jogador.position = sim.pos.round()
	jogador.position.y = jogador.position.y
	if camera != null:
		var vp: Vector2 = get_viewport_rect().size
		camera.position = sim.pos.round()
	# luz do dia
	var h: float = fposmod(sim.minute / 60.0, 24.0)
	var c: Color
	if h < 5.5:
		c = Color(0.45, 0.5, 0.75)
	elif h < 7.5:
		c = Color(0.45, 0.5, 0.75).lerp(Color(1, 1, 1), (h - 5.5) / 2.0)
	elif h < 17.0:
		c = Color(1, 1, 1)
	elif h < 20.0:
		c = Color(1, 1, 1).lerp(Color(0.95, 0.72, 0.6), (h - 17.0) / 3.0)
	else:
		c = Color(0.95, 0.72, 0.6).lerp(Color(0.42, 0.48, 0.78), clampf((h - 20.0) / 2.5, 0.0, 1.0))
	luz.color = c

## Troca entre a fazenda e o interior da casa (interior = um quadro com a sala; a colisão vem do layout).
var interior_node: Node2D
func mostrar_local(loc: String) -> void:
	var casa: bool = loc == "casa"
	terreno.visible = not casa
	mundo.visible = true
	for k in objetos_nodes.keys():
		objetos_nodes[k].visible = not casa
	if interior_node == null:
		interior_node = Node2D.new()
		interior_node.z_index = -9
		add_child(interior_node)
		var tx: Texture2D = Art.tex("sprites/interior_casa")
		if tx != null:
			var sp: Sprite2D = Sprite2D.new()
			sp.texture = tx
			sp.centered = false
			interior_node.add_child(sp)
	interior_node.visible = casa
	if camera != null:
		if casa:
			camera.limit_right = int(sim.lay.interior.w) * T
			camera.limit_bottom = int(sim.lay.interior.h) * T
		else:
			camera.limit_right = sim.lay.w * T
			camera.limit_bottom = sim.lay.h * T

func marcar_andando(a: bool) -> void:
	if a and not _andando:
		_frame_t = 0.0
	_andando = a

func redesenhar() -> void:
	terreno.queue_redraw()
