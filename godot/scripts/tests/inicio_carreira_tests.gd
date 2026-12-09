extends SceneTree
## MM16-E | Nova carreira (abertura "recuperacao"), compatibilidade de saves e comercio por oficio.
## godot --headless --path godot -s res://scripts/tests/inicio_carreira_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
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

func frente(s: Object, c: Vector2i, loc: String) -> void:
	s.loc = loc
	s.pos = FarmSim._centro(c)
	s.facing = "cima"

## Anda ate o centro da celula pelo mover() real (colisao, gatilhos). Falha se travar.
func andar_a(s: Object, c: Vector2i) -> bool:
	var alvo: Vector2 = FarmSim._centro(c)
	var loc0: String = s.loc
	for i in range(2400):
		var d: Vector2 = alvo - s.pos
		if d.length() < 1.5:
			return true
		if s.loc != loc0:
			return true          # atravessou um portal: o destino agora e noutro espaco
		s.mover(d / 3.5, 0.05)         # passo = 3,5 px a 70 px/s; sem ultrapassar o alvo
		if not (s.pos - alvo).is_finite():
			return false
	return false

func rodar() -> void:
	# ---- padrao intocado: FarmSim.new() e o baseline que saves e testes antigos assumem
	var b = FarmSim.new()
	check(b.inicio == "classico" and b.gold == 100 and b.galinhas == 2 and int(b.inv.racao) == 6 and int(b.inv.semente_nabo) == 12, "FarmSim.new() continua no baseline 100/12/6/2 galinhas")
	check(Defs.INICIOS.size() == 3 and Defs.INICIOS.has(Defs.INICIO_NOVA_CARREIRA), "perfis de abertura declarados e o padrao de nova carreira existe")
	# ---- nova carreira A
	var s = FarmSim.nova_carreira("recuperacao")
	check(s.inicio == "recuperacao" and s.gold == 250 and int(s.inv.semente_nabo) == 12 and int(s.inv.racao) == 0, "nova carreira A: 250 moedas, 12 sementes, sem racao")
	check(s.galinhas == 0 and s.aves.is_empty() and s.alimentadas == 0 and s.ovos_prontos == 0 and s.bando.aves.is_empty() if "aves" in s.bando else s.galinhas == 0, "galinheiro vazio: nenhuma ave, nenhum ovo")
	check(s.day == 1 and s.minute == float(Defs.DAY_START_MIN) and s.energy == Defs.ENERGY_MAX, "dia 1, 06h, energia cheia")
	var s_b = FarmSim.nova_carreira("recuperacao_folgada")
	check(s_b.gold == 300 and s_b.galinhas == 0, "alternativa B: 300 moedas sem aves")
	var s_x = FarmSim.new()
	check(not s_x.aplicar_inicio("inexistente") and s_x.gold == 100 and s_x.inicio == "classico", "perfil desconhecido recusado sem mutar")
	# ---- save: campo novo opcional, saves antigos continuam classicos com os recursos intactos
	var d: Dictionary = s.para_dict()
	check(d.inicio == "recuperacao" and FarmSim.validar(d) == "", "save da nova carreira valido e com o campo inicio")
	var r = FarmSim.new()
	var cam: String = "user://inicio_tmp.json"
	check(s.salvar(cam) and r.carregar(cam) == "" and r.inicio == "recuperacao" and r.gold == 250 and r.galinhas == 0, "salva/carrega A preservando abertura e recursos")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cam))
	var antigo: Dictionary = b.para_dict()
	b.gold = 777
	b.galinhas = 3
	antigo = b.para_dict()
	antigo.erase("inicio")
	var o = FarmSim.new()
	var f: FileAccess = FileAccess.open("user://inicio_antigo.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(antigo))
	f.close()
	check(o.carregar("user://inicio_antigo.json") == "" and o.inicio == "classico" and o.gold == 777 and o.galinhas == 3, "save sem o campo `inicio` (v9/v10 existentes) carrega como classico, sem tocar ouro/aves")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://inicio_antigo.json"))
	var ruim: Dictionary = s.para_dict()
	ruim["inicio"] = "futuro"
	check(FarmSim.validar(ruim) != "", "abertura desconhecida e recusada antes de mutar")
	# ---- galinheiro vazio nao quebra nada
	var v = FarmSim.nova_carreira("recuperacao")
	v.clima_forcado = "sol"
	for i in range(3):
		v.dormir(false)
	check(v.galinhas == 0 and v.ovos_prontos == 0 and v.gold == 250 and FarmSim.validar(v.para_dict()) == "", "tres noites sem aves: sem ovos, sem erro, save valido")
	var ativas: Array = v.prog.ativas(v)
	var ids: Array = []
	for a in ativas:
		ids.append(String(a.id))
	v.prog.missoes_ok = ["chegada", "lavrar", "plantar", "regar"]
	var texto: String = ""
	for a in v.prog.ativas(v):
		if String(a.id) == "galinheiro":
			texto = String(a.texto)
	check(texto.contains("vazio") and texto.contains("Lúcia"), "diario explica o galinheiro vazio e onde conseguir galinha")
	var c = FarmSim.new()
	c.prog.missoes_ok = ["chegada", "lavrar", "plantar", "regar"]
	var tc: String = ""
	for a in c.prog.ativas(c):
		if String(a.id) == "galinheiro":
			tc = String(a.texto)
	check(tc.contains("ovos") and not tc.contains("vazio"), "carreira classica mantem o texto original do galinheiro")
	# ---- comercio por oficio
	var m = FarmSim.nova_carreira("recuperacao")
	var cat: Array = []
	for e in m.catalogo_mercearia():
		cat.append(String(e.id))
	check(cat.has("semente_nabo") and cat.has("semente_milho") and cat.has("racao") and cat.has("galinha"), "mercearia vende sementes da estacao, racao e galinha (encomenda)")
	check(not cat.has("semente_tomate") and not cat.has("semente_abobora"), "primavera: tomate e abobora fora do estoque da mercearia")
	var obras: bool = false
	for id in cat:
		if id.begins_with("mel_") or id == "ampliacao":
			obras = true
	check(not obras, "mercearia nao vende obras da oficina")
	# Estoque sazonal de compra IMEDIATA acompanha a data de hoje.
	for dia_t in [1,28,29,56,57,84,85,112,113]:
		var fim = FarmSim.nova_carreira("recuperacao")
		fim.day = dia_t
		var estoque: Array = []
		for e in fim.catalogo_mercearia():
			estoque.append(String(e.id))
		for cu in Defs.CROPS:
			var dados: Dictionary = Defs.CROPS[cu]
			check(estoque.has(String(dados.semente_item)) == (fim.estacao() in dados.estacoes), "estoque da data atual dia=%d cultura=%s" % [dia_t,cu])
		check(estoque.has("racao") and estoque.has("galinha"),"insumos nao sazonais dia=%d" % dia_t)
	var virada = FarmSim.nova_carreira("recuperacao")
	virada.day = 28
	virada.minute = 600.0
	frente(virada,Vector2i(6,7),"mercearia")
	var pre: Dictionary = virada.para_dict()
	check(virada.comprar_servico("semente_tomate","mercearia").motivo=="fora_de_epoca" and virada.para_dict()==pre,"tomate de verao nao antecipado para ultimo dia de primavera")
	check(virada.comprar_servico("semente_nabo","mercearia").ok and virada.gold==160 and int(virada.inv.semente_nabo)==17,"nabo comprado no ultimo dia da primavera")
	virada.day = 56
	check(virada.semente_de_epoca("semente_milho") and not virada.semente_de_epoca("semente_abobora"),"ultimo dia de verao conserva estoque de verao")
	check(virada.previsao_plantio("milho").estado=="risco_estacao","estoque nao equivale a previsao de colheita segura")
	virada.day = 112
	check(not virada.semente_de_epoca("semente_nabo"),"ultimo dia de inverno nao antecipa sementes de primavera")
	frente(m, Vector2i(6, 7), "mercearia")
	m.minute = 600.0
	var base: Dictionary = m.para_dict()
	check(not m.comprar_servico("mel_casa", "mercearia").ok and m.para_dict() == base, "obra pela mercearia: recusada, sem mutar")
	check(m.comprar_servico("semente_tomate", "mercearia").motivo == "fora_de_epoca" and m.para_dict() == base, "semente fora de epoca recusada com motivo claro, sem mutar")
	var r1: Dictionary = m.comprar_servico("racao", "mercearia")
	check(r1.ok and m.gold == 226 and int(m.inv.racao) == 6 and int(m.entregas.get("racao", 0)) == 0, "racao e entregue no balcao (mochila na hora), sem fila para amanha")
	var r2: Dictionary = m.comprar_servico("semente_nabo", "mercearia")
	check(r2.ok and m.gold == 136 and int(m.inv.semente_nabo) == 17, "sementes entregues no balcao")
	var r3: Dictionary = m.comprar_servico("galinha", "mercearia")
	check(not r3.ok and r3.motivo == "sem_moedas" and m.gold == 136, "galinha custa 300: sem dinheiro, recusa sem cobrar")
	m.gold = 400
	var r4: Dictionary = m.comprar_servico("galinha", "mercearia")
	check(r4.ok and m.gold == 100 and int(m.entregas.get("galinha", 0)) == 1 and m.galinhas == 0, "galinha e encomenda: cobra uma vez, chega amanha")
	m.dormir(false)
	check(m.galinhas == 1 and int(m.entregas.get("galinha", 0)) == 0 and m.gold >= 100, "galinha chega na manha seguinte")
	check(m.para_dict().inicio == "recuperacao", "abertura persiste depois da compra")
	m.gold = 5000
	m.entregas["galinha"] = 0
	m.galinhas = 4
	frente(m, Vector2i(6, 7), "mercearia")
	m.minute = 600.0
	check(m.comprar_servico("galinha", "mercearia").motivo == "galinheiro_cheio" and m.gold == 5000, "abrigo cheio: encomenda recusada sem cobrar")
	var fe = FarmSim.nova_carreira("recuperacao")
	frente(fe, Vector2i(6, 7), "mercearia")
	fe.minute = 1260.0
	check(fe.comprar_servico("racao", "mercearia").motivo == "loja_fechada" and fe.gold == 250, "mercearia fechada: sem compra")
	fe.minute = 600.0
	fe.pos = FarmSim._centro(Vector2i(8, 10))
	check(fe.comprar_servico("racao", "mercearia").motivo == "longe_do_atendimento", "longe do balcao: sem compra")
	# estrada continua como fallback (obras/ferramentas ainda nao tem outro ponto de venda)
	var est = FarmSim.nova_carreira("recuperacao")
	est.gold = 1000
	check(est.comprar("mel_regador").ok or est.catalogo().size() > est.catalogo_mercearia().size(), "catalogo da estrada segue completo como fallback")
	# ---- primeiro dia SEM teletransporte: sai de casa, anda ate a mercearia, entra pelo portal, compra no balcao
	var j = FarmSim.nova_carreira("recuperacao")
	j.clima_forcado = "sol"
	j.minute = 600.0
	var mm = Moradores.new(j.lay)
	var merc: Dictionary = {}
	for ob in j.lay.objects:
		if String(ob.id) == "mercearia":
			merc = ob
	var porta := Vector2i(int(merc.x) + 5, int(merc.y) + 1)
	var rota: Array = mm._bfs(j.celula(), porta)
	check(not rota.is_empty(), "rota a pe do spawn ate a porta da mercearia")
	var chegou: bool = true
	var travou: String = ""
	var maior_salto: float = 0.0
	for cel in rota:
		var ant: Vector2 = j.pos
		if not andar_a(j, cel):
			chegou = false
			travou = "travou em %s indo a %s" % [str(j.celula()), str(cel)]
			break
		if j.loc == "mercearia":
			break
		maior_salto = maxf(maior_salto, (j.pos - ant).length())
	check(chegou and j.loc == "mercearia", "entrou na mercearia andando pelo portal (loc=%s %s)" % [j.loc, travou])
	check(maior_salto < 40.0, "nenhum salto de posicao na travessia (%.1f px)" % maior_salto)
	var ok_balcao: bool = andar_a(j, Vector2i(6, 7))
	j.facing = "cima"
	check(ok_balcao and j.contexto().tipo == "catalogo" and j.contexto().ok, "no balcao da mercearia o contexto abre o catalogo")
	var ouro0: int = j.gold
	check(j.comprar_servico("racao", "mercearia").ok and j.gold == ouro0 - 24 and int(j.inv.racao) == 6, "primeira compra fisica: racao na mochila na hora, 24 moedas")
	# a pe de volta e fora do horario, a loja nao atende
	j.minute = 1250.0
	check(not j.contexto().ok, "apos o fechamento o balcao nao atende")
	# ---- cena real: "Novo jogo" no menu inicia a abertura de recuperacao e a carta correspondente; "Continuar" nunca a altera
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	var caminho: String = "user://inicio_main_tmp.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	# primeira execucao (sem save): a carreira ja nasce com a abertura nova, antes da criacao de personagem
	var mn = Main.new()
	mn.save_path = caminho
	root.add_child(mn)
	mn.set_process(false)
	await process_frame
	check(mn.sim.inicio == Defs.INICIO_NOVA_CARREIRA and mn.sim.gold == 250 and mn.sim.galinhas == 0 and int(mn.sim.inv.semente_nabo) == 12 and int(mn.sim.inv.racao) == 0, "cena real, primeira execucao: abertura de recuperacao (250 moedas, 12 sementes, galinheiro vazio)")
	check(mn.world.sim == mn.sim and mn.hud.sim == mn.sim, "mundo e HUD usam a simulacao da nova carreira")
	check(mn.sim.para_dict().inicio == "recuperacao" and FarmSim.validar(mn.sim.para_dict()) == "", "save da cena real carrega o campo de abertura")
	mn.queue_free()
	await process_frame
	var velho = FarmSim.new()
	velho.gold = 777
	check(velho.salvar(caminho), "fixture de save classico existente")
	var m2 = Main.new()
	m2.save_path = caminho
	root.add_child(m2)
	m2.set_process(false)
	await process_frame
	check(m2._escolher_titulo(true) and m2.sim.inicio == "classico" and m2.sim.gold == 777 and m2.sim.galinhas == 2, "cena real: Continuar mantem save classico (777 moedas, 2 galinhas)")
	m2.queue_free()
	await process_frame
	var m3 = Main.new()
	m3.save_path = caminho
	root.add_child(m3)
	m3.set_process(false)
	await process_frame
	var antes_novo: String = FileAccess.get_file_as_string(caminho)
	check(m3._escolher_titulo(false) and m3.sim.inicio == "recuperacao" and m3.sim.gold == 250 and m3.world.sim == m3.sim, "cena real: Novo jogo no menu (com save existente) inicia a abertura de recuperacao")
	check(FileAccess.get_file_as_string(caminho) == antes_novo, "iniciar nova carreira nao apaga o save antigo antes de salvar a nova")
	m3.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	print("INICIO_CARREIRA checks=%d falhas=%d" % [checks, falhas])
	print("INICIO_CARREIRA_OK" if falhas == 0 else "INICIO_CARREIRA_FALHA")
	quit(1 if falhas > 0 else 0)
