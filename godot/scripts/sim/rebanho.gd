extends RefCounted
## MM14-C | Fauna ambiente da campina leste: dois zebus (animal de fazenda malgaxe) pastando, andando e se afastando com calma de quem chega perto.
## Sem combate, sem dano, sem captura: o jogador não é ameaça; a pegada física evita sobreposição. Estado ambiente (nao entra no save: nasce deterministico a cada carga).
## Locomocao ligada a DISTANCIA percorrida (1 ciclo de 8 quadros a cada CICLO_PX), entao os pes nao deslizam. Parado = quadro de repouso (arte PixelLab), nunca estatico deslocado.
const Defs = preload("res://scripts/sim/defs.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
const T: int = Defs.TILE
const REGIAO := Rect2i(60, 21, 19, 3)           # campina sul da estrada de servico (x 60..78, y 21..23): sem arvores na frente
const VEL_ANDAR: float = 14.0
const VEL_AFASTAR: float = 24.0
const CICLO_PX: float = 16.0                    # px por ciclo de 8 quadros de caminhada
const DIST_OLHAR: float = 56.0
const DIST_AFASTAR: float = 28.0
const MAX_DONOS: int = 2
const DIRS := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]
var lay: Object
var cells: Dictionary = {}
var animais: Array[Dictionary] = []          # fauna ambiente (so estes entram nos testes de ambiente)
var donos: Array[Dictionary] = []            # MM17-H1: zebus comprados (baias do celeiro); inativos ate a compra
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ocupadas: Array = []

func _init(layout: Object, n: int = 2, ocupadas: Array = []) -> void:
	lay = layout
	_ocupadas = ocupadas.duplicate()
	_rng.seed = 424242
	var cand: Dictionary = {}
	for y in range(REGIAO.position.y, REGIAO.end.y):
		for x in range(REGIAO.position.x, REGIAO.end.x):
			var c := Vector2i(x, y)
			if _livre_celula(c):
				cand[c] = true
	# maior componente conexa, ordem estavel
	var melhor: Array[Vector2i] = []
	var vistos: Dictionary = {}
	for c in cand:
		if vistos.has(c):
			continue
		var fila: Array[Vector2i] = [c]
		vistos[c] = true
		var i: int = 0
		while i < fila.size():
			var a: Vector2i = fila[i]
			i += 1
			for d in DIRS:
				var nb: Vector2i = a + d
				if cand.has(nb) and not vistos.has(nb):
					vistos[nb] = true
					fila.append(nb)
		if fila.size() > melhor.size():
			melhor = fila
	for c in melhor:
		cells[c] = true
	var lista: Array = cells.keys()
	lista.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	var livres: Array = []
	for c in lista:
		if pe_livre(Vector2(c * T) + Vector2(8, 8)):
			livres.append(c)
	for k in range(n):
		var c0: Vector2i = livres[(livres.size() * (2 * k + 1)) / (2 * n)] if not livres.is_empty() else Vector2i.ZERO
		var pe := Vector2(c0 * T) + Vector2(8, 8)
		var a: Dictionary = {"id": "zebu%d" % k, "pos": pe, "facing": "south" if k % 2 == 0 else "east", "estado": "pastar", "t": 3.0 + 2.0 * k, "alvo": pe, "dist": 0.0, "ativo": false}
		ativar_em_livre(a, pe)
		animais.append(a)
	for k in range(MAX_DONOS):
		var indice: int = mini(maxi(livres.size() - 1, 0), (livres.size() * (k + 1)) / (MAX_DONOS + 1) + 3)
		var c1: Vector2i = livres[indice] if not livres.is_empty() else Vector2i.ZERO
		var pe1 := Vector2(c1 * T) + Vector2(8, 8)
		donos.append({"id": "meu%d" % k, "slot": k, "dono": true, "ativo": false, "pos": pe1, "facing": "south", "estado": "pastar", "t": 2.0 + 1.5 * k, "alvo": pe1, "dist": 0.0})

func ativar_em_livre(a: Dictionary, preferido: Vector2) -> bool:
	var pontos: Array = [preferido]
	var cs: Array = cells.keys()
	cs.sort_custom(func(x, y): return x.y < y.y or (x.y == y.y and x.x < y.x))
	for c in cs:
		pontos.append(Vector2(c * T) + Vector2(8, 8))
	for p in pontos:
		if _mov_livre(a, p):
			a.pos = p
			a.alvo = p
			a.estado = "pastar"
			a.ativo = true
			return true
	return false

## Somente a entrega/ativação inicial busca outro lugar; caminhada nunca teleporta.
func sync_donos(gado: Array, ocupadas: Array = []) -> void:
	_ocupadas = ocupadas.duplicate()
	var ativos: Dictionary = {}
	for z in gado:
		ativos[int(z.id)] = true
	for a in donos:
		if not ativos.has(int(a.slot)):
			a.ativo = false
	for a in donos:
		if ativos.has(int(a.slot)) and not bool(a.ativo):
			ativar_em_livre(a, Vector2(a.pos))

func _livre_celula(c: Vector2i) -> bool:
	return lay.terreno(c) == "g" and not lay.bloqueada(c)

## O corpo ocupa ~2 celulas de largura: o pe so e livre se as 4 quinas (+-12 px, +-3 px) estao na campina e fora de obstaculos.
func pe_livre(p: Vector2) -> bool:
	for c in Pegada.celulas(Pegada.zebu(p)):
		if not cells.has(c) or lay.bloqueada(c):
			return false
	return true

func _mov_livre(a: Dictionary, p: Vector2) -> bool:
	var corpo: Rect2 = Pegada.zebu(p)
	if not pe_livre(p) or Pegada.conflita(corpo, _ocupadas):
		return false
	for outro in animais + donos:
		if String(outro.id) != String(a.id) and bool(outro.get("ativo", true)) and corpo.intersects(Pegada.zebu(Vector2(outro.pos))):
			return false
	return true

static func direcao_de(v: Vector2, atual: String) -> String:
	if v.length() < 0.001:
		return atual
	if absf(v.x) > absf(v.y):
		return "east" if v.x > 0.0 else "west"
	return "south" if v.y > 0.0 else "north"

func _novo_alvo(a: Dictionary) -> void:
	if cells.is_empty():
		a.estado = "pastar"
		return
	for tentativa in range(12):
		var c0: Vector2i = cells.keys()[_rng.randi() % cells.size()]
		var alvo := Vector2(c0 * T) + Vector2(8, 8)
		if _mov_livre(a, alvo) and alvo.distance_to(a.pos) > 20.0 and _caminho_livre(a.pos, alvo):
			a.alvo = alvo
			a.estado = "andar"
			return
	a.estado = "pastar"
	a.t = 3.0

func _caminho_livre(de: Vector2, ate: Vector2) -> bool:
	var n: int = int(de.distance_to(ate) / 4.0) + 1
	for i in range(n + 1):
		if not pe_livre(de.lerp(ate, float(i) / float(n))):
			return false
	return true

## Avanca o rebanho. `jogador` e o pe do jogador na fazenda (ou Vector2(-9999, -9999) se estiver em outro local); `minuto` = hora do dia (0..1439).
func tick(dt: float, minuto: float, jogador: Vector2, ocupadas: Array = []) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	dt = minf(dt, 0.25)
	_ocupadas = ocupadas.duplicate()
	if jogador.x >= 0.0 and jogador.y >= 0.0:
		_ocupadas.append_array(Pegada.celulas(Pegada.humano(jogador)))
	var noite: bool = minuto >= 1230.0 or minuto < 330.0
	for a in animais:
		if not bool(a.get("ativo", true)) and not ativar_em_livre(a, Vector2(a.pos)):
			continue
		var d: float = a.pos.distance_to(jogador)
		if noite:
			a.estado = "pastar"                      # dorme em pe, parado (quadro de repouso)
			a.t = 1.0
			continue
		if d < DIST_AFASTAR:
			a.estado = "afastar"
		elif d < DIST_OLHAR and a.estado != "afastar":
			a.estado = "olhar"
		elif a.estado in ["olhar", "afastar"]:
			a.estado = "pastar"
			a.t = 2.0 + _rng.randf() * 3.0
		_passo(a, dt, jogador)
	for a in donos:
		if bool(a.ativo):
			_tick_dono(a, dt, noite, jogador)

## Zebu comprado: manso. Observa de longe, deixa o jogador chegar (fica parado a < DIST_AFASTAR) e nunca foge.
func _tick_dono(a: Dictionary, dt: float, noite: bool, jogador: Vector2) -> void:
	var d: float = a.pos.distance_to(jogador)
	if noite or d < DIST_AFASTAR:
		a.estado = "pastar"
		a.t = 1.0
		if d < DIST_OLHAR:
			a.facing = direcao_de(jogador - a.pos, a.facing)
		return
	if d < DIST_OLHAR:
		a.estado = "olhar"
	elif a.estado == "olhar":
		a.estado = "pastar"
		a.t = 2.0 + _rng.randf() * 3.0
	_passo(a, dt, jogador)

func _passo(a: Dictionary, dt: float, jogador: Vector2) -> void:
	match String(a.estado):
		"pastar":
			a.t -= dt
			if a.t <= 0.0:
				_novo_alvo(a)
		"olhar":
			a.facing = direcao_de(jogador - a.pos, a.facing)
		"afastar":
			var fuga: Vector2 = (a.pos - jogador).normalized()
			_mover(a, fuga, VEL_AFASTAR * dt, true)
		"andar":
			var v: Vector2 = a.alvo - a.pos
			if v.length() <= 0.001:
				a.estado = "pastar"
				a.t = 4.0 + _rng.randf() * 5.0
			else:
				_mover(a, v.normalized(), minf(v.length(), VEL_ANDAR * dt), false)
				if Vector2(a.pos).distance_to(Vector2(a.alvo)) <= 0.001:
					a.estado = "pastar"
					a.t = 4.0 + _rng.randf() * 5.0

func _mover(a: Dictionary, dir: Vector2, passo: float, fugindo: bool) -> void:
	var tent: Array = [dir, Vector2(dir.x, 0.0).normalized(), Vector2(0.0, dir.y).normalized()]
	for v in tent:
		if v == Vector2.ZERO or is_nan(v.x):
			continue
		var inicio: Vector2 = a.pos
		var n: int = maxi(1, ceili(passo))
		var livre: bool = true
		for i in range(1, n + 1):
			if not _mov_livre(a, inicio + v * passo * float(i) / float(n)):
				livre = false
				break
		if livre:
			a.pos = inicio + v * passo
			a.facing = direcao_de(v, a.facing)
			a.dist += passo
			return
	if not fugindo:
		_novo_alvo(a)         # trancado: escolhe outro destino
	else:
		a.estado = "pastar"    # encurralado contra a cerca: fica parado (ninguem e perseguido)
		a.t = 1.0

## Quadro 0..7 da caminhada em funcao da distancia percorrida (pes sem deslizar) ou -1 se parado (usa o quadro de repouso).
func quadro(a: Dictionary) -> int:
	if a.estado in ["andar", "afastar"]:
		return int(float(a.dist) / (CICLO_PX / 8.0)) % 8
	return -1
