extends RefCounted
const Divisoria = preload("res://scripts/sim/divisoria.gd")
## Simulação pura da fazenda (sem cena): estado, movimento por colisão em grade, ferramentas, cultivo, tempo, sono, galinheiro, remessa, salvamento.
## Tudo que o jogador faz passa por aqui, então é testável em headless (positivo e negativo).
const Capitulos = preload("res://scripts/sim/capitulos_origem.gd")
const Caderno = preload("res://scripts/sim/caderno.gd")
const Tinturaria = preload("res://scripts/sim/tinturaria.gd")
const PistasIlha = preload("res://scripts/sim/pistas_ilha.gd")
const Natureza=preload("res://scripts/sim/rotas_natureza.gd")
const Broa=preload("res://scripts/sim/broa.gd")
const RedesTeo=preload("res://scripts/sim/pescadores.gd")
const Fibras=preload("res://scripts/sim/fibras.gd")
var bako:=preload("res://scripts/sim/kanto.gd").new(152.0,200.0)
var kanto:=preload("res://scripts/sim/kanto.gd").new()
const Oficio = preload("res://scripts/sim/oficio_flores.gd")
const Florada = preload("res://scripts/sim/florada.gd")
const Restinga = preload("res://scripts/sim/restinga.gd")
const Tramas = preload("res://scripts/sim/tramas.gd")
const Quadra = preload("res://scripts/sim/quadra.gd")
const Encontros = preload("res://scripts/sim/encontros.gd")
const Bercario = preload("res://scripts/sim/bercario.gd")
const Mesa = preload("res://scripts/sim/mesa_praca.gd")
const Vale = preload("res://scripts/sim/vale_sul.gd")
const Mutirao = preload("res://scripts/sim/mutirao.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Receitas = preload("res://scripts/sim/receitas.gd")
const EstoqueTx = preload("res://scripts/sim/estoque_tx.gd")
const Profissoes = preload("res://scripts/sim/profissoes.gd")
const Correio = preload("res://scripts/sim/correio.gd")
const Primeiros = preload("res://scripts/sim/primeiros_oficios.gd")
const PedidosCatalogo = preload("res://scripts/sim/pedidos_catalogo.gd")
const EstoquesLojas = preload("res://scripts/sim/estoques_lojas.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const ManejoSolo = preload("res://scripts/sim/manejo_solo.gd")
const Irrigacao = preload("res://scripts/sim/irrigacao.gd")
const Aves = preload("res://scripts/sim/aves.gd")
const Bando = preload("res://scripts/sim/chicken_flock.gd")
const RotinaAnimais = preload("res://scripts/sim/rotina_animais.gd")
const Gado = preload("res://scripts/sim/gado.gd")
const Lar = preload("res://scripts/sim/lar.gd")
const Hortas = preload("res://scripts/sim/hortas_vila.gd")
const Circuitos = preload("res://scripts/sim/circuitos.gd")
const Pastagem = preload("res://scripts/sim/pastagem.gd")
var _pasto_espera: float = 0.0
const Casa = preload("res://scripts/sim/convivencia.gd")
const Campo = preload("res://scripts/sim/campo_ria.gd")
const Topicos = preload("res://scripts/sim/topicos_vila.gd")
const MemoriasLugar = preload("res://scripts/sim/memorias_lugar.gd")
const Vigia=preload("res://scripts/sim/costa_viva.gd")
const PontaCosta = preload("res://scripts/sim/ponta_costa.gd")
const Cooperativa = preload("res://scripts/sim/cooperativa_vila.gd")
const Janela = preload("res://scripts/sim/janela.gd")
const MemoriaPresentes = preload("res://scripts/sim/memoria_presentes.gd")
const Voltas = preload("res://scripts/sim/voltas_estacao.gd")
const Compostagem = preload("res://scripts/sim/compostagem.gd")
const Layout = preload("res://scripts/sim/layout.gd")
const SalaSave = preload("res://scripts/sim/sala_save.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Aparencia = preload("res://scripts/world/aparencia.gd")
const Avatares = preload("res://scripts/sim/avatares.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
const LagoaPeixes = preload("res://scripts/sim/lagoa_peixes.gd")

var lay: Object
var guia = preload("res://scripts/sim/guia_mundo.gd").new()
var day: int = 1
var minute: float = float(Defs.DAY_START_MIN)
var gold: int = 100
var energy: int = Defs.ENERGY_MAX
var water: int = Defs.CAN_CAPACITY
var tool_idx: int = 0
var selecionados: Dictionary = {}  # compartimento -> cultura -> grau -> quantidade
var inv: Dictionary = {"semente_nabo": 12, "nabo": 0, "ovo": 0, "racao": 6}
var soil: Dictionary = {}                 # Vector2i -> {"lavrado":bool,"molhado":bool,"cultura":String,"idade":int}
var remessa: Dictionary = {}              # item -> quantidade (vendida ao dormir)
var despensa: Dictionary = {}             # estoque da casa, separado da mochila e da remessa
var composto: Dictionary = Compostagem.novo()
var irrigacao: Dictionary = Irrigacao.novo()
var ovos_prontos: int = 0
var galinhas: int = 2
var aves: Array = Aves.ajustar([], 2)
var bando: RefCounted
var rebanho: RefCounted                    # Fauna ambiente fora do save. Do gado próprio, só a baia já alcançada.
var loc: String = "fazenda"               # fazenda | casa
var pos: Vector2 = Vector2.ZERO          # px do PÉ do jogador (centro da base), no espaço da localização atual
var facing: String = "baixo"
var log: Array = []                       # eventos recentes ("lavrou", "plantou"...) para feedback e testes
var dormiu_tarde: bool = false
var alimentadas: int = 2                   # galinhas alimentadas hoje (so as alimentadas botam ovo na noite); comeca alimentadas no dia 1
var vagas_galinheiro: int = Defs.VAGAS_GALINHEIRO_BASE
var entregas: Dictionary = {}              # item -> qtd comprada no catalogo, chega na manha seguinte
var clima: String = "sol"
var clima_forcado: String = ""               # gancho de teste (nao salvo): fixa o clima para isolar ciclos agricolas
var ultima_entrega: Dictionary = {}           # o que chegou na manha atual (feedback)
var xp: Dictionary = {"agricultura": 0, "pesca": 0, "coleta": 0, "culinaria": 0}
var profissoes: Dictionary = {}
var flores_colhidas: Dictionary = {}       # id da flor -> dia da colheita (rebrota em FLOR_REBROTA_DIAS; nao ha flores no inverno)
var felicidade: int = 5                    # humor do bando 0..10: sobe com todas alimentadas, cai com fome; >=8 rende ovos extras
var chocando: Array = []                   # dias restantes de cada ovo no ninho
var pintos: Array = []                     # noites de crescimento; vira galinha em DIAS_PINTO
var pintos_alimentados: int = 0             # porções de ração dadas às crias hoje
var pescas: int = 0                        # lancamentos de linha (semente do sorteio determinista)
var habitats: Dictionary = {}
var _origem_linha := "lagoa"
# 0 fora do baixio, dia do lançamento pendente, -1 após resolver.
var _lance_mares:=0
var _pesca_seed: int = 0
var pescas_hoje: int = 0                   # lancamentos hoje: a lagoa tem peixes limitados (ecologia), repoe ao dormir
var cenas_vistas: Array = []               # MM17-H1-C5: ids das cutscenes ja exibidas/puladas (uma vez por jogo)
var lagoa_estoque: Dictionary = {}         # MM17-H1: estoque finito por especie (LagoaPeixes); vazio = cheio (saves antigos)
var vizinhos: RefCounted
var prog: RefCounted = Progresso.new()    # estatisticas, missoes, melhorias, marcos de historia
var avatar: String = Avatares.PADRAO
var nome: String = "Fazendeira"
var roupa: int = 0                         # indice da paleta de roupa da protagonista (criacao de personagem; ver world/aparencia.gd)
var fazenda: String = "Minha Fazenda"
var carreira: Dictionary = {}              # vazio = comportamento legado; definido somente ao criar/carregar
var inicio: String = "classico"             # MM16-E: abertura da carreira (Defs.INICIOS); saves antigos nao tem o campo e valem "classico"
var compras_lojas: Dictionary = {}          # lotes de materiais comprados hoje, fornecedor compartilhado
var mercado: Dictionary = {}               # MM17 (so carreiras novas, save v11): item -> unidades vendidas recentes (saturacao); decai pela metade a cada noite
var obras: Dictionary = {}                 # MM17-H1 (save v12): id do projeto -> {estado, lote, pedido, pronta}; ver obras_prop.gd
var recursos_colhidos: Dictionary = {}     # MM17-H1 (save v12): id do recurso de coleta (pedra, galhada) -> dia da coleta
var estufa: Array = []                      # MM17-H1 (save v12): vasos da Estufa de mudas [{c, pronto}]
var beneficio: Array = []                  # MM17-H1 (save v12): fila da Casa de Beneficiamento [{r, pronto}]
var previa_obra: Dictionary = {}           # MM17-H1: {arte, x, y, ox} da obra em previa (so visual; nada vai ao save)
var gado: Array = []                       # MM17-H1: zebus leiteiros do celeiro (so entra no save quando existe; eleva a versao para 12)
var silo: int = 0                          # MM17-H1 (save v12): racao no silo do celeiro (alimenta o bando todas as manhas)
var perdas_estacao: int = 0                # culturas perdidas na virada de estacao mais recente (feedback)

func _init(layout: Object = null) -> void:
	lay = layout if layout != null else Layout.carregar()
	lay.cond_fn = Callable(self, "_cond_layout")
	pos = _centro(lay.spawn)
	clima = clima_do_dia(day)
	vizinhos = Moradores.new(lay)
	_reconstruir_bando()

## A pesca so abre depois que o Teo entrega a vara (carreiras novas); partidas legadas sempre tem a vara.
func pesca_liberada() -> bool:
	return carreira.is_empty() or int(prog.stats.get("vara_entregue", 0)) > 0

## MM16-E | Nova carreira com abertura escolhida. NUNCA usada ao carregar save: o save traz tudo (ouro, estoque, aves) e o campo `inicio`.
static func nova_carreira(id: String, layout: Object = null) -> RefCounted:
	var s: RefCounted = load("res://scripts/sim/farm_sim.gd").new(layout)
	s.aplicar_inicio(id)
	return s

## A abertura MM16-E permanece a base. O perfil modifica apenas a nova
## instancia; nunca reconfigura uma partida em andamento.
static func nova_carreira_configurada(cfg: Dictionary, layout: Object = null) -> RefCounted:
	if not Perfis.valido(cfg):
		return null
	var s: RefCounted = nova_carreira(Defs.INICIO_NOVA_CARREIRA, layout)
	var recursos: Dictionary = Perfis.inicio(cfg)
	s.carreira = cfg.duplicate(true)
	s.gold = int(recursos.ouro)
	s.inv = recursos.inv.duplicate(true)
	if not Perfis.introducao(cfg):
		s.prog.historia_vista.append("intro")
	return s

func minutos_por_segundo() -> float:
	return Defs.MIN_PER_SECOND if carreira.is_empty() else Perfis.minutos_por_segundo(carreira)

func historia_guiada() -> bool:
	return carreira.is_empty() or Perfis.historia_guiada(carreira)

func _energia_perfil(base: int) -> int:
	return base if carreira.is_empty() else Perfis.custo_energia(carreira, base)

func custo_pesca() -> int:
	return _energia_perfil(Defs.PESCA_CUSTO)

func aplicar_inicio(id: String) -> bool:
	if not carreira.is_empty() or not Defs.INICIOS.has(id):
		return false
	var p: Dictionary = Defs.INICIOS[id]
	inicio = id
	gold = int(p.ouro)
	inv = {"semente_nabo": int(p.sementes), "nabo": 0, "ovo": 0, "racao": int(p.racao)}
	galinhas = int(p.galinhas)
	aves = Aves.ajustar([], galinhas)
	alimentadas = galinhas
	_reconstruir_bando()
	return true

## Objetos condicionais do layout (MM11): o reservatorio so existe depois de comprar a rede de gotejo.
func _cond_layout(c: String) -> bool:
	if c == "ala_despensa":
		return prog.nivel_mel("casa") >= 3
	if c.begins_with("margem:"):
		return Vale.maduro(prog.stats,day,c.trim_prefix("margem:"))
	if c == "irrigacao":
		return prog.nivel_mel("irrigacao") > 0
	if c == "ampliacao_pendente":
		return int(entregas.get("ampliacao", 0)) == 0   # M04 adendo 2: reserva de toras do Bento, ate a ampliacao do galinheiro ser entregue
	if c.begins_with("recurso:"):
		return recurso_disponivel(c.substr(8))
	return ObrasProp.cond(obras, c)

## Recurso de coleta (pedra solta, galhada): some ao ser colhido; `rebrota` > 0 dias o devolve (galhada); 0 = removido para sempre (pedra).
func recurso_disponivel(id: String) -> bool:
	if id.begins_with(Pastagem.PREFIXO) and not Pastagem.liberada(self):
		return false
	if not recursos_colhidos.has(id):
		return true
	var reb: int = int(lay.recurso_de(id).get("rebrota", 0))
	return reb > 0 and day - int(recursos_colhidos[id]) >= reb

## Aparencia do reservatorio fisico: derivada de irrigacao.agua (save v9), sem campo novo.
func estado_reservatorio() -> String:
	return "cheio" if int(irrigacao.agua) > 0 else "vazio"

func _reconstruir_bando() -> void:
	rebanho = preload("res://scripts/sim/rebanho.gd").new(lay, 2, _ocupadas_humanos_exterior())
	bando = Bando.new(lay)
	bando.sync(galinhas, _ocupadas_humanos_exterior() + _ocupadas_zebus())
	_sincroniza_gado()

func correspondencias() -> Array:
	return Correio.listar(prog.stats)

func cartas_novas() -> int:
	return Correio.nao_lidas(prog.stats)

func ler_carta(id: String) -> Dictionary:
	return Correio.ler(self,id)

## Toda mudanca relevante passa por aqui: entra no log (feedback), conta nas estatisticas e avalia missoes (que tambem entram no log como "missao:<id>").
func _ev(e: String) -> void:
	log.append(e)
	prog.contar(e)
	Topicos.registrar(prog.stats,e,day)
	for id in prog.avaliar(self):
		log.append("missao:" + id)
		_historia_da_missao(id)

## MM17: cena ligada ao objetivo ("hist_<id>") so em carreiras novas no modo Historia; Vida livre e saves antigos nunca recebem texto obrigatorio. Uma vez por marco.
func _historia_da_missao(id: String) -> void:
	var chave: String = "hist_" + id
	if carreira.is_empty() or not Perfis.historia_guiada(carreira) or not Progresso.HISTORIAS.has(chave) or chave in prog.historia_vista:
		return
	if prog.enfileirar_historia(chave):
		log.append("evento:" + chave)
		# Quem explorou a vila antes de entrar em casa reconhece a pista
		# só depois de encontrar o desenho ou o livro na gaveta.
		if id == "chegada" and Progresso.Origens.descobriu(self):
			prog.enfileirar_historia("lembranca_origem")

static func _centro(c: Vector2i) -> Vector2:
	return Vector2(c.x * Defs.TILE + Defs.TILE * 0.5, c.y * Defs.TILE + Defs.TILE - 2)

static func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(int(floorf(p.x / Defs.TILE)), int(floorf((p.y - 1.0) / Defs.TILE)))

func tool_name() -> String:
	return Defs.TOOLS[tool_idx]

func next_tool() -> void:
	tool_idx = (tool_idx + 1) % Defs.TOOLS.size()

# ---------------------------------------------------------------- movimento
func _bloqueada_fixa(c: Vector2i, pe: Rect2 = Rect2()) -> bool:
	if loc == "fazenda":
		return lay.bloqueada(c, pe)
	if not lay.sala_bloqueada(c, loc):
		return false
	var fora: Vector2i = lay.exterior_da_soleira(loc, c)
	return fora.x < 0 or _bloqueada_exterior(fora)

func _corpos_exteriores() -> Array:
	var corpos: Array = []
	for id in vizinhos.estado.keys():
		if vizinhos.presente(id):
			corpos.append(Pegada.humano(Vector2(vizinhos.estado[id].pos)))
	if bando != null:
		for a in bando.birds:
			if a.abrigada:
				continue
			corpos.append(Pegada.ave(Vector2(a.pos)))
	if rebanho != null:
		for a in rebanho.animais + rebanho.donos:
			if bool(a.get("ativo", true)):
				corpos.append(Pegada.zebu(Vector2(a.pos)))
	return corpos

func _corpos_locais() -> Array:
	if loc=="trancado": return [Pegada.humano(bako.pos)]
	if loc=="tinturaria": return [Pegada.humano(kanto.pos)]
	if loc == "fazenda":
		return _corpos_exteriores()
	var r: Dictionary = vizinhos.residente(loc)
	return [] if r.is_empty() else [Pegada.humano(Vector2(r.pos))]

## Grade conservadora para planejar rotas. Movimento usa interseção das pegadas.
func bloqueada(c: Vector2i) -> bool:
	if _bloqueada_fixa(c):
		return true
	for r in _corpos_locais():
		if Pegada.toca_celula(r, c):
			return true
	return false

func _bloqueada_exterior(c: Vector2i) -> bool:
	if lay.bloqueada(c):
		return true
	for r in _corpos_exteriores():
		if Pegada.toca_celula(r, c):
			return true
	return false

func _celulas_do_pe() -> Array:
	return Pegada.celulas(Pegada.humano(pos))

func _ocupadas_humanos_exterior() -> Array:
	var out: Array = _celulas_do_pe() if loc == "fazenda" else []
	for id in vizinhos.estado.keys():
		if vizinhos.presente(id):
			out.append_array(Pegada.celulas(Pegada.humano(Vector2(vizinhos.estado[id].pos))))
	return out

func _ocupadas_aves() -> Array:
	var out: Array = []
	if bando != null:
		for a in bando.birds:
			if a.abrigada:
				continue
			out.append_array(Pegada.celulas(Pegada.ave(Vector2(a.pos))))
	return out

func _ocupadas_zebus() -> Array:
	var out: Array = []
	if rebanho != null:
		for a in rebanho.animais + rebanho.donos:
			if bool(a.get("ativo", true)):
				out.append_array(Pegada.celulas(Pegada.zebu(Vector2(a.pos))))
	return out

## A sola ocupa 10×5 px acima de pos. O contorno físico do tronco pode ser mais estreito que a célula.
## H1: uma obra que termina cria solidos novos; se o jogador estiver dentro da nova pegada (ex.: desmaiou ao ar livre ao lado do canteiro),
## ele vai para a celula livre mais proxima (busca em aneis crescentes). Nunca teletransporta quem ja esta em pe livre.
func _garantir_pe_livre() -> void:
	if loc != "fazenda" or _pe_livre(pos):
		return
	var c0: Vector2i = celula()
	for r in range(1, 12):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var c: Vector2i = c0 + Vector2i(dx, dy)
				if not bloqueada(c) and _pe_livre(_centro(c)):
					pos = _centro(c)
					log.append("pe_realocado")
					return

func _pe_livre(p: Vector2, corpos: Variant = null) -> bool:
	if not p.is_finite():
		return false
	var corpo: Rect2 = Pegada.humano(p)
	for c in Pegada.celulas(corpo):
		if _bloqueada_fixa(c, corpo):
			return false
	for r in (_corpos_locais() if corpos == null else corpos):
		if corpo.intersects(r):
			return false
	return true

## Passos de no máximo 1 px por eixo impedem saltar uma célula bloqueada.
## Aproximação do contato evita sobras dependentes do FPS; eixo sem deslocamento
## não conta como caminhada. Joystick parcial preserva sua intensidade.
func _mover_eixo(delta: Vector2, corpos: Variant = null) -> bool:
	if delta == Vector2.ZERO:
		return false
	var destino: Vector2 = pos + delta
	# Bloqueia a entrada do visitante. Saída de um save antigo e rotina de Lúcia continuam livres.
	if loc != "fazenda" and celula() != cell_of(destino) and lay.entrada_servico(loc,celula(),cell_of(destino)):
		return false
	if _pe_livre(destino, corpos):
		pos = destino
		return true
	var lo: float = 0.0
	var hi: float = 1.0
	for i in range(12):
		var meio: float = (lo + hi) * 0.5
		if _pe_livre(pos + delta * meio, corpos):
			lo = meio
		else:
			hi = meio
	if delta.length() * lo < 0.001:
		return false
	pos += delta * lo
	return true

## Só no contato frontal com a quina. O deslocamento lateral gasta o
## subpasso bloqueado, com a mesma pegada e a mesma lista de obstáculos.
func _alinhar_vao(dy:float, corpos:Array) -> bool:
	if loc!="fazenda" or dy==0: return false
	var c:=celula()
	var rumo:=Vector2i.UP if dy<0 else Vector2i.DOWN
	var entrada:=c+rumo
	var escada:bool=dy<0 and lay.gatilho(entrada).get("tipo")=="entrar_casa"
	var cerca:bool=entrada.y==18 and entrada.x in [19,20] and not lay.bloqueada(entrada)
	var ponte:bool=c.x in [24,37] and c.y in [51,53,56,57] and lay.terreno(entrada)=="p" \
		and lay.terreno(entrada+Vector2i.LEFT)=="w" and lay.terreno(entrada+Vector2i.RIGHT)=="w"
	if not (escada or cerca or ponte): return false
	var dx:=_centro(c).x-pos.x
	if absf(dx)<=3.0: return false
	return _mover_eixo(Vector2(signf(dx)*minf(absf(dx),absf(dy)),0),corpos)

func mover(dir: Vector2, dt: float, vel: float = 70.0) -> bool:
	if not dir.is_finite() or not is_finite(dt) or not is_finite(vel) or dir == Vector2.ZERO or dt <= 0.0 or vel <= 0.0:
		return false
	if absf(dir.x) > absf(dir.y):
		facing = "dir" if dir.x > 0 else "esq"
	else:
		facing = "baixo" if dir.y > 0 else "cima"
	# Após uma pausa longa, não compensar o tempo perdido com um salto.
	var passo: Vector2 = dir.limit_length(1.0) * minf(vel, 256.0) * minf(dt, 0.25)
	var n: int = maxi(1, ceili(maxf(absf(passo.x), absf(passo.y))))
	var delta: Vector2 = passo / float(n)
	var movido: bool = false
	var local_inicial: String = loc
	# Os atores só avançam em tick_mundo. Reusar a fotografia durante
	# os subpassos deste comando, inclusive na busca binária de contato.
	var corpos := _corpos_locais()
	for i in range(n):
		var antes: Vector2 = pos
		var mx: bool = _mover_eixo(Vector2(delta.x, 0.0), corpos)
		var my: bool = _mover_eixo(Vector2(0.0, delta.y), corpos)
		if not mx and not my:
			if delta.x!=0 or not _alinhar_vao(delta.y,corpos): break
		_gatilhos_de_passo(antes)
		movido = movido or pos != antes or loc != local_inicial
		if loc != local_inicial:
			break
	return movido

func celula() -> Vector2i:
	return cell_of(pos)

func alvo() -> Vector2i:
	return celula() + Defs.DIRS[facing]

## Alcance compartilhado pela mira e pelo toque. A ação continua sujeita
## ao contexto no contato, inclusive gelo, falta de energia e ocupação.
func alvo_agricola(c: Vector2i) -> bool:
	if loc != "fazenda" or not Defs.DIRS.values().has(c - celula()):
		return false
	var ferramenta := tool_name()
	if ferramenta == "regador" and (lay.terreno(c) == "w" or lay.gatilho(c).get("servico", "") == "agua"):
		return true
	if lay.terreno(c) != "f":
		return false
	if ferramenta == "mao":
		return soil.has(c) and soil[c].cultura != ""
	return ferramenta in ["enxada", "sementes", "regador"]

## Espera acumulada na saída de um interior com a chegada ocupada: {retorno, espera, parado}; vazio quando não há espera.
var _saida_ocupada: Dictionary = {}
const ESPERA_SAIDA_ANIMAL_S := 4.0                     # depois disso, ave ou zebu parado na chegada volta ao próprio pasto (sem tocar no jogador)

var _ultimo_gatilho: Vector2i = Vector2i(-99, -99)    # celula do ultimo aviso de porta (evita repetir o aviso a cada passo)

## Coordenada física da entidade, mesmo quando a sala usa coordenadas locais.
## Nas salas legadas permanece local; o renderer futuro deve consultar o portal.
func pos_no_mundo() -> Vector2:
	var p: Dictionary = lay.portal_continuo(loc)
	return pos if p.is_empty() else Layout.portal_para_mundo(p, pos)

## Entrada contínua: mesma posição global antes/depois, nunca centralizar no spawn.
## Se a soleira interna está ocupada, desfaz só o subpasso e mantém o exterior.
func _entrar_continuo(id: String, portal: Dictionary, antes: Vector2) -> void:
	if pos.y >= antes.y:
		return
	var externa: Vector2 = pos
	loc = id
	pos = Layout.portal_para_sala(portal, externa)
	if not _pe_livre(pos):
		loc = "fazenda"
		pos = antes
		return
	vizinhos.preparar_residencia(loc, _celulas_do_pe())
	_ultimo_gatilho = Vector2i(-99, -99)
	_ev("entrou_" + id)

## Transição de mapas separados: reservar o destino pelo corpo real antes
## de emitir a troca de cena. Uma porta livre não garante chegada livre.
func _transicao_separada(destino: String, chegada: Vector2, antes: Vector2) -> bool:
	var origem: String = loc
	loc = destino
	pos = chegada
	if not _pe_livre(pos):
		loc = origem
		pos = antes
		return false
	return true

func _gatilhos_de_passo(antes: Vector2) -> void:
	var c: Vector2i = celula()
	if loc=="teo" and c==Vector2i(1,3) and pos.y<antes.y:
		if _transicao_separada("remendos",_centro(Vector2i(7,8)),antes):
			facing="cima"
			_ev("entrou_remendos")
		return
	if loc=="remendos" and lay.sala_saida(c,loc):
		if _transicao_separada("teo",_centro(Vector2i(1,4)),antes):
			vizinhos.preparar_residencia(loc,_celulas_do_pe())
			facing="baixo"
			_ev("entrou_teo")
		return
	if loc == "fazenda":
		var g: Dictionary = lay.gatilho(c)
		var tipo: String = String(g.get("tipo", ""))
		if tipo=="beneficio" and pos.y<antes.y:
			var casa_ben:Dictionary=lay.portal_sala("beneficiamento")
			if not casa_ben.is_empty() and _transicao_separada("beneficiamento",_centro(casa_ben.entrada),antes):
				facing="cima"
				_ev("entrou_beneficiamento")
			return
		if tipo=="galinheiro" and pos.y<antes.y:
			var abrigo:Dictionary=lay.portal_sala("aviario")
			if not abrigo.is_empty() and _transicao_separada("aviario",_centro(abrigo.entrada),antes):
				facing="cima"
				_ev("entrou_aviario")
			return
		if tipo == "entrar_casa":
			var portal: Dictionary = lay.portal_sala("casa")
			if portal.is_empty():
				return
			var continuo: Dictionary = lay.portal_continuo("casa")
			if not continuo.is_empty():
				_entrar_continuo("casa", continuo, antes)
				return
			if not _transicao_separada("casa", _centro(portal.entrada), antes):
				return
			_ultimo_gatilho = Vector2i(-99, -99)
			facing = "cima"
			_ev("entrou_casa")
		elif tipo.begins_with("sala:"):
			var id: String = tipo.substr(5)
			if not lay.salas.has(id):
				return
			if not lay.sala_aberta(id, minute):
				if c != _ultimo_gatilho:
					_ultimo_gatilho = c
					_ev("aviso:%s fechada: abre às %dh" % [String(lay.salas[id].nome), int(int(lay.salas[id].abre) / 60)])
				return
			var portal: Dictionary = lay.portal_sala(id)
			if portal.is_empty():
				return
			var continuo: Dictionary = lay.portal_continuo(id)
			if not continuo.is_empty():
				_entrar_continuo(id, continuo, antes)
				return
			var spawn_sala: Vector2i = portal.entrada
			if not _transicao_separada(id, _centro(spawn_sala), antes):
				if c != _ultimo_gatilho:
					_ultimo_gatilho = c
					_ev("aviso:Aguarde a passagem do morador.")
				return
			_ultimo_gatilho = Vector2i(-99, -99)
			vizinhos.preparar_residencia(loc, _celulas_do_pe())
			facing = "cima"
			_ev("entrou_" + id)
		else:
			_ultimo_gatilho = Vector2i(-99, -99)
	else:
		var continuo: Dictionary = lay.portal_continuo(loc)
		if not continuo.is_empty():
			var fora: Vector2i = lay.exterior_da_soleira(loc, c)
			if fora.x >= 0 and pos.y > antes.y:
				var de: String = loc
				var externa: Vector2 = Layout.portal_para_mundo(continuo, pos)
				loc = "fazenda"
				pos = externa
				if not _pe_livre(pos):
					loc = de
					pos = antes
					return
				_ultimo_gatilho = Vector2i(-99, -99)
				_ev("saiu_" + de)
			return
		if lay.sala_saida(c, loc):
			var de: String = loc
			var portal: Dictionary = lay.portal_sala(de)
			if portal.is_empty():
				return
			if not _transicao_separada("fazenda", _centro(portal.retorno), antes):
				if c != _ultimo_gatilho:
					_ultimo_gatilho = c
					_ev("aviso:Aguarde a passagem: há alguém na saída.")  # M04: a porta ocupada nunca fica muda (contrato de portal_tests: o jogador espera dentro)
				# M04 (adendo): o jogador segue empurrando a porta; tick_mundo conta a espera e libera a chegada de animal fora do seu pasto.
				_saida_ocupada = {"retorno": portal.retorno, "espera": float(_saida_ocupada.get("espera", 0.0)), "parado": 0.0}
				return
			_saida_ocupada = {}
			_ultimo_gatilho = Vector2i(-99, -99)
			facing = "baixo"
			_ev("saiu_casa" if de == "casa" else "saiu_" + de)

# ---------------------------------------------------------------- tempo
func avancar_minutos(m: float) -> void:
	minute += m
	if minute >= float(Defs.DAY_END_MIN):
		dormir(true)

const NOME_MAX: int = 14
static var _re_nome: RegEx

## Nome valido: 1..NOME_MAX caracteres (letras de qualquer idioma, numeros, espaco, apostrofo, hifen), sem espacos nas pontas nem repetidos. Devolve o nome normalizado ou "".
static func nome_valido(t: String) -> String:
	if _re_nome == null:
		_re_nome = RegEx.create_from_string("^[\\p{L}0-9 '\\-]+$")
	var n: String = " ".join(t.strip_edges().split(" ", false))
	if n.length() < 1 or n.length() > NOME_MAX or _re_nome.search(n) == null:
		return ""
	return n

## M04 (adendo): quem espera dentro de um interior não fica preso por um animal fora do pasto.
## Morador sai sozinho pela rotina. Ave ou zebu na chegada, depois de ESPERA_SAIDA_ANIMAL_S, volta à célula livre mais próxima do
## próprio pasto. O jogador nunca é movido: continua dentro, em posição livre, e atravessa na célula exata da porta.
func _liberar_saida_ocupada(dt: float) -> void:
	if _saida_ocupada.is_empty():
		return
	if loc == "fazenda":
		_saida_ocupada = {}
		return
	_saida_ocupada.parado = float(_saida_ocupada.parado) + dt
	if float(_saida_ocupada.parado) > 1.0:        # parou de empurrar a porta
		_saida_ocupada = {}
		return
	_saida_ocupada.espera = float(_saida_ocupada.espera) + dt
	if float(_saida_ocupada.espera) < ESPERA_SAIDA_ANIMAL_S:
		return
	if _afastar_animais_da_chegada(Vector2i(_saida_ocupada.retorno)) > 0:
		_saida_ocupada.espera = 0.0
		_ev("aviso:A passagem liberou.")

## Devolve ao pasto os animais cujo corpo ocupa a chegada. Devolve quantos foram afastados.
func _afastar_animais_da_chegada(retorno: Vector2i) -> int:
	var alvo: Rect2 = Pegada.humano(_centro(retorno))
	var outros: Array = []
	for id in vizinhos.estado.keys():
		if vizinhos.presente(id):
			outros.append(Pegada.humano(Vector2(vizinhos.estado[id].pos)))
	var n := 0
	if bando != null:
		for a in bando.birds:
			if a.abrigada or not Pegada.ave(Vector2(a.pos)).intersects(alvo):
				continue
			var melhor: Vector2 = Vector2.ZERO
			var dmin: float = INF
			for c in bando.cells:
				var q: Vector2 = bando.centro(c)
				var d: float = q.distance_to(Vector2(a.pos))
				if d >= dmin or not bando.pe_livre(q) or Pegada.ave(q).intersects(alvo) or not bando.separado(q, int(a.id)):
					continue
				var livre := true
				for o in outros + _corpos_exteriores_sem_ave(int(a.id)):
					if Pegada.ave(q).intersects(o):
						livre = false
						break
				if livre:
					melhor = q
					dmin = d
			if dmin < INF:
				a.pos = melhor
				a.rota.clear()
				a.espera = 1.0
				a.estado = "parada"
				n += 1
	if rebanho != null:
		for a in rebanho.animais + rebanho.donos:
			if not bool(a.get("ativo", true)) or not Pegada.zebu(Vector2(a.pos)).intersects(alvo):
				continue
			var melhor_z: Vector2 = Vector2.ZERO
			var dz: float = INF
			for c in rebanho.cells.keys():
				var q: Vector2 = Vector2(Vector2i(c) * Defs.TILE) + Vector2(Defs.TILE / 2.0, Defs.TILE / 2.0)
				var d: float = q.distance_to(Vector2(a.pos))
				if d >= dz or not rebanho.pe_livre(q, bool(a.get("dono", false))) or Pegada.zebu(q).intersects(alvo):
					continue
				var livre_z := true
				for o in outros + _corpos_exteriores_sem_animal(String(a.id)):
					if Pegada.zebu(q).intersects(o):
						livre_z = false
						break
				if livre_z:
					melhor_z = q
					dz = d
			if dz < INF:
				a.pos = melhor_z
				n += 1
	return n

func _corpos_exteriores_sem_ave(id: int) -> Array:
	var out: Array = []
	for b in bando.birds:
		if not b.abrigada and int(b.id) != id:
			out.append(Pegada.ave(Vector2(b.pos)))
	if rebanho != null:
		for z in rebanho.animais + rebanho.donos:
			if bool(z.get("ativo", true)):
				out.append(Pegada.zebu(Vector2(z.pos)))
	return out

func _corpos_exteriores_sem_animal(id: String) -> Array:
	var out: Array = []
	for b in bando.birds:
		if not b.abrigada:
			out.append(Pegada.ave(Vector2(b.pos)))
	for z in rebanho.animais + rebanho.donos:
		if bool(z.get("ativo", true)) and String(z.id) != id:
			out.append(Pegada.zebu(Vector2(z.pos)))
	return out

## Avanca os moradores em tempo real (chamado pelo laco do jogo e pelos testes).
func tick_mundo(dt: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	dt = minf(dt, 0.25)
	_liberar_saida_ocupada(dt)
	if loc=="trancado":
		# Seleciona cestos de manhã. Concentra-se na aula ao meio-dia.
		bako.pausa_dir=4.0 if minute<660 or minute>=1020 else 0.9
		bako.pausa_esq=4.0 if minute>=660 and minute<1020 else 1.2
		bako.andar(pos,dt)
	if loc=="tinturaria": kanto.andar(pos,dt)
	var ocupado: Array = _celulas_do_pe() if loc == "fazenda" else []
	vizinhos.visita_oficio=prog.stats.has(Oficio.BANHO) and not prog.stats.has(Oficio.TELA)
	vizinhos.visita_mares=Mares.estado(self) in ["espera","premio","fim"]
	vizinhos.tick(dt, minute, clima, (day - 1) % 7, ocupado + _ocupadas_aves() + _ocupadas_zebus(), feira_evento(), day,
		Pegada.humano(pos) if loc == "fazenda" else Rect2())
	vizinhos.tick_residencias(dt, minute, loc, _celulas_do_pe() if loc != "fazenda" else [])
	var humanos: Array = _ocupadas_humanos_exterior()
	var evitar_aves: Array = humanos + _ocupadas_zebus()
	bando.sync(galinhas, evitar_aves)
	var corpos_aves: Array = []
	if loc == "fazenda":
		corpos_aves.append(Pegada.humano(pos))
	for id in vizinhos.estado.keys():
		if vizinhos.presente(id):
			corpos_aves.append(Pegada.humano(Vector2(vizinhos.estado[id].pos)))
	if rebanho != null:
		for animal in rebanho.animais + rebanho.donos:
			if bool(animal.get("ativo", true)):
				corpos_aves.append(Pegada.zebu(Vector2(animal.pos)))
	var pasto_ativo := Pastagem.ativa(self)
	bando.buscar_pasto(self,pasto_ativo)
	bando.tick(dt, minute, clima, [], estacao(), corpos_aves)
	if rebanho != null:
		_sincroniza_gado()
		rebanho.tick(dt, minute, pos if loc == "fazenda" else Vector2(-9999.0, -9999.0), humanos + _ocupadas_aves(), clima, estacao())
	if pasto_ativo:
		_pasto_espera+=dt
		if _pasto_espera>=0.5:
			_pasto_espera=0.0
			Pastagem.tick(self)
	else:
		_pasto_espera=0.0

# ---------------------------------------------------------------- perícias
func nivel(p: String) -> int:
	return Profissoes.nivel_xp(int(xp.get(p,0)))

func beneficio_profissional(efeito: String) -> int:
	return 0 if carreira.is_empty() else Profissoes.beneficio(profissoes,xp,efeito)

func opcoes_profissionais(p: String) -> Array:
	return Profissoes.opcoes(p)

func escolher_profissao(p: String, id: String) -> Dictionary:
	if carreira.is_empty():
		return {"ok":false,"motivo":"carreira_legada"}
	if Profissoes.entrada(p,id).is_empty():
		return {"ok":false,"motivo":"profissao_desconhecida"}
	if nivel(p) < Profissoes.NIVEL_ESCOLHA:
		return {"ok":false,"motivo":"nivel_insuficiente"}
	if profissoes.has(p):
		return {"ok":false,"motivo":"profissao_ja_escolhida"}
	profissoes[p] = id
	_ev("profissao_" + id)
	return {"ok":true}

func ganha_xp(p: String, q: int) -> bool:
	var antes: int = nivel(p)
	xp[p] = clampi(int(xp.get(p, 0)) + q,0,100000)
	if nivel(p) > antes:
		_ev("nivel_" + p)
		return true
	return false

## Custo de energia da ferramenta: agricultura reduz 1 a cada 3 niveis (nunca abaixo de 1 se a base for >= 1).
func capacidade_agua() -> int:
	return prog.capacidade_regador()

## H1: machado (toco de arvore ja caida), picareta (afloramento solto) e foice (capim que rebrota). Ferramenta errada so informa; nada e destruido nem atacado.
const ROTULO_RECURSO := {"toco": "Arrancar toco", "pedra_grande": "Quebrar afloramento", "capim_alto": "Ceifar capim"}
const NOME_FERRAMENTA := {"machado": "o machado", "picareta": "a picareta", "foice": "a foice"}
func _ctx_recurso_ferramenta(c: Vector2i) -> Dictionary:
	var oid: String = lay.recurso_ferramenta_em(c)
	if oid == "" or not recurso_disponivel(oid):
		return {}
	var rec: Dictionary = lay.recurso_de(oid)
	var need: String = String(rec.ferramenta)
	if tool_name() == need:
		var nome: String = String(Defs.ITENS[String(rec.item)].nome).to_lower()
		var ro: String = String(ROTULO_RECURSO.get(String(Defs.FERRAMENTAS_RECURSO.get(need, "")), "Colher"))
		return {"tipo": "coletar_recurso", "rotulo": "%s (+%s)" % [ro, nome], "ok": true, "recurso": oid, "ferramenta": need}
	if tool_name() == "mao" and lay.gatilho(c).is_empty():
		return {"tipo": "dica_ferramenta", "rotulo": "Precisa d%s" % String(NOME_FERRAMENTA.get(need, "uma ferramenta")), "ok": false, "ferramenta": need}
	return {}

func custo_energia(tipo: String) -> int:
	if tipo=="horta_regar":
		tipo="regar"
	if tipo == "coletar_recurso":
		var base_t: int = int(Defs.ENERGY_COST.get(tool_name(), 0)) if tool_name() in Defs.FERRAMENTAS_RECURSO else 1
		return _energia_perfil(maxi(1, base_t - nivel("coleta") / 3 - prog.reducao_ferramenta(tool_name())) if base_t > 1 else 1)
	var base: int = int(Defs.ENERGY_COST.get(tool_name(), 0)) if tipo in ["lavrar", "regar", "plantar"] else 0
	if base <= 1:
		return _energia_perfil(base)
	var red: int = nivel("agricultura") / 3 + (prog.reducao_enxada() if tool_name() == "enxada" else 0)
	return _energia_perfil(maxi(1, base - red))

func hora_texto() -> String:
	var t: int = int(minute) % (24 * 60)
	return "%02d:%02d" % [t / 60, (t % 60) / 10 * 10]

# ---------------------------------------------------------------- calendario e clima
func estacao(d: int = -1) -> int:
	var dd: int = day if d < 0 else d
	return ((dd - 1) / Defs.DIAS_ESTACAO) % 4

func dia_da_estacao(d: int = -1) -> int:
	var dd: int = day if d < 0 else d
	return ((dd - 1) % Defs.DIAS_ESTACAO) + 1

func ano(d: int = -1) -> int:
	var dd: int = day if d < 0 else d
	return (dd - 1) / (Defs.DIAS_ESTACAO * 4) + 1

func dia_semana(d: int = -1) -> String:
	var dd: int = day if d < 0 else d
	return Defs.SEMANA[(dd - 1) % 7]

func data_texto() -> String:
	return "%s %d" % [Defs.ESTACOES[estacao()], dia_da_estacao()]

## Clima deterministico por dia (sem estado a salvar, previsivel para a previsao de amanha). Dia 1 e sempre de sol.
static func clima_do_dia(d: int) -> String:
	if d <= 1:
		return "sol"
	var h: int = (d * 1103515245 + 12345) & 0x7fffffff
	h = (h ^ (h >> 13)) & 0x7fffffff
	h = (h * 1274126177) & 0x7fffffff
	var r: int = (h >> 4) % 100
	var est: int = ((d - 1) / Defs.DIAS_ESTACAO) % 4
	var acc: int = 0
	for i in range(Defs.CLIMAS.size()):
		acc += int(Defs.PESOS_CLIMA[est][i])
		if r < acc:
			return Defs.CLIMAS[i]
	return "sol"

func previsao() -> String:
	return clima_do_dia(day + 1)

## Planejamento: consultas puras, sem alterar RNG, inventario, relogio ou save.
func previsao_semana() -> Array[Dictionary]:
	var dias: Array[Dictionary] = []
	for i in range(1, 8):
		var d: int = day + i
		dias.append({"dia": d, "dia_estacao": dia_da_estacao(d), "estacao": estacao(d), "semana": dia_semana(d), "clima": clima_do_dia(d)})
	return dias

## Colheita mais cedo SEM adubo, com solo regado todas as noites.
## A cultura precisa sobreviver inclusive na manha da colheita.
func previsao_plantio(cultura: String, d: int = -1) -> Dictionary:
	var inicio: int = day if d == -1 else d
	if inicio < 1 or not Defs.CROPS.has(cultura):
		return {"estado": "invalida"}
	var dados: Dictionary = Defs.CROPS[cultura]
	var noites: int = int(dados.dias)
	var colheita: int = inicio + noites
	var estado: String = "seguro"
	if not estacao(inicio) in dados.estacoes:
		estado = "fora_epoca"
	else:
		for dia in range(inicio + 1, colheita + 1):
			if not estacao(dia) in dados.estacoes:
				estado = "risco_estacao"
				break
	return {"estado": estado, "noites": noites, "colheita_dia": colheita, "sementes": int(inv.get(dados.semente_item, 0))}

## Resumo dos canteiros existentes; plantas maduras nao precisam crescer.
func resumo_lavoura() -> Dictionary:
	var r: Dictionary = {"plantadas": 0, "maduras": 0, "regar": 0, "livres": 0, "solo_bem_cuidado": 0, "umidas": 0}
	for c in soil.keys():
		var s: Dictionary = soil[c]
		var cultura: String = String(s.get("cultura", ""))
		if bool(s.get("lavrado", false)) and ManejoSolo.saude(s) >= ManejoSolo.LIMIAR_RETENCAO:
			r.solo_bem_cuidado += 1
		if cultura == "":
			if bool(s.get("lavrado", false)):
				r.livres += 1
			continue
		if not Defs.CROPS.has(cultura):
			continue
		r.plantadas += 1
		if int(s.get("idade", 0)) >= int(Defs.CROPS[cultura].dias):
			r.maduras += 1
		elif not bool(s.get("molhado", false)):
			r.regar += 1
		else:
			r.umidas += 1
	return r

## Feira do dia (Defs.FEIRAS) ou {}. `d` = dia absoluto (padrao: hoje).
func feira_do_dia(d: int = -1) -> Dictionary:
	return Defs.feira_em(estacao(d), dia_da_estacao(d))

## Evento da feira de hoje (Defs.FEIRAS[].evento + id/nome) ou {}: horario, praca, barracas dos moradores, concurso, ambientacao.
func feira_evento() -> Dictionary:
	var f: Dictionary = feira_do_dia()
	if f.is_empty() or not f.has("evento"):
		return {}
	var ev: Dictionary = f.evento.duplicate(true)
	ev["feira"] = f.id
	ev["nome"] = f.nome
	return ev

func feira_aberta() -> bool:
	var ev: Dictionary = feira_evento()
	return not ev.is_empty() and minute >= float(ev.abre) and minute < float(ev.fecha)

## Registro de participacao: uma por feira por ano ("ano_feira"). Salvo no save (opcional: saves antigos nao tem).
var feira_feitas: Dictionary = {}

func _chave_concurso() -> String:
	return "%d_%s" % [(day - 1) / (Defs.DIAS_ESTACAO * 4), String(feira_do_dia().get("id", ""))]

## Pontuacao DETERMINISTA de um rival no concurso de hoje (mesmo ano/feira = mesmo resultado; sem sorteio escondido).
func _pontos_rival(rival: String) -> int:
	var h: int = hash("%s|%s" % [rival, _chave_concurso()])
	return 40 + (absi(h) % 80)

## Inscreve um item no concurso da feira de hoje. Exige: feira aberta, na fazenda, ainda nao inscrito neste ano, item do tipo do concurso na mochila.
## Pontos do jogador = valor base do item (a feira mede capricho, nao bonus). Posicao = 1 + rivais com mais pontos (empate favorece quem se inscreveu).
## Premio em ouro por posicao (3 premios); amizade com o rival "teo" sobe se o jogador foi ao podio. Devolve {ok, motivo | posicao, pontos, rivais, ouro, fala}.
func concurso_inscrever(item: String) -> Dictionary:
	var ev: Dictionary = feira_evento()
	if ev.is_empty() or not ev.has("concurso"):
		return {"ok": false, "motivo": "sem_feira"}
	if not feira_aberta():
		return {"ok": false, "motivo": "fechada"}
	if loc != "fazenda":
		return {"ok": false, "motivo": "fora_da_praca"}
	var c: Dictionary = ev.concurso
	var k: String = _chave_concurso()
	if feira_feitas.has(k):
		return {"ok": false, "motivo": "ja_inscrito"}
	if int(inv.get(item, 0)) <= 0 or not String(Defs.ITENS.get(item, {}).get("tipo", "")) in c.tipos:
		return {"ok": false, "motivo": "item_invalido"}
	var pontos: int = int(Defs.ITENS[item].get("venda", 0)) / 2 + 20
	var rivais: Array = []
	var pos: int = 1
	for r in c.rivais:
		var pr: int = _pontos_rival(String(r))
		rivais.append({"id": r, "pontos": pr})
		if pr > pontos:
			pos += 1
	var ouro: int = int(c.premios[pos - 1]) if pos <= c.premios.size() else 0
	if not _cabe_ouro(ouro) or not _gastar(item):
		return {"ok": false, "motivo": "limite_quantidade"}
	gold += ouro
	feira_feitas[k] = {"item": item, "posicao": pos, "pontos": pontos, "ouro": ouro}
	prog.somar("feira_concursos", 1)
	_ev("feira_concurso")
	if pos <= 3:
		_ev("feira_podio")
	if pos <= 2 and vizinhos.amizades.has("teo"):
		vizinhos._ganha("teo", 15)
	var fala: String = "Participar já é bonito. Da próxima vez vai mais longe." if pos > 3 else ("Primeiro lugar. Eu... gostei de perder pra você." if pos == 1 else "Foi por pouco. Mereceu o pódio.")
	return {"ok": true, "posicao": pos, "pontos": pontos, "rivais": rivais, "ouro": ouro, "fala": fala, "rotulo": c.rotulo}

## Proxima feira a partir de hoje (inclusive): {feira, dias} (dias 0 = hoje). Sempre existe uma (ha uma por estacao).
func proxima_feira() -> Dictionary:
	for i in range(Defs.DIAS_ESTACAO * 4 + 1):
		var f: Dictionary = feira_do_dia(day + i)
		if not f.is_empty():
			return {"feira": f, "dias": i}
	return {}

## Preco de venda na remessa de HOJE: base do item, com o bonus da feira se o tipo for premiado (arredonda ao inteiro mais proximo).
func preco_base_venda(item: String) -> int:
	var base: int = int(Defs.ITENS.get(item, {}).get("venda", 0))
	if carreira.is_empty():
		return base
	var ajustado: int = Perfis.preco_venda(carreira,base)
	var bonus: int = beneficio_profissional("venda_" + String(Defs.ITENS.get(item,{}).get("tipo","")))
	return roundi(float(ajustado) * (100.0+float(bonus))/100.0)

func preco_venda(item: String) -> int:
	var base: int = preco_base_venda(item)
	var f: Dictionary = feira_do_dia()
	if base > 0 and not f.is_empty() and String(Defs.ITENS[item].get("tipo", "")) in f.tipos:
		base = int(round(float(base) * float(100 + int(f.bonus)) / 100.0))
	return base

## MM17 | Mercado: cada item tem uma demanda diaria de preco cheio (por tipo); alem dela o preco cai 6% por unidade extra, ate o piso de 50%.
## UMA funcao para cotar (caixa de remessa) e liquidar (dormir): sem arbitragem por lote/loja. Partidas legadas (carreira vazia) pagam o preco fixo de sempre.
const MERCADO_LIVRE := {"cultura": 10, "animal": 12, "peixe": 5, "coleta": 6, "prato": 6}
const MERCADO_QUEDA: float = 0.06
const MERCADO_PISO: float = 0.5
const MERCADO_DECAI: float = 0.5

func fator_mercado(item: String, saturacao: int) -> float:
	var livre: int = int(MERCADO_LIVRE.get(String(Defs.ITENS.get(item, {}).get("tipo", "")), 8))
	return maxf(MERCADO_PISO, 1.0 - MERCADO_QUEDA * float(maxi(0, saturacao - livre)))

## Unidades que ainda vendem a preco cheio hoje (-1 = sem saturacao: partida legada). A caixa de remessa mostra isto ao jogador.
func demanda_cheia(item: String) -> int:
	if carreira.is_empty():
		return -1
	var livre: int = int(MERCADO_LIVRE.get(String(Defs.ITENS.get(item, {}).get("tipo", "")), 8))
	# valor_item considera saturacao == livre ainda a preco cheio.
	# A UI deve informar a quantidade efetiva, sem mudar o preco de venda.
	return maxi(0, livre + 1 - int(mercado.get(item, 0)))

func valor_item(item: String, qtd: int) -> int:
	var p: int = preco_venda(item)
	if carreira.is_empty() or p <= 0:
		return qtd * p
	var sat: int = int(mercado.get(item, 0))
	# A partir do piso todas as unidades têm exatamente o mesmo preço.
	# Somar o trecho constante em O(1) evita travar com grandes pilhas.
	var livre: int = int(MERCADO_LIVRE.get(String(Defs.ITENS.get(item,{}).get("tipo","")),8))
	var inicio_piso: int = livre + ceili((1.0-MERCADO_PISO)/MERCADO_QUEDA)
	var n: int = maxi(0,qtd)
	var cheias: int = clampi(livre-sat+1,0,n)
	var total: int = cheias*p
	var trecho: int = mini(n-cheias,maxi(0,inicio_piso-sat-cheias))
	for i in range(trecho):
		total += maxi(1,int(floor(float(p)*fator_mercado(item,sat+cheias+i))))
	return total + (n-cheias-trecho)*maxi(1,int(floor(float(p)*MERCADO_PISO)))

## Semente escolhida pelo jogador (toque no slot de sementes alterna). Se a escolhida esta fora de epoca, planta-se a primeira em epoca com sementes.
var semente_sel: String = "nabo"

func cultura_para_plantar() -> String:
	var sel: String = semente_sel if Defs.CROPS.has(semente_sel) else "nabo"
	var tem_sel: bool = int(inv.get(Defs.CROPS[sel].semente_item, 0)) > 0
	if planta_em_epoca(sel) and tem_sel:
		return sel
	for c in Defs.CROPS.keys():                       # a escolhida nao serve (fora de epoca ou sem sementes): a primeira em epoca com sementes
		if planta_em_epoca(c) and int(inv.get(Defs.CROPS[c].semente_item, 0)) > 0:
			return c
	if planta_em_epoca(sel):
		return sel
	for c in Defs.CROPS.keys():
		if planta_em_epoca(c):
			return c                                  # sem sementes de nada em epoca: mostra a cultura da estacao ("Plantar nabo (0)")
	return sel

func proxima_semente() -> String:
	var ids: Array = Defs.CROPS.keys()
	semente_sel = String(ids[(ids.find(semente_sel) + 1) % ids.size()])
	return semente_sel

func planta_em_epoca(cultura: String) -> bool:
	return Defs.CROPS.has(cultura) and estacao() in Defs.CROPS[cultura].estacoes

# ---------------------------------------------------------------- contexto e ferramentas
## O que acontece se o jogador usar a ferramenta atual / interagir na célula alvo. {tipo, rotulo, ok}
func vao_ocupado() -> bool:
	if Pegada.toca_celula(Pegada.humano(pos),lay.PORTEIRA):
		return true
	for corpo in _corpos_exteriores():
		if Pegada.toca_celula(corpo,lay.PORTEIRA):
			return true
	return false

func _ctx_beneficiamento() -> Dictionary:
	var pr:=ObrasProp.ben_prontos(self)
	if pr>0:
		return {"tipo":"ben_recolher","rotulo":"Recolher do beneficiamento (%d)"%pr,"ok":true}
	var nome:="Processar" if loc=="beneficiamento" else "Processar · suba para entrar"
	return {"tipo":"beneficio","rotulo":"%s (%d/%d)"%[nome,beneficio.size(),ObrasProp.capacidade_beneficio()],"ok":true}

func contexto() -> Dictionary:
	var c: Vector2i = alvo()
	if loc=="aviario": return Primeiros.contexto(self,c)
	if loc in ["cura","apiario","padaria","estufim","entreposto"] or (loc=="fazenda" and Natureza.alvo(c)):
		var regional:=Natureza.contexto(self,c)
		if not regional.is_empty(): return regional
	if loc in ["padaria","moinho"] or (loc=="fazenda" and c==Broa.FEIRA):
		var forno:=Broa.contexto(self,c)
		if not forno.is_empty(): return forno
	if loc=="fazenda" and c==RedesTeo.MARGEM and tool_name()=="mao":
		var margem:=RedesTeo.contexto(self,c)
		if not margem.is_empty(): return margem
	if loc in ["trancado","secagem"] or (loc=="fazenda" and c==Fibras.JUNCO):
		var fibra:=Fibras.contexto(self,c)
		if not fibra.is_empty(): return fibra
	if loc == "fazenda" and c == lay.PORTEIRA and tool_name() == "mao":
		var livre: bool = not lay.porteira_aberta or not vao_ocupado()
		return {"tipo":"porteira","ok":livre,"rotulo":("Fechar porteira" if livre else "Passagem ocupada") if lay.porteira_aberta else "Abrir porteira"}
	if loc == "fazenda" and c == Vector2i(21,7):
		return {"tipo":"nada","ok":false,"rotulo":"Portinhola · cocho à esquerda"}
	if loc != "fazenda" and loc != "casa":
		var r: Dictionary = vizinhos.residente(loc)
		if not r.is_empty() and r.cell == c:
			return {"tipo": "conversar", "rotulo": "Conversar com %s" % Moradores.DADOS[String(r.id)].nome, "ok": true, "morador": String(r.id)}
		if loc in ["teo","remendos"]:
			var rede:=RedesTeo.contexto(self,c)
			if not rede.is_empty(): return rede
		if loc=="tinturaria": return Tinturaria.contexto(self,c)
		if lay.entrada_servico(loc,celula(),c):
			return {"tipo":"nada","rotulo":"Acesso de serviço","ok":false}
		var atend: Dictionary = lay.sala_dados(loc).get("atendente", {})
		if not atend.is_empty() and lay.sala_conversar(c, loc) and lay.sala_aberta(loc, minute):
			return {"tipo": "conversar", "rotulo": "Conversar com %s" % Moradores.DADOS[String(atend.id)].nome, "ok": true, "morador": String(atend.id)}
		if loc == "oficina" and lay.sala_encomendas(c, loc):
			var aberta: bool = lay.sala_aberta(loc, minute)
			return {"tipo": "oficina", "rotulo": "Encomendas de Bento" if aberta else "Oficina fechada", "ok": aberta}
		if loc=="mercearia" and c==Oficio.BALCAO:
			var servico:=Oficio.contexto(self,c)
			if not servico.is_empty(): return servico
		if lay.sala_balcao(c, loc):
			var aberta: bool = lay.sala_aberta(loc, minute)
			return {"tipo": "catalogo", "rotulo": "Catálogo" if aberta else "Mercearia fechada", "ok": aberta}
		var gs: String = lay.sala_gatilho(c, loc)
		if loc == "cozinha_comunitaria" and gs == "mesa_praca":
			var atende: bool = lay.sala_aberta(loc,minute) and feira_do_dia().is_empty()
			return {"tipo":"mesa_praca","rotulo":"Servir à vila" if atende else "Cozinha fechada","ok":atende}
		if gs=="beneficio": return _ctx_beneficiamento()
		if gs == "estufa":
			return _ctx_estufa()
		if gs == "silo":
			return _ctx_silo()
		if loc == "oficina" and gs == "torno" and lay.sala_aberta(loc,minute) and _pe_livre(pos):
			if Voltas.selos(prog.stats) == 4 and not prog.stats.has(Voltas.MEDIDA):
				return {"tipo":"medida","rotulo":"Tornear medida da praça","ok":true}
			if prog.stats.has(Caderno.INICIO) and not prog.stats.has(Caderno.CAPA):
				return {"tipo":"capa","rotulo":"Tornear a capa do caderno","ok":true}
		var leit: String = lay.sala_leitura(c, loc)
		if leit != "":
			return {"tipo": "ler", "rotulo": "Observar", "ok": true, "texto": leit}
		return {"tipo": "nada", "rotulo": "", "ok": false}
	if loc == "casa":
		var familiar: Dictionary = vizinhos.residente(loc)
		if not familiar.is_empty() and familiar.cell==c:
			return {"tipo":"conversar","rotulo":"Conversar com Teo","ok":true,"morador":"teo"}
		if Lar.mesa(self) and (Lar.juntos(self) or prog.stats.has(Lar.FILHA)):
			return {"tipo":"lar","rotulo":"Mesa da família","ok":true}
		if Lar.mesa(self):
			return {"tipo":"lar","rotulo":"Reformas da casa","ok":true,"obras":true}
		if lay.sala_cama(c):
			return {"tipo": "dormir", "rotulo": "Dormir", "ok": true}
		if lay.sala_fogao(c):
			return {"tipo": "cozinhar", "rotulo": "Cozinhar", "ok": true}
		if Janela.perto(self):
			return {"tipo":"janela","rotulo":"Janela de Almir","ok":true}
		if lay.sala_despensa(c):
			return {"tipo": "despensa", "rotulo": "Abrir despensa", "ok": true}
		return {"tipo": "nada", "rotulo": "", "ok": false}
	for id in vizinhos.estado.keys():
		if vizinhos.presente(id) and vizinhos.celula(id) == c:
			return {"tipo": "conversar", "rotulo": "Conversar com %s" % Moradores.DADOS[id].nome, "ok": true, "morador": id}
	if c in PistasIlha.ALVOS and tool_name() == "mao":
		var marca := PistasIlha.contexto(self,c)
		if not marca.is_empty():
			return marca
	if c in Oficio.CANTEIROS or c==Tramas.COSTA:
		var oficio:=Oficio.contexto(self,c)
		if not oficio.is_empty(): return oficio
	if c==Florada.PLACA and tool_name()=="mao":
		return {"tipo":"placa_istmo","ok":true,"rotulo":"Placa do istmo","texto":Florada.pista(self)}
	if c in Florada.PES:
		var florada:=Florada.contexto(self,c)
		if not florada.is_empty(): return florada
	if c in Restinga.PLANTAS:
		var restinga:=Restinga.contexto(self,c)
		if not restinga.is_empty(): return restinga
	if c in Tramas.PLANTAS:
		var trama:=Tramas.contexto(self,c)
		if not trama.is_empty(): return trama
	if c==Irrigacao.BICA:
		var bomba:=Irrigacao.contexto_bomba(self,c)
		if not bomba.is_empty():
			return bomba
	if c==Vigia.POSTO:
		var vigia:=Vigia.contexto(self)
		if not vigia.is_empty():
			return vigia
	if c==Queijaria.PRENSA or c==Queijaria.LOJA or c==Queijaria.RANCHO:
		var queijaria:=Queijaria.contexto(self,c)
		if not queijaria.is_empty():
			return queijaria
	if c.y==Frutos.TRIAGEM.y or c.y==Frutos.BANCA.y:
		var frutos:=Frutos.contexto(self,c)
		if not frutos.is_empty():
			return frutos
	if c.y >= Viveiro.TRAVESSIA.y:
		var secador:=Secador.contexto(self,c)
		if not secador.is_empty():
			return secador
		var redes:=Redes.contexto(self,c)
		if not redes.is_empty() and (c==Redes.BANCA or facing=="cima"):
			return redes
		var mare:=Mares.contexto(self,c)
		if not mare.is_empty():
			return mare
		var horto:=Viveiro.contexto(self,c)
		if not horto.is_empty():
			return horto
	if tool_name() == "mao" and guia.destino != "":
		var observacao := Campo.contexto(self)
		if not observacao.is_empty():
			return observacao
	var cf: Dictionary = _ctx_recurso_ferramenta(c)
	if not cf.is_empty():
		return cf
	var zi: int = zebu_no_alvo()
	if zi >= 0:
		return _ctx_zebu(zi)
	var g: Dictionary = lay.gatilho(c)
	if g.get("obj","") == "vmesa" and tool_name() == "mao" and feira_do_dia().is_empty():
		return {"tipo":"mesa_praca","rotulo":"Cozinha da praça","ok":true}
	if g.is_empty() and lay.objeto_em(c)=="":
		var horta := Hortas.contexto(self,c)
		if not horta.is_empty():
			return horta
	var ponto := Encontros.local(self)
	if ponto!="":
		return {"tipo":"encontro","rotulo":"Banco de Teo" if ponto==Encontros.BANCO else "Sementes de Soa","ok":true}
	if g.is_empty() and tool_name()=="mao" and loc=="fazenda":
		var indicacao:=Quadra.consultar(self,c)
		if not indicacao.is_empty():
			return indicacao
	var vale := Vale.contexto(self,g.get("obj",""))
	if not vale.is_empty():
		return vale
	var apoio := Mutirao.contexto(self,g.get("obj",""))
	if not apoio.is_empty():
		return apoio
	if g.get("servico", "") == "agenda":
		return {"tipo": "quadro", "rotulo": "Quadro de avisos", "ok": true}
	if g.get("servico", "") == "agua" and tool_name() == "regador":
		return _encher_no_poco()
	if g.get("tipo", "") == "reservatorio" or (c==Irrigacao.BICA+Vector2i.LEFT and tool_name()=="mao" and lay.objeto_em(c)=="reservatorio"):
		var di: Dictionary = Irrigacao.degrau(prog.nivel_mel("irrigacao"))
		var ac: int = Irrigacao.cobertura(lay, Irrigacao.centro(irrigacao), prog.nivel_mel("irrigacao")).size()
		return {"tipo": "reservatorio_info", "rotulo": "Reservatório %d/%d regas - %d canteiros" % [int(irrigacao.agua), int(di.cap), ac], "ok": false}
	if g.get("tipo", "") == "composteira":
		if int(composto.pronto) > 0:
			return {"tipo": "recolher_adubo", "rotulo": "Recolher adubo (%d)" % int(composto.pronto), "ok": true}
		if Compostagem.pode_iniciar(composto):
			return {"tipo": "iniciar_composto", "rotulo": "Iniciar compostagem (-%d cama, -%d resíduos)" % [Compostagem.CUSTO, Compostagem.CUSTO], "ok": true}
		if int(composto.noites) > 0:
			return {"tipo": "composteira_info", "rotulo": "Decompondo: faltam %d noites" % int(composto.noites), "ok": false}
		return {"tipo": "composteira_info", "rotulo": "Faltam cama %d/%d e resíduos %d/%d" % [int(composto.cama), Compostagem.CUSTO, int(composto.residuos), Compostagem.CUSTO], "ok": false}
	# O cocho fica na parede entre as duas portas, sem abrir a
	# portinhola a pessoas ou mudar a prioridade dos ovos na porta.
	var cocho: bool = c in [Vector2i(19,7),Vector2i(20,7)] and lay.objeto_em(c) == "galinheiro"
	if cocho or g.get("tipo", "") == "galinheiro":
		if not cocho and ovos_prontos > 0:
			return {"tipo": "ovos", "rotulo": "Pegar ovos (%d)" % ovos_prontos, "ok": true}
		if racao_pendente_aves() > 0:
			var rotulo_racao: String = "Dar ração (%d)" % int(inv.get("racao", 0))
			if not carreira.is_empty() and not pintos.is_empty():
				rotulo_racao = "Ração: %d aves, %d crias" % [galinhas - alimentadas, pintos.size() - pintos_alimentados]
			return {"tipo": "alimentar", "rotulo": rotulo_racao, "ok": int(inv.get("racao", 0)) >= Defs.RACAO_POR_GALINHA}
		if cocho:
			return {"tipo":"nada", "rotulo":"Cocho · bando alimentado" if galinhas + pintos.size() > 0 else "Cocho vazio", "ok":false}
		if int(inv.get("ovo", 0)) > 0 and chocando.is_empty() and _vagas_livres_aves() > 0:
			return {"tipo": "chocar", "rotulo": "Chocar ovo · %d noites" % incubacao(), "ok": true}
		if galinhas == 0:
			var estado := "Galinheiro vazio"
			if not pintos.is_empty():
				estado = "Pintinho alimentado" if pintos.size() == 1 else "Pintinhos alimentados"
			if not chocando.is_empty():
				estado = "Ovo no ninho" if pintos.is_empty() else estado + " · ovo no ninho"
			return {"tipo":"ovos", "rotulo":estado, "ok":false}
		var extra: String = ""
		if not chocando.is_empty() or not pintos.is_empty():
			extra = " - %d chocando, %d pintinhos" % [chocando.size(), pintos.size()]
		return {"tipo": "ovos", "rotulo": "Galinhas satisfeitas" + extra, "ok": false}
	if g.get("tipo", "") == "obra" or g.get("tipo", "") == "obra_lote":
		return _ctx_obra(String(g.get("projeto", "")), String(g.get("lote", "")))
	if g.get("tipo", "") == "beneficio":
		return _ctx_beneficiamento()
	if g.get("tipo", "") == "estufa":
		return _ctx_estufa()
	if g.get("tipo", "") == "silo":
		return _ctx_silo()
	if g.get("tipo", "") == "catalogo":
		return {"tipo": "catalogo", "rotulo": "Catálogo", "ok": true}
	if g.get("tipo", "") == "ler":
		var leitura := {"tipo": "ler", "rotulo": "Observar", "ok": true, "texto": String(g.get("texto", ""))}
		if tool_name() == "mao" and MemoriasLugar.pendente(prog.stats,String(g.get("obj",""))):
			leitura["detalhe_hud"] = "Anotar memória do lugar"
			if Progresso.Origens.antes_da_casa(self) and g.obj == Progresso.Origens.PISTAS[avatar]:
				leitura.rotulo = Progresso.Origens.ROTAS[avatar].acao
				leitura.detalhe_hud = Progresso.Origens.TITULOS[avatar]
		Capitulos.leitura(self,String(g.get("obj","")),leitura)
		return leitura
	if g.get("tipo", "") == "remessa":
		var n: int = 0
		for q in remessa_disponiveis().values():
			n += int(q)
		return {"tipo": "remessa", "rotulo": "Caixa de remessa (%d)" % n, "ok": n > 0}
	if tool_name() == "mao" and folhas_em(c):
		var cabe := int(composto.residuos) < Compostagem.CAP
		return {"tipo":"folhas","rotulo":"Juntar folhas" if cabe else "Resíduos no limite","ok":cabe}
	var cultivo := contexto_canteiro(c)
	if cultivo.tipo == "nada" and tool_name() == "mao":
		var ave_id: int = ave_no_alvo()
		if ave_id >= 0:
			return cuidado_no_alvo(ave_id)
	return cultivo

func cuidado_no_alvo(id: int) -> Dictionary:
	var perfil: Dictionary = aves[id] if id<aves.size() else Aves.nova(id)
	var nome: String = Aves.NOMES[id]
	var livre: bool = int(perfil.ultimo_cuidado)!=day
	var rotulo := "Cuidar de "+nome if livre else nome+" já recebeu carinho"
	var estado := "alimentada" if Aves.alimentada(id,galinhas,alimentadas,day) else "falta ração"
	var detalhe := "Cuidar de "+nome if livre else "%s · vínculo %d" % [nome,perfil.vinculo]
	return {"tipo":"carinho_ave","rotulo":rotulo,"detalhe_hud":detalhe+" · "+estado,
		"ok":livre,"ave":id,"nome_ave":nome}

func _encher_no_poco() -> Dictionary:
	return {"tipo": "encher", "rotulo": "Encher no poço", "ok": water < capacidade_agua()}

## A prévia usa as mesmas regras de solo, água e estoque do contato,
## sem virar o jogador nem atribuir a uma célula a ave de outra.
func contexto_canteiro(c: Vector2i) -> Dictionary:
	var terr: String = lay.terreno(c)
	if terr == "w" and estacao() == 3 and lay.congela(c) and tool_name() in ["mao","regador"]:
		return {"tipo":"gelo","rotulo":dica_gelo(c),"ok":false}
	var s: Dictionary = soil.get(c, {})
	match tool_name():
		"enxada":
			if terr == "f" and not s.get("lavrado", false) and lay.objeto_em(c) == "":
				if estacao() == 3:
					return {"tipo": "lavrar", "rotulo": "Solo congelado", "ok": false}
				return {"tipo": "lavrar", "rotulo": "Lavrar", "ok": true}
		"regador":
			if lay.gatilho(c).get("servico", "") == "agua":
				return _encher_no_poco()
			if terr == "w":
				if Capitulos.margem(self,c)>0:
					return {"tipo":"encher","rotulo":"Medir a corrente","ok":true,"medicao":true,
						"detalhe_hud":"Comparar a outra margem" if prog.stats.has(Capitulos.ESCOLHA) else "Esta margem dá nome ao mapa"}
				return {"tipo": "encher", "rotulo": "Encher regador", "ok": water < capacidade_agua()}
			if s.get("lavrado", false) and not s.get("molhado", false):
				return {"tipo": "regar", "rotulo": "Regar", "ok": water > 0}
			if s.get("lavrado", false) and s.get("molhado", false):
				return {"tipo": "nada", "rotulo": "A chuva já regou" if clima == "chuva" else "Solo já úmido", "ok": false}
		"sementes":
			if s.get("lavrado", false) and String(s.get("cultura", "")) == "":
				var cp: String = cultura_para_plantar()
				if not planta_em_epoca(cp):
					return {"tipo": "plantar", "rotulo": "Fora de época", "ok": false, "cultura": cp}
				return {"tipo": "plantar", "rotulo": "Plantar %s (%d)" % [String(Defs.CROPS[cp].nome).to_lower(), int(inv.get(Defs.CROPS[cp].semente_item, 0))], "ok": int(inv.get(Defs.CROPS[cp].semente_item, 0)) > 0, "cultura": cp}
		"mao":
			if terr == "w":
				if not pesca_liberada():
					return {"tipo": "pescar", "rotulo": "Sem vara: fale com o Teo", "ok": false}
				if pescas_hoje >= prog.limite_pesca():
					return {"tipo": "pescar", "rotulo": "Água quieta · cota diária", "ok": false}
				var local: String = lay.habitat(c)
				if local == "":
					return {"tipo":"nada","rotulo":"","ok":false}
				if _pesos_pesca(local).max() <= 0:
					return {"tipo": "pescar", "rotulo": "Sem peixes nesta margem", "ok": false}
				return {"tipo": "pescar", "rotulo": "Pescar · " + LagoaPeixes.NOMES[local], "habitat":local, "ok": energy >= custo_pesca()}
			var oid: String = lay.objeto_em(c)
			if oid != "":
				var rec: Dictionary = lay.recurso_de(oid)
				if not rec.is_empty() and String(rec.get("ferramenta", "")) == "":
					return {"tipo": "coletar_recurso", "rotulo": "Juntar %s" % String(Defs.ITENS[String(rec.item)].nome).to_lower(), "ok": true, "recurso": oid}
			var fid: String = lay.flor_em(c)
			if fid != "" and flor_disponivel(fid):
				return {"tipo": "colher_flor", "rotulo": "Colher flor", "ok": true, "flor": fid}
			var pid: String = lay.fruta_em(c)
			if pid != "":
				if fruta_disponivel(pid):
					return {"tipo": "colher_fruta", "rotulo": "Colher laranjas", "ok": true, "fruta": pid}
				return {"tipo": "fruta_info", "rotulo": fruta_motivo(pid), "ok": false}
			var cu: String = String(s.get("cultura", ""))
			if cu != "":
				var madura: bool = int(s.idade) >= int(Defs.CROPS[cu].dias)
				if not madura and int(inv.get("adubo", 0)) > 0 and not bool(s.get("adubado", false)):
					return {"tipo": "adubar", "rotulo": "Adubar: solo %d a %d" % [ManejoSolo.saude(s), mini(100,ManejoSolo.saude(s)+ManejoSolo.ADUBO_GANHO)], "ok": true}
				if not madura:
					var noites := maxi(1,int(Defs.CROPS[cu].dias)-int(s.idade)-int(bool(s.get("adubado",false))))
					var dica := "Regue hoje" if not s.molhado else "Adubado" if s.get("adubado",false) else "Úmido"
					return {"tipo":"colher","rotulo":"Crescendo (adubado)" if s.get("adubado",false) else "Crescendo",
						"detalhe_hud":"%s · %d noite(s) · %s" % [Defs.CROPS[cu].nome,noites,dica],"ok":false}
				return {"tipo": "colher", "rotulo": ("Colher %s (+10%%)" % String(Defs.CROPS[cu].nome).to_lower() if _selecao(s) else "Colher") if madura else "Crescendo", "ok": madura, "cultura_colhida": cu}
	return {"tipo":"nada","rotulo":"","ok":false}

## Obra da propriedade no gatilho (ruina ou placa de lote): dialogo de encomenda (ok) ou informacao do andamento.
func _ctx_estufa() -> Dictionary:
	var pe_: int = ObrasProp.est_prontos(self)
	if pe_ > 0:
		return {"tipo": "estufa_colher", "rotulo": "Colher da estufa (%d)" % pe_, "ok": true}
	return {"tipo": "estufa", "rotulo": "Estufa de mudas (%d/%d vasos)" % [estufa.size(), ObrasProp.est_cap()], "ok": true}

## MM17-H1 | Pecuaria: o zebu e abordado pela celula a frente (mao livre), nunca por lista remota. So os zebus do celeiro (donos) deixam o jogador chegar perto.
func zebu_no_alvo() -> int:
	if loc != "fazenda" or gado.is_empty() or tool_name() != "mao" or rebanho == null:
		return -1
	var centro: Vector2 = Vector2(alvo() * Defs.TILE) + Vector2(8, 8)
	var melhor: int = -1
	var dist: float = 26.0
	for a in rebanho.donos:
		if not bool(a.get("ativo", false)):
			continue
		var d: float = centro.distance_to(a.pos)
		if d < dist:
			dist = d
			melhor = int(a.slot)
	return melhor

func _zebu_de_slot(slot: int) -> Dictionary:
	for z in gado:
		if int(z.id) == slot:
			return z
	return {}

func _gado_tem_id(id: int) -> bool:
	return not _zebu_de_slot(id).is_empty()

func _sincroniza_gado() -> void:
	if rebanho != null:
		rebanho.definir_abrigo(_celulas_abrigo_celeiro())
		rebanho.sync_donos(gado, _ocupadas_humanos_exterior() + _ocupadas_aves())

## Celulas de campina a esquerda e a direita do portao do celeiro construido (nunca as do portao humano). Vazio sem celeiro pronto.
func _celulas_abrigo_celeiro() -> Array:
	if not ObrasProp.pronta(obras, "celeiro"):
		return []
	var lote: String = String(obras.get("celeiro", {}).get("lote", ""))
	for o in lay.objects:
		if String(o.tipo) != "celeiro" or not String(o.id).ends_with(lote):
			continue
		var xs: Array = []
		var y: int = 0
		for g in o.get("gatilhos", []):
			if String(g.tipo) == "sala:celeiro":
				xs.append(int(o.x) + int(g.dx))
				y = int(o.y) + int(g.dy)
		if xs.is_empty():
			return []
		return [Vector2i(int(xs.min()) - 2, y), Vector2i(int(xs.max()) + 2, y)]
	return []

## Ficha consultavel em qualquer lugar: nao alimenta, nao ordenha e nao modifica o save.
func status_gado() -> Dictionary:
	var lista: Array = []
	var falta: int = 0
	var leite_pronto: int = 0
	for z in gado:
		var alimentada: bool = Gado.alimentada(z, day)
		if not alimentada:
			falta += Gado.RACAO_POR_ZEBU
		# A previsao reflete a regra real de ordenha, inclusive o bonus de afeto.
		var rendimento: int = Gado.rendimento(z)
		var previsao: Dictionary = Gado.previsao(z, day, not carreira.is_empty())
		leite_pronto += rendimento
		var cel := Vector2i(-1, -1)
		var rotina: String = "Aguarda espaço"
		if rebanho != null:
			for a in rebanho.donos:
				if int(a.slot) == int(z.id) and bool(a.ativo):
					cel = Vector2i(floori(float(a.pos.x) / Defs.TILE), floori(float(a.pos.y) / Defs.TILE))
					rotina = rebanho.estado_rotina(a)
					break
		lista.append({"id": int(z.id), "nome": Gado.nome(int(z.id)), "afeto": int(z.afeto),
			"alimentada": alimentada, "escovada": not Gado.pode_escovar(z, day),
			"leite": rendimento, "celula": cel, "rotina": rotina, "bem_estar": int(z.get("bem_estar", -1)), "novo_leite": int(previsao.novo_leite)})
	var vagas: int = Gado.vagas(obras)
	var pendentes: int = int(entregas.get("zebu", 0))
	var diario: int = (galinhas + (pintos.size() if not carreira.is_empty() else 0)) * Defs.RACAO_POR_GALINHA + gado.size() * Gado.RACAO_POR_ZEBU
	var total: int = maxi(0, int(inv.get("racao", 0))) + silo
	return {"animais": lista, "vagas": vagas, "encomendados": pendentes, "faltam_racao": falta + racao_pendente_aves(),
		"leite_pronto": leite_pronto, "racao_mochila": int(inv.get("racao", 0)),
		"silo": silo, "silo_cap": ObrasProp.silo_cap() if vagas > 0 else 0,
		"racao_diaria": diario, "dias_racao": int(floor(float(total) / float(diario))) if diario > 0 else -1}

## O botao contextual e o mesmo comando fisico; nenhuma acao a distancia.
func manejar_zebu(slot: int) -> Dictionary:
	var ctx: Dictionary = contexto()
	if int(ctx.get("zebu", -1)) != slot or not bool(ctx.get("ok", false)):
		return {"ok": false, "motivo": "indisponivel"}
	if String(ctx.get("tipo", "")) not in ["alimentar_zebu", "escovar_zebu", "ordenhar_zebu"]:
		return {"ok": false, "motivo": "indisponivel"}
	return usar()

func _ctx_zebu(slot: int) -> Dictionary:
	var z: Dictionary = _zebu_de_slot(slot)
	if z.is_empty():
		return {"tipo": "nada", "rotulo": "", "ok": false}
	var nm: String = Gado.nome(slot)
	var base: Dictionary = {"zebu": slot, "nome_zebu": nm}
	if int(z.leite) > 0:
		base.merge({"tipo": "ordenhar_zebu", "rotulo": "Ordenhar %s (%d)" % [nm, Gado.rendimento(z)], "ok": true})
	elif not Gado.alimentada(z, day):
		base.merge({"tipo": "alimentar_zebu", "rotulo": "Dar ração a %s (%d)" % [nm, int(inv.get("racao", 0))], "ok": int(inv.get("racao", 0)) >= Gado.RACAO_POR_ZEBU})
	elif Gado.pode_escovar(z, day):
		base.merge({"tipo": "escovar_zebu", "rotulo": "Escovar %s (afeto %d/%d)" % [nm, int(z.afeto), Gado.AFETO_MAX], "ok": true})
	else:
		base.merge({"tipo": "zebu_info", "rotulo": "%s: satisfeita (afeto %d/%d)" % [nm, int(z.afeto), Gado.AFETO_MAX], "ok": false})
	return base

func _usar_zebu(tipo: String, ctx: Dictionary) -> Dictionary:
	var z: Dictionary = _zebu_de_slot(int(ctx.zebu))
	if z.is_empty():
		return {"ok": false, "tipo": tipo, "motivo": "nada_aqui"}
	match tipo:
		"alimentar_zebu":
			if not _gastar("racao", Gado.RACAO_POR_ZEBU):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			Gado.alimentar(z, day)
			_ev("alimentou_zebu")
		"escovar_zebu":
			if not Gado.escovar(z, day):
				return {"ok": false, "tipo": tipo, "motivo": "ja_cuidada"}
			ganha_xp("coleta", 1)
			_ev("carinho_zebu")
		"ordenhar_zebu":
			var n: int = Gado.rendimento(z)
			if n <= 0:
				return {"ok": false, "tipo": tipo, "motivo": "sem_leite"}
			if not _receber("leite", n):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			Gado.ordenhar(z)
			prog.somar("coletou_leite", n)
			ganha_xp("coleta", 2)
			_ev("ordenhou_zebu")
	return {"ok": true, "tipo": tipo, "motivo": ""}

func _ctx_silo() -> Dictionary:
	if ObrasProp.silo_motivo(self) == "":
		return {"tipo": "silo", "rotulo": "Abastecer silo (%d/%d)" % [silo, ObrasProp.silo_cap()], "ok": true}
	return {"tipo": "silo_info", "rotulo": "Silo: %d/%d de ração" % [silo, ObrasProp.silo_cap()], "ok": false}

func _ctx_obra(pid: String, lote: String) -> Dictionary:
	if pid == "" and lote != "":
		var ocupa: String = ObrasProp.lote_ocupado_por(obras, lote)
		if ocupa != "":
			return _ctx_obra(ocupa, lote)
		var cand: Array = []
		for cid in ObrasProp.projetos_do_lote(lote):
			if not obras.has(cid):                       # um projeto ja encomendado em outro lote nao e mais opcao aqui
				cand.append(cid)
		if cand.is_empty():
			return {"tipo": "nada", "rotulo": "", "ok": false}
		pid = String(cand[0])
		if cand.size() > 1:
			return {"tipo": "obra", "rotulo": "Obras do lote (%d opcoes)" % cand.size(), "ok": true, "projeto": pid, "lote": lote}
	var p: Dictionary = ObrasProp.projeto(pid)
	if p.is_empty():
		return {"tipo": "nada", "rotulo": "", "ok": false}
	if ObrasProp.pronta(obras, pid):
		return {"tipo": "obra_info", "rotulo": "%s: pronta" % String(p.nome), "ok": false}
	if ObrasProp.em_andamento(obras, pid):
		var falta: int = maxi(0, int(obras[pid].pronta) - day)
		return {"tipo": "obra_info", "rotulo": "Obra em andamento: %s" % ("pronta amanhã" if falta <= 1 else "faltam %d dias" % falta), "ok": false}
	return {"tipo": "obra", "rotulo": String(p.nome), "ok": true, "projeto": pid, "lote": lote}

# Inteiros representáveis sem arredondamento no JSON do save.
const MAX_OURO: int = 9007199254740991

func _cabe_ouro(qtd: int) -> bool:
	return gold >= 0 and qtd >= 0 and qtd <= MAX_OURO - gold

func _selecao(s: Dictionary) -> bool:
	return EstoqueTx.cultura(s.cultura) and ManejoSolo.saude(s) >= ManejoSolo.LIMIAR_RETENCAO

func selecionados_em(fonte: String, item: String) -> int:
	return EstoqueTx.quantidade(selecionados, fonte, item)

## A pilha deve caber inteira antes de tocar no mundo ou conceder XP.
func _receber(id: String, n: int, selecionado: bool = false) -> bool:
	return n > 0 and EstoqueTx.lotes(self, ["inv"], [{}], [{id: n}], false, selecionado).ok

func _gastar(id: String, n: int = 1) -> bool:
	return n > 0 and EstoqueTx.lotes(self, ["inv"], [{id: n}], [{}]).ok

## Usa a ferramenta/interação no alvo. Devolve {ok, tipo, motivo}. Nunca muda o estado quando falha.
## Bolsões de folhas na beira da estrada, sob o tamarindo e no pomar.
const FOLHAS := {Vector2i(16,21):"pasto",Vector2i(54,16):"vila",Vector2i(17,41):"pomar"}
const REPOSICAO := 5

func folhas_em(c: Vector2i) -> bool:
	if estacao() != 2 or not FOLHAS.has(c):
		return false
	return day - int(prog.stats.get("folhas_"+FOLHAS[c],0)) >= REPOSICAO

const Viveiro = preload("res://scripts/sim/viveiro_comunitario.gd")
const Secador = preload("res://scripts/sim/secador.gd")
const Mares = preload("res://scripts/sim/feira_mares.gd")
const Redes = preload("res://scripts/sim/casa_redes.gd")
const SemanaVila = preload("res://scripts/sim/semana_vila.gd")
const Queijaria = preload("res://scripts/sim/queijaria.gd")
const Frutos = preload("res://scripts/sim/frutos_vila.gd")
const Passagens = preload("res://scripts/sim/passagens_roca.gd")

func usar() -> Dictionary:
	var ctx: Dictionary = contexto()
	var tipo: String = String(ctx.tipo)
	if tipo == "nada":
		return {"ok": false, "tipo": "nada", "motivo": "nada_aqui"}
	if not ctx.ok:
		return {"ok": false, "tipo": tipo, "motivo": _motivo(tipo)}
	if ctx.has("rota_quadra"):
		guia.definir(self,ctx.rota_quadra)
		return ctx
	if tipo == "janela":
		return ctx
	if tipo == "porteira":
		lay.porteira_aberta = not lay.porteira_aberta
		prog.stats["porteira_aves"] = int(lay.porteira_aberta)
		guia.definir(self,guia.destino,guia.caderno=="horta")
		return {"tipo":tipo,"ok":true}
	if ctx.has("marca_ilha"):
		return PistasIlha.examinar(self,ctx)
	if tipo=="natureza": return Natureza.usar(self,ctx)
	if tipo=="broa": return Broa.usar(self,ctx)
	if tipo=="reparo": return RedesTeo.usar(self,ctx)
	if tipo=="fibras": return Fibras.usar(self,ctx)
	if tipo in ["placa_istmo","bilhete_kanto","falar_kanto","falar_bako"]: return ctx
	if tipo=="tinturaria": return Tinturaria.usar(self,ctx)
	if tipo=="oficio_flores": return Oficio.usar(self,ctx)
	if tipo=="florada":
		return Florada.usar(self,ctx)
	if tipo=="restinga":
		return Restinga.usar(self,ctx)
	if tipo=="trama":
		return Tramas.usar(self,ctx)
	if tipo=="bombear":
		return Irrigacao.bombear(self,ctx)
	if tipo.begins_with("queijaria_"):
		return Queijaria.usar(self,ctx)
	if tipo.begins_with("frutos_"):
		return Frutos.usar(self,ctx)
	if tipo.begins_with("vigia_"):
		return Vigia.usar(self,ctx)
	if tipo.begins_with("redes_"):
		return Redes.usar(self,ctx)
	if tipo.begins_with("secador_"):
		return Secador.usar(self,ctx)
	if tipo.begins_with("mares_"):
		return Mares.usar(self,ctx)
	if tipo.begins_with("viveiro_"):
		return Viveiro.usar(self,ctx)
	if tipo.begins_with("horta_"):
		return Hortas.usar(self,ctx)
	if tipo == "observar_ria":
		var feito := Campo.observar(self,ctx.habitat)
		if feito:
			log.append("aviso:"+Campo.PONTOS[ctx.habitat][3])
		return {"tipo":tipo,"ok":feito,"motivo":"" if feito else "nada_aqui"}
	if tipo == "carinho_ave":
		var cuidado: Dictionary = cuidar_ave(int(ctx.ave))
		if cuidado.ok and loc=="fazenda":
			bando.receber_carinho(int(ctx.ave))
		cuidado["tipo"] = tipo
		return cuidado
	if tipo in ["alimentar_zebu", "escovar_zebu", "ordenhar_zebu"]:
		return _usar_zebu(tipo, ctx)
	var custo: int = custo_energia(tipo)
	if tipo == "pescar":
		custo = custo_pesca()
	if custo > energy:
		return {"ok": false, "tipo": tipo, "motivo": "sem_energia"}
	var c: Vector2i = alvo()
	var s: Dictionary = soil.get(c, {"lavrado": false, "molhado": false, "cultura": "", "idade": 0})
	match tipo:
		"lavrar":
			Passagens.recolher(self, c)
			s.lavrado = true
			# A chuva continua caindo durante o dia: solo recém-lavrado também fica úmido.
			s.molhado = false
			if clima == "chuva":
				ManejoSolo.regar(s)
			soil[c] = s
		"encher":
			water = capacidade_agua()
			if ctx.get("medicao",false):
				Capitulos.medir(self,c)
		"regar":
			ManejoSolo.regar(s)
			soil[c] = s
			water -= 1
		"plantar":
			var cp: String = String(ctx.cultura)
			if not _gastar(Defs.CROPS[cp].semente_item):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			s.cultura = cp
			s.idade = 0
			soil[c] = s
			ganha_xp("agricultura", 1)
		"colher":
			var cu: String = String(s.cultura)
			var especial := _selecao(s)
			if not _receber(Defs.CROPS[cu].item, 1, especial):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			if especial:
				log.append("aviso:%s de seleção! +10%% na remessa." % Defs.CROPS[cu].nome)
			var rotacao: bool = prog.stats.has(Campo.ROTACAO)
			var preserva := ManejoSolo.desgaste(s,cu,rotacao)==0
			ManejoSolo.colher(s,cu,rotacao)
			if preserva:
				log.append("aviso:Rotação de culturas · solo preservado")
			Compostagem.colher(composto)
			s.cultura = ""
			s.idade = 0
			soil[c] = s
			ganha_xp("agricultura", 3)
		"adubar":
			if not _gastar("adubo"):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			s.adubado = true
			soil[c] = s
			ganha_xp("agricultura", 1)
		"ovos":
			if not _receber("ovo", ovos_prontos):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			if not carreira.is_empty() and not prog.stats.has(Primeiros.OVO): prog.stats[Primeiros.OVO]=day
			ovos_prontos = 0
		"alimentar":
			var por: int = Defs.RACAO_POR_GALINHA
			var gasto: int = mini(int(inv.racao) / por * por, racao_pendente_aves())
			if not _gastar("racao", gasto):
				return {"ok": false, "tipo": tipo, "motivo": "sem_racao"}
			alimentar_bando(gasto)
		"catalogo", "oficina", "cozinhar", "conversar":
			pass
		"capa":
			prog.stats[Caderno.CAPA] = day
			log.append("aviso:Capa pronta! Leve nabo a Lúcia, ovo a Bento e bagre a Teo.")
		"medida":
			prog.stats[Voltas.MEDIDA] = day
			log.append("aviso:Medida pronta! A praça agora rende 7 rações.")
		"ler":
			var anotou := MemoriasLugar.registrar(self,c)
			Capitulos.observar(self,c)
			if ctx.get("boletim",false):
				log.append("aviso:"+String(ctx.texto))
			else:
				_ev("aviso:" + ("Memória anotada · " if anotou else "") + String(ctx.texto))
		"pescar":
			_origem_linha = ctx.habitat
			_lance_mares=day if c==Mares.BAIXIO and Mares.alta(self) else 0
			pescas += 1
			pescas_hoje += 1
			_pesca_seed = (day * 7919 + int(minute) * 31 + pescas * 104729) & 0x7fffffff
		"conhecer_vale":
			prog.stats[Vale.INICIO] = day
			log.append("aviso:Regador e 2 madeiras por placa. Fonte, curva e foz.")
		"recuperar_margem":
			if not _gastar("madeira",2):
				return {"tipo":tipo,"ok":false,"motivo":"sem_madeira"}
			water -= int(ctx.agua)
			prog.stats[Vale.PREFIXO + ctx.trecho] = day
			ganha_xp("coleta",4)
			log.append("aviso:Mudas protegidas! Veja a margem amanhã.")
		"instalar_suporte":
			prog.stats[Mutirao.INSTALADO] = day
			log.append("aviso:Barril pronto! Lúcia recebe milho e ovo na mercearia.")
		"refeicao_mata":
			prog.stats[Mutirao.PORCOES] -= 1
			prog.stats[Mutirao.ULTIMA] = day
			energy = mini(energia_max(),energy+24)
			log.append("aviso:Refeições restantes: %d" % prog.stats[Mutirao.PORCOES])
		"colher_flor":
			var qtd: int = 1 + nivel("coleta") / 4
			if not _receber("flor", qtd):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			flores_colhidas[ctx.flor] = day
			ganha_xp("coleta", 2)
		"coletar_recurso":
			var rr: Dictionary = lay.recurso_de(String(ctx.recurso))
			var it: String = String(rr.item)
			var bonus_material: int = beneficio_profissional("material_extra") if it in ["madeira","pedra"] else 0
			if not _receber(it, int(rr.qtd) + nivel("coleta") / 6 + prog.extra_ferramenta(String(rr.get("ferramenta", ""))) + bonus_material):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			recursos_colhidos[String(ctx.recurso)] = day
			ganha_xp("coleta", 2)
			prog.somar("coletou_" + it, int(rr.qtd))
		"silo":
			var rs: Dictionary = ObrasProp.silo_abastecer(self)
			rs["tipo"] = tipo
			return rs
		"ben_recolher":
			var rb: Dictionary = ObrasProp.ben_recolher(self)
			rb["tipo"] = tipo
			return rb
		"estufa_colher":
			var re_: Dictionary = ObrasProp.est_colher(self)
			re_["tipo"] = tipo
			return re_
		"colher_fruta":
			var qf: int = 2 + nivel("coleta") / 4
			if not _receber("laranja", qf):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			flores_colhidas[ctx.fruta] = day   # reaproveita o dicionario do save v9 (ids "pomar_*" nao colidem com flores)
			ganha_xp("coleta", 3)
		"chocar":
			if not _gastar("ovo"):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			chocando.append(incubacao())
		"folhas":
			Compostagem.colher(composto)
			prog.stats["folhas_"+FOLHAS[c]] = day
		"iniciar_composto":
			Compostagem.iniciar(composto)
		"recolher_adubo":
			if not _receber("adubo", int(composto.pronto)):
				return {"ok": false, "tipo": tipo, "motivo": "limite_quantidade"}
			Compostagem.recolher(composto)
		"lar":
			return ctx
		"encontro", "despensa", "mesa_praca", "quadro", "obra", "beneficio", "estufa":
			return {"ok": true, "tipo": tipo, "motivo": ""}
		"remessa":
			# Abrir a caixa não vende nada. A confirmação explícita aplica o plano.
			return {"ok": true, "tipo": tipo, "motivo": ""}
		"dormir":
			dormir(false)
	energy -= custo
	Voltas.registrar(self,"fruta" if tipo == "colher_fruta" else tipo)
	_ev(tipo)
	if guia.caderno=="semana" and tipo in ["lavrar","plantar","regar","colher","encher"]:
		preload("res://scripts/sim/roteiro_semana.gd").avancar(self)
	if tipo == "colher":
		_ev("colheu_" + String(ctx.get("cultura_colhida", "")))
	if tipo == "plantar":
		_ev("plantou_" + String(ctx.cultura))
	if ctx.get("medicao",false):
		return {"ok":true,"tipo":tipo,"motivo":"","msg":"Margem medida"}
	return {"ok": true, "tipo": tipo, "motivo": ""}

## Produtos disponíveis para remessa incluem os já guardados na caixa.
## A configuração é uma transação: validar todas as quantidades antes de alterar
## inventário/remessa. O dinheiro continua sendo recebido somente ao dormir.
func remessa_disponiveis() -> Dictionary:
	var total: Dictionary = {}
	for k in Defs.ITENS:
		if int(Defs.ITENS[k].get("venda", 0)) > 0:
			var n: int = int(inv.get(k, 0)) + int(remessa.get(k, 0))
			if n > 0:
				total[k] = n
	return total

## O plano de venda e o plano de movimento compartilham a validação.
## A cotação também recusa uma distribuição que transborde qualquer pilha.
func _plano_remessa(plano: Dictionary) -> Dictionary:
	var total: int = 0
	var disponiveis: Dictionary = remessa_disponiveis()
	for k in plano:
		if not Defs.ITENS.has(k) or int(Defs.ITENS[k].get("venda", 0)) <= 0:
			return {"ok": false, "motivo": "quantidade_invalida"}
		if not EstoqueTx.quantidade_valida(plano[k]) or int(plano[k]) > int(disponiveis.get(k, 0)):
			return {"ok": false, "motivo": "quantidade_invalida"}
	var sai_m: Dictionary = {}
	var entra_m: Dictionary = {}
	var sai_r: Dictionary = {}
	var entra_r: Dictionary = {}
	for k in disponiveis:
		var delta: int = int(plano.get(k, 0)) - int(remessa.get(k, 0))
		if delta > 0:
			sai_m[k] = delta
			entra_r[k] = delta
		elif delta < 0:
			sai_r[k] = -delta
			entra_m[k] = -delta
	var retiradas: Array = [sai_m, sai_r]
	var entradas: Array = [entra_m, entra_r]
	var tx: Dictionary = EstoqueTx.lotes(self, ["inv", "remessa"], retiradas, entradas, true, false, false)
	if not tx.ok:
		return tx
	for k in plano:
		total += _valor_lotes(k, int(plano[k]), EstoqueTx.quantidade(tx.graus, "remessa", k))
	return {"ok": true, "valor": total, "retiradas": retiradas, "entradas": entradas, "graus": tx.graus}

## O trecho selecionado ocupa as últimas posições da mesma curva de demanda.
func _valor_lotes(id: String, qtd: int, especiais: int) -> int:
	var total := valor_item(id, qtd)
	if not EstoqueTx.cultura(id) or especiais == 0:
		return total
	var trecho := total - valor_item(id, qtd - especiais)
	return total + trecho / 10

## Valor da alternativa de vender os mesmos insumos agora, normais primeiro.
func valor_na_mochila(id: String, qtd: int) -> int:
	var normais := int(inv.get(id,0)) - selecionados_em("inv",id)
	return _valor_lotes(id,qtd,maxi(0,qtd-normais))

func selecao_prevista(plano: Dictionary, id: String) -> int:
	return EstoqueTx.quantidade(_plano_remessa(plano).get("graus", {}), "remessa", id)

func cotar_remessa(plano: Dictionary) -> int:
	var p: Dictionary = _plano_remessa(plano)
	return int(p.valor) if p.ok else -1

func configurar_remessa(plano: Dictionary) -> Dictionary:
	if loc != "fazenda" or lay.gatilho(alvo()).get("tipo", "") != "remessa":
		return {"ok": false, "motivo": "longe_da_caixa"}
	var p: Dictionary = _plano_remessa(plano)
	if not p.ok:
		return {"ok": false, "motivo": "quantidade_invalida"}
	var tx: Dictionary = EstoqueTx.lotes(self, ["inv", "remessa"], p.retiradas, p.entradas, true)
	if not tx.ok:
		return {"ok": false, "motivo": "quantidade_invalida"}
	for k in remessa.keys():
		if int(remessa[k]) == 0:
			remessa.erase(k)
	_ev("remessa")
	return {"ok": true, "valor": int(p.valor)}

## Na estante da ala nova, guardar as colheitas em uma única transferência
## verificada. Compartilha estoque e qualidade com o baú e a cozinha.
func lote_da_horta() -> Dictionary:
	var lote := {}
	if loc == "casa" and lay.ESTANTE.has_point(alvo()) and lay.ala_despensa():
		for id in inv:
			if EstoqueTx.cultura(id) and inv[id] > 0:
				var cabe := mini(inv[id], EstoqueTx.MAX_PILHA - int(despensa.get(id,0)))
				if cabe > 0:
					lote[id] = cabe
	return lote

func guardar_horta(lote: Dictionary) -> bool:
	if lote.is_empty() or lote != lote_da_horta():
		return false
	return EstoqueTx.lotes(self, ["inv","despensa"], [lote,{}], [{},lote], true).ok

## Guarda ou retira uma quantidade inteira. Sem venda, XP, recompensa ou custo.
## O modelo, não a tela, valida alcance, procedência do item e disponibilidade.
func transferir_despensa(item: String, quantidade: Variant, guardar: bool) -> Dictionary:
	if loc != "casa" or not lay.sala_despensa(alvo()):
		return {"ok": false, "motivo": "longe_da_despensa"}
	if not Defs.ITENS.has(item):
		return {"ok": false, "motivo": "item_desconhecido"}
	if not (quantidade is int or quantidade is float):
		return {"ok": false, "motivo": "quantidade_invalida"}
	var v: float = float(quantidade)
	if not is_finite(v) or v < 1.0 or v != floorf(v) or v > 2147483647.0:
		return {"ok": false, "motivo": "quantidade_invalida"}
	var q: int = int(v)
	var retiradas: Array = [{item: q}, {}] if guardar else [{}, {item: q}]
	var entradas: Array = [{}, {item: q}] if guardar else [{item: q}, {}]
	var tx: Dictionary = EstoqueTx.lotes(self, ["inv", "despensa"], retiradas, entradas, true)
	if not tx.ok:
		return tx
	return {"ok": true, "quantidade": q, "motivo": ""}

func flor_disponivel(id: String) -> bool:
	if estacao() == 3:
		return false
	return not flores_colhidas.has(id) or day - int(flores_colhidas[id]) >= Defs.FLOR_REBROTA_DIAS

## Pomar (MM13): frutifica so no verao/outono e rebrota FRUTA_REBROTA_DIAS dias depois da colheita.
func prazo_pomar() -> int:
	return Defs.FRUTA_REBROTA_DIAS-int(Campo.restaurado(self))

func fruta_disponivel(id: String) -> bool:
	if not (estacao() in Defs.FRUTA_ESTACOES):
		return false
	return not flores_colhidas.has(id) or day - int(flores_colhidas[id]) >= prazo_pomar()

func fruta_motivo(id: String) -> String:
	if not (estacao() in Defs.FRUTA_ESTACOES):
		return "Fora de safra: laranjas so no verao e no outono"
	var faltam: int = prazo_pomar() - (day - int(flores_colhidas.get(id, day - prazo_pomar())))
	return "A laranjeira ainda descansa (%d dia%s)" % [maxi(faltam, 1), "" if faltam <= 1 else "s"]

# ---------------------------------------------------------------- pesca (sorteio determinista; o minigame de tempo vive na cena)
func pesca_espera() -> float:
	return maxf(0.8, 1.5 + float(_pesca_seed % 250) / 100.0 - 0.4 * float(prog.bonus_vara()))

func pesca_janela() -> float:
	return 0.7 + 0.08 * float(nivel("pesca")) + 0.15 * float(prog.bonus_vara()) + float(beneficio_profissional("janela_pesca_ms")) / 1000.0

## Estoque da lagoa (lazy: vazio = cheio no nivel de manejo atual, que cobre saves anteriores a MM17-H1).
func _lagoa() -> Dictionary:
	if lagoa_estoque.is_empty():
		lagoa_estoque = LagoaPeixes.novo(prog.nivel_mel("lagoa"))
	return lagoa_estoque

func cena_vista(id: String) -> bool:
	return id in cenas_vistas

func cena_marcar(id: String) -> void:
	if not (id in cenas_vistas) and cenas_vistas.size() < 64:
		cenas_vistas.append(id)
		# H1: acontecimento social rende amizade UMA vez (so quando a cena e marcada pela 1a vez)
		var r: Dictionary = CENAS_SOCIAIS.get(id, {})
		if not r.is_empty() and vizinhos.amizades.has(String(r.morador)):
			vizinhos._ganha(String(r.morador), int(r.pontos))
	if id == "chegada_teo" and cena_vista(id):
		prog.stats.erase(Progresso.CHEGADA_PENDENTE)

## H1: cenas sociais disparadas pelo mundo (nao pela historia). morador = quem fala; dist = alcance em celulas; exige a intro/chegada ja vista.
const CENAS_SOCIAIS := {"lucia_praca": {"morador": "lucia", "pontos": 15, "dist": 7.0}}

## id da cena social pronta para tocar agora ou "". Regras: ao ar livre na fazenda, sem cena ja vista, chegada do Teo ja vista (a intro nao e atropelada),
## o morador esta presente, PARADO (nao no meio do trajeto) e perto da jogadora.
func cena_social_pronta() -> String:
	if loc != "fazenda" or not cena_vista("chegada_teo"):
		return ""
	var c: Vector2i = cell_of(pos)
	for id in CENAS_SOCIAIS.keys():
		if cena_vista(String(id)):
			continue
		var r: Dictionary = CENAS_SOCIAIS[id]
		var m: String = String(r.morador)
		if not vizinhos.presente(m) or vizinhos.andando(m):
			continue
		var mc: Vector2i = vizinhos.celula(m)
		if Vector2(mc - c).length() <= float(r.dist):
			return String(id)
	return ""

func lagoa_pescavel() -> int:
	return LagoaPeixes.total_pescavel(_lagoa())

func lagoa_peixes(especie: String) -> float:
	return float(_lagoa().get(especie, 0.0))

func _populacao(local: String) -> Dictionary:
	if local == "lagoa":
		return lagoa_estoque if not lagoa_estoque.is_empty() else LagoaPeixes.novo(prog.nivel_mel("lagoa"))
	return habitats[local] if habitats.has(local) else LagoaPeixes.novo(0)

func _pesos_pesca(local: String) -> Array:
	var w: Array = Defs.PESCA_PESOS[estacao()].duplicate()
	if clima == "chuva":
		w[1] = int(w[1] * 1.5)
	if int(w[1]) > 0:
		w[1] = int(w[1]) + 4 * nivel("pesca")
	# estoque finito: lagoa cheia = sorteio identico ao anterior; abaixo disso pesos ponderados pelo que resta (0 = especie esgotada)
	var estoque := _populacao(local)
	var manejo := int(prog.nivel_mel("lagoa")) if local == "lagoa" else 0
	if local in LagoaPeixes.PERFIS:
		for i in w.size():
			w[i] *= LagoaPeixes.PERFIS[local][i]
	return w if LagoaPeixes.cheio(estoque,manejo) else LagoaPeixes.pesos(w,estoque,manejo)

## "Fonte do vale" no mapa é outra região. O olho de água que
## compartilha o estoque da Lagoa aparece em Rotas como Nascente.
func descanso_pesca(local:String) -> String:
	if pescas_hoje>=prog.limite_pesca():
		return "Cota do dia atingida · volte amanhã."
	var p:=previsao_pesca(local)
	if p.is_empty():return "Procure outra margem."
	if p.amanha==0:return "Sem peixes amanhã · descanse esta água."
	return "%s · previsão de %d amanhã." % [p.nome,p.amanha]

func dica_gelo(c:Vector2i) -> String:
	var mata:bool=lay.habitat(c)=="mata"
	if tool_name()=="regador":
		return "Gelo · água a nordeste" if mata else "Gelo · fonte da vila (Nascente)"
	if not pesca_liberada(): return "Gelo · peça a vara a Teo"
	if pescas_hoje>=prog.limite_pesca(): return "Gelo · cota diária atingida"
	if mata and _pesos_pesca("mata").max()>0: return "Gelo · pesque a nordeste na correnteza"
	if _pesos_pesca("lagoa").max()>0: return "Gelo · pesque na Nascente da vila"
	if _pesos_pesca("enseada").max()>0: return "Gelo · pesque na Enseada"
	if _pesos_pesca("mata").max()>0: return "Gelo · correnteza a nordeste da Mata"
	return "Gelo · deixe os peixes voltarem"

## Expectativa condicional a acertar o duelo, vendendo uma unidade hoje.
func previsao_pesca(local: String) -> Dictionary:
	if not local in LagoaPeixes.NOMES:
		return {}
	var w := _pesos_pesca(local)
	var soma := 0
	var valor := 0
	for i in w.size():
		soma += int(w[i])
		valor += int(w[i]) * valor_item(LagoaPeixes.ESPECIES[i],1)
	var estoque := _populacao(local).duplicate()
	var hoje := LagoaPeixes.total_pescavel(estoque)
	LagoaPeixes.noite(estoque,prog.nivel_mel("lagoa") if local == "lagoa" else 0)
	if local == "enseada":
		Vale.recuperar(estoque,prog.stats,day+1)
	return {"nome":LagoaPeixes.NOMES[local], "hoje":hoje, "amanha":LagoaPeixes.total_pescavel(estoque),
		"valor":roundi(float(valor)/soma) if soma else 0,
		"comum":LagoaPeixes.ESPECIES[w.find(w.max())] if soma else ""}

func peixe_sorteado(seed: int) -> String:
	var w := _pesos_pesca(_origem_linha)
	var total: int = int(w[0]) + int(w[1]) + int(w[2])
	if total <= 0:
		return ""
	var r: int = (seed >> 3) % total
	var especies: Array = ["carpa", "truta", "bagre"]
	for i in range(3):
		if r < int(w[i]):
			return especies[i]
		r -= int(w[i])
	return "carpa"

## Peixe que esta na linha neste lancamento (o mesmo que pescar_resolver entrega se o duelo for vencido).
func peixe_da_linha() -> String:
	return peixe_sorteado(_pesca_seed)

func pescar_resolver(acertou: bool) -> Dictionary:
	var baixio:=_lance_mares==day
	if _lance_mares!=0:
		_lance_mares=-1
		if not baixio:
			return {"ok":false,"motivo":"linha_recolhida"}
	if not acertou:
		ganha_xp("pesca", 1)
		return {"ok": false, "motivo": "escapou"}
	var peixe: String = peixe_sorteado(_pesca_seed)
	if peixe == "":
		return {"ok": false, "motivo": "lagoa_vazia"}
	if not _receber(peixe, 1):
		return {"ok": false, "motivo": "limite_quantidade"}
	var estoque := _populacao(_origem_linha)
	LagoaPeixes.retira(estoque, peixe)
	if _origem_linha == "lagoa":
		lagoa_estoque = estoque
	else:
		habitats[_origem_linha] = estoque
	if _origem_linha == "enseada":
		Voltas.registrar(self,"mar")
	if estacao() == 3:
		prog.stats["frio_"+_origem_linha] = day
	if baixio and Mares.estado(self)=="pesca":
		prog.stats[Mares.PESCA]=day
		log.append("aviso:Peixe para a feira · confira as mudas do viveiro")
	ganha_xp("pesca", 4)
	if not carreira.is_empty() and not prog.stats.has(Primeiros.LANCE):
		prog.stats[Primeiros.LANCE]=day
		log.append("aviso:Primeiro peixe! Venda na remessa ao lado de casa.")
	_ev("pescou_" + peixe)
	return {"ok": true, "peixe": peixe}

# ---------------------------------------------------------------- comer e cozinhar
func energia_do_item(item: String) -> int:
	var base: int = int(Defs.ITENS.get(item, {}).get("comer", 0))
	if String(Defs.ITENS.get(item, {}).get("tipo", "")) == "prato":
		base = int(round(float(base) * (1.0 + 0.05 * float(nivel("culinaria")) + 0.01 * float(prog.bonus_prato()))))
		base = int(round(float(base) * (100.0 + float(beneficio_profissional("energia_prato"))) / 100.0))
	return base

## Nivel de uma melhoria como o save declara (0 se ausente/malformado; a validacao de progresso recusa o resto).
static func _nivel_no_save(d: Dictionary, id: String) -> int:
	var p: Variant = d.get("progresso", {})
	if not p is Dictionary or not p.get("melhorias", {}) is Dictionary:
		return 0
	var v: Variant = p.get("melhorias", {}).get(id, 0)
	return int(v) if (v is int or v is float) else 0

func energia_max() -> int:
	return prog.energia_max()

# ---------------------------------------------------------------- pedidos do Teo
var pedido: Dictionary = {}               # {item, qtd, dia, prazo, feito}: um pedido por semana, so depois de conhecer o Teo

func pedido_ativo() -> Dictionary:
	if pedido.is_empty() or bool(pedido.feito) or day > int(pedido.prazo):
		return {}
	return pedido

static func recompensa_pedido(p: Dictionary) -> int:
	return int(round(float(p.qtd) * float(Defs.ITENS[String(p.item)].venda) * Defs.PEDIDO_BONUS))

## Catálogo de pedidos autoral, com condições e viabilidade conservadora.
const MORADORES_PEDIDOS := ["teo", "lucia", "bento"]

## Não promete que o jogador conseguirá o item: recusa as ofertas claramente
## impossíveis pela estação, duração, falta de instalações ou falta de acesso.
func pedido_viavel(item: String, qtd: int, prazo: int = Defs.PEDIDO_PRAZO_DIAS) -> bool:
	if prazo < 0 or qtd < 1 or not Defs.ITENS.has(item):
		return false
	var falta: int = qtd - int(inv.get(item, 0))
	if falta <= 0:
		return true
	if item == "ovo":
		return galinhas > 0 and ovos_prontos + galinhas * prazo >= falta
	if item == "leite":
		return not gado.is_empty() and ObrasProp.pronta(obras, "celeiro") and gado.size() * (prazo + 1) * 2 >= falta
	var tipo: String = String(Defs.ITENS[item].tipo)
	if tipo == "peixe":
		return prazo > 0 and pesca_liberada()
	if tipo == "cultura":
		for cid in Defs.CROPS:
			var c: Dictionary = Defs.CROPS[cid]
			if String(c.item) != item:
				continue
			var em_campo: int = 0
			for cel in soil:
				var planta: Dictionary = soil[cel]
				if String(planta.get("cultura", "")) != cid:
					continue
				var noites: int = maxi(0, int(c.dias) - int(planta.get("idade", 0)))
				if noites > prazo:
					continue
				var viva: bool = true
				for dia in range(day, day + noites + 1):
					if not estacao(dia) in c.estacoes:
						viva = false
						break
				if viva:
					em_campo += 1
			if ObrasProp.pronta(obras, "estufa"):
				for vaso in estufa:
					if String(vaso.c) == cid and int(vaso.pronto) <= day + prazo:
						em_campo += 1
			if em_campo >= falta:
				return true
			var previsao: Dictionary = previsao_plantio(String(cid))
			var ciclo: int = int(c.dias)
			var sementes: int = int(inv.get(String(c.semente_item), 0))
			# Um canteiro leva pelo menos o ciclo previsto; compra de sementes
			# ainda depende da loja/horário e dinheiro. Não usar o preço de Stardew.
			var pode_semear: bool = sementes + int(gold / maxi(1, int(c.semente))) >= falta - em_campo
			if not pode_semear or ciclo > prazo:
				return false
			if String(previsao.estado) == "seguro":
				return true
			return ObrasProp.pronta(obras, "estufa") and ObrasProp.est_cap() - estufa.size() >= falta - em_campo
		return false
	if tipo == "processado":
		if not ObrasProp.pronta(obras, "reforma_cabana"):
			return false
		var plano: Dictionary = ObrasProp.ben_planejar(beneficio, item, falta, day, prazo)
		if not plano.viavel:
			return false
		for k in plano.ingredientes:
			if not pedido_viavel(String(k), int(plano.ingredientes[k]), int(plano.prazo_ingredientes)):
				return false
		return true
	if tipo == "prato":
		for rec in Defs.RECEITAS:
			if String(rec.id) == item and String(rec.get("cat", "cozinhar")) == "cozinhar":
				for k in rec.ing:
					if not pedido_viavel(String(k), int(rec.ing[k]) * falta, prazo):
						return false
				return true
		return false
	if item == "flor":
		return estacao() != 3 and prazo > 0
	if item == "laranja":
		return estacao() in [1,2] and prazo > 0
	return false

func _gera_pedido(morador: String = "teo") -> Dictionary:
	var el: Array = PedidosCatalogo.ofertas(self, morador)
	if el.is_empty():
		return {}
	var e: Dictionary = PedidosCatalogo.escolher(self,el)
	var p: Dictionary = {"item": String(e.item), "qtd": int(e.qtd), "dia": day, "prazo": day + Defs.PEDIDO_PRAZO_DIAS, "feito": false}
	if morador != "teo":
		p["morador"] = morador
	return p

## Uma oportunidade semanal, rotacionada entre moradores conhecidos.
## Nao substitui um contrato ativo por visitar outro estabelecimento.
func _atualiza_pedido() -> void:
	# Uma oferta de balcão no primeiro giro. Não tomar a vaga de um pedido existente.
	if day <= 7 and not carreira.is_empty() and pedido.is_empty() and int(inv.get("nabo",0)) >= 4:
		for oferta in PedidosCatalogo.ofertas(self,"lucia"):
			if oferta.id == "lucia_legado_01":
				pedido = {"item":oferta.item,"qtd":int(oferta.qtd),"dia":day,"prazo":day+Defs.PEDIDO_PRAZO_DIAS,"feito":false,"morador":"lucia"}
				log.append("pedido_novo")
				log.append("aviso:Lúcia quer quatro nabos na mercearia")
				return
	if (pedido.is_empty() or ((day-1)%7==0 and (pedido.feito or day>pedido.prazo))) and Primeiros.encomenda(self): return
	var conhecidos: Array = []
	for id in MORADORES_PEDIDOS:
		if vizinhos.amizades.has(id) and int(vizinhos.amizades[id].pontos) >= 100:
			conhecidos.append(id)
	if conhecidos.is_empty():
		return
	var segunda: bool = (day - 1) % 7 == 0
	if pedido.is_empty() or (segunda and (bool(pedido.feito) or day > int(pedido.prazo) or day - int(pedido.dia) >= 7)):
		var indice: int = floori(float(day - 1) / 7.0) % conhecidos.size()
		# Se o primeiro morador não tem oferta viável, tentar os outros.
		# Nunca substituir um pedido ativo nem aumentar o limite semanal.
		for i in range(conhecidos.size()):
			var candidato: Dictionary = _gera_pedido(String(conhecidos[(indice + i) % conhecidos.size()]))
			if not candidato.is_empty():
				pedido = candidato
				PedidosCatalogo.publicado(self,pedido)
				log.append("pedido_novo")
				break

func dono_pedido(p: Dictionary) -> String:
	return String(p.get("morador", "teo"))

func _perto_do_morador(id: String) -> bool:
	if not Moradores.DADOS.has(id) or not _pe_livre(pos):
		return false
	if loc == "fazenda":
		return vizinhos.presente(id) and vizinhos.celula(id) == alvo()
	var r: Dictionary = vizinhos.residente(loc)
	if not r.is_empty() and String(r.id) == id and r.cell == alvo():
		return true
	var at: Dictionary = lay.sala_dados(loc).get("atendente", {})
	return not at.is_empty() and String(at.id) == id and lay.sala_aberta(loc, minute) and lay.sala_conversar(alvo(), loc)

func entregar_pedido(morador: String = "") -> Dictionary:
	if valida_pedido(pedido) != "":
		return {"ok": false, "motivo": "pedido_invalido"}
	var p: Dictionary = pedido_ativo()
	if p.is_empty():
		return {"ok": false, "motivo": "sem_pedido"}
	var id: String = dono_pedido(p)
	if morador != "" and morador != id:
		return {"ok": false, "motivo": "morador_errado"}
	if not _perto_do_morador(id):
		return {"ok": false, "motivo": "teo_ausente" if id == "teo" else "morador_ausente"}
	if int(inv.get(String(p.item), 0)) < int(p.qtd):
		return {"ok": false, "motivo": "faltam_itens"}
	var ouro: int = recompensa_pedido(p)
	if not vizinhos.amizades.has(id) or not _cabe_ouro(ouro) or not _gastar(p.item, int(p.qtd)):
		return {"ok": false, "motivo": "limite_quantidade"}
	gold += ouro
	vizinhos._ganha(id, Defs.PEDIDO_AMIZADE)
	pedido.feito = true
	if id == "lucia" and p.item == "nabo":
		prog.stats["nabos_lucia"] = 1
	_ev("pedido_entregue")
	_eventos_amizade()
	return {"ok": true, "ouro": ouro, "pontos": Defs.PEDIDO_AMIZADE}

## Consulta pura para o quadro da praca. Nao aceita, entrega ou cria pedidos.
func agenda_povoado() -> Dictionary:
	var p: Dictionary = pedido_ativo().duplicate(true)
	if not p.is_empty():
		var id: String = dono_pedido(p)
		p["morador"] = id
		p["nome_morador"] = String(Moradores.DADOS[id].nome)
		p["nome_item"] = String(Defs.ITENS[String(p.item)].nome)
		p["tem"] = int(inv.get(String(p.item), 0))
		p["ouro"] = recompensa_pedido(p)
		p["dias_restantes"] = maxi(0, int(p.prazo) - day)
		p["destino"] = {"teo": "Procure Teo no povoado ou na lagoa.", "lucia": "Entregue a Lucia no balcao (8h-20h).", "bento": "Entregue a Bento na bancada (7h-18h)."}[id]
	return {"pedido": p, "feira": proxima_feira(), "feira_aberta": feira_aberta(), "mercearia_aberta": lay.sala_aberta("mercearia",minute), "oficina_aberta": lay.sala_aberta("oficina",minute)}

static func valida_pedido(v: Variant) -> String:
	if not v is Dictionary:
		return "pedido invalido"
	if v.is_empty():
		return ""
	for k in ["item", "qtd", "dia", "prazo", "feito"]:
		if not v.has(k):
			return "pedido incompleto"
	if not v.item is String or not Defs.ITENS.has(v.item) or int(Defs.ITENS[v.item].get("venda", 0)) <= 0:
		return "item de pedido invalido"
	for k in ["qtd", "dia", "prazo"]:
		if not (v[k] is int or v[k] is float) or float(v[k]) != floorf(float(v[k])) or float(v[k]) < 1.0 or float(v[k]) > 100000.0:
			return "numero de pedido invalido: " + k
	if float(v.qtd) > 20.0 or float(v.prazo) < float(v.dia):
		return "pedido fora de faixa"
	if not v.feito is bool:
		return "flag de pedido invalida"
	if v.has("morador") and (not v.morador is String or not v.morador in MORADORES_PEDIDOS):
		return "morador de pedido invalido"
	return ""

func comer(item: String) -> Dictionary:
	if energia_do_item(item) <= 0:
		return {"ok": false, "motivo": "nao_comestivel"}
	if int(inv.get(item, 0)) <= 0:
		return {"ok": false, "motivo": "sem_item"}
	if energy >= energia_max():
		return {"ok": false, "motivo": "energia_cheia"}
	if not _gastar(item):
		return {"ok": false, "motivo": "sem_item"}
	var antes: int = energy
	energy = mini(energia_max(), energy + energia_do_item(item))
	_ev("comeu_" + item)
	return {"ok": true, "ganho": energy - antes}

## Consulta pura para decidir entre consumir, vender os ingredientes ou preparar um prato.
## Usa a cotacao de hoje, inclusive feira; nao pressupoe ingredientes disponiveis.
func cotacao_receita(id: String, lotes: Variant = 1, usar_despensa: bool = false) -> Dictionary:
	if not Receitas.inteiro(lotes,1,Receitas.MAX_LOTES):
		return {}
	var r: Dictionary = Receitas.receita(id)
	if r.is_empty() or String(r.get("cat","cozinhar")) != "cozinhar":
		return {}
	var insumos: int = 0
	var energia_insumos: int = 0
	var flex: bool = not r.get("grupos",[]).is_empty()
	var necessidades: Dictionary = {}
	if flex:
		var plano: Dictionary = Receitas.planejar(id,lotes,inv,despensa,usar_despensa)
		if not plano.faltam.is_empty():
			# Sem composição concreta não existe preço exato dos ingredientes.
			var saida_flex: String = String(r.get("saida",id))
			var n_flex: int = int(r.get("qtd",1))*int(lotes)
			return {"cotavel":false,"venda":valor_item(saida_flex,n_flex),"energia":energia_do_item(saida_flex),"qtd":n_flex,"lotes":int(lotes)}
		for fonte in [plano.mochila,plano.despensa]:
			for k in fonte:
				necessidades[k]=int(necessidades.get(k,0))+int(fonte[k])
	else:
		for k in r.ing:
			necessidades[k]=int(r.ing[k])*int(lotes)
	for k in necessidades:
		var unidades: int = int(necessidades[k])
		# Cotação independente de uma remessa hipotética, com saturação e feira.
		var especiais := 0
		if EstoqueTx.cultura(k) and not selecionados.is_empty():
			var restante := unidades
			for fonte in (["inv", "despensa"] if usar_despensa else ["inv"]):
				var total := int(get(fonte).get(k, 0))
				var retirar := mini(total, restante)
				especiais += maxi(0, retirar - (total - selecionados_em(fonte, k)))
				restante -= retirar
		insumos += _valor_lotes(k, unidades, especiais)
		energia_insumos += energia_do_item(String(k)) * unidades
	var qtd: int = int(r.get("qtd",1)) * int(lotes)
	var saida: String = String(r.get("saida",id))
	var venda: int = valor_item(saida,qtd)
	return {"cotavel":true,"insumos":insumos,"venda":venda,"delta":venda-insumos,
		"energia":energia_do_item(saida),"energia_insumos":energia_insumos,"qtd":qtd,"lotes":int(lotes)}

## Manejo da composteira junto ao galinheiro: consulta remota, acao somente no local.
func status_irrigacao() -> Dictionary:
	var nivel_ir: int = prog.nivel_mel("irrigacao")
	var deg: Dictionary = Irrigacao.degrau(nivel_ir)
	var r: Dictionary = irrigacao.duplicate(true)
	r["nivel"] = nivel_ir
	r["cap"] = int(deg.cap)
	r["limite"] = int(deg.limite)
	r["lado"] = 2 * int(deg.raio) + 1 if nivel_ir > 0 else 0
	r["cobertura"] = Irrigacao.cobertura(lay, Irrigacao.centro(irrigacao), nivel_ir).size()
	r["pode_marcar"] = nivel_ir > 0 and loc == "fazenda" and lay.terreno(alvo()) == "f" and lay.objeto_em(alvo()) == "" and not lay.bloqueada(alvo())
	r["pode_abastecer"] = nivel_ir > 0 and loc == "fazenda" and lay.terreno(alvo()) == "w" and int(irrigacao.agua) < int(deg.cap) and energy >= Irrigacao.CUSTO_ENERGIA
	r["custo_energia"] = Irrigacao.CUSTO_ENERGIA
	return r

func definir_area_irrigacao() -> Dictionary:
	if not status_irrigacao().pode_marcar:
		return {"ok": false, "motivo": "alvo_invalido"}
	var c: Vector2i = alvo()
	irrigacao.centro = [c.x, c.y]
	# Apenas configura para a manha seguinte; nao rega instantaneamente.
	return {"ok": true}

func abastecer_irrigacao() -> Dictionary:
	var r: Dictionary = status_irrigacao()
	if not r.pode_abastecer:
		return {"ok": false, "motivo": "indisponivel"}
	var qtd: int = int(r.cap) - int(irrigacao.agua)
	irrigacao.agua = int(r.cap)
	energy -= Irrigacao.CUSTO_ENERGIA
	return {"ok": true, "qtd": qtd}

## A interacao usa a posicao real da ave na celula a frente, nunca o sprite ou uma lista remota.
func ave_no_alvo() -> int:
	if loc=="aviario" and tool_name()=="mao" and facing=="cima":
		var id := Aves.POSTOS.find(alvo())
		return id if Aves.pousada(self,id) else -1
	if loc != "fazenda" or tool_name() != "mao" or bando == null:
		return -1
	var alvo_c: Vector2i = alvo()
	var melhor: int = -1
	var distancia: float = 28.0
	for a in bando.birds:
		if a.abrigada or int(a.id) >= galinhas or Bando.cell(a.pos) != alvo_c:
			continue
		var d: float = pos.distance_to(a.pos)
		if d < distancia:
			distancia = d
			melhor = int(a.id)
	return melhor

## Adultas primeiro por padrão. A divisória permite priorizar pintos.
func racao_pendente_aves() -> int:
	var n: int = maxi(0, galinhas - alimentadas)
	if not carreira.is_empty():
		n += maxi(0, pintos.size() - pintos_alimentados)
	return n * Defs.RACAO_POR_GALINHA

## Devolve a quantidade consumida; o chamador desconta uma única vez.
func alimentar_bando(disponivel: int) -> int:
	var por: int = Defs.RACAO_POR_GALINHA
	var n: int = maxi(0, disponivel) / por
	var jovens := 0 if carreira.is_empty() else maxi(0,pintos.size()-pintos_alimentados)
	var reserva := mini(n,jovens) if Divisoria.crias_primeiro(self) else 0
	var a := mini(n-reserva,maxi(0,galinhas-alimentadas))
	var p := mini(n-a,jovens)
	alimentadas += a
	pintos_alimentados += p
	return (a + p) * por

## Consulta de progresso sem mutação de estado.
func incubacao() -> int:
	if not carreira.is_empty() and alimentadas >= galinhas:
		for a in aves:
			if a.ultimo_cuidado == day and a.vinculo >= 12 and a.bem_estar >= 50:
				return Defs.DIAS_CHOCAR-1
	return Defs.DIAS_CHOCAR

func status_crias() -> Dictionary:
	var mais_perto: int = Defs.DIAS_PINTO
	for idade in pintos:
		mais_perto = mini(mais_perto, maxi(1, Defs.DIAS_PINTO - int(idade)))
	return {"chocando": chocando.size(), "pintos": pintos.size(),
		"alimentados": pintos_alimentados, "racao_necessaria": racao_pendente_aves(),
		"noites_ate_adulto": mais_perto if not pintos.is_empty() else -1,
		"nutricao_ativa": not carreira.is_empty()}

## Ficha individual; idade contabilizada desde o registro adulto, nao idade biologica.
func status_aves() -> Array:
	var r: Array = Aves.ajustar(aves, galinhas)
	for a in r:
		var id: int = int(a.id)
		a["nome"] = String(Aves.NOMES[id])
		a["perfil"] = Aves.perfil(id)
		a["alimentada"] = Aves.alimentada(id, galinhas, alimentadas, day)
		a["rotina"] = "Aguarda espaço"
		if bando != null and id < bando.birds.size():
			var ave: Dictionary = bando.birds[id]
			a["rotina"] = RotinaAnimais.rotulo(String(ave.get("fase","pasto")), String(ave.estado) == "descansando")
		a["pode_cuidar"] = (perto_composto() or ave_no_alvo() == id) and int(a.ultimo_cuidado) != day
	return r

func cuidar_ave(id: int) -> Dictionary:
	if id < 0 or id >= galinhas or not (perto_composto() or ave_no_alvo() == id):
		return {"ok": false, "motivo": "indisponivel"}
	var r: Array = Aves.ajustar(aves, galinhas)
	if not Aves.cuidar(r[id], day):
		return {"ok": false, "motivo": "ja_cuidada"}
	aves = r
	_ev("carinho_ave")
	return {"ok": true}

func perto_composto() -> bool:
	return loc == "fazenda" and String(lay.gatilho(alvo()).get("tipo", "")) in ["galinheiro", "composteira"]

## Estado visual da composteira fisica (MM11): derivado do estado persistente (save v9), nunca guardado a parte.
func estado_composteira() -> String:
	if int(composto.pronto) > 0:
		return "pronta"
	if int(composto.noites) > 0:
		return "ativa"
	return "vazia"

func status_composto() -> Dictionary:
	var r: Dictionary = composto.duplicate()
	r["perto"] = perto_composto()
	r["pode_iniciar"] = Compostagem.pode_iniciar(composto) and bool(r.perto)
	r["pode_recolher"] = int(composto.pronto) > 0 and bool(r.perto)
	r["cap"] = Compostagem.CAP
	r["custo"] = Compostagem.CUSTO
	r["duracao"] = Compostagem.NOITES
	r["rendimento"] = Compostagem.RENDIMENTO
	return r

func iniciar_composto() -> Dictionary:
	if not perto_composto():
		return {"ok": false, "motivo": "longe"}
	if not Compostagem.iniciar(composto):
		return {"ok": false, "motivo": "indisponivel"}
	_ev("iniciou_composto")
	return {"ok": true}

func recolher_composto() -> Dictionary:
	if not perto_composto():
		return {"ok": false, "motivo": "longe"}
	if int(composto.pronto) <= 0:
		return {"ok": false, "motivo": "nao_pronto"}
	if not _receber("adubo", int(composto.pronto)):
		return {"ok": false, "motivo": "limite_quantidade"}
	var qtd: int = Compostagem.recolher(composto)
	_ev("fabricou_adubo")
	return {"ok": true, "qtd": qtd}

## Planejamento puro de consumo e rendimento; o jogador escolhe se a
## despensa da casa participa. A remessa nunca é fonte de ingredientes.
func plano_receita(id: String, lotes: Variant = 1, usar_despensa: bool = false) -> Dictionary:
	var plano: Dictionary = Receitas.planejar(id,lotes,inv,despensa,usar_despensa,prog.extra_fabricacao()+beneficio_profissional("fabricacao_extra"))
	if plano.has("lotes") and not Receitas.disponivel(self,id):
		plano.ok = false
		plano.motivo = "receita_bloqueada"
		return plano
	if plano.has("lotes") and (usar_despensa or int(plano.lotes) > 1 or bool(plano.variante)):
		if loc != "casa" or not lay.sala_fogao(alvo()) or not _pe_livre(pos):
			plano.ok = false
			plano.motivo = "longe_do_fogao"
	return plano

func pode_cozinhar(id: String, lotes: Variant = 1, usar_despensa: bool = false) -> bool:
	return bool(plano_receita(id,lotes,usar_despensa).ok)

func cozinhar(id: String, lotes: Variant = 1, usar_despensa: bool = false) -> Dictionary:
	if loc != "casa":
		return {"ok": false, "motivo": "longe_do_fogao"}
	var plano: Dictionary = plano_receita(id,lotes,usar_despensa)
	if not plano.ok:
		return {"ok":false,"motivo":plano.motivo}
	# Valida novamente todos os insumos e a saída antes de qualquer mutação.
	var saida: String = String(plano.saida)
	var tx: Dictionary = EstoqueTx.lotes(self, ["inv", "despensa"], [plano.mochila, plano.despensa], [{saida: int(plano.qtd)}, {}])
	if not tx.ok:
		return tx
	# Cada lote mantém a mesma XP e os mesmos eventos da receita unitária.
	# Nenhuma recompensa intermediária entra no plano de consumo já fechado.
	for _i in range(int(plano.lotes)):
		if plano.cat == "fabricar":
			_ev("fabricou_" + saida)
		else:
			ganha_xp("culinaria",5)
			_ev("cozinhou_" + saida)
	Capitulos.receita(self,saida)
	if bool(plano.variante):
		prog.somar("variacao_" + id,int(plano.lotes))
	return {"ok":true,"qtd":int(plano.qtd),"lotes":int(plano.lotes),"despensa":plano.despensa,"saida":saida}

# ---------------------------------------------------------------- moradores
func conversar_com(id: String) -> Dictionary:
	var r: Dictionary = vizinhos.conversar(id, day, estacao(), clima, feira_evento() if feira_aberta() else {})
	var texto_base: String = String(r.texto)
	if id == "teo" and loc == "fazenda" and _perto_do_morador(id) and lay.regiao(alvo()).get("id") in ["vale_sul","rancho"]:
		r.texto = "Olhe a água entre os juncos. Viu os filhotes? A gente fez bem em cuidar daqui." if Vale.total(prog.stats,day) == 3 else "Ali no varal deixei mudas de junco. É onde os peixes pequenos se escondem."
	elif id == "teo" and dia_da_estacao() % 7 == 3 and clima == "sol" and estacao() < 2:
		r.texto = "Lúcia guarda adubo para quem planta, colhe e recolhe ovos. Veja as Voltas em Planejar." if estacao() == 0 else "De manhã vou ao pomar, depois sigo para o mar. Se servir alguém na praça, conte ao Bento."
	elif id == "teo" and estacao() == 3 and dia_da_estacao() % 7 == 3 and clima == "sol":
		r.texto = "Nem pise no gelo fino! A fonte da vila ainda corre. Na Mata, siga até a correnteza a nordeste."
	elif id == "teo" and estacao() == 2 and dia_da_estacao() % 7 == 3 and clima == "sol":
		r.texto = "Junto folhas perto da cerca do pasto, do tamarindo da vila e do pomar. Com a cama das galinhas, dão um ótimo adubo."
	# No reencontro, a vila reage ao que está acontecendo na fazenda.
	# Preservar a fala de abertura e as conversas especiais da feira.
	if r.pontos == 0 and not feira_aberta():
		if id == "lucia" and not pintos.is_empty() and not carreira.is_empty():
			var crias := status_crias()
			if crias.alimentados < crias.pintos:
				r.texto = "Ouvi piados lá do portão! Ainda faltam %d porções para os pequenos. Confira o cocho." % (crias.pintos - crias.alimentados)
			else:
				r.texto = "De papo cheio, eles dormem tão quietos… Se comerem todo dia, o primeiro cresce em %d noite(s)." % crias.noites_ate_adulto
		elif id == "bento" and inv.get("bolinho_bagre",0) > 0:
			r.texto = "Reconheço esse cheiro. Meu pai trazia bolinhos de bagre embrulhados numa folha. A gente dividia ali na soleira."
		elif id == "teo" and pesca_liberada() and clima == "chuva":
			r.texto = "Quando a truta para, eu quase prendo a respiração. Deixo a vara no meio, pronta pro arranque."
	Mesa.conversar(self,id,r)
	Voltas.conversar(self,id,r)
	# Encontro presencial e opcional, depois de conhecer as placas da MM56.
	# Nao interceptar eventos de feira, historias ou falas de abertura.
	if id == "teo" and r.texto == texto_base and not r.get("mesa",false) and not feira_aberta():
		var fala_ponta: String = PontaCosta.conversar(self)
		if fala_ponta != "":
			r.texto = fala_ponta
			r.expressao = "feliz"
			r.ponta = true
	if id == "lucia" and _perto_do_morador(id) and not feira_aberta() and r.texto == texto_base and not r.get("mesa",false):
		if Natureza.R.vaso(self) and not prog.stats.has(Natureza.R.COMENTARIO):
			r.texto = "Viu o vaso lá fora? É a sua salicórnia da Foz. Veio pelo Entreposto e já soltou uma folha!"
			r.expressao = "feliz"
			prog.stats[Natureza.R.COMENTARIO] = day
		elif prog.stats.has("nabos_lucia") and not prog.stats.has("fala_nabos"):
			r.texto = "Viu a caixa na entrada? Os seus nabos vão na sopa de hoje. Guardei as folhas para o caldo."
			prog.stats["fala_nabos"] = 1
	# Só substituir a primeira fala normal, presencial, sem encobrir eventos ou serviços.
	if r.pontos > 0 and r.texto == texto_base and not r.get("mesa",false) and not feira_aberta() and _perto_do_morador(id) and (id != "teo" or pesca_liberada()):
		Topicos.aplicar(prog.stats,id,day,r)
	if id=="teo" and loc=="casa" and Lar.juntos(self) and _perto_do_morador(id) and r.texto==texto_base:
		r.texto = Lar.fala(self)
		r.expressao = "feliz"
	if r.texto==texto_base and Hortas.encontro(self,id):
		r.texto = "Trouxe a colher de pau. Lúcia disse que hoje dá para mais uma tigela." if id=="bento" else "É terça de caldo! Bento já pôs a mesa. Trouxe algo da horta?"
	if r.texto==texto_base and not r.get("mesa",false) and not feira_aberta() and _perto_do_morador(id):
		var fala := Capitulos.reacao(self,id)
		if fala!="":
			r.texto = fala
			prog.stats[Capitulos.COMENTARIO] = day
	# A conversa é da visita presencial, sem sobrepor marcos da história,
	# atendimento ou a primeira fala especial do dia.
	if loc=="fazenda" and vizinhos.visita_mares and not r.get("mesa",false) and not feira_aberta() and _perto_do_morador(id):
		# Só as dicas recorrentes de chuva e pintinhos cedem no reencontro.
		var dica_recorrente:bool=r.pontos==0 and ((id=="teo" and clima=="chuva" and pesca_liberada()) or (id=="lucia" and not pintos.is_empty() and not carreira.is_empty()))
		if r.texto==texto_base or dica_recorrente:
			var reacao:String=vizinhos.reacao_mares(id,Mares.escolha(self),Mares.estado(self))
			if not reacao.is_empty():
				r.texto=reacao
				r.expressao="feliz"
				r.mares=true
	if loc=="fazenda" and r.texto==texto_base and not r.get("mesa",false) and not feira_aberta() and _perto_do_morador(id):
		var resposta_redes:=Redes.reacao(self,id)
		if resposta_redes!="":
			r.texto=resposta_redes
			r.expressao="feliz"
			r.redes=true
	if r.texto==texto_base and not r.get("mesa",false) and not feira_aberta() and _perto_do_morador(id):
		var resposta_frutos:=Frutos.reacao(self,id)
		if resposta_frutos!="":
			r.texto=resposta_frutos
			r.expressao="feliz"
			r.frutos=true
	if r.pontos > 0 and r.texto == texto_base and not r.get("mesa",false) and not feira_aberta() and _perto_do_morador(id):
		r.texto = MemoriaPresentes.reencontro(prog.stats, id, day, texto_base)
	if id=="bento" and r.texto==texto_base and not r.get("mesa",false) and not feira_aberta() and _perto_do_morador(id) and prog.stats.has(Primeiros.OVO) and not prog.stats.has("bento_postura"):
		r.texto="Saiu o primeiro ovo? Eu guardava o meu na serragem pra não trincar no caminho até a feira."
		r.expressao="feliz"
		prog.stats["bento_postura"]=day
	SemanaVila.comentar(self,id,r,texto_base)
	if id=="lucia" and (loc=="mercearia" or vizinhos.estado[id].get("tipo_rotina")=="oficio") and _perto_do_morador(id) and not feira_aberta() and not r.get("mesa",false) and r.texto==texto_base:
		var encomenda:=Oficio.fala(self)
		if encomenda!="": r.texto=encomenda
	_ev("conversou_" + id)
	# MM17: carreiras novas aprendem a pescar com o Teo (dia 2 em diante): cena unica, vara simples, pesca liberada; nunca refeita nem recompensada duas vezes.
	if id == "teo" and not carreira.is_empty() and day >= 2 and not "teo_pesca" in prog.historia_vista:
		if prog.enfileirar_historia("teo_pesca"):
			prog.somar("vara_entregue", 1)
			log.append("evento:teo_pesca")
	_eventos_amizade()
	return r

func presentear(id: String, item: String) -> Dictionary:
	if int(inv.get(item, 0)) <= 0:
		return {"ok": false, "motivo": "sem_item"}
	if not vizinhos.amizades.has(id) or not EstoqueTx.lotes(self, ["inv"], [{item: 1}], [{}], false, false, false).ok:
		return {"ok": false, "motivo": "item_invalido"}
	var r: Dictionary = vizinhos.presentear(id, item, day, estacao(), dia_da_estacao())
	if r.ok:
		_gastar(item)
		_ev("presenteou_" + id)
		MemoriaPresentes.registrar(prog.stats,id,item,String(r.reacao),day)
		_eventos_amizade()
	return r

## Eventos de amizade: cada patamar dispara uma cena e uma recompensa uma unica vez (marcado em historia_vista, que e salvo).
func _eventos_amizade() -> void:
	for e in Progresso.EVENTOS_AMIZADE:
		var id: String = String(e.id)
		if id in prog.historia_vista or not vizinhos.amizades.has(e.morador):
			continue
		var minimo: int = 0
		for q in Moradores.TIERS:
			if String(q[1]) == String(e.tier):
				minimo = int(q[0])
		if int(vizinhos.amizades[e.morador].pontos) >= minimo:
			if prog.enfileirar_historia(id):
				prog.premiar(self, id, e.rec)
				log.append("evento:" + id)

## Compra no catalogo: paga agora, entrega na manha seguinte. Nunca muda o estado quando falha.
## Catalogo atual: itens fixos + o proximo degrau de cada melhoria (some enquanto a compra anterior nao chegou ou no degrau maximo).
func _anotar_desbloqueio(e: Dictionary) -> void:
	if carreira.is_empty():
		return
	var bloqueio: Dictionary = EstoquesLojas.bloqueio(self, String(e.id))
	if not bloqueio.is_empty():
		e["bloqueio_rotulo"] = bloqueio.rotulo
		e["desabilitado"] = true

func estoque_restante(id: String) -> int:
	return EstoquesLojas.restante(compras_lojas, id, not carreira.is_empty())

func catalogo() -> Array:
	var out: Array = Defs.CATALOGO.duplicate(true)
	for e in out:
		var restante: int = estoque_restante(String(e.id))
		if restante >= 0:
			e["estoque_restante"] = restante
			e["desabilitado"] = restante == 0
		_anotar_desbloqueio(e)
	for id in Defs.MELHORIAS.keys():
		var deg: Dictionary = prog.proximo_degrau(id)
		if deg.is_empty() or int(entregas.get("mel_" + id, 0)) > 0 or prog.servicos.has(id):
			continue
		out.append({"id": "mel_" + id, "rotulo": "%s (%s)" % [deg.nome, _efeito_melhoria(id, deg)], "preco": int(deg.preco), "qtd": 1, "melhoria": id, "pericia": String(deg.get("pericia", "")), "nivel": int(deg.get("nivel", 0))})
	return out

static func _efeito_melhoria(id: String, deg: Dictionary) -> String:
	match id:
		"regador": return "cabe %d de água" % int(deg.cap)
		"enxada": return "-%d de energia ao lavrar" % int(deg.reducao)
		"machado", "picareta", "foice": return "-%d energia/golpe%s" % [int(deg.reducao), ", +%d por coleta" % int(deg.extra) if int(deg.extra) > 0 else ""]
		"vara": return "peixe morde mais rápido, janela maior"
		"casa": return "dormir tarde restaura %d%% da energia" % int(deg.sono)
		"vigor": return "energia máxima %d" % int(deg.max)
		"lagoa": return "até %d lançamentos por dia" % int(deg.limite)
		"roca": return "+10 canteiros a leste da trilha"
		"irrigacao": return "até %d regas por dia" % int(deg.limite)
		"cozinha": return "pratos +%d%% de energia%s" % [int(deg.prato), ", fabricação rende +%d" % int(deg.extra) if int(deg.extra) > 0 else ""]
	return ""

## Oficina tem um catalogo de obras, distinto da loja. Mesma fila de entrega,
## preco, progressao e validacao: nao criar um segundo sistema economico.
## H1-C3: as melhorias de enxada e regador tambem sao servico fisico do Bento (balcao da oficina, horario da loja); vara/viveiro seguem com o Teo.
const OBRAS_BENTO := ["ampliacao", "mel_casa", "mel_roca", "mel_irrigacao", "mel_cozinha", "mel_enxada", "mel_regador", "mel_machado", "mel_picareta", "mel_foice", "madeira", "pedra"]

func catalogo_oficina() -> Array:
	var out: Array = []
	for id in OBRAS_BENTO:                  # ordem declarada: obras da propriedade primeiro, depois ferramentas e materiais
		var tool: String = String(id).substr(4) if String(id).begins_with("mel_") else ""
		if tool in prog.FERRAMENTAS_SERVICO and prog.servicos.has(tool):
			out.append(_entrada_servico(tool))
			continue
		for e in catalogo():
			if String(e.id) == id:
				if tool in prog.FERRAMENTAS_SERVICO:
					e = e.duplicate()
					e["preco"] = servico_preco(int(e.preco))
					var dias: int = SERVICO_PRAZO[prog.nivel_mel(tool) + 1]      # curto de proposito: o rotulo divide a linha do balcao com o preco (36 px de linha, 340 de largura)
					e["rotulo"] = "%s - %d dia%s" % [String(e.rotulo), dias, "" if dias == 1 else "s"]
					e["servico"] = "pedido"
				out.append(e)
	return out

# ---------------------------------------------------------------- H1: servico fisico de ferramenta (Bento)
## Preco no balcao do Bento: 15% menos que a encomenda da estrada, em troca de prazo e de usar a ferramenta emprestada (nivel base) ate a retirada.
const SERVICO_PRAZO := [0, 1, 2, 3]       # dias por degrau alvo (1..3)
static func servico_preco(preco: int) -> int:
	return int(roundf(float(preco) * 0.85))

func servico_pronto(tool: String) -> bool:
	return prog.servicos.has(tool) and day >= int(prog.servicos[tool].pronto)

func _entrada_servico(tool: String) -> Dictionary:
	var s: Dictionary = prog.servicos[tool]
	var nome: String = String(Defs.MELHORIAS[tool].niveis[int(s.nivel)].nome)
	if servico_pronto(tool):
		return {"id": "retirar_" + tool, "rotulo": "Retirar: %s (pronta)" % nome, "preco": 0, "qtd": 1, "servico": "retirar", "icone_de": tool}
	return {"id": "aguarda_" + tool, "rotulo": "%s: pronta no dia %d (faltam %d)" % [nome, int(s.pronto), int(s.pronto) - day], "preco": 0, "qtd": 1, "servico": "aguarda", "desabilitado": true, "icone_de": tool}

func _servico_pedir(mid: String) -> Dictionary:
	var tool: String = mid.substr(4)
	if not tool in prog.FERRAMENTAS_SERVICO:
		return {"ok": false, "motivo": "fora_do_servico"}
	if prog.servicos.has(tool):
		return {"ok": false, "motivo": "servico_em_curso"}
	var item: Dictionary = {}
	for e in catalogo():
		if String(e.id) == mid:
			item = e
	if item.is_empty():
		return {"ok": false, "motivo": "item_desconhecido"}
	if String(item.pericia) != "" and nivel(String(item.pericia)) < int(item.nivel):
		return {"ok": false, "motivo": "nivel_insuficiente"}
	var preco: int = servico_preco(int(item.preco))
	if gold < preco:
		return {"ok": false, "motivo": "sem_moedas"}
	var alvo: int = prog.nivel_mel(tool) + 1
	gold -= preco
	prog.somar("gasto_melhoria", preco)
	prog.servicos[tool] = {"nivel": alvo, "pronto": day + int(SERVICO_PRAZO[alvo]), "avisado": false}
	water = mini(water, capacidade_agua())      # a ferramenta emprestada pode ser menor: o excesso nao fica "de graca"
	_ev("servico_pedido")
	return {"ok": true, "motivo": "", "pronto": int(prog.servicos[tool].pronto), "prazo": int(SERVICO_PRAZO[alvo])}

func _servico_retirar(id: String) -> Dictionary:
	var tool: String = id.substr(8)
	if not prog.servicos.has(tool):
		return {"ok": false, "motivo": "item_desconhecido"}
	if not servico_pronto(tool):
		return {"ok": false, "motivo": "servico_nao_pronto"}
	prog.melhorias[tool] = int(prog.servicos[tool].nivel)
	prog.servicos.erase(tool)
	_ev("servico_retirado")
	return {"ok": true, "motivo": "", "retirada": tool}

## MM16-E | Mercearia da Lucia: insumos comuns (sementes da estacao, racao) entregues NO BALCAO; animal por encomenda (chega na manha seguinte,
## com a mesma validacao de abrigo). Obras e melhorias estruturais nao passam por aqui (Bento) e o catalogo da estrada segue como fallback.
const INSUMOS_MERCEARIA := ["semente_nabo", "semente_tomate", "semente_milho", "semente_abobora", "semente_mandioca", "semente_batata_doce", "racao"]
const ENCOMENDAS_MERCEARIA := ["galinha", "zebu"]

## A última vaga é a mesma para o ninho e para o pedido de Lúcia.
func _vagas_livres_aves() -> int:
	return maxi(0, vagas_galinheiro - galinhas - pintos.size() - chocando.size() - int(entregas.get("galinha", 0)))

## A prévia é apenas uma cotação. Não segura dinheiro ou vaga, nem vai ao save.
func previa_animal(id: String) -> Dictionary:
	if id in ENCOMENDAS_MERCEARIA:
		for item in Defs.CATALOGO:
			if item.id == id:
				return _cotacao_animal(item)
	return {"ok": false, "motivo": "item_desconhecido"}

func _cotacao_animal(item: Dictionary) -> Dictionary:
	var id := String(item.id)
	var ave := id == "galinha"
	var preco := int(item.preco)
	var capacidade: int = vagas_galinheiro if ave else Gado.vagas(obras)
	var pendentes := int(entregas.get(id, 0))
	var reservadas := pendentes + (chocando.size() if ave else int(Bercario.reservado(self)))
	var livres := _vagas_livres_aves() if ave else maxi(0, capacidade - gado.size() - reservadas)
	var motivo := ""
	var bloqueio := EstoquesLojas.bloqueio(self, id)
	if gold < preco:
		motivo = "sem_moedas"
	elif not bloqueio.is_empty():
		motivo = bloqueio.motivo
	elif not ave and capacidade == 0:
		motivo = "sem_celeiro"
	elif livres < int(item.qtd):
		motivo = "galinheiro_cheio" if ave else "baias_cheias"
	return {"id": id, "nome": "Galinha" if ave else "Zebu leiteiro",
		"preco": preco, "saldo": gold, "falta": maxi(0, preco - gold),
		"dia": day, "prazo": 1, "chegada": day + 1, "abrigo": "Galinheiro" if ave else "Celeiro",
		"racao": Defs.RACAO_POR_GALINHA if ave else Gado.RACAO_POR_ZEBU,
		"vagas": livres, "capacidade": capacidade, "reservadas": reservadas,
		"pendentes": pendentes, "ok": motivo.is_empty(), "motivo": motivo}

## Data mais cedo no campo, se o jogador semear no recebimento e regar
## todos os dias. A estufa é independente da estação.
func lote_sementes(id: String, imediato: bool) -> Dictionary:
	for cu in Defs.CROPS:
		if Defs.CROPS[cu].semente_item != id:
			continue
		var inicio := day if imediato else day+1
		var plano := previsao_plantio(cu,inicio)
		var safra := "Fora de época"
		if plano.estado=="seguro":
			var d:int = plano.colheita_dia
			safra = "Colheita · %s %d" % [Defs.ESTACOES[estacao(d)],dia_da_estacao(d)]
		elif plano.estado=="risco_estacao":
			safra = "Perda na virada"
		return {"cultura":cu,"nome":Defs.CROPS[cu].nome,"safra":safra,"estado":plano.estado,"inicio":inicio}
	return {}

## A consulta detalhada só é feita ao tocar no saco. Uma janela pode
## cruzar estações e a próxima pode cair no ano seguinte.
func janela_semente(id:String,imediato:bool)->Dictionary:
	var lote:=lote_sementes(id,imediato)
	if lote.is_empty():return {}
	var cu:String=lote.cultura
	var inicio:int=lote.inicio
	var ano:=Defs.DIAS_ESTACAO*Defs.ESTACOES.size()
	while inicio<day+ano+1 and previsao_plantio(cu,inicio).estado!="seguro":
		inicio+=1
	var plano:=previsao_plantio(cu,inicio)
	if plano.estado!="seguro":return {}
	var fim:=inicio
	while fim<inicio+ano and previsao_plantio(cu,fim+1).estado=="seguro":
		fim+=1
	var dados:Dictionary={"dias":plano.noites}
	for k in ["inicio","fim","colheita"]:
		var d:int=inicio if k=="inicio" else (fim if k=="fim" else plano.colheita_dia)
		dados[k]="%s %d"%[Defs.ESTACOES[estacao(d)],dia_da_estacao(d)]
	return dados

func semente_de_epoca(id: String) -> bool:
	for c in Defs.CROPS.keys():
		if String(Defs.CROPS[c].semente_item) == id:
			return estacao() in Defs.CROPS[c].estacoes   # entrega imediata; risco de maturacao e informado separadamente
	return true

func catalogo_mercearia() -> Array:
	var out: Array = []
	for e in Defs.CATALOGO:
		var id: String = String(e.id)
		if id in ENCOMENDAS_MERCEARIA or (id in INSUMOS_MERCEARIA and semente_de_epoca(id)):
			var x: Dictionary = e.duplicate()
			x["entrega"] = "encomenda" if id in ENCOMENDAS_MERCEARIA else "balcao"
			_anotar_desbloqueio(x)
			out.append(x)
	return out

## Compra feita em um estabelecimento fisico precisa de local, ponto de
## atendimento, horario e capacidade real de interagir, mesmo se a UI estiver aberta.
## O catalogo de estrada original continua disponivel por compatibilidade.
## MM17: Teo vende o equipamento de pesca (vara melhor, viveiro da lagoa): so durante a conversa com ele; mesma fila de entrega e validacao.
const OBRAS_TEO := ["mel_vara", "mel_lagoa"]

func catalogo_teo() -> Array:
	var out: Array = []
	for e in catalogo():
		if String(e.id) in OBRAS_TEO:
			out.append(e)
	return out

func _falando_com_teo() -> bool:
	var c: Dictionary = contexto()
	return String(c.get("tipo", "")) == "conversar" and String(c.get("morador", "")) == "teo" and bool(c.get("ok", false))

const REFORMAS := ["mel_casa","mel_cozinha"]

## A ficha pertence a um único degrau, dia e saldo. Uma ficha antiga nunca
## autoriza a etapa seguinte, nem após a entrega ou a reabertura do jogo.
func previa_reforma(id: String, modo: String = "geral") -> Dictionary:
	if id == "ampliacao":
		var cotado := vagas_galinheiro + 2 * int(entregas.get(id,0))
		var preco := 0
		for item in Defs.CATALOGO:
			if item.id == id:
				preco = item.preco
		var cabe := cotado + 2 <= Defs.VAGAS_GALINHEIRO_MAX
		return {"id":id,"nome":"Ampliar galinheiro" if cabe else "Galinheiro completo",
			"anterior":"Reforma", "etapa":cotado, "nivel":0,"atual":0,"pericia":"",
			"saldo":gold,"preco":preco,"chegada":day+1,
			"ganho":"Vagas   %d → %d   ·   %d livres hoje" % [cotado,cotado+2,_vagas_livres_aves()] if cabe else "Limite de %d vagas já reservado." % cotado,
			"detalhe":"Bento fornece a madeira. Mesmo terreno.",
			"ok":cabe and preco>0 and gold>=preco}
	if modo=="oficina" and id.begins_with("mel_") and id not in REFORMAS:
		return _previa_oficio(id)
	return _previa_lar(id)

func _previa_oficio(id: String) -> Dictionary:
	var area := id.substr(4)
	if id not in OBRAS_BENTO or entregas.has(id) or prog.servicos.has(area):
		return {}
	var deg: Dictionary = prog.proximo_degrau(area)
	if deg.is_empty():
		return {}
	var n: int = prog.nivel_mel(area)
	var antiga: Dictionary = Defs.MELHORIAS[area].niveis[n]
	var pericia := String(deg.get("pericia",""))
	var exigido := int(deg.get("nivel",0))
	var atual := nivel(pericia) if pericia!="" else 0
	var servico: bool = area in prog.FERRAMENTAS_SERVICO
	var preco := servico_preco(deg.preco) if servico else int(deg.preco)
	var dias := int(SERVICO_PRAZO[n+1]) if servico else 1
	var ganho: String
	var detalhe := "Até retirar aqui, use a ferramenta básica."
	match area:
		"roca":
			ganho = "Roça do leste   %d → %d canteiros extras" % [antiga.extra,deg.extra]
			detalhe = "Atravesse a trilha a leste da horta."
		"irrigacao":
			ganho = "Reserva   %d → %d   ·   Até %d regas por dia" % [antiga.cap,deg.cap,deg.limite]
			detalhe = "Marque o centro e abasteça o reservatório."
		"regador":
			ganho = "Capacidade de água   %d → %d" % [antiga.cap,deg.cap]
		_:
			var oficio := "agricultura" if area=="enxada" else "coleta"
			var custo := int(Defs.ENERGY_COST[area]) - nivel(oficio)/3
			ganho = "Energia por uso   %d → %d" % [_energia_perfil(maxi(1,custo-antiga.reducao)),_energia_perfil(maxi(1,custo-deg.reducao))]
			if deg.get("extra",0)>antiga.get("extra",0):
				ganho += "   ·   +1 por coleta"
	return {"id":id,"nome":deg.nome,"anterior":antiga.nome,"etapa":n,
		"saldo":gold,"preco":preco,"chegada":day+dias,"retirar":servico,
		"pericia":pericia,"atual":atual,"nivel":exigido,"ganho":ganho,"detalhe":detalhe,
		"ok":gold>=preco and atual>=exigido}

func _previa_lar(id: String) -> Dictionary:
	if id not in REFORMAS or entregas.has(id):
		return {}
	var area := id.substr(4)
	var deg: Dictionary = prog.proximo_degrau(area)
	if deg.is_empty():
		return {}
	var etapa: int = prog.nivel_mel(area)
	var antes: Dictionary = Defs.MELHORIAS[area].niveis[etapa]
	var pericia := String(deg.get("pericia", ""))
	var requisito := int(deg.get("nivel", 0))
	var atual := nivel(pericia) if pericia != "" else 0
	var custo := int(deg.preco)
	var ganho: String
	var detalhe: String
	if area == "casa":
		ganho = "Ao desmaiar às 2h   %d%% → %d%% de energia" % [antes.sono, deg.sono]
		detalhe = "Após a entrega. Nova ala de despensa." if etapa == 2 else "Repouso melhorado só após a entrega."
	else:
		ganho = "Energia dos pratos   +%d%% → +%d%%" % [antes.prato, deg.prato]
		detalhe = "Fabricação rende +1 unidade por lote." if deg.extra else "Mais fôlego ao comer um prato."
	return {"id":id, "etapa":etapa, "nome":deg.nome, "anterior":antes.nome,
		"saldo":gold, "preco":custo, "chegada":day+1, "atual":atual,
		"pericia":pericia, "nivel":requisito, "ganho":ganho, "detalhe":detalhe,
		"ok":gold >= custo and atual >= requisito}

func pagar_reforma(previa: Dictionary, modo: String, salvar_agora: Callable) -> Dictionary:
	var id := String(previa.get("id", ""))
	if modo not in ["geral","oficina"] or previa.is_empty() or previa != previa_reforma(id,modo) or not previa.ok:
		return {"ok":false,"motivo":"pedido_alterado"}
	return _pagar_e_salvar(id, modo, {}, salvar_agora)

## Confirma com a mesma cotação que o jogador viu. O registro da compra e o
## save precisam ter o mesmo resultado, inclusive se _ev liberar uma recompensa.
func pagar_animal(previa: Dictionary, modo: String, salvar_agora: Callable) -> Dictionary:
	var id := String(previa.get("id", ""))
	if id not in ENCOMENDAS_MERCEARIA or modo not in ["geral", "mercearia"]:
		return {"ok": false, "motivo": "pedido_alterado"}
	return _pagar_e_salvar(id, modo, previa, salvar_agora)

func _pagar_e_salvar(id: String, modo: String, previa: Dictionary, salvar_agora: Callable) -> Dictionary:
	var saldo := gold
	var agua := water
	var pedidos := entregas.duplicate()
	var lojas := compras_lojas.duplicate()
	var itens := inv.duplicate()
	var graus := selecionados.duplicate(true)
	var progresso: Dictionary = prog.para_dict()
	var premios: Array = prog.premios.duplicate()
	var eventos := log.size()
	var resultado := comprar(id, false, previa) if modo == "geral" else comprar_servico(id, modo, previa)
	if not resultado.ok or not salvar_agora.is_valid() or salvar_agora.call():
		return resultado
	# Restaurar apenas os efeitos da transação, sem reconstruir o mundo nem
	# reposicionar os animais e moradores que estão em movimento.
	gold = saldo
	water = agua
	entregas.assign(pedidos)
	compras_lojas.assign(lojas)
	inv.assign(itens)
	selecionados = graus
	prog.de_dict(progresso)
	prog.premios = premios
	log.resize(eventos)
	return {"ok": false, "motivo": "falha_save"}

func comprar_servico(id: String, modo: String, previa: Dictionary = {}) -> Dictionary:
	if not previa.is_empty() and (modo != "mercearia" or id not in ENCOMENDAS_MERCEARIA):
		return {"ok": false, "motivo": "pedido_alterado"}
	if modo == "teo":
		if not _falando_com_teo():
			return {"ok": false, "motivo": "longe_do_atendimento"}
		if not id in OBRAS_TEO:
			return {"ok": false, "motivo": "fora_do_servico"}
		return comprar(id)
	if modo not in ["oficina", "mercearia"] or loc != modo or not _pe_livre(pos):
		return {"ok": false, "motivo": "longe_do_atendimento"}
	var ponto: bool = lay.sala_encomendas(alvo(), loc) if modo == "oficina" else lay.sala_balcao(alvo(), loc)
	if not ponto:
		return {"ok": false, "motivo": "longe_do_atendimento"}
	if not lay.sala_aberta(loc, minute):
		return {"ok": false, "motivo": "loja_fechada"}
	if modo == "oficina" and id.begins_with("retirar_"):
		return _servico_retirar(id)
	if modo == "oficina" and id.begins_with("mel_") and id.substr(4) in prog.FERRAMENTAS_SERVICO:
		return _servico_pedir(id)
	if modo == "oficina" and not id in OBRAS_BENTO:
		return {"ok": false, "motivo": "fora_do_servico"}
	if modo == "mercearia":
		var no_estoque: bool = false
		for e in catalogo_mercearia():
			if String(e.id) == id:
				no_estoque = true
		if not no_estoque:
			return {"ok": false, "motivo": "fora_de_epoca" if id in INSUMOS_MERCEARIA else "fora_do_servico"}
		return comprar(id, id in INSUMOS_MERCEARIA, previa)
	return comprar(id)

func comprar(id: String, no_balcao: bool = false, previa: Dictionary = {}) -> Dictionary:
	var item: Dictionary = {}
	for e in catalogo():
		if String(e.id) == id:
			item = e
	if item.is_empty():
		return {"ok": false, "motivo": "item_desconhecido"}
	if item.has("melhoria") and String(item.pericia) != "" and nivel(String(item.pericia)) < int(item.nivel):
		return {"ok": false, "motivo": "nivel_insuficiente"}
	if id in ENCOMENDAS_MERCEARIA:
		# Revalidar imediatamente antes do débito. Um toque repetido traz a
		# prévia anterior, mesmo se ainda houver dinheiro e outra vaga livre.
		var atual := _cotacao_animal(item)
		if not previa.is_empty() and previa != atual:
			return {"ok": false, "motivo": "pedido_alterado"}
		if not atual.ok:
			return {"ok": false, "motivo": atual.motivo}
		if no_balcao:
			return {"ok": false, "motivo": "fora_do_servico"}
	else:
		if not previa.is_empty():
			return {"ok": false, "motivo": "pedido_alterado"}
		if gold < int(item.preco):
			return {"ok": false, "motivo": "sem_moedas"}
		var bloqueio: Dictionary = EstoquesLojas.bloqueio(self, id)
		if not bloqueio.is_empty():
			return {"ok": false, "motivo": bloqueio.motivo}
	if id == "ampliacao" and vagas_galinheiro + 2 * (1 + int(entregas.get("ampliacao", 0))) > Defs.VAGAS_GALINHEIRO_MAX:
		return {"ok": false, "motivo": "ampliacao_maxima"}
	var estoque: int = estoque_restante(id)
	if estoque == 0:
		return {"ok": false, "motivo": "estoque_esgotado"}
	if no_balcao:
		if not _receber(id, int(item.qtd)):
			return {"ok": false, "motivo": "limite_quantidade"}
	else:
		var anterior: Variant = entregas.get(id, 0)
		if not EstoqueTx.quantidade_valida(anterior) or int(anterior) + int(item.qtd) > EstoqueTx.MAX_PILHA:
			return {"ok": false, "motivo": "limite_quantidade"}
		entregas[id] = int(anterior) + int(item.qtd)
	gold -= int(item.preco)
	if estoque > 0:
		compras_lojas[id] = int(compras_lojas.get(id, 0)) + 1
	prog.somar("gasto_" + ("melhoria" if item.has("melhoria") or id == "ampliacao" else ("animal" if id in ["galinha", "zebu"] else "insumo")), int(item.preco))
	_ev("comprou_" + id)
	return {"ok": true, "motivo": ""}

func _motivo(tipo: String) -> String:
	match tipo:
		"gelo": return "lago_congelado"
		"folhas": return "residuos_cheios"
		"recuperar_margem": return "solo_congelado" if estacao() == 3 else ("sem_madeira" if int(inv.get("madeira",0)) < 2 else "regador_vazio")
		"regar": return "regador_vazio"
		"plantar": return "fora_de_epoca" if not planta_em_epoca(cultura_para_plantar()) else "sem_sementes"
		"colher": return "ainda_crescendo"
		"ovos": return "sem_ovos"
		"remessa": return "nada_para_despachar"
		"encher": return "regador_cheio"
		"alimentar": return "sem_racao"
		"pescar": return "sem_vara" if not pesca_liberada() else ("lagoa_quieta" if pescas_hoje >= prog.limite_pesca() else ("lagoa_vazia" if _pesos_pesca(lay.habitat(alvo())).max() <= 0 else "sem_energia"))
		"lavrar": return "solo_congelado"
		"carinho_ave": return "ja_cuidada"
		"dica_ferramenta": return "ferramenta_necessaria"
		"composteira_info": return "composteira_ocupada"
		"bombear": return "sem_energia" if energy<Irrigacao.ESFORCO else "limite_quantidade"
		"reservatorio_info": return "composteira_ocupada"
		"oficina", "catalogo": return "loja_fechada"
		"obra_info": return "obra_em_curso"
		"silo_info": return ObrasProp.silo_motivo(self)
		"alimentar_zebu": return "sem_racao"
		"escovar_zebu": return "ja_cuidada"
		"ordenhar_zebu": return "sem_leite"
		"zebu_info": return "ja_cuidada"
	return "invalido"

# ---------------------------------------------------------------- fim do dia
## Dormir: cultivos regados crescem 1 dia, solo seca, ovos novos, remessa é vendida, energia volta. `tarde` = desmaiou às 02:00.
func dormir(tarde: bool) -> void:
	SemanaVila.ao_dormir(self)
	pescas_hoje = 0
	LagoaPeixes.noite(_lagoa(), prog.nivel_mel("lagoa"))
	for local in habitats:
		LagoaPeixes.noite(habitats[local],0)
		if local == "enseada":
			Vale.recuperar(habitats[local],prog.stats,day+1)
	var proximo_clima: String = clima_forcado if clima_forcado != "" else clima_do_dia(day + 1)
	var proxima_estacao: int = estacao(day + 1)
	for c in soil.keys():
		var s: Dictionary = soil[c]
		ManejoSolo.noite(s, proxima_estacao, proximo_clima)
		soil[c] = s
	var venda: int = 0
	var extra_feira: int = 0
	var vender: bool = _cabe_ouro(cotar_remessa(remessa))
	if not vender:
		log.append("aviso:Sem espaço para ouro. Remessa mantida.")
	var vendidos: Dictionary = remessa if vender else {}
	for k in vendidos.keys():
		var v_item: int = _valor_lotes(k, int(remessa[k]), selecionados_em("remessa", k))
		venda += v_item
		if v_item > 0 and prog.stats.has(Primeiros.LANCE) and k in ["carpa","truta","bagre"]:
			prog.stats["venda_cais_"+k]=day
		prog.somar("receita_" + String(Defs.ITENS.get(k, {}).get("tipo", "outro")), v_item)
		extra_feira += maxi(0, valor_item(k, int(remessa[k])) - int(remessa[k]) * preco_base_venda(String(k)))   # bonus de feira real (a saturacao nunca vira "bonus")
	if not carreira.is_empty():
		for k in vendidos.keys():
			mercado[k] = int(mercado.get(k, 0)) + int(remessa[k])
		for k in mercado.keys():
			mercado[k] = int(floor(float(mercado[k]) * MERCADO_DECAI))
			if int(mercado[k]) <= 0:
				mercado.erase(k)
	gold += venda
	prog.somar("ouro_vendido", venda)
	if extra_feira > 0:
		prog.somar("ouro_feira", extra_feira)
		_ev("feira_venda")
	if vender:
		remessa.clear()
		selecionados.erase("remessa")
	# humor do bando: todas alimentadas +1, fome -2
	if galinhas > 0:
		felicidade = clampi(felicidade + (1 if alimentadas >= galinhas else -2), 0, Defs.FELICIDADE_MAX)
	# so as galinhas alimentadas botam (+1 ovo a cada 4 galinhas com humor >= 8); ovos nao coletados se acumulam (limite: 2 por vaga)
	var extra: int = galinhas / 4 if felicidade >= 8 and alimentadas >= galinhas else 0
	ovos_prontos += mini(alimentadas + extra, maxi(0, vagas_galinheiro * 2 - ovos_prontos))
	Compostagem.noite(composto, alimentadas)
	aves = Aves.noite(aves, galinhas, alimentadas, day)
	if not gado.is_empty():
		var rg: Dictionary = Gado.noite(gado, day, not carreira.is_empty())
		if int(rg.leite) > 0:
			_ev("leite_pronto")
		if not carreira.is_empty() and int(rg.fome) > 0:
			_ev("gado_sem_racao")
	alimentadas = 0
	# pintinhos crescem; ovos no ninho chocam
	var crescimento: Dictionary = Aves.crescer_pintos(pintos, pintos_alimentados, day, not carreira.is_empty())
	if not carreira.is_empty() and pintos_alimentados < pintos.size():
		_ev("crias_sem_racao")
	galinhas += int(crescimento.adultos)
	for i in range(int(crescimento.adultos)):
		_ev("pinto_cresceu")
	pintos = crescimento.jovens
	pintos_alimentados = 0
	var ainda: Array = []
	for d in chocando:
		if int(d) - 1 <= 0:
			pintos.append(0)
			_ev("pinto_nasceu")
		else:
			ainda.append(int(d) - 1)
	chocando = ainda
	var est_antes: int = estacao()
	Hortas.noite(self)
	day += 1
	compras_lojas.clear()
	minute = float(Defs.DAY_START_MIN)
	energy = energia_max() * prog.sono_tarde() / 100 if tarde else energia_max()
	water = capacidade_agua()
	dormiu_tarde = tarde
	clima = clima_forcado if clima_forcado != "" else clima_do_dia(day)
	vizinhos.novo_dia(day)
	perdas_estacao = 0
	_atualiza_pedido()
	if estacao() != est_antes:
		for c in soil.keys():
			var s2: Dictionary = soil[c]
			if String(s2.cultura) != "" and not planta_em_epoca(String(s2.cultura)):
				s2.cultura = ""
				s2.idade = 0
				s2.adubado = false
				perdas_estacao += 1
				soil[c] = s2
		_ev("virou_estacao")
	if clima == "chuva":
		for c in soil.keys():
			if soil[c].lavrado:
				ManejoSolo.regar(soil[c])
	ultima_entrega = {}
	for k in entregas.keys():
		ultima_entrega[k] = entregas[k]
		var q: int = int(entregas[k])
		if String(k).begins_with("mel_"):
			var mid: String = String(k).substr(4)
			prog.melhorias[mid] = mini(prog.nivel_mel(mid) + q, Defs.MELHORIAS[mid].niveis.size() - 1)
			entregas.erase(k)
			continue
		match String(k):
			"galinha": galinhas = mini(galinhas + q, vagas_galinheiro)
			"zebu":
				for _i in range(q):
					if gado.size() < Gado.vagas(obras):
						var livre: int = 0
						while _gado_tem_id(livre):
							livre += 1
						gado.append(Gado.novo(livre, day, not carreira.is_empty()))
				_sincroniza_gado()
			"ampliacao": vagas_galinheiro = mini(vagas_galinheiro + 2 * q, Defs.VAGAS_GALINHEIRO_MAX)
			_:
				if not _receber(k, q):
					ultima_entrega.erase(k)
					log.append("aviso:Libere espaço para %s. Nova entrega amanhã." % Defs.ITENS[k].nome)
					continue
		entregas.erase(k)
	aves = Aves.ajustar(aves, galinhas)
	bando.sync(galinhas, _ocupadas_humanos_exterior() + _ocupadas_zebus())
	for tool in prog.servicos.keys():                 # H1: servico de ferramenta pronto -> avisa uma vez (a retirada e no balcao)
		if day >= int(prog.servicos[tool].pronto) and not bool(prog.servicos[tool].avisado):
			prog.servicos[tool].avisado = true
			log.append("aviso:Sua %s esta pronta: retire na oficina do Bento" % String(Defs.MELHORIAS[tool].nome).to_lower())
	var concluiu: bool = false
	for oid in ObrasProp.avancar(obras, day):
		_ev("obra_pronta")
		log.append("obra_pronta:" + String(oid))
		concluiu = true
	if concluiu:
		_garantir_pe_livre()
	Bercario.amanhecer(self)
	ObrasProp.silo_amanhecer(self)
	if not gado.is_empty() and silo > 0:
		silo -= int(Gado.silo_amanhecer(gado, silo, day, not carreira.is_empty()).gasto)
	lay.aplicar_expansoes(prog.nivel_mel("roca"))
	Irrigacao.amanhecer(irrigacao, soil, lay, prog.nivel_mel("irrigacao"), estacao(), clima)
	Casa.amanhecer(self)
	Encontros.amanhecer(self)
	if not feira_do_dia().is_empty():
		_ev("feira")
	if not ultima_entrega.is_empty():
		_ev("entrega")
	prog.retomar_premios(self)
	if loc == "casa" or tarde:
		loc = "casa"
		pos = _centro(Vector2i(int(lay.interior.cama_pe[0]), int(lay.interior.cama_pe[1])))
		facing = "baixo"
	Lar.amanhecer(self)
	vizinhos.morar(Lar.juntos(self))
	if vizinhos.em_casal:
		vizinhos.preparar_residencia("casa", _celulas_do_pe() if loc=="casa" else [])
	_ev("dormiu_tarde" if tarde else "dormiu")
	if Correio.amanhecer(self) > 0:
		log.append("correio_novo")

# ---------------------------------------------------------------- salvamento
func para_dict() -> Dictionary:
	var sl: Array = []
	var manejo: Array = []
	for c in soil.keys():
		var s: Dictionary = soil[c]
		sl.append([c.x, c.y, 1 if s.lavrado else 0, 1 if s.molhado else 0, String(s.cultura), int(s.idade), 1 if bool(s.get("adubado", false)) else 0])
		manejo.append(ManejoSolo.linha(c, s))
	var d: Dictionary = {"versao": Defs.SAVE_VERSION, "dia": day, "minuto": minute, "ouro": gold, "energia": energy, "agua": water, "ferramenta": tool_idx,
			"inv": inv.duplicate(), "remessa": remessa.duplicate(), "despensa": despensa.duplicate(), "ovos": ovos_prontos, "galinhas": galinhas, "aves": Aves.ajustar(aves, galinhas), "loc": loc,
			"pos": [pos.x, pos.y], "facing": facing, "solo": sl, "manejo_solo": manejo, "compostagem": composto.duplicate(), "irrigacao": irrigacao.duplicate(true),
			"alimentadas": alimentadas, "vagas": vagas_galinheiro, "entregas": entregas.duplicate(),
			"xp": xp.duplicate(), "flores": flores_colhidas.duplicate(), "felicidade": felicidade, "chocando": chocando.duplicate(), "pintos": pintos.duplicate(),
			"pescas": pescas, "pescas_hoje": pescas_hoje, "lagoa_estoque": _lagoa().duplicate(), "cenas_vistas": cenas_vistas.duplicate(), "amizades": vizinhos.para_dict(), "nome": nome, "inicio": inicio, "fazenda": fazenda, "roupa": roupa, "pedido": pedido.duplicate(), "progresso": prog.para_dict(), "feira_feitas": feira_feitas.duplicate(true)}
	SalaSave.registrar(lay, d)
	if not carreira.is_empty():
		d.versao = Defs.SAVE_VERSION_CARREIRA
		d.carreira = carreira.duplicate(true)
		d.mercado = mercado.duplicate()
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	# MM17-H1: obras, recursos coletados, beneficiamento e silo so existem no save quando usados; presenca eleva a versao (builds antigos recusam em vez de perder a obra).
	if not obras.is_empty() or not recursos_colhidos.is_empty() or not beneficio.is_empty() or not estufa.is_empty() or silo > 0 or not gado.is_empty():
		d.versao = Defs.SAVE_VERSION_OBRAS
		d.obras = ObrasProp.normalizar(obras)
		d.recursos_colhidos = recursos_colhidos.duplicate()
		d.beneficio = beneficio.duplicate(true)
		d.estufa = estufa.duplicate(true)
		d.silo = silo
		if not gado.is_empty():
			d.gado = Gado.normalizar(gado)
			rebanho.registrar_baias(d.gado, minute)
	if avatar != Avatares.PADRAO:
		d.versao = Defs.SAVE_VERSION_AVATAR
		d.avatar = avatar
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	if not compras_lojas.is_empty():
		d.versao = Defs.SAVE_VERSION_ESTOQUE
		d.compras_lojas = compras_lojas.duplicate()
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	if pintos_alimentados > 0:
		d.versao = Defs.SAVE_VERSION_CRIAS
		d.pintos_alimentados = pintos_alimentados
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	if Gado.manejo_ativo(gado):
		d.versao = Defs.SAVE_VERSION_MANEJO
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	if not profissoes.is_empty():
		d.versao = Defs.SAVE_VERSION_PROFISSOES
		d.profissoes = profissoes.duplicate()
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	if not prog.premios.is_empty():
		d.versao = Defs.SAVE_VERSION_PREMIOS
		d.premios = prog.premios.duplicate()
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	if not beneficio.is_empty():
		d.versao = Defs.SAVE_VERSION_BANCADAS
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
		for lote in d.beneficio:
			lote.qtd = ObrasProp.ben_saida(lote)
	if not selecionados.is_empty():
		d.versao = Defs.SAVE_VERSION_LOTES
		d.qualidade = selecionados.duplicate(true)
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	if not habitats.is_empty():
		d.versao = Defs.SAVE_VERSION_HABITATS
		d.habitats = habitats.duplicate(true)
		if not d.has("revisoes_salas"):
			d.revisoes_salas = {}
	return d

## Valida um dicionário de save SEM tocar no estado. Devolve "" se válido, senão o motivo.
static func validar(d: Variant) -> String:
	if not d is Dictionary:
		return "raiz nao e objeto"
	for k in ["versao", "dia", "minuto", "ouro", "energia", "agua", "ferramenta", "inv", "remessa", "ovos", "galinhas", "loc", "pos", "facing", "solo"]:
		if not d.has(k):
			return "campo ausente: " + k
	if not EstoqueTx.quantidade_valida(d.versao) or not int(d.versao) in [1, 2, 3, 4, 5, 6, 7, 8, Defs.SAVE_VERSION, Defs.SAVE_VERSION_PLANTAS, Defs.SAVE_VERSION_CARREIRA, Defs.SAVE_VERSION_OBRAS, Defs.SAVE_VERSION_AVATAR, Defs.SAVE_VERSION_ESTOQUE, Defs.SAVE_VERSION_CRIAS, Defs.SAVE_VERSION_MANEJO, Defs.SAVE_VERSION_PROFISSOES, Defs.SAVE_VERSION_PREMIOS, Defs.SAVE_VERSION_QUALIDADE, Defs.SAVE_VERSION_BANCADAS, Defs.SAVE_VERSION_LOTES, Defs.SAVE_VERSION_HABITATS]:
		return "versao desconhecida: %s" % str(d.versao)
	if d.has("avatar") or int(d.versao) == Defs.SAVE_VERSION_AVATAR:
		if int(d.versao) < Defs.SAVE_VERSION_AVATAR or not d.get("avatar") is String or not Avatares.disponivel(String(d.avatar)):
			return "avatar indisponivel ou invalido"
	if d.has("inicio") and not Defs.INICIOS.has(String(d.inicio)):
		return "inicio desconhecido"
	if int(d.versao) >= Defs.SAVE_VERSION_CARREIRA and (d.has("carreira") or int(d.versao) == Defs.SAVE_VERSION_CARREIRA):
		if not Perfis.valido(d.get("carreira", null)) or d.get("inicio", "") != Defs.INICIO_NOVA_CARREIRA:
			return "perfil de carreira invalido"
	elif d.has("carreira"):
		return "perfil de carreira em save legado"
	if d.has("mercado"):
		if int(d.versao) < Defs.SAVE_VERSION_CARREIRA or not d.get("carreira", null) is Dictionary or not d.mercado is Dictionary:
			return "mercado invalido"
		for k in d.mercado:
			var q: Variant = d.mercado[k]
			if not Defs.ITENS.has(k) or not (q is int or q is float) or not is_finite(float(q)) or float(q) < 0.0 or float(q) > EstoqueTx.MAX_PILHA or float(q) != floorf(float(q)):
				return "mercado invalido"
	if d.has("compras_lojas") or int(d.versao) == Defs.SAVE_VERSION_ESTOQUE:
		if int(d.versao) < Defs.SAVE_VERSION_ESTOQUE or not Perfis.valido(d.get("carreira", null)):
			return "estoque em save incompatível"
		var erro_estoque: String = EstoquesLojas.validar_save(d.get("compras_lojas", null))
		if erro_estoque != "":
			return erro_estoque
	if int(d.dia) < 1 or float(d.minuto) < 0.0 or float(d.minuto) > float(Defs.DAY_END_MIN) + 1.0:
		return "tempo fora de faixa"
	if not (d.ouro is int or d.ouro is float) or not is_finite(float(d.ouro)) or float(d.ouro) != floorf(float(d.ouro)) or d.ouro > MAX_OURO or d.ouro < 0:
		return "ouro invalido"
	if int(d.energia) < 0 or int(d.energia) > int(Defs.MELHORIAS.vigor.niveis[clampi(_nivel_no_save(d, "vigor"), 0, Defs.MELHORIAS.vigor.niveis.size() - 1)].max) or int(d.agua) < 0 or int(d.agua) > Defs.AGUA_MAX:
		return "recursos fora de faixa"
	if int(d.ferramenta) < 0 or int(d.ferramenta) >= Defs.TOOLS.size():
		return "ferramenta invalida"
	if not (d.loc in ["fazenda", "casa"] or d.loc in Defs.SALAS_EXTRAS) or not (d.facing in Defs.DIRS.keys()):
		return "localizacao/direcao invalida"
	if not d.pos is Array or d.pos.size() != 2 or not is_finite(float(d.pos[0])) or not is_finite(float(d.pos[1])):
		return "posicao invalida"
	var erro_planta: String = SalaSave.validar_metadados(d)
	if erro_planta != "":
		return erro_planta
	if not d.inv is Dictionary or not d.remessa is Dictionary or not d.solo is Array:
		return "tipos invalidos"
	for k in d.inv.keys():
		if not (k is String or k is StringName) or not Defs.ITENS.has(k) or not EstoqueTx.quantidade_valida(d.inv[k]):
			return "inventario invalido: " + str(k)
	if int(d.versao) >= 5 and not d.has("despensa"):
		return "despensa ausente"
	var arm: Variant = d.get("despensa", {})
	if not arm is Dictionary:
		return "despensa invalida"
	for k in arm:
		if not Defs.ITENS.has(k):
			return "item de despensa desconhecido"
		var q: Variant = arm[k]
		if not (q is int or q is float):
			return "quantidade de despensa invalida"
		var v: float = float(q)
		if not is_finite(v) or v < 0.0 or v != floorf(v) or v > 2147483647.0:
			return "quantidade de despensa invalida"
	for k in d.remessa:
		if not Defs.ITENS.has(k) or int(Defs.ITENS[k].get("venda", 0)) <= 0:
			return "produto de remessa invalido"
		var q: Variant = d.remessa[k]
		if not (q is int or q is float):
			return "quantidade de remessa invalida"
		var v: float = float(q)
		if not is_finite(v) or v < 0.0 or v != floorf(v) or v > 2147483647.0:
			return "quantidade de remessa invalida"
	if not EstoqueTx.quantidade_valida(d.ovos) or not EstoqueTx.quantidade_valida(d.galinhas) or not EstoqueTx.quantidade_valida(d.get("vagas", 0)):
		return "plantel invalido"
	if int(d.galinhas) < 0 or int(d.galinhas) > Defs.VAGAS_GALINHEIRO_MAX:
		return "galinhas fora de faixa"
	var vg: int = int(d.get("vagas", Defs.VAGAS_GALINHEIRO_BASE))
	if vg < Defs.VAGAS_GALINHEIRO_BASE or vg > Defs.VAGAS_GALINHEIRO_MAX or int(d.galinhas) > vg:
		return "vagas do galinheiro invalidas"
	if not ManejoSolo.inteiro(d.get("alimentadas", 0), 0, int(d.galinhas)):
		return "galinhas alimentadas invalidas"
	var xpd: Variant = d.get("xp", {})
	if not xpd is Dictionary:
		return "xp invalido"
	for k in xpd.keys():
		if not k in Defs.PERICIAS or float(xpd[k]) < 0.0 or float(xpd[k]) > 100000.0:
			return "xp fora de faixa: " + str(k)
	if int(d.get("felicidade", 5)) < 0 or int(d.get("felicidade", 5)) > Defs.FELICIDADE_MAX or int(d.get("pescas", 0)) < 0 or int(d.get("pescas_hoje", 0)) < 0 or int(d.get("pescas_hoje", 0)) > int(Defs.MELHORIAS.lagoa.niveis[clampi(_nivel_no_save(d, "lagoa"), 0, Defs.MELHORIAS.lagoa.niveis.size() - 1)].limite):
		return "pecuaria/pesca fora de faixa"
	if d.has("cenas_vistas"):
		if not d.cenas_vistas is Array or (d.cenas_vistas as Array).size() > 64:
			return "cenas vistas invalidas"
		for cv in d.cenas_vistas:
			if not cv is String or String(cv) == "" or String(cv).length() > 40:
				return "cena vista invalida"
	if d.has("habitats") or int(d.versao) == Defs.SAVE_VERSION_HABITATS:
		if int(d.versao) != Defs.SAVE_VERSION_HABITATS or not LagoaPeixes.validar_habitats(d.get("habitats")):
			return "habitat invalido"
	if d.has("lagoa_estoque"):
		var erro_lagoa: String = LagoaPeixes.validar(d.lagoa_estoque, Defs.MELHORIAS.lagoa.niveis.size() - 1)
		if erro_lagoa != "":
			return erro_lagoa
	for lista in ["chocando", "pintos"]:
		var l: Variant = d.get(lista, [])
		if not l is Array:
			return lista + " invalido"
		for v in l:
			if float(v) < 0.0 or float(v) > 30.0:
				return lista + " fora de faixa"
	if d.has("pintos_alimentados") or int(d.versao) == Defs.SAVE_VERSION_CRIAS:
		if int(d.versao) < Defs.SAVE_VERSION_CRIAS or not Perfis.valido(d.get("carreira", null)):
			return "crias alimentadas em save incompatível"
		if not ManejoSolo.inteiro(d.get("pintos_alimentados", null), 1, d.get("pintos", []).size()):
			return "quantidade de crias alimentadas inválida"
	if int(d.get("galinhas", 0)) + d.get("pintos", []).size() + d.get("chocando", []).size() > int(d.get("vagas", Defs.VAGAS_GALINHEIRO_BASE)) and int(d.versao) >= 3:
		return "bando acima das vagas"
	if not d.get("flores", {}) is Dictionary:
		return "flores invalidas"
	# Flores e laranjeiras compartilham as datas de coleta desde o save v9.
	# Preservar IDs de mapas antigos, mas não aceitar datas futuras ou fracionárias.
	for id in d.get("flores", {}):
		if not (id is String or id is StringName) or not ManejoSolo.inteiro(d.flores[id], 1, int(d.dia)):
			return "dia de colheita invalido"
	if d.has("roupa") and not Aparencia.valida(d.roupa):
		return "roupa invalida"
	if d.has("feira_feitas"):
		if not d.feira_feitas is Dictionary:
			return "feira_feitas invalido"
		for k in d.feira_feitas.keys():
			var v: Variant = d.feira_feitas[k]
			if not k is String or not v is Dictionary or not v.has("posicao") or int(v.posicao) < 1 or int(v.posicao) > 9 or not v.has("ouro") or int(v.ouro) < 0:
				return "feira_feitas: entrada invalida"
	if d.has("pedido"):
		var pe: String = valida_pedido(d.pedido)
		if pe != "":
			return pe
	for campo in ["nome", "fazenda"]:
		if d.has(campo) and (not d[campo] is String or nome_valido(d[campo]) != d[campo]):
			return "nome invalido: " + campo
	var pg: String = Progresso.validar(d.get("progresso", {}))
	if pg != "":
		return pg
	var dados: Dictionary = d.get("progresso",{}).get("stats",{})
	if not PistasIlha.validar(dados):
		return "registro de trilha inválido"
	if not Janela.validar(dados,int(d.dia)):
		return "estado dos vasos da janela inválido"
	if not Viveiro.validar(dados,int(d.dia)):
		return "estado do viveiro comunitário inválido"
	if not SemanaVila.validar(dados,int(d.dia)):
		return "desafio da semana inválido"
	if not Queijaria.validar(dados,int(d.dia)):
		return "estado da queijaria inválido"
	if not Natureza.validar(dados,int(d.dia)): return "estado do mangue ou da serra inválido"
	if not Broa.validar(dados): return "fornada inválida"
	if not RedesTeo.validar(dados): return "estado da rede inválido"
	if not Fibras.validar(dados,int(d.dia)): return "encomenda de fibras inválida"
	if not Tinturaria.validar(dados,int(d.dia)): return "lote da tinturaria inválido"
	if not Oficio.validar(dados,int(d.dia)): return "sequência da peneira inválida"
	if not Florada.validar(dados,int(d.dia)):
		return "sequência da florada inválida"
	if not Restinga.validar(dados,int(d.dia)):
		return "sequência da restinga inválida"
	if not Tramas.validar(dados,int(d.dia)):
		return "sequência de Tramas inválida"
	if not Frutos.validar(dados,int(d.dia)):
		return "estado da banca de laranjas inválido"
	if not Redes.validar(dados,int(d.dia)):
		return "estado da Casa das Redes inválido"
	if not Vigia.validar(dados,int(d.dia)):
		return "ordem dos registros da Vigia inválida"
	if not Secador.validar(dados,int(d.dia)):
		return "estado do secador inválido"
	if not Mares.validar(dados,int(d.dia)):
		return "estado da feira das marés inválido"
	for chave in ["porteira_aves","nabos_lucia","fala_nabos"]:
		if not ManejoSolo.inteiro(dados.get(chave,0),0,1):
			return "estado do quintal inválido"
	if not Passagens.validar(d.get("progresso",{}).get("stats",{})):
		return "caminhos da roça inválidos"
	if not ObrasProp.estaca_valida(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "estaca inválida"
	if not Hortas.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),d.has("carreira")):
		return "horta comunitária inválida"
	if not Circuitos.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),d.has("carreira")):
		return "circuito inválido"
	if not preload("res://scripts/sim/cancoes_ilha.gd").validar(dados, int(d.dia), d.has("carreira")):
		return "registros musicais inválidos"
	if not Pastagem.validar(d.get("progresso",{}).get("stats",{}),d.has("carreira")):
		return "pastagem inválida"
	if not Lar.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),d.has("carreira")):
		return "convivência doméstica inválida"
	if not Encontros.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),d.has("carreira")):
		return "encontro inválido"
	if not MemoriaPresentes.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "memória de presentes inválida"
	if not Cooperativa.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "contribuição comunitária inválida"
	if not MemoriasLugar.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "memória de lugar inválida"
	if not PontaCosta.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "encontro da Ponta inválido"
	if not Topicos.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "memória da vila inválida"
	if not Campo.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "datas de campo inválidas"
	if not Casa.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),d.has("carreira")):
		return "acordo de visita inválido"
	if not Voltas.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "volta sazonal inválida"
	if not Mesa.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "cozinha da praça inválida"
	if not Caderno.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),d.has("carreira")):
		return "caderno de família inválido"
	if not Divisoria.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),d.has("carreira")):
		return "divisória inválida"
	if not Vale.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "restauração inválida"
	if not Mutirao.validar(d.get("progresso",{}).get("stats",{}),int(d.dia)):
		return "mutirão inválido"
	if d.has("nabo_selecionado") or int(d.versao) == Defs.SAVE_VERSION_QUALIDADE:
		if d.has("qualidade") or not int(d.versao) in [Defs.SAVE_VERSION_QUALIDADE, Defs.SAVE_VERSION_BANCADAS] or not d.get("nabo_selecionado") is Dictionary or d.nabo_selecionado.is_empty():
			return "qualidade legada invalida"
		if not EstoqueTx.graus_validos(EstoqueTx.ler_graus(d), d):
			return "qualidade legada divergente"
	if d.has("qualidade") or int(d.versao) == Defs.SAVE_VERSION_LOTES:
		if int(d.versao) < Defs.SAVE_VERSION_LOTES or not EstoqueTx.graus_validos(d.get("qualidade"), d) or d.qualidade.is_empty():
			return "qualidade invalida"
	if d.has("premios") or int(d.versao) == Defs.SAVE_VERSION_PREMIOS:
		if int(d.versao) < Defs.SAVE_VERSION_PREMIOS or not Progresso.premios_validos(d.get("premios"), d.get("progresso", {})):
			return "premios invalidos"
	if d.get("progresso", {}).get("stats", {}).has(Progresso.CHEGADA_PENDENTE):
		if not Perfis.valido(d.get("carreira", null)) or not Perfis.introducao(d.carreira) or "chegada_teo" in d.get("cenas_vistas", []):
			return "chegada pendente em carreira incompativel"
	var correio_ok: String = Correio.validar_estado(d.get("progresso", {}), int(d.dia), d.get("carreira", {}), d.get("avatar", Avatares.PADRAO))
	if correio_ok != "":
		return correio_ok
	if d.has("progresso"):
		var capmax: int = int(Defs.MELHORIAS.regador.niveis[int(d.progresso.get("melhorias", {}).get("regador", 0))].cap)
		if int(d.agua) > capmax:
			return "agua acima da capacidade do regador"
	elif int(d.agua) > Defs.CAN_CAPACITY:
		return "agua acima da capacidade do regador"
	var amz: String = Moradores.validar(d.get("amizades", {}))
	if amz != "":
		return amz
	var ent: Variant = d.get("entregas", {})
	if not ent is Dictionary:
		return "entregas invalidas"
	for k in ent:
		if not (k is String or k is StringName) or not EstoqueTx.quantidade_valida(ent[k]) or int(ent[k]) == 0:
			return "entrega invalida"
		if k.begins_with("mel_"):
			var mid: String = k.substr(4)
			if not Defs.MELHORIAS.has(mid) or int(ent[k]) != 1 or _nivel_no_save(d, mid) + 1 >= Defs.MELHORIAS[mid].niveis.size() or d.get("progresso", {}).get("servicos", {}).has(mid):
				return "melhoria invalida"
		elif not Defs.CATALOGO.any(func(e): return e.id == k):
			return "entrega desconhecida"
	if vg + 2 * int(ent.get("ampliacao", 0)) > Defs.VAGAS_GALINHEIRO_MAX:
		return "ampliacao invalida"
	if int(ent.get("galinha", 0)) + int(d.galinhas) + d.get("pintos", []).size() + d.get("chocando", []).size() > vg and ent.has("galinha"):
		return "entrega sem vaga"
	if int(d.versao) < Defs.SAVE_VERSION_OBRAS and (d.has("obras") or d.has("recursos_colhidos") or d.has("beneficio") or d.has("estufa") or d.has("silo") or d.has("gado")):
		return "obras em versao antiga"
	var manejo: bool = int(d.versao) == Defs.SAVE_VERSION_MANEJO
	if int(d.versao) > Defs.SAVE_VERSION_MANEJO and d.get("gado") is Array:
		for z in d.gado:
			if z is Dictionary and (z.has("bem_estar") or z.has("leite_extra")):
				manejo = true
				break
	if manejo and (not d.has("gado") or not Perfis.valido(d.get("carreira", null))):
		return "manejo de gado em save incompatível"
	if d.has("profissoes") or int(d.versao) == Defs.SAVE_VERSION_PROFISSOES:
		if int(d.versao) < Defs.SAVE_VERSION_PROFISSOES or not Perfis.valido(d.get("carreira",null)):
			return "profissões em save incompatível"
		var erro_prof: String = Profissoes.validar_estado(d.get("profissoes",null), d.get("xp",{}))
		if erro_prof != "":
			return erro_prof
	if d.has("gado"):
		var eg: String = Gado.validar(d.gado, int(d.dia), Gado.vagas(ObrasProp.normalizar(d.get("obras", {}))), manejo)
		if eg != "":
			return eg
		var ocupadas := {}
		for z in d.gado:
			if not z.has("baia"):
				continue
			if not EstoqueTx.quantidade_valida(z.baia) or int(z.baia) >= Gado.VAGAS_CELEIRO or ocupadas.has(int(z.baia)):
				return "baia de repouso inválida"
			ocupadas[int(z.baia)] = true
	if d.has("obras"):
		var eo: String = ObrasProp.validar(d.obras)
		if eo != "":
			return eo
	if d.loc=="beneficiamento":
		if not ObrasProp.pronta(ObrasProp.normalizar(d.get("obras",{})),"reforma_cabana"):
			return "beneficiamento sem reforma"
	if not Bercario.validar(d.get("progresso",{}).get("stats",{}),int(d.dia),manejo,d.get("gado",[]),Gado.vagas(ObrasProp.normalizar(d.get("obras",{}))),int(ent.get("zebu",0))):
		return "berçário incompatível"
	if ent.has("zebu") and int(ent.zebu) + d.get("gado", []).size() > Gado.vagas(ObrasProp.normalizar(d.get("obras", {}))):
		return "entrega sem baia"
	if d.has("recursos_colhidos"):
		if not d.recursos_colhidos is Dictionary:
			return "recursos invalidos"
		for k in d.recursos_colhidos.keys():
			var vr: Variant = d.recursos_colhidos[k]
			if not k is String or not (vr is int or vr is float) or int(vr) < 1 or int(vr) > 100000:
				return "recurso coletado invalido"
	if int(d.versao) == Defs.SAVE_VERSION_BANCADAS or (int(d.versao) > Defs.SAVE_VERSION_BANCADAS and d.get("beneficio") is Array and not d.beneficio.is_empty()):
		if not d.get("beneficio") is Array or d.beneficio.is_empty() or not ObrasProp.pronta(d.get("obras", {}), "reforma_cabana"):
			return "bancadas sem casa de beneficiamento"
	if d.has("beneficio"):
		var eb: String = ObrasProp.ben_validar(d.beneficio)
		if eb != "":
			return eb
		for lote in d.beneficio:
			if lote.has("qtd") != (int(d.versao) >= Defs.SAVE_VERSION_BANCADAS):
				return "rendimento incompatível com a versão"
	if d.has("estufa"):
		var ee: String = ObrasProp.est_validar(d.estufa)
		if ee != "":
			return ee
	if d.has("silo") and (not EstoqueTx.quantidade_valida(d.silo) or int(d.silo) > ObrasProp.silo_cap()):
		return "silo fora de faixa"
	for s in d.solo:
		if not s is Array or (s.size() != 6 and s.size() != 7):
			return "linha de solo malformada"
		if s.size() == 7:
			if not (s[6] is int or s[6] is float) or not (float(s[6]) == 0.0 or float(s[6]) == 1.0):
				return "flag de adubo invalida"
		var cu: String = String(s[4])
		if cu != "" and not Defs.CROPS.has(cu):
			return "cultura desconhecida: " + cu
		if not (s[5] is int or s[5] is float):
			return "idade de cultura invalida"
		var idade: float = float(s[5])
		if not is_finite(idade) or idade < 0.0 or idade != floorf(idade):
			return "idade de cultura invalida"
		# Saves anteriores podiam acumular idade acima de 99 em plantas maduras.
		# Normalizar na leitura sem perder a colheita.
	if int(d.versao) >= 6:
		var erro_manejo: String = ManejoSolo.validar(d.solo, d.get("manejo_solo", null))
		if erro_manejo != "":
			return erro_manejo
	if int(d.versao) >= 7:
		var erro_composto: String = Compostagem.validar(d.get("compostagem", null))
		if erro_composto != "":
			return erro_composto
	if int(d.versao) >= 8:
		var erro_ir: String = Irrigacao.validar(d.get("irrigacao", null), _nivel_no_save(d, "irrigacao"), _nivel_no_save(d, "roca"))
		if erro_ir != "":
			return erro_ir
	if int(d.versao) >= 9:
		var erro_aves: String = Aves.validar(d.get("aves", null), int(d.galinhas), int(d.dia))
		if erro_aves != "":
			return erro_aves
	return ""

## Carrega de um dicionário já validado. Devolve "" ou o motivo; em caso de erro o estado atual não é alterado.
func de_dict(d: Variant) -> String:
	var motivo: String = validar(d)
	if motivo != "":
		return motivo
	# Preflight espacial antes de qualquer mutação do estado atual.
	if d.loc=="beneficiamento" and not SalaSave._pe_livre(lay,d.loc,Vector2(d.pos[0],d.pos[1])):
		return "posição inválida no beneficiamento"
	var ajuste: Dictionary = SalaSave.preparar(lay, d)
	if String(ajuste.erro) != "":
		return String(ajuste.erro)
	guia.definir(self,"")
	inicio = String(d.get("inicio", "classico"))
	carreira = d.get("carreira", {}).duplicate(true)
	profissoes = d.get("profissoes", {}).duplicate()
	compras_lojas = EstoquesLojas.normalizar(d.get("compras_lojas", {}))
	mercado = {}
	for k in d.get("mercado", {}):
		mercado[String(k)] = int(d.mercado[k])
	day = int(d.dia); minute = float(d.minuto); gold = int(d.ouro); energy = int(d.energia); water = int(d.agua); tool_idx = int(d.ferramenta)
	selecionados = EstoqueTx.ler_graus(d)
	for fonte in selecionados:
		for id in selecionados[fonte]:
			var lote: Dictionary = selecionados[fonte][id]
			lote[EstoqueTx.GRAU] = int(lote[EstoqueTx.GRAU])
	inv = {"semente_nabo": 0, "nabo": 0, "ovo": 0, "racao": 0}
	for k in d.inv.keys():
		inv[k] = int(d.inv[k])
	remessa = {}
	for k in d.remessa.keys():
		remessa[k] = int(d.remessa[k])
	despensa = {}
	for k in d.get("despensa", {}):
		if int(d.despensa[k]) > 0:
			despensa[k] = int(d.despensa[k])
	# v1 (sem racao/vagas/entregas) migra para o padrao: galinhas contam como alimentadas no dia carregado
	alimentadas = int(d.get("alimentadas", d.galinhas)); vagas_galinheiro = int(d.get("vagas", Defs.VAGAS_GALINHEIRO_BASE))
	xp = {"agricultura": 0, "pesca": 0, "coleta": 0, "culinaria": 0}
	for k in d.get("xp", {}).keys():
		xp[k] = int(d.xp[k])
	flores_colhidas = {}
	for k in d.get("flores", {}).keys():
		flores_colhidas[String(k)] = int(d.flores[k])
	felicidade = int(d.get("felicidade", 5)); pescas = int(d.get("pescas", 0)); pescas_hoje = int(d.get("pescas_hoje", 0))
	cenas_vistas = []
	for cv in d.get("cenas_vistas", []):
		cenas_vistas.append(String(cv))
	lagoa_estoque = {}
	habitats = d.get("habitats",{}).duplicate(true)
	_origem_linha = "lagoa"
	_lance_mares=0
	if d.has("lagoa_estoque"):
		for k in d.lagoa_estoque.keys():
			lagoa_estoque[String(k)] = float(d.lagoa_estoque[k])
	pedido = {}
	if d.has("pedido") and not d.pedido.is_empty():
		pedido = {"item": String(d.pedido.item), "qtd": int(d.pedido.qtd), "dia": int(d.pedido.dia), "prazo": int(d.pedido.prazo), "feito": bool(d.pedido.feito)}
		if d.pedido.has("morador"):
			pedido["morador"] = String(d.pedido.morador)
	feira_feitas = {}
	for k in d.get("feira_feitas", {}).keys():
		var fv: Dictionary = d.feira_feitas[k]
		feira_feitas[String(k)] = {"item": String(fv.get("item", "")), "posicao": int(fv.posicao), "pontos": int(fv.get("pontos", 0)), "ouro": int(fv.ouro)}
	avatar = String(d.get("avatar", Avatares.PADRAO))
	roupa = int(d.get("roupa", 0)); nome = String(d.get("nome", "Fazendeira")); fazenda = String(d.get("fazenda", "Minha Fazenda"))
	chocando = []; pintos = []
	pintos_alimentados = int(d.get("pintos_alimentados", 0))
	for v in d.get("chocando", []):
		chocando.append(int(v))
	for v in d.get("pintos", []):
		pintos.append(int(v))
	prog = Progresso.new()
	if d.has("progresso"):
		prog.de_dict(d.progresso)
		prog.premios = d.get("premios", []).duplicate()
	elif int(d.dia) > 1:
		prog.missoes_ok = Progresso.TUTORIAL.duplicate()
		prog.historia_vista = ["intro"]
	lay.porteira_aberta = bool(prog.stats.get("porteira_aves",0))
	lay.aplicar_expansoes(prog.nivel_mel("roca"))
	vizinhos = Moradores.new(lay)
	if d.has("amizades"):
		vizinhos.de_dict(d.amizades)
	# Uma carga no mesmo objeto não herda o aviso de outro amanhecer.
	ultima_entrega = {}
	entregas = {}
	for k in d.get("entregas", {}).keys():
		entregas[k] = int(d.entregas[k])
	obras = ObrasProp.normalizar(d.get("obras", {}))
	recursos_colhidos = {}
	for k in d.get("recursos_colhidos", {}).keys():
		recursos_colhidos[String(k)] = int(d.recursos_colhidos[k])
	beneficio = []
	for e in d.get("beneficio", []):
		beneficio.append({"r": String(e.r), "pronto": int(e.pronto), "qtd": ObrasProp.ben_saida(e)})
	estufa = []
	for e in d.get("estufa", []):
		estufa.append({"c": String(e.c), "pronto": int(e.pronto)})
	silo = int(d.get("silo", 0))
	gado = Gado.normalizar(d.gado) if d.has("gado") else []
	clima = clima_do_dia(int(d.dia))
	ovos_prontos = int(d.ovos); galinhas = int(d.galinhas); loc = String(d.loc); facing = String(d.facing)
	pos = Vector2(ajuste.pos)
	kanto.iniciar(pos)
	bako.iniciar(pos)
	soil = {}
	for s in d.solo:
		var cultura: String = String(s[4])
		var idade: int = int(minf(float(s[5]), float(Defs.CROPS[cultura].dias))) if cultura != "" else 0
		soil[Vector2i(int(s[0]), int(s[1]))] = {"lavrado": int(s[2]) == 1, "molhado": int(s[3]) == 1, "cultura": cultura, "idade": idade, "adubado": s.size() == 7 and int(s[6]) == 1 and cultura != ""}
	if int(d.versao) >= 6:
		ManejoSolo.carregar(soil, d.manejo_solo)
	composto = Compostagem.carregar(d.compostagem) if int(d.versao) >= 7 else Compostagem.novo()
	irrigacao = Irrigacao.carregar(d.irrigacao) if int(d.versao) >= 8 else Irrigacao.novo()
	aves = Aves.carregar(d.aves) if int(d.versao) >= 9 else Aves.ajustar([], galinhas)
	_reconstruir_bando()
	rebanho.restaurar_baias(d.get("gado", []), minute)
	_reposicionar_remessa_se_necessario()
	# Pés sob a nova bancada vão para o lado de atendimento da mesma
	# metade. Somente se o acesso estiver ocupado, buscar em anéis.
	if loc=="fazenda" and not _pe_livre(pos):
		for c in _celulas_do_pe():
			if lay.objeto_em(c)=="triagem_pomar":
				var livre:=_centro(c+Vector2i.DOWN)
				if _pe_livre(livre):
					pos=livre
					log.append("pe_realocado")
				else:
					_garantir_pe_livre()
				break
	# Pandano da MM35 e quatro laranjeiras realocadas na MM37.
	# Só migrar pés que realmente tocam a nova base, sem alterar os demais saves.
	if loc == "fazenda":
		for c in _celulas_do_pe():
			if c in lay.CERCAS or (c == lay.PORTEIRA and not lay.porteira_aberta) or lay.objeto_em(c) in ["estufim","entreposto","mb_mangueira_080","mb_jacaranda_115","mb_mangueira_117","mb_mangueira_118","cura","tutor_poente","tutor_leste","terreiro_cura","apiario","caixa_poente","caixa_nascente","cume","padaria","moinho","varv24","varv25","varv26","costa_3","coco_v0","bambu_v1","bambu_v2","rafia_v0","pandano_v0","jacaranda_v1","rafia_v1","vs_copa_52_43","pomar1","pomar2","pomar3","pomar5"]:
				_garantir_pe_livre()
				break
	# A crista, o córrego e o replantio da trilha podem ocupar o antigo
	# apoio. Considerar a sola inteira e apenas sólidos fixos alterados,
	# nunca um morador em movimento ou o contorno livre de um tronco.
	if loc == "fazenda" and lay.salas.has("farol"):
		const RAIZ := Rect2i(103,10,3,1)
		const CORREGO := Rect2i(36,13,10,15)
		var sola := Pegada.humano(pos)
		for c: Vector2i in Pegada.celulas(sola):
			if c.y <= 7 or c.y == 37 or RAIZ.has_point(c) or CORREGO.has_point(c) or lay.objeto_em(c) in ["arv19","placa_povoado"]:
				if _bloqueada_fixa(c,sola):
					_garantir_pe_livre()
					break
	vizinhos.morar(Lar.juntos(self))
	vizinhos.preparar_residencia(loc, _celulas_do_pe() if loc != "fazenda" else [])
	return ""

## Layout mudou a caixa de remessa, sem alterar schema. Saves com os pes na
## nova pegada sao recuperados para uma celula livre do lado do acesso.
func _reposicionar_remessa_se_necessario() -> void:
	if loc != "fazenda" or _pe_livre(pos):
		return
	for o in lay.objects:
		if String(o.id) != "caixa":
			continue
		var base := Vector2i(int(o.x), int(o.y))
		var toca: bool = false
		for b in o.bloqueia:
			if base + Vector2i(int(b[0]), int(b[1])) in _celulas_do_pe():
				toca = true
		if not toca:
			return
		var melhor: Vector2 = pos
		var dist: float = INF
		for dy in range(1, 3):
			for dx in range(-1, 3):
				var c: Vector2i = base + Vector2i(dx, dy)
				var p: Vector2 = _centro(c)
				if _pe_livre(p) and not lay.gatilho(c).get("tipo", "") == "entrar_casa":
					var d: float = pos.distance_squared_to(p)
					if d < dist:
						melhor = p
						dist = d
		pos = melhor
		return

const SAVE_PATH: String = "user://save_slot1.json"

## Salva de forma atômica (escreve .tmp e renomeia): uma queda no meio não corrompe o save anterior.
func salvar(path: String = SAVE_PATH) -> bool:
	var tmp: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var conteudo: String = JSON.stringify(para_dict())
	f.store_string(conteudo)
	f.flush()
	var erro: Error = f.get_error()
	f.close()
	if erro != OK or FileAccess.get_file_as_string(tmp) != conteudo:
		return false
	return _publicar_save(tmp, path)

## Não apagar o destino: DirAccess.rename_absolute substitui o arquivo existente.
## A gravação temporária precisa existir antes de tentar publicá-la.
static func _publicar_save(tmp: String, path: String) -> bool:
	if not FileAccess.file_exists(tmp):
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) == OK

func carregar(path: String = SAVE_PATH) -> String:
	if not FileAccess.file_exists(path):
		return "sem save"
	var j: JSON = JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		return "json invalido"
	return de_dict(j.data)
