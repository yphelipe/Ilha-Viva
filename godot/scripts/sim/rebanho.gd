extends RefCounted
## MM14-C | Fauna ambiente da campina leste: dois zebus (animal de fazenda malgaxe) pastando, andando e se afastando com calma de quem chega perto.
## Sem combate, sem dano, sem captura: o jogador não é ameaça; a pegada física evita sobreposição. Estado ambiente (nao entra no save: nasce deterministico a cada carga).
## Locomocao ligada a DISTANCIA percorrida (1 ciclo de 8 quadros a cada CICLO_PX), entao os pes nao deslizam. Parado = quadro de repouso (arte PixelLab), nunca estatico deslocado.
const Defs = preload("res://scripts/sim/defs.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
const Rotina = preload("res://scripts/sim/rotina_animais.gd")
const T: int = Defs.TILE
const REGIAO := Rect2i(60, 21, 19, 3)           # campina sul da estrada de servico (x 60..78, y 21..23): sem arvores na frente
const VEL_ANDAR: float = 14.0
const VEL_AFASTAR: float = 24.0
const CICLO_PX: float = 16.0                    # px por ciclo de 8 quadros de caminhada
const DIST_OLHAR: float = 56.0
const DIST_AFASTAR: float = 28.0
const MAX_DONOS: int = 2
const DIRS := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]
const DIRS_PASTO := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i(-1,-1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(1,1)]
var lay: Object
var cells: Dictionary = {}
var animais: Array[Dictionary] = []          # fauna ambiente (so estes entram nos testes de ambiente)
var donos: Array[Dictionary] = []            # MM17-H1: zebus comprados (baias do celeiro); inativos ate a compra
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ocupadas: Array = []
var pontos_descanso: Array[Vector2i] = []
# Apenas animais de propriedade partem antes do escurecer, conforme o lote.
var inicio_recolha: float = INF
var corredor: Dictionary = {}                # MM18-P2: celulas extras (campina/estrada) que ligam o pasto ao abrigo; so zebus comprados as usam
var pontos_abrigo: Array[Vector2i] = []      # MM18-P2: celulas de campina ao lado do portao do celeiro (so zebus comprados, a noite); portao humano fica livre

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
	# Descanso perto de vegetação arbórea existente, não um abrigo fechado.
	# Não presume máscara de copa ou cobertura que o mapa ainda não possui.
	for c in lista:
		var p: Vector2 = Vector2(c * T) + Vector2(8,8)
		if not pe_livre(p):
			continue
		for o in lay.objects:
			if not String(o.tipo) in ["mangueira", "tamarindo", "acacia", "bananeira", "ravenala", "bambu", "pinheiro"]:
				continue
			if lay.ativo(String(o.id)) and Vector2(c).distance_to(Vector2(float(o.x), float(o.y))) <= 2.0:
				pontos_descanso.append(c)
				break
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
		if _mov_livre(a, p, true):                 # ativacao: sempre dentro do pasto (o corredor so serve ao trajeto)
			a.pos = p
			a.alvo = p
			a.estado = "pastar"
			a.ativo = true
			return true
	return false

## Somente a entrega/ativação inicial busca outro lugar; caminhada nunca teleporta.
## Abrigo fisico: os zebus comprados recolhem-se a noite ao lado do portao do celeiro, caminhando por um corredor real
## (campina ou estrada livre, 3 celulas de largura) que parte do pasto. Sem corredor alcancavel nao ha abrigo (e nada some).
func definir_abrigo(celulas: Array) -> void:
	var pedido: Array[Vector2i] = []
	for c in celulas:
		pedido.append(Vector2i(c))
	if pedido == _abrigo_pedido:
		return
	_abrigo_pedido = pedido
	pontos_abrigo = []
	inicio_recolha = INF
	corredor = {}
	if not pedido.is_empty():
		_calcular_corredor(pedido)
	for a in donos:
		a.erase("alvo_descanso")
		a.rota_descanso = []

var _abrigo_pedido: Array[Vector2i] = []

func _centro_corredor_livre(c: Vector2i) -> bool:
	if c.x < 0 or c.y < 0 or c.x >= lay.w or c.y >= lay.h:
		return false
	for v in Pegada.celulas(Pegada.zebu(Vector2(c * T) + Vector2(8, 8))):
		if v.x < 0 or v.y < 0 or v.x >= lay.w or v.y >= lay.h or lay.bloqueada(v):
			return false
		if not String(lay.terreno(v)) in ["g", "p"]:
			return false
	return true

func _incluir_trecho(c: Vector2i) -> void:
	for v in Pegada.celulas(Pegada.zebu(Vector2(c * T) + Vector2(8, 8))):
		if not cells.has(v):
			corredor[v] = true

func _calcular_corredor(alvos: Array[Vector2i]) -> void:
	var pais: Dictionary = {}
	var fila: Array[Vector2i] = []
	for c in cells.keys():
		pais[c] = c
		fila.append(c)
	var i: int = 0
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		for d in DIRS:
			var v: Vector2i = c + d
			if pais.has(v) or not _centro_corredor_livre(v):
				continue
			pais[v] = c
			fila.append(v)
	for t in alvos:
		if not pais.has(t) or not _centro_corredor_livre(t):
			continue
		pontos_abrigo.append(t)
		# Uma zebu em repouso ocupa a largura da baia. A outra precisa
		# poder contorná-la pela frente, sem atravessar o corpo ou a porta.
		for dx in range(-3, 4):
			var desvio := t + Vector2i(dx, 1)
			if pais.has(desvio) and _centro_corredor_livre(desvio):
				_incluir_trecho(desvio)
		var cur: Vector2i = t
		var trechos := 0
		while true:
			_incluir_trecho(cur)
			if pais[cur] == cur:
				break
			cur = pais[cur]
			trechos += 1
		# A rota fixa começa na borda do pasto. Incluir o percurso desde
		# a outra ponta e até um passo de simulação perdido em cada curva.
		var celulas := trechos + REGIAO.size.x + REGIAO.size.y
		var segundos := celulas * (float(T) / VEL_ANDAR + 0.25)
		# Chegar até 1h deixa margem para aguardar uma passagem ocupada.
		inicio_recolha = minf(inicio_recolha, Defs.DAY_END_MIN - 60.0 - segundos * Defs.MIN_PER_SECOND)

func local_do_animal(c: Vector2i) -> String:
	if c in pontos_abrigo:
		return "Celeiro"
	if cells.has(c):
		return "Campina leste"
	return "Caminho do celeiro"

func _regiao_tem(c: Vector2i, dono: bool) -> bool:
	return cells.has(c) or (dono and corredor.has(c))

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
func pe_livre(p: Vector2, dono: bool = false) -> bool:
	for c in Pegada.celulas(Pegada.zebu(p)):
		if not _regiao_tem(c, dono) or lay.bloqueada(c):
			return false
	return true

func _mov_livre(a: Dictionary, p: Vector2, so_pasto: bool = false) -> bool:
	var corpo: Rect2 = Pegada.zebu(p)
	if not pe_livre(p, bool(a.get("dono", false)) and not so_pasto) or Pegada.conflita(corpo, _ocupadas):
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

## Do pé real ao primeiro centro livre, inclusive se outro zebu estiver
## no centro da célula atual. Usar a mesma verificação de 1 px da caminhada.
func _passo_livre(a: Dictionary, de: Vector2, ate: Vector2) -> bool:
	var n := maxi(1, ceili(de.distance_to(ate)))
	for i in range(1, n+1):
		if not _mov_livre(a, de.lerp(ate, float(i)/float(n))):
			return false
	return true

## Busca física e limitada a uma campina pequena. Um objetivo reservado
## por outro animal não pode ser escolhido, mesmo antes de ele chegar.
func _reservado(a: Dictionary, p: Vector2) -> bool:
	for outro in animais + donos:
		if String(outro.id) == String(a.id) or not bool(outro.get("ativo", true)):
			continue
		if outro.has("alvo_descanso") and Pegada.zebu(p).intersects(Pegada.zebu(Vector2(outro.alvo_descanso))):
			return true
	return false

func _rota_descanso(a: Dictionary) -> Array:
	var ini := Vector2i(floori(float(a.pos.x) / T), floori(float(a.pos.y) / T))
	var dono: bool = bool(a.get("dono", false))
	if not _regiao_tem(ini, dono):
		return []
	var centro := Vector2(ini * T) + Vector2(8, 8)
	var centrar := _passo_livre(a, a.pos, centro)
	var recolher := dono and String(a.get("fase", "pasto")) == "noite" and not pontos_abrigo.is_empty()
	var fila: Array[Vector2i] = [ini]
	var pais: Dictionary = {ini: ini}
	var cursor: int = 0
	while cursor < fila.size():
		var c: Vector2i = fila[cursor]
		cursor += 1
		# No pasto estreito, dois animais parados podem deixar apenas
		# uma diagonal transitável. Nunca cortar quinas da estrada.
		var pasto := recolher and cells.has(c)
		for d in (DIRS_PASTO if pasto else DIRS):
			var v: Vector2i = c + d
			if d.x != 0 and d.y != 0 and not cells.has(v):
				continue
			if pais.has(v) or not _regiao_tem(v, dono):
				continue
			var p: Vector2 = Vector2(v * T) + Vector2(8,8)
			if not _mov_livre(a, p):
				continue
			if c == ini and not centrar:
				if not _passo_livre(a, a.pos, p):
					continue
			elif pasto and d.y != 0 and not _passo_livre(a, Vector2(c*T) + Vector2(8,8), p):
				continue
			pais[v] = c
			fila.append(v)
	var melhor: Vector2i = Vector2i(-1,-1)
	var dist: float = INF
	var alvos: Array[Vector2i] = pontos_descanso
	if recolher:
		alvos = pontos_abrigo
	elif dono and not cells.has(ini):
		alvos = []                                # fora do pasto (abrigo): volta a campina por rota real
		for c in cells.keys():
			alvos.append(c)
	for c in alvos:
		if not pais.has(c) or (c == ini and not centrar):
			continue
		var p: Vector2 = Vector2(c * T) + Vector2(8,8)
		if not _mov_livre(a,p) or _reservado(a,p):
			continue
		var dd: float = Vector2(a.pos).distance_squared_to(p)
		if dd < dist:
			dist = dd
			melhor = c
	if melhor.x < 0:
		return []
	var rota: Array = []
	var cur: Vector2i = melhor
	while cur != ini:
		rota.push_front(Vector2(cur * T) + Vector2(8,8))
		cur = pais[cur]
	if centrar:
		rota.push_front(centro)
	a.alvo_descanso = Vector2(melhor * T) + Vector2(8,8)
	return rota

func _fase(a: Dictionary, fase: String) -> void:
	if String(a.get("fase","pasto")) == fase:
		return
	a.fase = fase
	a.erase("alvo_descanso")
	a.rota_descanso = []
	a.replanejar_em = 0.0
	a.estado = "pastar"
	a.t = 0.5

## Retorna a uma área próxima de árvores, com velocidade normal e sem
## teleporte. Se não houver caminho, espera e tenta de novo, sem desaparecer.
func _descansar(a: Dictionary, dt: float) -> void:
	if a.has("alvo_descanso") and Vector2(a.pos).distance_to(Vector2(a.alvo_descanso)) <= 0.01:
		a.estado = "pastar"
		a.rota_descanso = []
		return
	a.replanejar_em = maxf(0.0, float(a.get("replanejar_em",0.0)) - dt)
	if a.get("rota_descanso", []).is_empty():
		if float(a.replanejar_em) > 0:
			a.estado = "pastar"
			return
		a.erase("alvo_descanso")
		a.rota_descanso = _rota_descanso(a)
		a.replanejar_em = 0.8
		if a.rota_descanso.is_empty():
			a.estado = "pastar"
			return
	var destino: Vector2 = a.rota_descanso[0]
	var anterior: Vector2 = a.pos
	var novo: Vector2 = anterior.move_toward(destino, VEL_ANDAR * dt)
	if not _passo_livre(a, anterior, novo):
		a.rota_descanso = []
		a.erase("alvo_descanso")
		a.estado = "pastar"
		a.replanejar_em = 0.8
		return
	a.pos = novo
	var mov: Vector2 = novo - anterior
	a.dist += mov.length()
	a.facing = direcao_de(mov, a.facing)
	a.estado = "andar" if mov.length() > 0.001 else "pastar"
	if novo.distance_to(destino) <= 0.01:
		a.rota_descanso.pop_front()

func estado_rotina(a: Dictionary) -> String:
	var fase: String = String(a.get("fase","pasto"))
	if fase == "pasto":
		return "Pasto"
	if fase == "noite" and not bool(a.get("dono",false)) and String(a.estado) == "pastar":
		return "Descanso"
	if a.has("alvo_descanso") and Vector2(a.pos).distance_to(Vector2(a.alvo_descanso)) <= 0.01:
		return "Descanso"
	return "Busca descanso" if String(a.estado) == "andar" else "Aguarda passagem"

## Na carga de uma partida, só reconstituir o repouso já atingido. Não
## presumir chegada pelo horário, pois a outra zebu pode estar a caminho.
## Os dois índices são locais ao celeiro. Nenhuma coordenada vem do save.
func registrar_baias(registros: Array, minuto: float) -> void:
	if not _hora_de_recolher(minuto):
		return
	for z in registros:
		var a: Dictionary = donos[int(z.id)]
		if not a.ativo or estado_rotina(a) != "Descanso":
			continue
		var i := pontos_abrigo.find(Vector2i(a.pos) / T)
		if i >= 0:
			z.baia = i

func restaurar_baias(registros: Array, minuto: float) -> void:
	if not _hora_de_recolher(minuto):
		return
	for z in registros:
		var i := int(z.get("baia", -1))
		if i < 0 or i >= pontos_abrigo.size():
			continue
		var a: Dictionary = donos[int(z.id)]
		var p := Vector2(pontos_abrigo[i] * T) + Vector2(8,8)
		if not a.ativo or not _mov_livre(a, p):
			continue
		_fase(a, "noite")
		a.pos = p
		a.alvo_descanso = p

func _hora_de_recolher(minuto: float) -> bool:
	return Rotina.hora(minuto) >= inicio_recolha or Rotina.zebus(minuto, "") == "noite"

## Avanca o rebanho. `jogador` e o pe do jogador na fazenda (ou Vector2(-9999, -9999) se estiver em outro local); `minuto` = hora do dia (0..1439).
func tick(dt: float, minuto: float, jogador: Vector2, ocupadas: Array = [], clima: String = "sol", estacao: int = -1) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	dt = minf(dt, 0.25)
	_ocupadas = ocupadas.duplicate()
	if jogador.x >= 0.0 and jogador.y >= 0.0:
		_ocupadas.append_array(Pegada.celulas(Pegada.humano(jogador)))
	var fase: String = Rotina.zebus(minuto, clima, estacao)
	var noite: bool = fase == "noite"
	for a in animais:
		if not bool(a.get("ativo", true)) and not ativar_em_livre(a, Vector2(a.pos)):
			continue
		_fase(a, fase)
		var d: float = a.pos.distance_to(jogador)
		if fase != "pasto" and not noite and d >= DIST_OLHAR:
			_descansar(a, dt)
			continue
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
	if Rotina.hora(minuto) >= inicio_recolha:
		fase = "noite"
		noite = true
	for a in donos:
		if bool(a.ativo):
			_fase(a, fase)
			var fora_do_pasto: bool = not cells.has(Vector2i(floori(float(a.pos.x) / T), floori(float(a.pos.y) / T)))
			if (fase != "pasto" or fora_do_pasto) and a.pos.distance_to(jogador) >= DIST_AFASTAR:
				_descansar(a, dt)
			else:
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
