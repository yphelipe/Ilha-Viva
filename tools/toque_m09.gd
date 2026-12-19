extends "res://scripts/tests/enxada_solo_tests.gd"
## Regressão M09. As coordenadas chegam como toques à janela de jogo.
## A quina nordeste da célula abaixo dos pés toca a célula à direita.
const LIBERAR := preload("encerrar_m08.gd")
var s: F
var avatar := OS.get_environment("ROTA_AVATAR")
var recusas := 0

func ponta(p: Vector2, baixo: bool, cancelar := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 2
	e.position = p
	e.pressed = baixo
	e.canceled = cancelar
	root.push_input(e, true)

func mover_dedo(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 2
	e.position = p
	root.push_input(e, true)

func curto(p: Vector2) -> void:
	ponta(p, true)
	ponta(p, false)

func recursos() -> Array:
	return [s.energy, s.water, s.gold, s.soil.duplicate(true), s.inv.duplicate(true), s.Passagens.ler(s)]

func recusa(antes: Array, motivo: String) -> void:
	passar()
	checar(recursos() == antes and m._pendente.is_empty() and m.world.previa.x < 0, motivo)
	recusas += 1

func borda() -> void:
	var p := ponto(C)
	var inicio := p + Vector2(7, -7)
	var fim := p + Vector2(9, -9)
	var antes := recursos()
	ponta(inicio, true)
	checar(m.world.previa == C, "a primeira quina está dentro do alvo")
	ponta(fim, false)
	recusa(antes, "soltar na célula lateral deve cancelar a enxadada")
	print("BORDA_M09 ", avatar, " alvo=", C, " soltura=", C + Vector2i(1,-1), " lavradas=", s.soil.keys(), " energia=", antes[0], "->",s.energy)

	# Deslizar para fora e voltar ainda cancela. A tolerância normal é de 4 px.
	for d in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		var toque: Vector2 = p + d * 7
		ponta(toque, true)
		mover_dedo(toque + d * 2)
		checar(m.world.previa.x < 0, "cruzar a borda desfaz a mira " + str(d))
		mover_dedo(toque)
		ponta(toque, false)
		recusa(antes, "voltar à célula depois de sair " + str(d))

func negativas() -> void:
	var p := ponto(C)
	var antes := recursos()
	ponta(p, true)
	ponta(p, false, true)
	recusa(antes, "cancelamento do sistema")
	ponta(p, true)
	m.touch._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ponta(p, false)
	recusa(antes, "perda de foco")
	ponta(p, true)
	m._selecionar_ferramenta(1)
	ponta(p, false)
	recusa(antes, "ferramenta trocada")
	m._selecionar_ferramenta(0)
	ponta(p, true)
	mover_dedo(p + Vector2(5,0))
	ponta(p, false)
	recusa(antes, "arrastar dentro da mesma célula")
	curto(ponto(C + Vector2i.RIGHT))
	checar("ao lado" in m.hud.confirmacao.text, "explica a diagonal")
	recusa(antes, "diagonal")
	curto(ponto(C + Vector2i.DOWN))
	recusa(antes, "fora do alcance")
	curto(ponto(s.celula()))
	recusa(antes, "alvo sob os pés")
	# O avatar sai ou entra em alcance com o dedo pressionado.
	ponta(p, true)
	posicionar(C + Vector2i.UP * 2)
	ponta(p, false)
	recusa(antes, "saiu do alcance")
	ponta(ponto(C), true)
	posicionar(C + Vector2i.UP)
	ponta(ponto(C), false)
	recusa(antes, "aproximar não arma a enxada")
	posicionar(s.lay.PORTEIRA + Vector2i.DOWN)
	checar(s.lay.bloqueada(s.lay.PORTEIRA), "porteira inicialmente fechada")
	curto(ponto(s.lay.PORTEIRA))
	checar(m.hud.confirmacao.text == "Espaço ocupado", "explica o obstáculo")
	recusa(antes, "porteira fechada")
	posicionar(C + Vector2i.UP)
	var energia := s.energy
	s.energy = s.custo_energia("lavrar") - 1
	antes = recursos()
	curto(ponto(C))
	recusa(antes, "sem energia")
	s.energy = energia

func parcela(c: Vector2i, nivel: int) -> void:
	s.prog.melhorias.enxada = nivel
	m._selecionar_ferramenta(0)
	posicionar(c + Vector2i.UP)
	s.facing = "esq"
	var p := ponto(c)
	var antes := recursos()
	var custo := s.custo_energia("lavrar")
	checar(custo == 4 - nivel, "energia por nível " + str(nivel))
	var lado := s.celula() + Vector2i.RIGHT
	checar(s.lay.terreno(lado)=="f", "duas direções válidas")
	# Ficar dentro da quina é válido, mesmo junto à outra direção permitida.
	ponta(p + Vector2(7,-7),true)
	m._process(0)
	checar(s.facing == "esq" and m.world.previa == c and m.world.mira_solo.position == Vector2(c*D.TILE), "mira isolada, mesmo de costas")
	ponta(p + Vector2(6,-5),false)
	checar(m.world.acao_ativa() and recursos() == antes, "sem débito antes do impacto")
	curto(ponto(lado))
	passar()
	checar(s.alvo() == c and s.energy == antes[0] - custo and s.soil.has(c) and s.soil[c].lavrado, "enxada atinge uma célula")
	var resto := s.soil.duplicate(true)
	resto.erase(c)
	var intactos: bool = resto == antes[3] and s.water == antes[1] and s.inv == antes[4]
	checar(intactos, "vizinhos e estoque preservados")
	# A coluna x=10 carrega pedras da passagem. Só sai a da célula atingida.
	var piso: Array = antes[5]
	if c.x==10:
		checar((piso[1] & 16) != 0, "pedra do caminho no alvo")
		piso[1] &= ~16
	checar(s.Passagens.ler(s)==piso, "pedras vizinhas preservadas")
	antes = recursos()
	curto(p)
	recusa(antes, "enxada sobre terra já preparada")
	print("ENXADA_M09 nivel=",nivel," alvo=",c," custo=",custo," vizinhos_preservados=",intactos)

func insumos() -> void:
	posicionar(C + Vector2i.UP)
	var p := ponto(C)
	m._selecionar_ferramenta(2)
	var estoque := s.inv.duplicate(true)
	for dados: Dictionary in D.CROPS.values():
		s.inv.erase(dados.semente_item)
	var antes := recursos()
	curto(p)
	recusa(antes, "sem sementes")
	s.inv = estoque
	antes = recursos()
	ponta(p + Vector2(7,0),true)
	ponta(p + Vector2(8,0),false)
	recusa(antes, "deslize ao semear")
	curto(p)
	curto(p)
	passar()
	checar(s.soil[C].cultura=="nabo" and s.inv.semente_nabo==antes[4].semente_nabo-1 and s.energy==antes[0]-1, "uma semente, um gasto")
	m._selecionar_ferramenta(1)
	s.water = 0
	antes = recursos()
	curto(p)
	recusa(antes, "regador vazio")
	s.water = 1
	antes = recursos()
	ponta(p + Vector2(-7,0),true)
	ponta(p + Vector2(-9,0),false)
	recusa(antes,"deslize na rega")
	curto(p)
	curto(p)
	passar()
	checar(s.water==0 and s.energy==antes[0]-2 and s.soil[C].molhado, "um gasto de água e energia")
	s.water = 1
	antes = recursos()
	curto(p)
	recusa(antes, "rega repetida")
	m._selecionar_ferramenta(D.TOOLS.find("mao"))
	s.soil[C].idade = D.CROPS.nabo.dias
	antes = recursos()
	ponta(p + Vector2(0,-8),true)
	ponta(p + Vector2(0,-9),false)
	recusa(antes, "deslize na colheita")
	curto(p)
	curto(p)
	passar()
	checar(int(s.inv.get("nabo",0))==int(antes[4].get("nabo",0))+1 and s.soil[C].cultura=="", "uma colheita")

func rodar() -> void:
	assert(avatar in ["masculino","feminino"])
	root.size = Vector2i(1170,540)
	s = F.nova_carreira_configurada(F.Perfis.criar("vida_livre" if avatar=="masculino" else "historia","classico",true))
	s.avatar = avatar
	m = Main.new()
	m.save_path = "user://toque_m09_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	s.clima_forcado = "sol"
	s.minute = 660
	s.tool_idx = D.TOOLS.find("enxada")
	posicionar(C + Vector2i.UP)
	await process_frame
	await process_frame
	borda()
	if falhas==0:
		negativas()
		for nivel in 4:
			parcela(C + Vector2i.RIGHT*nivel, nivel)
		insumos()
	await LIBERAR.liberar(m)
	checar(recusas == 26, "todas as recusas foram exercitadas")
	if falhas == 0:
		print("TOQUE_M09_OK ", avatar," recusas=",recusas)
	quit(1 if falhas else 0)
