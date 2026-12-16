extends SceneTree
## M04 | Bloqueio invisível: toda célula bloqueada por objeto da fazenda precisa ter algo VISÍVEL do mesmo objeto sobre ela.
## Lê os nós reais do mundo (sprites e texturas), sem usar a lógica de colisão como oráculo da arte.
## Para cada objeto do layout com células bloqueantes: conta os pixels opacos (alfa > 0,25) do sprite do objeto dentro da
## célula e na sua vizinhança de 4 px. Zero = "bloqueio sem nada visível" (invisível). Também lista as células bloqueadas
## cuja causa não é objeto nem água/cerca (bloqueio_sem_objeto).
## godot --headless --path godot -s /home/user/novo-rpg/tools/auditar_bloqueios_m04.gd  (AUDITORIA_OUT=<json>, FAIL_INVISIVEL=1 reprova)
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const T := 16
const LIMITE_PX := 16   # até uma célula entre o último pixel visível e a parede física (canto de telhado / sombra)
var s := F.new()
var w := World.new()

func _init() -> void:
	call_deferred("rodar")

func imagem(tx: Texture2D) -> Image:
	var im: Image = tx.get_image()
	if im.is_compressed():
		im.decompress()
	return im

## Pixels opacos de um sprite que caem dentro do retângulo (coordenadas de mundo).
func opacos(sp: Sprite2D, area: Rect2) -> int:
	if sp.texture == null:
		return 0
	var im: Image = imagem(sp.texture)
	var origem: Vector2 = sp.global_position + sp.get_rect().position * sp.scale
	var n := 0
	var x0: int = maxi(0, int(floor(area.position.x - origem.x)))
	var y0: int = maxi(0, int(floor(area.position.y - origem.y)))
	var x1: int = mini(im.get_width(), int(ceil(area.end.x - origem.x)))
	var y1: int = mini(im.get_height(), int(ceil(area.end.y - origem.y)))
	for y in range(y0, y1):
		for x in range(x0, x1):
			if im.get_pixel(x, y).a > 0.25:
				n += 1
	return n

## Menor distância (px, Chebyshev) entre a célula e o pixel opaco mais próximo dos sprites do objeto; 64 = nenhum até 64 px.
func folga_visual(spr: Array, c: Vector2i) -> int:
	for raio in [0, 2, 4, 6, 8, 12, 16, 24, 32, 48]:
		var area := Rect2(Vector2(c * T) - Vector2(raio, raio), Vector2(T + 2 * raio, T + 2 * raio))
		for sp in spr:
			if opacos(sp, area) > 0:
				return raio
	return 64

## Células andáveis ligadas ao ponto de partida (4 vizinhos, mesma regra do jogo).
func alcance() -> Dictionary:
	var vistos := {s.lay.spawn: true}
	var fila: Array[Vector2i] = [s.lay.spawn]
	var i := 0
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		for r in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var v: Vector2i = c + r
			if vistos.has(v) or s.lay.bloqueada(v) or not s.lay.dentro(v):
				continue
			vistos[v] = true
			fila.append(v)
	return vistos

func _toca_livre(livres: Dictionary, c: Vector2i) -> bool:
	for r in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if livres.has(c + r):
			return true
	return false

func sprites_do(id: String) -> Array:
	var out: Array = []
	var g: Node = w.objetos_nodes.get(id)
	if g != null:
		for f in g.get_children():
			if f is Sprite2D and f.visible and f.texture != null:
				out.append(f)
	return out

func rodar() -> void:
	root.add_child(w)
	s.day = F.Defs.DIAS_ESTACAO + 1
	w.iniciar(s)
	w.atualizar(0.0)
	var livres: Dictionary = alcance()
	var invisiveis: Array = []
	var sem_sprite: Array = []
	var por_causa := {}
	var total_objeto := 0
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if not s.lay.bloqueada(c):
				continue
			var causa := ""
			if s.lay.terreno(c) == "w":
				causa = "agua"
			elif c in s.lay.CERCAS or c == s.lay.PORTEIRA:
				causa = "cerca"
			else:
				var id: String = s.lay.objeto_em(c)
				if id == "":
					# gatilho, limite ou alternativa condicional
					causa = "gatilho_ou_limite" if (not s.lay.gatilho(c).is_empty() or not s.lay.dentro(c)) else "bloqueio_sem_objeto"
				else:
					causa = "objeto"
					total_objeto += 1
					var area := Rect2(Vector2(c * T) - Vector2(4, 4), Vector2(T + 8, T + 8))
					var n := 0
					var spr: Array = sprites_do(id)
					for sp in spr:
						n += opacos(sp, area)
					if spr.is_empty():
						sem_sprite.append({"id": id, "celula": str(c)})
					elif n == 0:
						invisiveis.append({"id": id, "celula": str(c), "folga_px": folga_visual(spr, c), "alcancavel": _toca_livre(livres, c)})
			por_causa[causa] = int(por_causa.get(causa, 0)) + 1
	print("BLOQUEIOS_POR_CAUSA ", JSON.stringify(por_causa))
	print("BLOQUEIOS_OBJETO total=%d sem_sprite=%d invisiveis=%d" % [total_objeto, sem_sprite.size(), invisiveis.size()])
	var folga_max := 0
	var por_id := {}
	var alcancaveis_longe := 0
	for r in invisiveis:
		if r.alcancavel:
			folga_max = maxi(folga_max, int(r.folga_px))
			por_id[r.id] = maxi(int(por_id.get(r.id, 0)), int(r.folga_px))
			if int(r.folga_px) > LIMITE_PX:
				alcancaveis_longe += 1
	print("INVISIVEIS_ALCANCAVEIS folga_max_px=", folga_max, " acima_de_", LIMITE_PX, "px=", alcancaveis_longe, " por_objeto=", JSON.stringify(por_id), " nao_alcancaveis=", invisiveis.filter(func(r): return not r.alcancavel).size())
	for r in invisiveis.slice(0, 60):
		print("  INVISIVEL ", r)
	for r in sem_sprite.slice(0, 20):
		print("  SEM_SPRITE ", r)
	var out := OS.get_environment("AUDITORIA_OUT")
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify({"por_causa": por_causa, "total_objeto": total_objeto, "invisiveis": invisiveis, "sem_sprite": sem_sprite}, "\t"))
		f.close()
	var falha: bool = por_causa.get("bloqueio_sem_objeto", 0) > 0 or alcancaveis_longe > 0
	print("BLOQUEIOS_M04_OK" if not falha else "BLOQUEIOS_M04_FALHA")
	w.free()
	quit(1 if falha else 0)
