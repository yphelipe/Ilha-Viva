extends SceneTree
## MM08-B (adendo do Jarbas): a arte de uma construcao tem de COINCIDIR com a interacao, a colisao, a sombra e a circulacao dos animais.
## Nao basta passar "alcance ao gatilho abstrato": mede-se a porta DESENHADA, a pegada pelos PIXELS OPACOS e o terreiro.
## godot --headless --path godot -s res://scripts/tests/arquitetura_tests.gd   (sentinela ARQUITETURA_OK)
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const ChickenFlock = preload("res://scripts/sim/chicken_flock.gd")
const T := 16
var falhas: int = 0

func check(c: bool, m: String) -> void:
	if not c:
		falhas += 1
		push_error("FALHA: " + m)
	else:
		print("OK   " + m)

func _init() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/portas_construcoes.json"))
	var s = FarmSim.new()
	var L = s.lay
	var spec: Dictionary = WorldView.SPRITES["galinheiro"]
	var d: Dictionary = dados["galinheiro"]
	check(String(spec.arte) == String(d.arte), "world_view usa a arte medida (%s)" % spec.arte)
	var img: Image = preload("res://scripts/world/aviario_view.gd").fachada(load("res://art/%s.png" % String(spec.arte)))
	var w: int = img.get_width()
	var h: int = img.get_height()
	var o: Dictionary = {}
	for ob in L.objects:
		if ob.tipo == "galinheiro":
			o = ob
	var ox: int = int(spec.get("ox", 0))
	var base_y: int = (int(o.y) + 1) * T                 # base do sprite = fundo da linha da base
	var left: int = int(o.x) * T + ox                   # x do canto esquerdo do sprite no mundo
	var topo: int = base_y - h
	# 1) porta desenhada x gatilho: o centro da celula-gatilho cai dentro da porta, e a celula e livre
	var gat: Dictionary = o.gatilhos[0]
	var gc := Vector2i(int(o.x) + int(gat.dx), int(o.y) + int(gat.dy))
	var cx: float = gc.x * T + T * 0.5 - left
	check(cx >= float(d.porta_px[0]) and cx <= float(d.porta_px[1]), "centro do gatilho (x=%.1f da arte) dentro da porta desenhada %s" % [cx, str(d.porta_px)])
	check(not s.bloqueada(gc), "celula do gatilho (porta) livre")
	check(not s.bloqueada(gc + Vector2i(0, 1)), "celula diante da porta livre")
	# a porta tem largura <= 2 celulas e nenhuma celula livre na linha da base fora dela (sem passagem pela parede)
	var livres_base: Array = []
	for dx in range(0, int(ceil(float(w + ox) / T))):
		var c := Vector2i(int(o.x) + dx, int(o.y))
		if not s.bloqueada(c):
			livres_base.append(dx)
	check(livres_base == [int(gat.dx)], "linha da base: unica celula livre e a da porta, livres=%s" % str(livres_base))
	# 2) pegada = pixels opacos: toda celula com >=50% de pixels opacos esta bloqueada (exceto a porta); celula com <25% nao bloqueia (sem parede fantasma)
	var cols: int = int(ceil(float(w + ox) / T)) + 1
	var rows: int = int(ceil(float(h) / T)) + 1
	var fantasma: Array = []
	var vazada: Array = []
	for dy in range(-rows, 1):
		for dx in range(0, cols):
			var x0: int = (int(o.x) + dx) * T - left
			var y0: int = (int(o.y) + dy) * T - topo
			var opacos: int = 0
			var area: int = 0                              # so a parte da celula que a arte cobre (celula de borda tem < 16 px)
			for yy in range(max(y0, 0), min(y0 + T, h)):
				for xx in range(max(x0, 0), min(x0 + T, w)):
					area += 1
					if img.get_pixel(xx, yy).a > 0.5:
						opacos += 1
			if area == 0:
				continue
			var c := Vector2i(int(o.x) + dx, int(o.y) + dy)
			var bl: bool = s.bloqueada(c)
			if area >= 128 and opacos * 2 >= area and not bl and c != gc:   # celula coberta < 50% pela arte (faixa de beiral de 5 px) nao exige bloqueio
				vazada.append("%d,%d(%d/%d px)" % [dx, dy, opacos, area])
			if opacos * 4 < area and bl:
				fantasma.append("%d,%d(%d/%d px)" % [dx, dy, opacos, area])
	check(vazada.is_empty(), "pegada sem buracos: celulas >=50%% opacas bloqueadas, falhas=%s" % str(vazada))
	check(fantasma.is_empty(), "pegada sem parede fantasma: celulas <25%% opacas livres, falhas=%s" % str(fantasma))
	# 3) sombra: largura da elipse entre 55% e 100% da largura da arte (segue o corpo da construcao)
	var som: Dictionary = WorldView.SOMBRAS["galinheiro"]
	var frac: float = 2.0 * float(som.rx) / float(w)
	check(frac >= 0.55 and frac <= 1.0, "sombra cobre %.0f%% da largura da construcao" % (frac * 100.0))
	# 4) circulacao das galinhas: portinhola desenhada cai num terreiro permitido e a saida diante dela e livre
	var rebanho = ChickenFlock.new(L)
	var hx: float = (float(d.portinhola_px[0]) + float(d.portinhola_px[1])) * 0.5 + left
	var hcel := Vector2i(int(floor(hx / T)), int(o.y) + 1)
	check(rebanho.allowed.has(hcel), "terreiro permite a celula diante da portinhola %s" % str(hcel))
	check(rebanho.cells.size() >= 12, "terreiro com espaco (>=12 celulas): %d" % rebanho.cells.size())
	# 5) escala relativa a casa_d: largura e altura entre 0,68-0,95x e 0,75-1,15x
	var casa: Image = (load("res://art/sprites/casa_d.png") as Texture2D).get_image()
	var ur: Rect2i = casa.get_used_rect()
	var rl: float = float(w) / float(ur.size.x)
	var ra: float = float(h) / float(ur.size.y)
	check(rl >= 0.68 and rl <= 0.95 and ra >= 0.75 and ra <= 1.15, "escala relativa a casa_d: largura %.2fx altura %.2fx" % [rl, ra])
	print("ARQUITETURA_OK" if falhas == 0 else "ARQUITETURA_FALHAS %d" % falhas)
	quit(1 if falhas > 0 else 0)
