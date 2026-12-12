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
var lay: Object
var cells: Dictionary = {}
var animais: Array[Dictionary] = []          # fauna ambiente (so estes entram nos testes de ambiente)
var donos: Array[Dictionary] = []            # MM17-H1: zebus comprados (baias do celeiro); inativos ate a compra
var forragem: Dictionary = {} # destinos transitórios por slot, apenas de donos
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ocupadas: Array = []
var pontos_descanso: Array[Vector2i] = []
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
		var cur: Vector2i = t
		while true:
			for v in Pegada.celulas(Pegada.zebu(Vector2(cur * T) + Vector2(8, 8))):
				if not cells.has(v):
					corredor[v] = true
			if pais[cur] == cur:
				break
			cur = pais[cur]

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
			_limpar_forragem(a)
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
	var fila: Array[Vector2i] = [ini]
	var pais: Dictionary = {ini: ini}
	var cursor: int = 0
	while cursor < fila.size():
		var c: Vector2i = fila[cursor]
		cursor += 1
		for d in DIRS:
			var v: Vector2i = c + d
			if pais.has(v) or not _regiao_tem(v, dono):
				continue
			var p: Vector2 = Vector2(v * T) + Vector2(8,8)
			if not _mov_livre(a, p):
				continue
			pais[v] = c
			fila.append(v)
	var melhor: Vector2i = Vector2i(-1,-1)
	var dist: float = INF
	var alvos: Array[Vector2i] = pontos_descanso
	if dono and String(a.get("fase", "pasto")) == "noite" and not pontos_abrigo.is_empty():
		alvos = pontos_abrigo
	elif dono and not cells.has(ini):
		alvos = []                                # fora do pasto (abrigo): volta a campina por rota real
		for c in cells.keys():
			alvos.append(c)
	for c in alvos:
		if not pais.has(c):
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
	rota.push_front(Vector2(ini * T) + Vector2(8,8))
	a.alvo_descanso = Vector2(melhor * T) + Vector2(8,8)
	return rota

## Busca de forragem é restrita à campina e respeita a pegada inteira.
func _limpar_forragem(a: Dictionary) -> void:
	a.erase("alvo_forragem")
	a.erase("rota_forragem")
	a.erase("replanejar_forragem")

func definir_forragem(novos: Dictionary) -> void:
	for a in donos:
		var alvos: Array=novos.get(int(a.slot),[])
		if alvos.is_empty() or (a.has("alvo_forragem") and not a.alvo_forragem in alvos):
			_limpar_forragem(a)
	forragem=novos

func _forragem_reservada(a: Dictionary, p: Vector2) -> bool:
	for outro in donos:
		if String(outro.id)==String(a.id) or not bool(outro.ativo) or not outro.has("alvo_forragem"):
			continue
		var q: Vector2=Vector2(Vector2i(outro.alvo_forragem)*T)+Vector2(8,8)
		if Pegada.zebu(p).intersects(Pegada.zebu(q)):
			return true
	return false

static func centro_forragem(c: Vector2i) -> Vector2:
	return Vector2(c*T)+Vector2(8,8)

func _trecho_forragem_livre(a: Dictionary, de: Vector2, ate: Vector2) -> bool:
	var passos: int=maxi(1,ceili(de.distance_to(ate)))
	for i in range(1,passos+1):
		if not _mov_livre(a,de.lerp(ate,float(i)/float(passos)),true):
			return false
	return true

func _rota_forragem(a: Dictionary) -> Array:
	var pos: Vector2=a.pos
	var ini:=Vector2i(floori(pos.x/T),floori(pos.y/T))
	var alvos: Array=forragem.get(int(a.slot),[])
	if alvos.is_empty() or not cells.has(ini):
		return []
	# Pode estar entre dois centros após uma pausa ou colisão dinâmica.
	# Só entra no grafo por um segmento que a pegada percorre de verdade.
	var sementes: Array[Vector2i]=[ini]
	for off in DIRS:
		sementes.append(ini+Vector2i(off))
	sementes.sort_custom(func(x,y):
		return pos.distance_squared_to(centro_forragem(Vector2i(x))) < pos.distance_squared_to(centro_forragem(Vector2i(y))))
	var fila: Array[Vector2i]=[]
	var pais: Dictionary={}
	for v in sementes:
		if cells.has(v) and not pais.has(v) and _trecho_forragem_livre(a,pos,centro_forragem(v)):
			fila.append(v)
			pais[v]=v
	var i: int=0
	while i<fila.size():
		var c: Vector2i=fila[i]
		i+=1
		var p: Vector2=centro_forragem(c)
		if c in alvos and _mov_livre(a,p,true) and not _forragem_reservada(a,p):
			var rota: Array=[]
			var cur: Vector2i=c
			while pais[cur]!=cur:
				rota.push_front(centro_forragem(cur))
				cur=pais[cur]
			rota.push_front(centro_forragem(cur))
			a.alvo_forragem=c
			return rota
		for off in DIRS:
			var v: Vector2i=c+Vector2i(off)
			if pais.has(v) or not cells.has(v) or not _trecho_forragem_livre(a,p,centro_forragem(v)):
				continue
			pais[v]=c
			fila.append(v)
	return []

## A espera de replanejamento não pode chamar a caminhada aleatória:
## isso trocaria a posição inicial e o objetivo no meio da busca.
func _seguir_forragem(a: Dictionary, dt: float) -> bool:
	if a.has("alvo_forragem"):
		var destino: Vector2=centro_forragem(Vector2i(a.alvo_forragem))
		if Vector2(a.pos).distance_to(destino)<=0.01:
			a.estado="pastar"
			a.rota_forragem=[]
			return true
	if a.get("rota_forragem",[]).is_empty():
		a.replanejar_forragem=maxf(0.0,float(a.get("replanejar_forragem",0.0))-dt)
		a.estado="pastar"
		if float(a.replanejar_forragem)>0.0:
			return true
		a.erase("alvo_forragem")
		a.rota_forragem=_rota_forragem(a)
		a.replanejar_forragem=0.8
		if a.rota_forragem.is_empty():
			return true
	var alvo: Vector2=a.rota_forragem[0]
	var antes: Vector2=a.pos
	var novo: Vector2=antes.move_toward(alvo,VEL_ANDAR*dt)
	if not _trecho_forragem_livre(a,antes,novo):
		_limpar_forragem(a)
		a.replanejar_forragem=0.8
		a.estado="pastar"
		return true
	a.pos=novo
	var mov: Vector2=novo-antes
	a.dist+=mov.length()
	a.facing=direcao_de(mov,a.facing)
	a.estado="andar" if mov.length()>0.001 else "pastar"
	if novo.distance_to(alvo)<=0.01:
		a.rota_forragem.pop_front()
		if a.rota_forragem.is_empty():
			a.estado="pastar"
	return true

func _fase(a: Dictionary, fase: String) -> void:
	if String(a.get("fase","pasto")) == fase:
		return
	a.fase = fase
	_limpar_forragem(a)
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
	var n: int = maxi(1, ceili(anterior.distance_to(novo)))
	for i in range(1,n+1):
		if not _mov_livre(a, anterior.lerp(novo, float(i)/float(n))):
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
	for a in donos:
		if bool(a.ativo):
			_fase(a, fase)
			var fora_do_pasto: bool = not cells.has(Vector2i(floori(float(a.pos.x) / T), floori(float(a.pos.y) / T)))
			if (fase != "pasto" or fora_do_pasto) and a.pos.distance_to(jogador) >= DIST_AFASTAR:
				_descansar(a, dt)
			elif fase=="pasto" and not fora_do_pasto and a.pos.distance_to(jogador)>=DIST_OLHAR and forragem.has(int(a.slot)) and _seguir_forragem(a,dt):
				continue
			else:
				# A aproximação humana tem prioridade. Ao retomar, calcular
				# uma rota nova a partir da posição real, não de um waypoint antigo.
				if a.has("alvo_forragem"):
					_limpar_forragem(a)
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
