extends SceneTree
## Teste integrado de controles nativos, sinais e ciclo de cultivo sem teleportar.
const Main = preload("res://scripts/main.gd")
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Touch = preload("res://scripts/ui/touch.gd")
var falhas: int = 0
var checks: int = 0
var m: Node
const PATH := "user://qa_fluxo_controles.json"

func check(ok: bool, nome: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + nome)

func _init() -> void:
	call_deferred("rodar")

func dedo(i: int, p: Vector2, pressionado: bool, cancelado: bool = false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = pressionado
	e.canceled = cancelado
	m.touch._input(e)

func arrastar(i: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p
	m.touch._input(e)

func clicar(p: Vector2, i: int = 5) -> void:
	dedo(i, p, true)
	dedo(i, p, false)

func ferramenta(i: int) -> void:
	var r: Rect2 = m.hud._rect_slot(i, m.hud.raiz.size)
	if m.sim.tool_idx == i:
		r.position.y -= 3.0
	clicar(r.get_center())
	check(m.sim.tool_idx == i, "slot nativo %d" % i)

func acao(tipo: String) -> void:
	m.touch._layout()
	var n: int = m.sim.log.size()
	check(m.sim.contexto().tipo == tipo, "contexto " + tipo)
	clicar(m.touch.rect_a.get_center())
	if tipo in ["lavrar","regar","colher"]:
		check(m.sim.log.size() == n and m.acao_bloqueio > 0.0,"sem débito no início "+tipo)
	# O tempo agora vem do clip real (9/14s para as ferramentas atuais).
	# Verifica o bloqueio durante a animação e avança em quadros limitados.
	if m.acao_bloqueio > 0.0:
		var log_antes: int = m.sim.log.size()
		var ferramenta_antes: int = m.sim.tool_idx
		var outra: int = (ferramenta_antes + 1) % Defs.TOOLS.size()
		clicar(m.hud._rect_slot(outra, m.hud.raiz.size).get_center())
		clicar(m.touch.rect_a.get_center())
		check(m.sim.log.size() == log_antes and m.sim.tool_idx == ferramenta_antes, "bloqueio impede ação dupla e troca antes do fim: " + tipo)
	var quadros: int = 0
	while (m.acao_bloqueio > 0.0 or m.world.acao_ativa()) and quadros < 120:
		m._process(1.0 / 60.0)
		quadros += 1
	check(m.sim.log.slice(n).count(tipo) == 1,"ação única por toque "+tipo)
	check(m.acao_bloqueio <= 0.0 and not m.world.acao_ativa(), "ação termina e libera controles: " + tipo)
	if quadros == 0:
		m._process(0.0)

## BFS sobre células transitáveis, excluindo portais intermediários.
## Caminha por mover(), não escreve pos, loc ou inventário.
func rota(s: RefCounted, alvo: Vector2i) -> Array:
	var ini: Vector2i = s.celula()
	var fila: Array[Vector2i] = [ini]
	var pais: Dictionary = {ini: ini}
	var cursor: int = 0
	while cursor < fila.size() and not pais.has(alvo):
		var c: Vector2i = fila[cursor]
		cursor += 1
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var v: Vector2i = c + d
			if pais.has(v) or s.bloqueada(v):
				continue
			if v != alvo:
				if s.loc == "fazenda" and s.lay.gatilho(v).get("tipo", "") == "entrar_casa":
					continue
				if s.loc == "casa" and s.lay.sala_saida(v):
					continue
			pais[v] = c
			fila.append(v)
	if not pais.has(alvo):
		return []
	var caminho: Array = []
	var cur: Vector2i = alvo
	while cur != ini:
		caminho.push_front(cur)
		cur = pais[cur]
	return caminho

func andar_ate(c: Vector2i, local_final: String) -> bool:
	var s: RefCounted = m.sim
	var origem: String = s.loc
	var trajeto: Array = rota(s, c)
	if trajeto.is_empty() and s.celula() != c:
		return false
	for etapa in trajeto:
		var fim: Vector2 = FarmSim._centro(etapa)
		for i in range(60):
			if s.loc != origem:
				m._process(0.0)
				return s.loc == local_final and etapa == c
			var d: Vector2 = fim - s.pos
			if d.length() < 0.01:
				break
			if not s.mover(d.normalized(), minf(0.02, d.length()/70.0)):
				return false
			if not s._pe_livre(s.pos):
				return false
		if s.loc == origem and s.pos.distance_to(fim) >= 0.01:
			return false
	m._process(0.0)
	return s.loc == local_final and s.celula() == c

func face(d: Vector2) -> void:
	# Movimento mínimo real para escolher direção; não escreve facing.
	m.sim.mover(d, 0.001)

func dormir_na_cama() -> bool:
	if not andar_ate(Vector2i(7,7), "casa"):
		return false
	if not andar_ate(Vector2i(3,6), "casa"):
		return false
	face(Vector2.UP)
	acao("dormir")
	return m.sim.loc == "casa"

func sair() -> bool:
	return andar_ate(Vector2i(8,11), "fazenda")

## Encontra uma ave no terreiro e chega ao lado dela por movimento real.
func aproximar_ave() -> bool:
	for ave in m.sim.bando.birds:
		var alvo_c: Vector2i = m.sim.bando.cell(ave.pos)
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var pe: Vector2i = alvo_c - d
			if m.sim.bloqueada(pe) or not m.sim.lay.gatilho(pe).is_empty():
				continue
			if not andar_ate(pe, "fazenda"):
				continue
			face(Vector2(d))
			if m.sim.contexto().tipo == "carinho_ave":
				return true
	return false

## Testa a propriedade exclusiva de A fora do mundo (sem gastar recursos nem
## depender de ação bloqueada, animação ou estado da pesca para mascarar duplicação).
func _toque_a(t: Node, i: int, pressionado: bool, cancelado: bool = false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = t.rect_a.get_center()
	e.pressed = pressionado
	e.canceled = cancelado
	t._input(e)

func _propriedade_a() -> void:
	var t = Touch.new()
	root.add_child(t)
	t.iniciar(ThemeDB.fallback_font)
	await process_frame
	t._layout()
	var acoes: Array = [0]
	t.agir.connect(func() -> void: acoes[0] += 1)
	_toque_a(t, 11, true)
	_toque_a(t, 12, true)
	check(acoes[0] == 1 and t.segurando_a and t._idx_a == 11, "segundo dedo em A não duplica nem rouba dono")
	_toque_a(t, 12, false)
	check(t.segurando_a and t._idx_a == 11, "soltar dedo secundário não interrompe pesca")
	_toque_a(t, 12, true)
	_toque_a(t, 11, false)
	check(not t.segurando_a and t._idx_a == -99, "soltar dono encerra pressão sem promoção de outro dedo")
	_toque_a(t, 12, true)
	check(acoes[0] == 1 and not t.segurando_a, "dedo secundário precisa soltar para iniciar nova ação")
	_toque_a(t, 12, false)
	_toque_a(t, 12, true)
	check(acoes[0] == 2 and t.segurando_a, "nova pressão após soltar funciona")
	_toque_a(t, 12, false, true)
	check(not t.segurando_a and t._idx_a == -99, "cancelar dono limpa A")
	_toque_a(t, 13, true)
	t.definir_ativo(false)
	check(not t.segurando_a and t._idx_a == -99 and t._pressoes.is_empty(), "abrir menu cancela todos os dedos")
	t.definir_ativo(true)
	_toque_a(t, 13, false)
	check(acoes[0] == 3 and not t.segurando_a, "release antigo não gera ação depois de menu")
	t.queue_free()
	await process_frame


func rodar() -> void:
	await _propriedade_a()
	for p in [PATH, PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	# A abertura do menu não pode destruir uma partida existente.
	var original = FarmSim.new()
	original.gold = 777
	check(original.salvar(PATH), "fixture de save existente")
	var antes: String = FileAccess.get_file_as_string(PATH)
	m = Main.new()
	m.save_path = PATH
	root.add_child(m)
	m.set_process(false)
	await process_frame
	check(m.pausado and not m.touch.ativo, "menu bloqueia controles")
	m._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(FileAccess.get_file_as_string(PATH) == antes, "pausar antes de Continuar preserva save")
	check(m._escolher_titulo(true) and m.sim.gold == 777, "Continuar restaura a partida")
	m.sim.clima_forcado = "sol"   # o ciclo agricola por toque e isolado do clima (chuva/neve tem testes proprios em sim_tests)
	check(not m.pausado and m.touch.ativo, "menu libera entrada somente apos carga")
	m.touch._layout()
	check(not m.touch.rect_menu.intersects(m.touch.rect_mapa) and not m.hud.painel_relogio.get_rect().intersects(m.touch.rect_mapa), "Mapa fora do relógio e do menu")
	clicar(m.touch.rect_mapa.get_center())
	var menus := m.get_children().filter(func(n: Node): return n.has_method("_mochila"))
	check(m.pausado and not m.touch.ativo and menus.size()==1 and menus[0].aba=="mapa","botão tátil abre o mapa sem andar")
	if not menus.is_empty():
		menus[0].fechar_menu()
	await process_frame
	check(m.touch.ativo and not m.pausado and m.touch._pressoes.is_empty(),"Fechar mapa devolve os controles")
	# Joystick e comandos simultâneos, cancelamento e repetição de press.
	var p0 := Vector2(35, 100)
	dedo(0, p0, true)
	arrastar(0, p0 + Vector2(13,0))
	check(is_equal_approx(m.touch.vetor.x, 0.5), "joystick proporcional")
	var pos0: Vector2 = m.sim.pos
	m._process(0.1)
	check(m.sim.pos.x > pos0.x, "joystick move a simulação real")
	m.touch._layout()
	var idx: int = m.sim.tool_idx
	dedo(1, m.touch.rect_b.get_center(), true)
	dedo(1, m.touch.rect_b.get_center(), true)
	check(m.sim.tool_idx == (idx + 1) % 4, "botao B repetido no mesmo dedo nao duplica")
	dedo(1, m.touch.rect_b.get_center(), false)
	check(m.touch.vetor.x > 0.0, "soltar segundo dedo nao para joystick")
	dedo(0, p0, false, true)
	check(m.touch.vetor == Vector2.ZERO, "cancelamento para joystick")
	dedo(0, p0, true)
	arrastar(0, p0 + Vector2(13,0))
	m.touch._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(m.touch.vetor == Vector2.ZERO, "perda de foco limpa entrada")
	# Ciclo completo: ações através de toque, rotas através da simulação.
	check(andar_ate(Vector2i(8,12), "fazenda"), "chega ao canteiro")
	face(Vector2.DOWN)
	ferramenta(0)
	m._process(0.0)
	m.world.camera.force_update_scroll()
	var alvo_tela: Vector2 = m.world.get_global_transform_with_canvas()*Vector2(m.sim.alvo()*Defs.TILE)
	var alvo_rect := Rect2(alvo_tela, Vector2.ONE*Defs.TILE)
	check(m.hud.rotulo_ctx.visible and not alvo_rect.intersects(m.hud.rotulo_ctx.get_rect()),"Lavrar não cobre a mira")
	var energia_contato: int = m.sim.energy
	m._agir()
	m._process(0.3)
	check(m.sim.energy == energia_contato and not m._pendente.is_empty(),"antes do contato")
	m._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	m._process(0.8)
	check(m.sim.energy == energia_contato and m._pendente.is_empty(),"interrupção sem débito")
	m._agir()
	face(Vector2.LEFT)
	m._process(0.8)
	check(m.sim.energy == energia_contato and m._pendente.is_empty(),"mudança de alvo cancela")
	face(Vector2.DOWN)
	m._agir()
	m.sim.energy = 0
	m._process(0.8)
	check(m.sim.energy == 0 and not m.sim.soil.has(Vector2i(8,13)) and m._pendente.is_empty(),"energia revalidada no impacto")
	m.sim.energy = energia_contato
	acao("lavrar")
	energia_contato = m.sim.energy
	m.world.contato.emit("hoe")
	check(m.sim.energy == energia_contato,"evento repetido sem débito")
	ferramenta(2); acao("plantar")
	ferramenta(1); acao("regar")
	check(m.hud.confirmacao.visible and m.hud.confirmacao.text=="Regado","Uma confirmação para três ações seguidas")
	check(not alvo_rect.intersects(m.hud.confirmacao.get_rect()) and not m.hud.confirmacao.get_rect().intersects(m.hud.rotulo_ctx.get_rect()),"Aviso não encobre o solo nem a instrução")
	# Playtest issue 14 (F-N2): os números 1 a 7 impressos nos slots escolhem a ferramenta.
	for k in [[KEY_3,2],[KEY_2,1],[KEY_1,0],[KEY_7,6]]:
		var ev := InputEventKey.new()
		ev.keycode = k[0]
		ev.physical_keycode = k[0]
		ev.pressed = true
		Input.parse_input_event(ev)
		Input.flush_buffered_events()
		m.set_process(true)
		await process_frame
		m.set_process(false)
		check(m.sim.tool_idx == k[1], "tecla numérica escolhe o slot %d" % (k[1] + 1))
		ev = ev.duplicate()
		ev.pressed = false
		Input.parse_input_event(ev)
		Input.flush_buffered_events()
		await process_frame
	ferramenta(0)
	# Playtest issue 14 (F-N1): A/Espaço contra chão que a enxada não lavra devia dar motivo, não silêncio.
	ferramenta(0); face(Vector2.UP)
	if m.sim.lay.terreno(m.sim.alvo()) != "f":
		m.hud.confirmacao.hide()
		m._agir()
		check(m.hud.confirmacao.visible and m.hud.confirmacao.text.begins_with("Só a terra marrom"),"enxada em grama explica o motivo")
		ferramenta(1); m.hud.confirmacao.hide(); m._agir()
		check(m.hud.confirmacao.visible and m.hud.confirmacao.text=="Nada para regar aqui","regador sem canteiro explica o motivo")
	var plot := Vector2i(8,13)
	for dia in range(4):
		check(dormir_na_cama(), "entra, dorme dia %d" % (dia + 1))
		check(m.sim.day == dia + 2, "vira exatamente um dia")
		check(sair(), "sai pela porta dia %d" % (dia + 2))
		check(andar_ate(Vector2i(8,12), "fazenda"), "retorna ao canteiro")
		face(Vector2.DOWN)
		if dia < 3:
			ferramenta(1); acao("regar")
	check(int(m.sim.soil.get(plot, {}).get("idade", 0)) == 4, "quatro dias de cultivo")
	ferramenta(3); acao("colher")
	check(m.sim.inv.nabo == 1, "colheita no inventario")
	if falhas > 0:
		print("FLUXO_INTERROMPIDO: cultivo ou entrada falhou; não acessar menu inexistente.")
		quit(1)
		return
	check(andar_ate(Vector2i(18,8), "fazenda"), "chega ao galinheiro")
	face(Vector2.UP)
	acao("ovos")
	check(m.sim.inv.ovo == 2, "dois ovos no inventario")
	# No dia 5, a mesma porta passa de coleta a ração e depois a incubação.
	var estoque: int = m.sim.inv.racao
	check(m.sim.contexto().tipo == "alimentar" and estoque >= 2, "há comida disponível depois da coleta")
	m._process(0.10)
	clicar(m.touch.rect_a.get_center())
	check(m.sim.inv.racao == estoque and m.sim.alimentadas == 0, "dois toques na coleta não gastam ração")
	check(m.hud.confirmacao.text == "+2 ovos", "a confirmação preserva o total de ovos")
	m._process(0.25)
	acao("alimentar")
	check(m.sim.alimentadas == 2 and m.sim.inv.racao == estoque - 2 * Defs.RACAO_POR_GALINHA, "novo gesto alimenta uma única vez")
	check(m.sim.contexto().tipo == "chocar", "incubação disponível após a refeição")
	clicar(m.touch.rect_a.get_center())
	check(m.sim.chocando.is_empty() and m.sim.inv.ovo == 2, "toque repetido depois de alimentar não incuba ovo")
	if not m.sim.chocando.is_empty():
		quit(1)
		return
	check(andar_ate(Vector2i(4,11), "fazenda"), "chega a remessa fora da trilha")
	face(Vector2.UP)
	m.touch._layout()
	clicar(m.touch.rect_a.get_center())
	var caixas: Array = m.get_children().filter(func(c: Node) -> bool: return c.has_method("confirmar") and c.has_method("_ajustar"))
	check(caixas.size() == 1 and m.pausado, "toque abre caixa de remessa")
	if caixas.size() != 1:
		quit(1)
		return
	var caixa: Node = caixas[0]
	check(m.sim.inv.nabo == 1 and m.sim.inv.ovo == 2, "abrir caixa nao vende automaticamente")
	for id in ["nabo", "ovo"]:
		var ev := InputEventScreenTouch.new()
		ev.pressed = true
		ev.index = 0
		var botao: Node = caixa.find_child("tudo_" + id, true, false)
		check(botao != null, "remessa oferece produto colhido: " + id)
		if botao == null:
			quit(1)
			return
		botao.gui_input.emit(ev)
	var ev_confirm := InputEventScreenTouch.new()
	ev_confirm.pressed = true
	ev_confirm.index = 0
	var confirmar: Node = caixa.find_child("confirmar", true, false)
	check(confirmar != null, "botão confirmar remessa")
	if confirmar == null:
		quit(1)
		return
	confirmar.gui_input.emit(ev_confirm)
	check(not m.pausado and m.sim.remessa.get("nabo", 0) == 1 and m.sim.remessa.get("ovo", 0) == 2, "confirmacao por toque seleciona produtos")
	var ouro: int = m.sim.gold
	check(dormir_na_cama(), "dorme para vender")
	check(m.sim.gold == ouro + Defs.CROPS.nabo.venda + 2*Defs.EGG_PRICE, "recebe venda exata")
	check(m.sim.remessa.is_empty(), "remessa nao duplica")
	check(m._salvar_sessao(), "salva ciclo completo")
	var loaded = FarmSim.new()
	check(loaded.carregar(PATH) == "" and JSON.stringify(loaded.para_dict()) == JSON.stringify(m.sim.para_dict()), "reabre estado completo")
	check(sair(), "retorna a fazenda para visitar as aves")
	ferramenta(3)
	check(m.world._bando == m.sim.bando, "cena e simulacao compartilham as mesmas aves")
	var encontrou: bool = aproximar_ave()
	check(encontrou, "caminha ate uma ave real")
	if encontrou:
		var id: int = int(m.sim.contexto().ave)
		var vinculo: int = int(m.sim.aves[id].vinculo)
		var energia: int = m.sim.energy
		m.touch._layout()
		clicar(m.touch.rect_a.get_center())
		check(int(m.sim.aves[id].vinculo) > vinculo and m.sim.energy == energia, "carinho por toque fortalece vinculo sem energia")
		check(float(m.sim.bando.birds[id].espera) >= 1.2, "ave pausa no local em resposta ao carinho")
		var snap: Dictionary = m.sim.para_dict().duplicate(true)
		clicar(m.touch.rect_a.get_center())
		check(m.sim.para_dict() == snap, "carinho repetido no dia nao duplica")
	m.queue_free()
	await process_frame
	await create_timer(0.3).timeout   # a thread de audio solta os playbacks de forma assincrona; frames headless sao rapidos demais
	for p in [PATH, PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	print("FLUXO_CONTROLES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("FLUXO_CONTROLES_OK")
	quit(0 if falhas == 0 else 1)
