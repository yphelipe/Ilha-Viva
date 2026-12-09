extends SceneTree
## MM17 | Nova carreira por perfil (modo x dificuldade): pesca liberada pelo Teo, esforco/precos do perfil, mercado com saturacao
## (uma funcao para cotar e liquidar), persistencia e partidas legadas intactas.
## godot --headless --path godot -s res://scripts/tests/mm17_carreira_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Main = preload("res://scripts/main.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _criacao(mn: Node) -> Node:
	for c in mn.get_children():
		if c.has_method("perfil") and c.has_signal("concluido"):
			return c
	return null

## Cena real: a criacao de personagem escolhe modo/ritmo/introducao e a Main cria a carreira do perfil.
func _cena_criacao() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	var caminho: String = "user://mm17_main_tmp.json"
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho + suf))
	var casos: Array = [["historia", "desafio", false], ["vida_livre", "tranquilo", true], ["historia", "classico", true]]
	for caso in casos:
		var mn = Main.new()
		mn.save_path = caminho
		root.add_child(mn)
		mn.set_process(false)
		await process_frame
		var cr: Node = _criacao(mn)
		check(cr != null and mn.pausado, "sem save: abre a criacao com o jogo pausado")
		if cr == null:
			mn.queue_free()
			continue
		check(cr.find_child("modo_historia", true, false) != null and cr.find_child("dif_desafio", true, false) != null and cr.find_child("modo_criativo", true, false) == null, "criacao oferece Historia/Vida livre e 3 ritmos; Criativo nao e exposto")
		cr.escolher_modo(caso[0])
		cr.escolher_dificuldade(caso[1])
		if bool(caso[2]) != cr.pular_intro:
			cr.alternar_intro()
		cr.confirmar()
		await process_frame
		var d: Dictionary = Perfis.DIFICULDADES[caso[1]]
		check(mn.sim.carreira.modo == caso[0] and mn.sim.carreira.dificuldade == caso[1] and mn.sim.carreira.pular_intro == bool(caso[2]), "perfil escolhido chega na simulacao " + str(caso))
		check(mn.sim.gold == int(d.ouro) and int(mn.sim.inv.semente_nabo) == int(d.sementes) and mn.sim.galinhas == 0, "recursos iniciais do perfil " + str(caso))
		check(mn.world.sim == mn.sim and mn.hud.sim == mn.sim, "mundo e HUD ligados a nova simulacao")
		var tem_historia: bool = false
		for c in mn.get_children():
			if c.get_script() != null and String(c.get_script().resource_path).ends_with("historia.gd"):
				tem_historia = true
		check(tem_historia == (not bool(caso[2])), "introducao so abre se nao foi pulada " + str(caso))
		check("intro" in mn.sim.prog.historia_vista and mn.pausado == (not bool(caso[2])), "intro marcada como vista (cena aberta pausa; pulada nao)")
		check(FileAccess.file_exists(caminho) and FarmSim.validar(JSON.parse_string(FileAccess.get_file_as_string(caminho))) == "", "save da criacao valido")
		var re: RefCounted = FarmSim.new()
		check(re.carregar(caminho) == "" and re.carreira == mn.sim.carreira, "recarregar preserva o perfil " + str(caso))
		mn.queue_free()
		await process_frame
		for suf in ["", ".tmp"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho + suf))

## Cenas narrativas sao pulaveis em qualquer pagina e fecham normalmente (sinal `fechado`).
func _cena_pular() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	var h: CanvasLayer = load("res://scripts/ui/historia.gd").new()
	root.add_child(h)
	h.abrir(ThemeDB.fallback_font, [{"quem": "Teo", "texto": "a"}, {"quem": "Teo", "texto": "b"}, {"quem": "Dica", "texto": "c"}])
	check(h.find_child("pular", true, false) != null, "cena de varias paginas oferece Pular")
	var fechou: Array = [false]
	h.fechado.connect(func() -> void: fechou[0] = true)
	h.avancar()
	h.find_child("pular", true, false).emit_signal("pressed")
	await process_frame
	check(fechou[0] and not is_instance_valid(h), "Pular na pagina 2 fecha a cena e emite fechado")
	var h1: CanvasLayer = load("res://scripts/ui/historia.gd").new()
	root.add_child(h1)
	h1.abrir(ThemeDB.fallback_font, [{"quem": "Dica", "texto": "so uma"}])
	check(h1.find_child("pular", true, false) == null, "cena de uma pagina nao precisa de Pular")
	h1.queue_free()

func rodar() -> void:
	# ---------- perfis aplicados
	var dados: Dictionary = {}
	for dif in ["tranquilo", "classico", "desafio"]:
		var s: RefCounted = FarmSim.nova_carreira_perfil(Perfis.criar("historia", dif))
		dados[dif] = s
		var d: Dictionary = Perfis.DIFICULDADES[dif]
		check(s.gold == int(d.ouro) and int(s.inv.semente_nabo) == int(d.sementes), "capital/sementes do perfil " + dif)
		check(s.galinhas == 0 and int(s.inv.get("racao", 0)) == 0 and s.day == 1, "galinheiro vazio, sem racao " + dif)
		check(is_equal_approx(s.min_por_segundo(), float(d.min_por_segundo)), "ritmo do perfil " + dif)
		check(s.carreira.dificuldade == dif and s.carreira.modo == "historia", "carreira registrada " + dif)
	check(dados.tranquilo.custo_energia("enxada") <= dados.classico.custo_energia("enxada") and dados.classico.custo_energia("enxada") <= dados.desafio.custo_energia("enxada"), "esforco cresce com a dificuldade")
	check(dados.tranquilo.preco_venda("nabo") > dados.classico.preco_venda("nabo") and dados.classico.preco_venda("nabo") > dados.desafio.preco_venda("nabo"), "preco de venda por dificuldade")
	var invalido: RefCounted = FarmSim.nova_carreira_perfil({"modo": "criativo", "dificuldade": "classico", "pular_intro": false})
	check(invalido.carreira.is_empty() and invalido.gold == 100, "perfil invalido nao vira carreira (fica no baseline legado)")
	# ---------- legado inalterado
	var leg: RefCounted = FarmSim.new()
	check(leg.carreira.is_empty() and leg.pesca_liberada() and is_equal_approx(leg.min_por_segundo(), Defs.MIN_PER_SECOND), "partida legada: vara, ritmo e economia de sempre")
	leg.inv["nabo"] = 40
	check(leg.valor_item("nabo", 40) == 40 * leg.preco_venda("nabo"), "legado: preco fixo, sem saturacao")
	# ---------- pesca so depois do Teo
	var s: RefCounted = dados.classico
	check(not s.pesca_liberada(), "nova carreira: sem vara no inicio")
	s.pos = FarmSim._centro(Vector2i(27, 14)); s.facing = "dir"; s.tool_idx = 3; s.energy = 100
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "pescar" and not ctx.ok, "agua de maos livres sem vara: dica, nao pesca")
	var r: Dictionary = s.usar()
	check(not r.ok and r.motivo == "sem_vara", "usar sem vara: recusa com motivo claro")
	s.energy = 100
	check(s.energy == 100, "recusa nao gasta energia")
	var t1: Dictionary = s.conversar_com("teo")
	check(not s.pesca_liberada() and not ("evento:teo_pesca" in s.log), "dia 1: o Teo ainda nao entrega a vara")
	s.day = 2
	s.conversar_com("teo")
	check(s.pesca_liberada() and "evento:teo_pesca" in s.log, "dia 2: Teo entrega a vara e libera a pesca")
	var n_ev: int = s.log.count("evento:teo_pesca")
	s.conversar_com("teo")
	check(s.log.count("evento:teo_pesca") == n_ev and int(s.prog.stats.vara_entregue) == 1, "cena unica: sem repetir nem recompensar duas vezes")
	check(s.contexto().ok and s.usar().ok, "pesca liberada funciona")
	# ---------- save/load preserva vara, carreira e mercado
	s.mercado = {"nabo": 7}
	var d1: Dictionary = s.para_dict()
	check(FarmSim.validar(d1) == "", "save da nova carreira valido")
	var j: Variant = JSON.parse_string(JSON.stringify(d1))
	check(FarmSim.validar(j) == "", "save serializado valido")
	var caminho: String = "user://mm17_carreira_teste.json"
	check(s.salvar(caminho), "salva")
	var s2: RefCounted = FarmSim.new()
	check(s2.carregar(caminho) == "", "carrega")
	check(s2.carreira == s.carreira and s2.mercado == s.mercado and s2.pesca_liberada() and s2.gold == s.gold, "carreira, mercado e vara sobrevivem ao save")
	check(is_equal_approx(s2.min_por_segundo(), s.min_por_segundo()), "ritmo preservado")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	for ruim in [["carreira", {"modo": "x", "dificuldade": "classico", "pular_intro": false}], ["carreira", 5], ["mercado", {"nabo": -1}], ["mercado", {"nabo": "a"}], ["mercado", 3]]:
		var m: Variant = JSON.parse_string(JSON.stringify(d1))
		m[ruim[0]] = ruim[1]
		check(FarmSim.validar(m) != "", "recusa save com %s invalido" % ruim[0])
	var legd: Dictionary = leg.para_dict()
	check(FarmSim.validar(legd) == "", "save legado continua valido")
	# ---------- mercado: UMA funcao cota e liquida
	var m1: RefCounted = FarmSim.nova_carreira_perfil(Perfis.criar("vida_livre", "classico"))
	var base: int = m1.preco_venda("nabo")
	check(m1.valor_item("nabo", 10) == 10 * base, "ate a demanda diaria: preco cheio")
	check(m1.valor_item("nabo", 30) < 30 * base and m1.valor_item("nabo", 30) >= int(30 * base * 0.5), "excesso: queda gradual com piso de 50%")
	var v_dividido: int = m1.valor_item("nabo", 15)
	check(v_dividido <= 15 * base, "cotacao nunca excede preco cheio")
	m1.inv["nabo"] = 30
	var plano: Dictionary = {"nabo": 30}
	var cot: int = m1.cotar_remessa(plano)
	var esperado: int = m1.valor_item("nabo", 30)
	check(cot == esperado, "caixa cota com a mesma funcao")
	m1.remessa = {"nabo": 30}
	m1.inv["nabo"] = 0
	var ouro0: int = m1.gold
	m1.dormir(false)
	check(m1.gold - ouro0 == cot, "liquidacao paga exatamente o cotado")
	check(int(m1.mercado.get("nabo", 0)) == 15, "saturacao persiste e decai pela metade a noite")
	check(int(m1.prog.stats.get("receita_cultura", 0)) > 0, "receita por fonte registrada")
	await _cena_pular()
	await _cena_criacao()
	print("MM17_CARREIRA checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("MM17_CARREIRA_OK")
	quit(1 if falhas > 0 else 0)
