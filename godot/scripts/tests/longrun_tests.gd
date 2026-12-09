extends SceneTree
## Partida longa (pente-fino): bots jogam anos inteiros pela simulacao pura. Verifica crescimento economico, ausencia de bloqueio de progressao
## (inverno sem cultura, sementes/racao/dinheiro), integridade do save a cada estacao, missoes alcancaveis e retomada identica apos salvar/carregar.
## godot --headless --path godot -s res://scripts/tests/longrun_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const DIRS := {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}
var falhas: int = 0
var checks: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

const Bot = preload("res://scripts/tests/bot_jogador.gd")

func _init() -> void:
	call_deferred("rodar")

func _sao(s: Object, rotulo: String) -> void:
	check(s.gold >= 0 and s.energy >= 0 and s.water >= 0 and s.water <= s.capacidade_agua(), rotulo + ": ouro/energia/agua nao negativos")
	for k in s.inv.keys():
		if int(s.inv[k]) < 0:
			check(false, "%s: inventario negativo em %s" % [rotulo, k])
	check(FarmSim.validar(s.para_dict()) == "", rotulo + ": save valido (%s)" % FarmSim.validar(s.para_dict()))

func rodar() -> void:
	var ANOS: int = 3
	var total: int = ANOS * 4 * Defs.DIAS_ESTACAO
	# ---- bot ativo (lavoura + pesca) e bot preguicoso (so galinhas): ambos jogam 3 anos
	var resultados: Dictionary = {}
	for nome in ["ativo", "preguicoso", "diversificado"]:
		var s = FarmSim.new()
		var bot = Bot.new(s, nome != "preguicoso", nome != "preguicoso")
		bot.diversificado = nome == "diversificado"
		check(bot.plots.size() >= 12 and not bot.agua.is_empty() and not bot.galinheiro.is_empty() and not bot.caixa.is_empty(), nome + ": layout tem canteiros, agua, galinheiro e caixa alcancaveis (%d canteiros)" % bot.plots.size())
		var ouro_estacao: Array = []
		var minimo: int = 99999
		var primavera_sem_saida: int = 0
		for d in range(total):
			if s.day % Defs.DIAS_ESTACAO == 1:
				ouro_estacao.append(s.gold)
				if s.estacao() == 0 and s.gold < 90 + 24 and int(s.inv.semente_nabo) <= 0 and bot.cultiva:
					primavera_sem_saida += 1
			bot.dia()
			minimo = mini(minimo, s.gold)
			if s.day % Defs.DIAS_ESTACAO == 0:
				_sao(s, "%s dia %d" % [nome, s.day])
		_sao(s, nome + " final")
		if bot.diversificado:
			for cultura in ["milho", "abobora"]:
				var colhidas: int = int(s.prog.stats.get("colheu_" + cultura, 0))
				check(colhidas > 0, "%s colhidas na partida longa: %d" % [cultura, colhidas])
		resultados[nome] = {"ouro": s.gold, "estacoes": ouro_estacao, "missoes": s.prog.missoes_ok.size(), "galinhas": s.galinhas, "minimo": minimo, "nivel_agri": s.nivel("agricultura"), "nivel_pesca": s.nivel("pesca"), "sem_saida": primavera_sem_saida, "dia": s.day, "melhorias": s.prog.melhorias.duplicate()}
		print("LONGRUN %s: dia %d ouro=%d missoes=%d galinhas=%d agri=%d pesca=%d melhorias=%s min=%d sem_saida=%d" % [nome, s.day, s.gold, s.prog.missoes_ok.size(), s.galinhas, s.nivel("agricultura"), s.nivel("pesca"), str(s.prog.melhorias), minimo, primavera_sem_saida])
		print("   ouro no inicio de cada estacao: ", ouro_estacao)
		print("   compras (id@dia): ", bot.compras)
		var faltam: Array = []
		for m in s.prog.MISSOES:
			if not s.prog.cumprida(String(m.id)):
				faltam.append(String(m.id))
		print("   missoes nao cumpridas pelo bot: ", faltam)
	var a: Dictionary = resultados.ativo
	var p: Dictionary = resultados.preguicoso
	check(a.dia == total + 1 and p.dia == total + 1, "passaram %d dias (3 anos)" % total)
	check(int(a.ouro) > 5 * int(p.ouro) or int(a.ouro) > 3000, "quem joga a fazenda cresce muito mais que quem so cuida das galinhas")
	check(int(a.sem_saida) == 0 and int(p.sem_saida) == 0, "nunca fica sem como recomecar na primavera")
	check(int(a.estacoes[a.estacoes.size() - 1]) > int(a.estacoes[4]) and int(a.estacoes[4]) > int(a.estacoes[0]), "economia do bot ativo cresce de ano para ano")
	check(int(p.ouro) >= 0 and int(p.minimo) >= 0, "bot preguicoso nunca quebra")
	check(int(a.melhorias.get("casa", 0)) >= 2, "bot ativo reforma a casa (sumidouro de ouro de longo prazo em uso): " + str(a.melhorias))
	check(int(p.melhorias.get("casa", 0)) <= 1 and int(a.melhorias.get("casa", 0)) > int(p.melhorias.get("casa", 0)), "reformas dependem de pericia: o preguicoso nao chega ao topo")
	check(int(a.missoes) >= 12, "o bot ativo cumpre a maior parte das missoes sem seguir o roteiro (%d)" % int(a.missoes))
	# ---- salvar/carregar no meio da partida e continuar: o futuro e identico
	var s1 = FarmSim.new()
	var b1 = Bot.new(s1, true, true)
	for d in range(100):
		b1.dia()
	var caminho: String = "user://longrun_tmp.json"
	check(s1.salvar(caminho), "salva no dia 100")
	var s2 = FarmSim.new()
	check(s2.carregar(caminho) == "", "carrega o dia 100")
	var b2 = Bot.new(s2, true, true)
	for d in range(60):
		b1.dia()
		b2.dia()
	check(s1.gold == s2.gold and s1.day == s2.day and s1.inv == s2.inv and s1.prog.missoes_ok == s2.prog.missoes_ok, "apos recarregar, 60 dias depois ouro/inventario/missoes sao identicos (%d x %d)" % [s1.gold, s2.gold])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	print("LONGRUN checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("LONGRUN_OK")
	quit(1 if falhas > 0 else 0)
