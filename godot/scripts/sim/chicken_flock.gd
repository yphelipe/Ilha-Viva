extends RefCounted
## Modelo leve da circulação do galinheiro. Usa a mesma geometria do mapa.
## Posições de circulação pertencem à FarmSim e são reconstruídas no carregamento.
## Nenhuma animação ou arte é gerada aqui.
const Defs = preload("res://scripts/sim/defs.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
const Aves = preload("res://scripts/sim/aves.gd")
const Rotina = preload("res://scripts/sim/rotina_animais.gd")
const T: int = Defs.TILE
const SEP: float = 10.0
const DIRS := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]
var acesso: Vector2i
var forrageira := -1
var forragem: Array[Vector2i] = []
var touceiras := {}
var lay: Object
var cells: Array[Vector2i] = []
var allowed: Dictionary = {}
var birds: Array[Dictionary] = []

func _init(layout: Object) -> void:
	lay = layout
	var candidatos: Dictionary = {}
	for o in lay.objects:
		if String(o.tipo) != "galinheiro":
			continue
		acesso = Vector2i(int(o.x)+4,int(o.y)+1)
		# O serviço entre as duas casas do cocho e a saída da porteira
		# não é local de pouso. A ave continua na malha física do lado
		# da portinhola, com acesso às oito touceiras e à volta para casa.
		var servico := Rect2i(acesso + Vector2i.LEFT, Vector2i(1,3))
		var coleta := acesso + Vector2i.LEFT * 2
		# Terreiro relativo ao galinheiro: não atravessar caminhos, água,
		# construções ou objetos sólidos, mesmo quando o herói está na casa.
		for y in range(int(o.y) + 1, int(o.y) + 6):
			for x in range(int(o.x) + 1, int(o.x) + 9):
				var c := Vector2i(x, y)
				if c == coleta or servico.has_point(c):
					continue
				if c != lay.PORTEIRA and lay.terreno(c) == "g" and not lay.bloqueada(c):
					candidatos[c] = true
		break
	# Maior componente conexa, com ordem estável da planta.
	var vistos: Dictionary = {}
	for c in candidatos:
		if vistos.has(c):
			continue
		var fila: Array[Vector2i] = [c]
		vistos[c] = true
		var i: int = 0
		while i < fila.size():
			var atual: Vector2i = fila[i]
			i += 1
			for d in DIRS:
				var n: Vector2i = atual + d
				if candidatos.has(n) and not vistos.has(n):
					vistos[n] = true
					fila.append(n)
		if fila.size() > cells.size():
			cells = fila
	if acesso in cells:
		cells.erase(acesso)
		cells.push_front(acesso)
	for c in cells:
		allowed[c] = true
	# O circuito de Vola pode ser completado depois da construção do
	# bando. Indexar a localização, nunca a disponibilidade do dia.
	for o in lay.objects:
		if String(o.id).begins_with("pastagem_aves_"):
			var local := Vector2i(o.x,o.y)
			if allowed.has(local):
				touceiras[local] = String(o.id)

static func cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / T), floori(p.y / T))

static func centro(c: Vector2i) -> Vector2:
	return Vector2(c * T) + Vector2(8, 8)

func pe_livre(p: Vector2) -> bool:
	for dx in [-4.0, 4.0]:
		for dy in [-3.0, 3.0]:
			var c: Vector2i = cell(p + Vector2(dx, dy))
			if not allowed.has(c) or lay.bloqueada(c):
				return false
	return true

func separado(p: Vector2, id: int) -> bool:
	# Uma ave recolhida já não ocupa o terreiro. A saída, ao contrário,
	# exige testar de novo o espaço compartilhado na portinhola.
	return (id < birds.size() and id >= 0 and birds[id].abrigada) or _espaco_externo(p,id)

func _espaco_externo(p: Vector2, id: int) -> bool:
	for b in birds:
		if not b.abrigada and int(b.id) != id and p.distance_to(b.pos) < SEP:
			return false
	return true

## O número de animais apresentados acompanha compras, entregas e carregamento.
func sync(n: int, ocupadas: Array = []) -> bool:
	if n < 0 or n > Defs.VAGAS_GALINHEIRO_MAX:
		return false
	while birds.size() > n:
		birds.pop_back()
	while birds.size() < n:
		var id: int = birds.size()
		var achou: bool = false
		for c in cells:
			var p: Vector2 = centro(c)
			if not pe_livre(p) or not separado(p, id) or Pegada.conflita(Pegada.ave(p), ocupadas):
				continue
			birds.append({"id": id, "home": acesso, "abrigada": false, "pos": p, "rota": [], "espera": 0.3 + float(id) * 0.22,
				"ciclo": 0, "flip": false, "repouso": false, "estado": "parada", "fase": "pasto"})
			achou = true
			break
		if not achou:
			return false
	return true

## Reacao imediata ao cuidado direto: pausa curta, sem teleporte nem ganho de recurso.
func receber_carinho(id: int) -> void:
	if id < 0 or id >= birds.size():
		return
	var a: Dictionary = birds[id]
	a.rota.clear()
	a.espera = maxf(float(a.espera), 1.2)
	a.estado = "parada"

## Na simulação real, testar retângulos físicos dos outros atores.
## Células reservadas continuam disponíveis para fixtures e reservas estáticas.
func _livre_dinamico(p: Vector2, ocupadas: Array, corpos: Array) -> bool:
	var pe: Rect2 = Pegada.ave(p)
	if Pegada.conflita(pe, ocupadas):
		return false
	for corpo in corpos:
		if pe.intersects(corpo):
			return false
	return true

## Reservar a próxima célula antes de deixar o centro. Sem isso duas
## aves podem se prender a meio passo, cada uma esperando a outra ceder.
func _disponivel(p: Vector2, id: int) -> bool:
	if not _espaco_externo(p,id):
		return false
	for outra in birds:
		if outra.id != id and not outra.abrigada and not outra.rota.is_empty() and outra.rota[0] == p:
			return false
	return true

func _rota(ini: Vector2i, fim: Vector2i, id: int, ocupadas: Array = [], corpos: Array = []) -> Array:
	if not allowed.has(ini) or not allowed.has(fim):
		return []
	var fila: Array[Vector2i] = [ini]
	var pais: Dictionary = {ini: ini}
	var cursor: int = 0
	while cursor < fila.size() and not pais.has(fim):
		var c: Vector2i = fila[cursor]
		cursor += 1
		for d in DIRS:
			var n: Vector2i = c + d
			if not allowed.has(n) or pais.has(n) or not pe_livre(centro(n)) or not _disponivel(centro(n), id) or not _livre_dinamico(centro(n), ocupadas, corpos):
				continue
			pais[n] = c
			fila.append(n)
	if not pais.has(fim):
		return []
	var caminho: Array = []
	var cur: Vector2i = fim
	while cur != ini:
		caminho.push_front(centro(cur))
		cur = pais[cur]
	# Retomar a partir do centro da célula atual antes de mudar de eixo.
	caminho.push_front(centro(ini))
	return caminho

func _planejar(b: Dictionary, repouso: bool, ocupadas: Array, corpos: Array) -> void:
	if repouso:
		b.rota = _rota(cell(b.pos), b.home, int(b.id), ocupadas, corpos)
		return
	if b.id == forrageira:
		for alvo in forragem:
			if cell(b.pos) == alvo:
				return
			b.rota = _rota(cell(b.pos), alvo, b.id, ocupadas, corpos)
			if not b.rota.is_empty():
				return
	for i in range(cells.size()):
		b.ciclo += 1
		var k: int = posmod(int(b.id) * 11 + int(b.ciclo) * 7 + i, cells.size())
		var c: Vector2i = cells[k]
		if c == cell(b.pos) or c == acesso:
			continue
		var caminho: Array = _rota(cell(b.pos), c, int(b.id), ocupadas, corpos)
		if not caminho.is_empty():
			b.rota = caminho
			return

## Só a adulta da vez recebe uma rota de alimentação. O débito
## pertence a Pastagem.tick, inclusive se a foice chegar antes.
func buscar_pasto(s: Object, habilitada: bool) -> void:
	forrageira = -1
	forragem.clear()
	if not habilitada or s.alimentadas >= s.galinhas:
		return
	forrageira = posmod(s.alimentadas+s.day-1,s.galinhas)
	for c in touceiras:
		if s.recurso_disponivel(touceiras[c]):
			forragem.append(c)

func tick(dt: float, minuto: float, clima: String, ocupadas: Array = [], estacao: int = -1, corpos: Array = []) -> void:
	if not is_finite(dt) or dt <= 0.0 or cells.is_empty():
		return
	dt = minf(dt, 0.25)
	var fase: String = Rotina.aves(minuto, clima, estacao)
	var repouso: bool = fase != "pasto"
	var velocidade: float = 12.0 if clima in ["chuva", "neve"] else 18.0
	for b in birds:
		b.fase = fase
		if bool(b.repouso) != repouso:
			b.repouso = repouso
			b.rota.clear()
			b.espera = 0.0
		# O interior não reserva chão exterior. Reentrar pela mesma
		# portinhola, uma por vez, só depois de liberar a pegada.
		if b.abrigada:
			if repouso or not _disponivel(b.pos,b.id) or not _livre_dinamico(b.pos,ocupadas,corpos):
				continue
			b.abrigada = false
		if repouso and b.pos.distance_to(centro(b.home)) < 0.01:
			b.abrigada = true
			b.estado = "descansando"
			continue
		if float(b.espera) > 0.0:
			b.espera = maxf(0.0, float(b.espera) - dt)
			b.estado = "parada"
			continue
		if b.rota.is_empty():
			_planejar(b, repouso, ocupadas, corpos)
			if b.rota.is_empty():
				b.espera = 0.4 + float(b.id) * 0.06
				b.estado = "parada"
				continue
		var destino: Vector2 = b.rota[0]
		var anterior: Vector2 = b.pos
		if anterior == centro(cell(anterior)) and anterior != destino and not _disponivel(destino,b.id):
			b.rota.clear()
			b.espera = 0.15
			continue
		var fator: float = 1.10 if Aves.perfil(int(b.id)) == "Curiosa" else (0.85 if Aves.perfil(int(b.id)) == "Tranquila" else 1.0)
		var proximo: Vector2 = anterior.move_toward(destino, velocidade * fator * dt)
		# Testa subpassos de até 1 px para não atravessar uma pegada móvel.
		var livre: bool = true
		var n: int = maxi(1, ceili(anterior.distance_to(proximo)))
		for i in range(1, n + 1):
			var p: Vector2 = anterior.lerp(proximo, float(i) / float(n))
			if not pe_livre(p) or not separado(p, int(b.id)) or not _livre_dinamico(p, ocupadas, corpos):
				livre = false
				break
		if not livre:
			b.rota.clear()
			b.espera = 0.35 + float(b.id) * 0.07
			b.estado = "parada"
			continue
		b.pos = proximo
		if absf(proximo.x - anterior.x) > 0.01:
			b.flip = proximo.x < anterior.x
		b.estado = "andando" if proximo.distance_to(anterior) > 0.001 else "parada"
		if proximo.distance_to(destino) < 0.01:
			b.rota.pop_front()
			if b.rota.is_empty():
				b.espera = (0.7 + float(posmod(int(b.id) + int(b.ciclo), 5)) * 0.28) / fator

func portinhola_aberta() -> bool:
	for b in birds:
		if not b.abrigada:
			return true
	return false
