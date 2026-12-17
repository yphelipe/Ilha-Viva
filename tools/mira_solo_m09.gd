extends "toque_m09.gd"
## Contraprova renderizada. Um canteiro válido à frente não é o alvo
## quando o dedo está sobre o obstáculo do outro lado do personagem.
## A trajetória completa sem posicionamento dirigido fica em ciclo_m09.gd.

func conferir_rotulo(l: Label, trecho: String, alvo: Vector2i) -> void:
	checar(l.is_visible_in_tree() and trecho in l.text, "pista de " + trecho + " em " + l.text)
	checar(m.hud.raiz.get_rect().encloses(l.get_rect()), "pista dentro da tela")
	var area := Rect2(ponto(alvo) - Vector2.ONE * 8, Vector2.ONE * 16)
	checar(not l.get_rect().intersects(area), "pista fora do alvo")

func preparar(pe: Vector2i, direcao: String, ferramenta: String) -> void:
	checar(not s.lay.bloqueada(pe), "apoio livre " + str(pe))
	posicionar(pe)
	s.facing = direcao
	s.tool_idx = D.TOOLS.find(ferramenta)
	m._process(0.0)
	checar(s.lay.terreno(s.alvo()) == "f", "teste com terra ao alcance")
	checar(m.world.mira_solo.visible and m.world.mira_solo.position == Vector2(s.alvo() * D.TILE), "mira inicial")

func cena(nome: String, c: Vector2i) -> void:
	m._process(0.0)
	await foto("mira_" + nome + "_" + avatar)
	var mira: Node2D = m.world.mira_solo
	var ctx: Label = m.hud.rotulo_ctx
	print("M09_PREVIA ", avatar, " ", nome, " dedo=", c, " frente=", s.alvo(),
		" mira=", str(mira.position / D.TILE) if mira.visible else "-", " hud=", ctx.text if ctx.visible else "-")

func obstaculo(nome: String, pe: Vector2i, direcao: String, c: Vector2i) -> void:
	preparar(pe, direcao, "enxada")
	checar(s.lay.bloqueada(c) and not s.alvo_agricola(c), "obstáculo sólido")
	var antes := recursos()
	ponta(ponto(c), true)
	if nome == "tronco":
		conferir_rotulo(m.hud.confirmacao, "Regado", c)
	await cena(nome, c)
	checar(not m.world.mira_solo.visible, "retirar mira do canteiro ao segurar " + nome)
	conferir_rotulo(m.hud.rotulo_ctx, "Espaço ocupado", c)
	checar(recursos() == antes and s.facing == direcao, "prévia sem efeito")
	ponta(ponto(c), false)
	m._process(0.0)
	conferir_rotulo(m.hud.confirmacao, "Espaço ocupado", c)
	recusa(antes, nome)
	checar(m.world.mira_solo.visible and s.celula() == pe and s.facing == direcao, "volta ao alvo de A")

func agua() -> void:
	preparar(Vector2i(26,15), "esq", "regador")
	var c := Vector2i(27,15)
	checar(s.lay.terreno(c) == "w" and s.lay.bloqueada(c) and s.alvo_agricola(c), "água ao lado")
	var antes := recursos()
	ponta(ponto(c), true)
	checar(not m.hud.confirmacao.visible, "água sem a recusa anterior")
	await cena("agua", c)
	checar(m.world.mira_solo.visible and m.world.mira_solo.position == Vector2(c * D.TILE), "mira na água")
	conferir_rotulo(m.hud.rotulo_ctx, "Encher regador", c)
	checar(recursos() == antes and s.facing == "esq", "indicação sem girar nem encher")
	ponta(ponto(c), false, true)
	recusa(antes, "cancelar água")
	curto(ponto(c))
	passar()
	antes[1] = s.capacidade_agua()
	checar(recursos() == antes and s.alvo() == c, "só reabastece")

func inverno() -> void:
	s.day = D.DIAS_ESTACAO * 3 + 1
	s.water = 0
	var antes := recursos()
	preparar(Vector2i(26,15), "esq", "regador")
	var gelo := Vector2i(27,15)
	ponta(ponto(gelo), true)
	m._process(0.0)
	conferir_rotulo(m.hud.rotulo_ctx, "Gelo", gelo)
	ponta(ponto(gelo), false)
	recusa(antes, "não abastecer no gelo")
	posicionar(Vector2i(56,20))
	var poco := Vector2i(56,19)
	ponta(ponto(poco), true)
	m._process(0.0)
	conferir_rotulo(m.hud.rotulo_ctx, "Encher no poço", poco)
	ponta(ponto(poco), false)
	passar()
	antes[1] = s.capacidade_agua()
	checar(recursos() == antes and s.alvo() == poco, "poço acessível no inverno")

func rodar() -> void:
	saida = OS.get_environment("M09_OUT")
	assert(avatar in ["masculino","feminino"] and not saida.is_empty())
	assert(DisplayServer.get_name() != "headless" and DirAccess.make_dir_recursive_absolute(saida) == OK)
	s = F.nova_carreira_configurada(F.Perfis.criar("vida_livre" if avatar == "masculino" else "historia", "classico", true))
	s.avatar = avatar
	m = Main.new()
	m.save_path = "user://mira_solo_m09_%d.json" % OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	s.clima_forcado = "sol"
	s.minute = 720
	await obstaculo("cerca", Vector2i(8,17), "cima", Vector2i(8,18))
	var c := Vector2i(9,17)
	var antes := recursos()
	ponta(ponto(c), true)
	checar(not m.hud.confirmacao.visible, "enxada sem a recusa anterior")
	await cena("valida", c)
	conferir_rotulo(m.hud.rotulo_ctx, "Lavrar", c)
	checar(m.world.mira_solo.visible and m.world.mira_solo.position == Vector2(c * D.TILE), "mira sobre terra livre")
	ponta(ponto(c), false)
	passar()
	checar(s.soil.size() == 1 and s.soil.has(c) and s.energy == antes[0] - s.custo_energia("lavrar"), "uma lavragem")
	m._selecionar_ferramenta(D.TOOLS.find("regador"))
	curto(ponto(c))
	passar()
	checar(s.water == antes[1] - 1 and s.soil[c].molhado, "uma rega")
	s.prog.melhorias.roca = 2
	checar(s.lay.aplicar_expansoes(2) == 20, "lote ampliado")
	m.world.redesenhar()
	await obstaculo("tronco", Vector2i(22,14), "dir", Vector2i(21,14))
	await agua()
	inverno()
	await LIBERAR.liberar(m)
	if falhas == 0:
		print("MIRA_SOLO_M09_OK ", avatar)
	quit(int(falhas != 0))
