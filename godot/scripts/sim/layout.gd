extends RefCounted
## Mapa da fazenda carregado de data/farm_layout.json (gerado por tools/make_layout.py). Terreno por célula + objetos com pegada de colisão.
## Códigos de terreno: g grama, p caminho de terra, f canteiro (lavrável), w água.
const Defs = preload("res://scripts/sim/defs.gd")
var w: int = 0
var h: int = 0
var mundo: Dictionary = {}
var rows: Array = []
var objects: Array = []          # {id, tipo, x, y, bloqueia:[[dx,dy]...], gatilhos:{...}}
var spawn: Vector2i = Vector2i.ZERO
var expansoes: Array = []        # [{id, nivel, rect:[x0,y0,x1,y1]}]: gramado reservado que vira canteiro ('f') com a melhoria 'roca'
var interior: Dictionary = {}    # sala "casa": {w,h,rows,objetos,cama:[x,y],porta:[x,y]}
var salas: Dictionary = {}       # MM12-1: salas extras (id -> {nome,w,h,rows,arte,objetos,saida,spawn,fora,balcao,abre,fecha}); "casa" continua em `interior`
var _gatilhos: Dictionary = {}  # célula -> ações em ordem de layout, com condições avaliadas na consulta
var _block: Dictionary = {}
## O jardim ocupa o solo para plantio e construção, mas não é uma parede.
## Nas árvores estreitas só as bordas laterais ficam livres para a sola.
const FOLHAGEM_BAIXA := ["arbusto", "pervinca", "samambaia"]
const TRONCO_ESTREITO := ["tamarindo", "bananeira", "ravenala", "coqueiro", "palmeira_rafia", "acacia", "mangueira"]
var _folhagem_baixa: Dictionary = {}
var _troncos: Dictionary = {}
var _block_alt: Dictionary = {}   # MM17-H1: celula -> ids adicionais (objetos condicionais que trocam de lugar: ruina/cabana, canteiro/celeiro compartilham pegada)
var lotes: Dictionary = {}        # MM17-H1: lotes de obra reservados {id: {nome, rect:[x0,y0,x1,y1]}} (rect inclui pegada + 2 linhas de calcada)
var _cond_de: Dictionary = {}     # id de objeto -> condicao (MM11: reservatorio so existe com a rede de gotejo; decidido em tempo de execucao, nada vai ao save)
var cond_fn: Callable = Callable()
var _rows_base: Array = []
var superficies: Dictionary = {} # classes de acabamento, independentes da colisao e cultivo
var _superficie_em: Dictionary = {}

static func carregar(path: String = "res://data/farm_layout.json") -> Object:
	var l = load("res://scripts/sim/layout.gd").new()
	var txt: String = FileAccess.get_file_as_string(path)
	var d: Variant = JSON.parse_string(txt)
	if not d is Dictionary:
		push_error("layout invalido: " + path)
		return l
	l.w = int(d.w); l.h = int(d.h)
	l.rows = d.rows
	l.mundo = d.get("mundo", {})
	l._rows_base = d.rows.duplicate()
	l.objects = d.objects
	l.spawn = Vector2i(int(d.spawn[0]), int(d.spawn[1]))
	l.interior = d.get("interior", {})
	l.salas = d.get("salas", {})
	l.expansoes = d.get("expansoes", [])
	l.superficies = d.get("superficies", {})
	l.lotes = d.get("lotes", {})
	for id in l.superficies:
		for xy in l.superficies[id]:
			l._superficie_em[Vector2i(int(xy[0]), int(xy[1]))] = String(id)
	l._indexar()
	return l

func regiao(c: Vector2i) -> Dictionary:
	if not dentro(c) or mundo.is_empty():
		return {}
	return mundo.regioes[mundo.zonas[c.y][c.x]]

func corpo_agua(c: Vector2i) -> Dictionary:
	if terreno(c) != "w" or mundo.is_empty():
		return {}
	return mundo.corpos[mundo.agua[c.y][c.x]]

## A bacia da Mata termina no estreitamento da cabeceira a nordeste.
## Não inferir pelo habitat: a fonte da vila compartilha os peixes da lagoa.
func congela(c: Vector2i) -> bool:
	match corpo_agua(c).get("id", ""):
		"lagoa_fazenda": return true
		"riacho_mata": return c.y >= 6 or c.x < 119
	return false

func habitat(c: Vector2i) -> String:
	return corpo_agua(c).get("habitat","")

func _indexar() -> void:
	_block.clear()
	_folhagem_baixa.clear()
	_troncos.clear()
	_gatilhos.clear()
	_block_alt.clear()
	_cond_de.clear()
	for o in objects:
		if o.has("cond"):
			_cond_de[String(o.id)] = String(o.cond)
		for g in o.get("gatilhos", []):
			var pos := Vector2i(int(o.x)+int(g.dx),int(o.y)+int(g.dy))
			if not _gatilhos.has(pos):
				_gatilhos[pos] = []
			var acao := {"obj":o.id, "tipo":g.tipo, "texto":String(g.get("texto",""))}
			for k in ["servico","projeto","lote"]:
				if g.has(k):
					acao[k] = String(g[k])
			_gatilhos[pos].append(acao)
		for c in o.get("bloqueia", []):
			var cel: Vector2i = Vector2i(int(o.x) + int(c[0]), int(o.y) + int(c[1]))
			if o.bloqueia.size() == 1 and c[0] == 0 and c[1] == 0 and not o.has("cond") and not o.has("recurso") and o.get("gatilhos", []).is_empty():
				var tipo := String(o.get("tipo", ""))
				if tipo in FOLHAGEM_BAIXA:
					_folhagem_baixa[cel] = true
				elif tipo in TRONCO_ESTREITO:
					# 12 px centrais de madeira. Preserva o eixo vertical e o contato frontal.
					_troncos[cel] = Rect2(Vector2(cel * Defs.TILE) + Vector2(2, 0), Vector2(Defs.TILE - 4, Defs.TILE))
			if _block.has(cel) and String(_block[cel]) != String(o.id):
				if not _block_alt.has(cel):
					_block_alt[cel] = []
				_block_alt[cel].append(o.id)
			else:
				_block[cel] = o.id

## Roca do leste: converte em canteiro os gramados reservados ate o `nivel` da melhoria. Idempotente; so toca celulas ainda gramadas e sem objeto.
func aplicar_expansoes(nivel: int) -> int:
	if not _rows_base.is_empty():
		rows = _rows_base.duplicate()                # parte sempre do mapa base: carregar um save de nivel menor desfaz a expansao
	var n: int = 0
	for e in expansoes:
		if int(e.nivel) > nivel:
			continue
		var r: Array = e.rect
		for y in range(int(r[1]), int(r[3]) + 1):
			for x in range(int(r[0]), int(r[2]) + 1):
				var c: Vector2i = Vector2i(x, y)
				if terreno(c) == "g" and objeto_em(c) == "":
					rows[y] = String(rows[y]).substr(0, x) + "f" + String(rows[y]).substr(x + 1)
					n += 1
	return n

func canteiros_extra(nivel: int) -> int:
	var n: int = 0
	for e in expansoes:
		if int(e.nivel) <= nivel:
			n += (int(e.rect[2]) - int(e.rect[0]) + 1) * (int(e.rect[3]) - int(e.rect[1]) + 1)
	return n

func terreno(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.x >= w or c.y >= h:
		return ""
	return String(rows[c.y]).substr(c.x, 1)

## Acabamento visual de caminho; nunca transforma solo cultivavel em pavimento.
func material_terreno(c: Vector2i) -> String:
	if terreno(c) != "p":
		return terreno(c)
	return String(_superficie_em.get(c, "caminho"))

func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < w and c.y < h

## Sem pegada, a busca de rotas trata a célula inteira do tronco como sólida.
## Com pegada, conferir o contato de fato. Portas e sólidos alternativos são integrais.
# A abertura lateral em (19,11) dá acesso mesmo com a porteira fechada.
const PORTEIRA := Vector2i(19,10)
const CERCAS := [Vector2i(19,9), Vector2i(19,12), Vector2i(20,12), Vector2i(25,10), Vector2i(25,11)]
var porteira_aberta := false

func bloqueada(c: Vector2i, pe: Rect2 = Rect2()) -> bool:
	if not dentro(c):
		return true
	if terreno(c) == "w":
		return true
	if c in CERCAS or (c == PORTEIRA and not porteira_aberta):
		return true
	if objeto_em(c) == "":
		return false
	if _block_alt.has(c) or _gatilhos.has(c):
		return true
	if _folhagem_baixa.has(c):
		return false
	if pe.has_area() and _troncos.has(c):
		return pe.intersects(_troncos[c])
	return true

## Objeto condicional (ex.: reservatorio) so conta quando a condicao vale; sem cond_fn ele esta ausente.
func ativo(id: String) -> bool:
	if not _cond_de.has(id):
		return true
	return cond_fn.is_valid() and bool(cond_fn.call(String(_cond_de[id])))

func objeto_em(c: Vector2i) -> String:
	var id: String = String(_block.get(c, ""))
	if id != "" and ativo(id):
		return id
	for alt in _block_alt.get(c, []):
		if ativo(String(alt)):
			return String(alt)
	return ""

func gatilho(c: Vector2i) -> Dictionary:
	for acao in _gatilhos.get(c,[]):
		if ativo(acao.obj):
			return acao.duplicate()
	return {}

# A planta-base fica intacta. O nível entregue (inclusive nos saves antigos)
# abre duas células na parede leste. A caixa de pedra continua no mesmo lugar.
var _casa_maior: Dictionary = {}
const ESTANTE := Rect2i(16,4,4,1)

func ala_despensa() -> bool:
	return cond_fn.is_valid() and bool(cond_fn.call("ala_despensa"))

func _com_despensa() -> Dictionary:
	if _casa_maior.is_empty():
		_casa_maior = interior.duplicate(true)
		_casa_maior.w = 21
		for y in int(_casa_maior.h):
			var fila: String = interior.rows[y]
			if y in [6,7]:
				fila = fila.left(15) + "f"
			_casa_maior.rows[y] = fila + ("ffff#" if y >= 4 and y <= 9 else "#####")
		_casa_maior.objetos.append({"id":"estante","x":ESTANTE.position.x,"y":ESTANTE.position.y,
			"bloqueia":[[0,0],[1,0],[2,0],[3,0]]})
	return _casa_maior

## Dados da sala por id: "casa" = interior original; outros ids vem de `salas` (MM12-1).
func sala_dados(loc: String) -> Dictionary:
	if loc=="beneficiamento": return preload("res://scripts/sim/obras_prop.gd").SALA
	if loc=="aviario": return preload("res://scripts/sim/primeiros_oficios.gd").SALA
	if loc == "casa":
		return _com_despensa() if ala_despensa() else interior
	return salas.get(loc, {})

func eh_sala(loc: String) -> bool:
	return loc in ["casa","aviario","beneficiamento"] or salas.has(loc)

## MM15-I: ligação porta/sala derivada dos gatilhos reais. O envelope projetado
## de colisão NÃO é a planta física. Ainda não habilita recorte de cobertura.
func portal_sala(loc: String) -> Dictionary:
	var sd: Dictionary = sala_dados(loc)
	if sd.is_empty() or not (sd.has("fora") or bool(sd.get("fora_dinamico", false))) or not sd.has("spawn") or not sd.has("saida"):
		return {}
	var tipo: String = "entrar_casa" if loc == "casa" else "sala:" + loc
	if loc=="aviario": tipo="galinheiro"
	if loc=="beneficiamento": tipo="beneficio"
	var portas: Array[Vector2i] = []
	var edificio: Dictionary = {}
	for o in objects:
		if not ativo(String(o.id)):                  # salas de obras: so o edificio erguido (cond ativa) forma o portal
			continue
		for g in o.get("gatilhos", []):
			if String(g.tipo) != tipo:
				continue
			if not edificio.is_empty() and String(edificio.id) != String(o.id):
				return {}
			edificio = o
			var c := Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy))
			if c in portas or bloqueada(c):
				return {}
			portas.append(c)
	var saidas: Array[Vector2i] = []
	for a in sd.saida:
		var c := Vector2i(int(a[0]), int(a[1]))
		if c in saidas or sala_bloqueada(c, loc):
			return {}
		saidas.append(c)
	if edificio.is_empty() or not _faixa_soleira(portas) or not _faixa_soleira(saidas):
		return {}
	var entrada := Vector2i(int(sd.spawn[0]), int(sd.spawn[1]))
	var retorno := Vector2i(portas[0].x, portas[0].y + 1) if bool(sd.get("fora_dinamico", false)) else Vector2i(int(sd.fora[0]), int(sd.fora[1]))
	if sala_bloqueada(entrada, loc) or entrada in saidas or bloqueada(retorno) or not gatilho(retorno).is_empty():
		return {}
	# Uma planta pode ter portas livres e mesmo assim não possuir passagem.
	# Valida a conexão de cada soleira com o piso de chegada.
	if not _saidas_alcancaveis(loc, entrada, saidas):
		return {}
	var ancora_externa: Vector2 = _centro_soleira(portas)
	var ancora_interna: Vector2 = _centro_soleira(saidas)
	var origem: Vector2 = ancora_externa - ancora_interna
	var minimo: Vector2i = portas[0]
	var maximo: Vector2i = portas[0]
	var celulas: Array[Vector2i] = portas.duplicate()
	for b in edificio.get("bloqueia", []):
		celulas.append(Vector2i(int(edificio.x) + int(b[0]), int(edificio.y) + int(b[1])))
	for c in celulas:
		minimo.x = mini(minimo.x, c.x)
		minimo.y = mini(minimo.y, c.y)
		maximo.x = maxi(maximo.x, c.x)
		maximo.y = maxi(maximo.y, c.y)
	var envelope := Rect2i(minimo * Defs.TILE, (maximo - minimo + Vector2i.ONE) * Defs.TILE)
	var projecao := Rect2i(Vector2i(origem), Vector2i(int(sd.w), int(sd.h)) * Defs.TILE)
	var pendencias: Array[String] = []
	if portas.size() != saidas.size():
		pendencias.append("largura_soleira")
	if posmod(int(origem.x), Defs.TILE) != 0 or posmod(int(origem.y), Defs.TILE) != 0:
		pendencias.append("grade_desalinhada")
	if not envelope.encloses(projecao):
		pendencias.append("sala_excede_envelope")
	return {"id": loc, "obj": String(edificio.id), "portas": portas, "saidas": saidas,
		"entrada": entrada, "retorno": retorno, "ancora_externa": ancora_externa,
		"ancora_interna": ancora_interna, "origem": origem, "envelope": envelope,
		"projecao": projecao, "pendencias": pendencias}

func _saidas_alcancaveis(loc: String, entrada: Vector2i, saidas: Array[Vector2i]) -> bool:
	var vistos: Dictionary = {entrada: true}
	var fila: Array[Vector2i] = [entrada]
	var faltam: int = saidas.size()
	var i: int = 0
	while i < fila.size():
		var atual: Vector2i = fila[i]
		i += 1
		if atual in saidas:
			faltam -= 1
			if faltam == 0:
				return true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var prox: Vector2i = atual + d
			if vistos.has(prox) or sala_bloqueada(prox, loc):
				continue
			vistos[prox] = true
			fila.append(prox)
	return false

static func _faixa_soleira(celulas: Array[Vector2i]) -> bool:
	if celulas.is_empty():
		return false
	var y: int = celulas[0].y
	var x0: int = celulas[0].x
	var x1: int = x0
	for c in celulas:
		if c.y != y:
			return false
		x0 = mini(x0, c.x)
		x1 = maxi(x1, c.x)
	return x1 - x0 + 1 == celulas.size()

static func _centro_soleira(celulas: Array[Vector2i]) -> Vector2:
	var soma := Vector2.ZERO
	for c in celulas:
		soma += Vector2(c) * Defs.TILE + Vector2(Defs.TILE * 0.5, Defs.TILE)
	return soma / float(celulas.size())

## Transformações inversas em pixels nativos. Nenhuma escala ou novo campo no save.
static func portal_para_mundo(portal: Dictionary, pos_local: Vector2) -> Vector2:
	return pos_local + Vector2(portal.origem)

static func portal_para_sala(portal: Dictionary, pos_mundo: Vector2) -> Vector2:
	return pos_mundo - Vector2(portal.origem)

## MM15-P: só um projeto explicitamente habilitado e alinhado pode usar a
## travessia contínua. Salas legadas permanecem com seu comportamento atual.
func portal_continuo(loc: String) -> Dictionary:
	var sd: Dictionary = sala_dados(loc)
	if not bool(sd.get("continua", false)):
		return {}
	var p: Dictionary = portal_sala(loc)
	if p.is_empty() or not p.pendencias.is_empty():
		return {}
	var deslocamento := Vector2i(Vector2(p.origem) / float(Defs.TILE))
	for c in p.saidas:
		if c.y != int(sd.h) - 1 or not (c + deslocamento in p.portas):
			return {}
		var frente: Vector2i = c + deslocamento + Vector2i.DOWN
		if bloqueada(frente) or not gatilho(frente).is_empty():
			return {}
	return p

## O único vizinho exterior permitido ao pé que atravessa a soleira sul.
func exterior_da_soleira(loc: String, c: Vector2i) -> Vector2i:
	var sd: Dictionary = sala_dados(loc)
	if sd.is_empty() or c.y != int(sd.h) or not sala_saida(c + Vector2i.UP, loc):
		return Vector2i(-1, -1)
	var p: Dictionary = portal_continuo(loc)
	if p.is_empty():
		return Vector2i(-1, -1)
	return c + Vector2i(Vector2(p.origem) / float(Defs.TILE))

## Sala interior: terreno 'f' = piso livre, '#' parede, objetos com bloqueio próprio.
func entrada_servico(loc: String, de: Vector2i, para: Vector2i) -> bool:
	var estrutura: Dictionary = sala_dados(loc).get("estrutura",{})
	for p in estrutura.get("portas_internas",[]):
		if p.acesso == "servico" and de == Vector2i(p.frente[0],p.frente[1]):
			for xy in p.cells:
				if para == Vector2i(xy[0],xy[1]):
					return true
	return false

func sala_bloqueada(c: Vector2i, loc: String = "casa") -> bool:
	var sd: Dictionary = sala_dados(loc)
	if sd.is_empty():
		return true
	var iw: int = int(sd.w)
	var ih: int = int(sd.h)
	if c.x < 0 or c.y < 0 or c.x >= iw or c.y >= ih:
		return true
	if String(sd.rows[c.y]).substr(c.x, 1) == "#":
		return true
	for o in sd.objetos:
		for b in o.bloqueia:
			if Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1])) == c:
				return true
	return false

func sala_saida(c: Vector2i, loc: String = "casa") -> bool:
	for q in sala_dados(loc).get("saida", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## Gatilho funcional dentro da sala (`gatilhos`: [{cells, tipo}]): "estufa" (canteiros), "silo" (cocho de racao). "" = nenhum.
func sala_gatilho(c: Vector2i, loc: String) -> String:
	for g in sala_dados(loc).get("gatilhos", []):
		for q in g.cells:
			if Vector2i(int(q[0]), int(q[1])) == c:
				return String(g.tipo)
	return ""

## Balcao de atendimento (catalogo) da sala: celulas bloqueadas que o jogador interage de frente.
func sala_balcao(c: Vector2i, loc: String) -> bool:
	for q in sala_dados(loc).get("balcao", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## Celulas do balcao diante da atendente: interagir ali e conversar com ela (o resto do balcao abre o catalogo).
func sala_encomendas(c: Vector2i, loc: String) -> bool:
	for q in sala_dados(loc).get("encomendas", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

func sala_conversar(c: Vector2i, loc: String) -> bool:
	for q in sala_dados(loc).get("conversar", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## Micro-historia da sala (MM12-ID): objetos com `leituras` [{cells, texto}] mostram um texto curto ao serem observados de frente. "" = nada a ler.
func sala_leitura(c: Vector2i, loc: String) -> String:
	for l in sala_dados(loc).get("leituras", []):
		for q in l.cells:
			if Vector2i(int(q[0]), int(q[1])) == c:
				return String(l.texto)
	return ""

## Horario de funcionamento (minutos do dia): sem `abre` a sala esta sempre aberta.
func sala_aberta(loc: String, minuto: float) -> bool:
	var sd: Dictionary = sala_dados(loc)
	return minuto >= float(sd.get("abre", 0)) and minuto < float(sd.get("fecha", 100000))

func sala_cama(c: Vector2i) -> bool:
	for q in interior.cama:
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

func sala_fogao(c: Vector2i) -> bool:
	for q in interior.get("fogao", []):
		if Vector2i(int(q[0]), int(q[1])) == c:
			return true
	return false

## A caixa de pedra existente na sala serve de despensa nesta fatia.
## Derivar a interação da pegada do móvel, sem duplicar coordenadas.
func sala_despensa(c: Vector2i) -> bool:
	if ESTANTE.has_point(c) and ala_despensa():
		return true
	for o in interior.get("objetos", []):
		if String(o.get("id", "")) != "caixa_pedra":
			continue
		for b in o.get("bloqueia", []):
			if Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1])) == c:
				return true
	return false

## Flor silvestre (objeto decorativo colhivel) na celula, ou "".
func flor_em(c: Vector2i) -> String:
	if _flores.is_empty():
		for o in objects:
			if String(o.tipo) in ["flor", "flor2", "girassol"]:
				_flores[Vector2i(int(o.x), int(o.y))] = String(o.id)
	return String(_flores.get(c, ""))
var _flores: Dictionary = {}

## Arvore frutifera (tipo "pomar") cujo TRONCO esta na celula: devolve o id ou "". O tronco bloqueia; colhe-se de frente.
func fruta_em(c: Vector2i) -> String:
	if _frutas.is_empty():
		for o in objects:
			if String(o.tipo) == "pomar":
				_frutas[Vector2i(int(o.x), int(o.y))] = String(o.id)
	return String(_frutas.get(c, ""))
var _frutas: Dictionary = {}

## Recurso de coleta do objeto ({item, qtd, rebrota}) ou {}: pedras soltas e galhadas (MM17-H1).
func recurso_de(id: String) -> Dictionary:
	if _recursos.is_empty():
		for o in objects:
			if o.has("recurso"):
				_recursos[String(o.id)] = o.recurso
	return _recursos.get(id, {})
var _recursos: Dictionary = {}

## H1: recurso que exige ferramenta ocupando a celula (pegada ou origem, mesmo sem colisao como o capim): id do objeto ou "".
func recurso_ferramenta_em(c: Vector2i) -> String:
	if _rec_cel.is_empty():
		for o in objects:
			if o.has("recurso") and String(o.recurso.get("ferramenta", "")) != "":
				_rec_cel[Vector2i(int(o.x), int(o.y))] = String(o.id)
				for b in o.get("bloqueia", []):
					_rec_cel[Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1]))] = String(o.id)
	var id: String = String(_rec_cel.get(c, ""))
	return id if id != "" and ativo(id) else ""
var _rec_cel: Dictionary = {}
