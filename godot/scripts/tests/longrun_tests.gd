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

class Bot:
	var s: Object
	var plots: Array = []
	var agua: Array = []         # [stand, facing]
	var galinheiro: Array = []
	var caixa: Array = []
	var pesca: bool = true
	var cultiva: bool = true
	var diversificado: bool = false
	var compras: Array = []
	var gasto: float = 0.0        # minutos de jogo gastos hoje (acao ~5 min = 1 s; andar ~1,2 min por tile; lancar a linha ~65 min); o dia tem 1200
	var _ultimo: Vector2i = Vector2i(-1, -1)
	const ORCAMENTO: float = 1100.0

	func _init(sim: Object, pescar: bool, cultivar: bool) -> void:
		s = sim
		pesca = pescar
		cultiva = cultivar
		var lay: Object = s.lay
		for y in range(lay.h):
			for x in range(lay.w):
				var c := Vector2i(x, y)
				var t: String = lay.terreno(c)
				var g: String = String(lay.gatilho(c).get("tipo", ""))
				for d in DIRS.keys():
					var stand: Vector2i = c - DIRS[d]
					if not lay.dentro(stand) or lay.terreno(stand) == "w" or lay.bloqueada(stand):
						continue
					if t == "w" and agua.is_empty():
						agua = [stand, d]
					if g == "galinheiro" and galinheiro.is_empty():
						galinheiro = [stand, d]
					if g == "remessa" and caixa.is_empty():
						caixa = [stand, d]
					if t == "f" and lay.objeto_em(c) == "" and plots.size() < 24 and x >= 9 and x <= 14 and not _tem(c):
						plots.append([stand, d, c])
						break

	func _tem(c: Vector2i) -> bool:
		for p in plots:
			if p[2] == c:
				return true
		return false

	func ir(stand: Vector2i, d: String, ferramenta: String) -> void:
		if stand != _ultimo:
			var dist: float = 30.0 if _ultimo.x < 0 else maxf(2.0, 1.2 * float(absi(stand.x - _ultimo.x) + absi(stand.y - _ultimo.y)))
			gasto += dist
			_ultimo = stand
		s.pos = FarmSim._centro(stand)
		s.facing = d
		s.tool_idx = Defs.TOOLS.find(ferramenta)

	func fazer() -> bool:
		if gasto > ORCAMENTO:
			return false
		gasto += 5.0
		var r: Dictionary = s.usar()
		return bool(r.ok)

	func dia() -> void:
		gasto = 0.0
		_ultimo = Vector2i(-1, -1)
		if not s.prog.cumprida("chegada"):
			s._ev("entrou_casa")
		var est: int = s.estacao()
		# compras (pagas na hora, entregues amanha)
		var cultura_dia: String = ("abobora" if est == 2 else "milho") if diversificado else ("tomate" if (est == 1 or est == 2) else "nabo")
		var pode_plantar: bool = not diversificado or s.previsao_plantio(cultura_dia).estado == "seguro"
		if diversificado and cultiva and est != 3 and s.previsao_plantio(cultura_dia, s.day + 1).estado == "seguro":
			var sid: String = String(Defs.CROPS[cultura_dia].semente_item)
			var preco: int = 5 * int(Defs.CROPS[cultura_dia].semente)
			var faltam: int = plots.size() - int(s.inv.get(sid, 0)) - int(s.entregas.get(sid, 0))
			while faltam > 0 and s.gold >= preco + 24:
				if not s.comprar(sid).ok:
					break
				faltam -= 5
		if not diversificado and cultiva and est != 3:
			var falta: int = plots.size() - int(s.inv.semente_nabo) - int(s.entregas.get("semente_nabo", 0))
			while falta > 0 and s.gold >= 90 + 24:
				s.comprar("semente_nabo")
				falta -= 5
		if not diversificado and cultiva and (est == 1 or est == 2):         # verao/outono: tomate (mais lucrativo; um jogador razoavel troca)
			var tom: int = int(s.inv.get("semente_tomate", 0)) + int(s.entregas.get("semente_tomate", 0))
			while tom < plots.size() and s.gold >= 190 + 300:
				s.comprar("semente_tomate")
				tom += 5
		# investimentos (o que um jogador razoavel faria): melhorias de ferramenta, galinhas, ampliacao do galinheiro
		for item in s.catalogo():
			var id: String = String(item.id)
			if id.begins_with("semente_") or id == "racao" or (id == "mel_irrigacao" and not cultiva):
				continue
			if s.gold >= int(item.preco) + 300:
				var r: Dictionary = s.comprar(id)
				if bool(r.ok) and not compras.has(id + "@" + str(s.day)):
					compras.append(id + "@" + str(s.day))
		if int(s.inv.racao) + int(s.entregas.get("racao", 0)) < (s.galinhas + 2) * 2 and s.gold >= 24:
			s.comprar("racao")
		# galinheiro: ovos e racao
		ir(galinheiro[0], galinheiro[1], "mao")
		for i in range(6):
			if not fazer():
				break
		# Rede localizada: configura uma vez, abastece quando a reserva cai.
		if cultiva and s.prog.nivel_mel("irrigacao") > 0 and est != 3 and not plots.is_empty():
			var ri: Dictionary = s.status_irrigacao()
			if int(ri.centro[0]) < 0:
				var meio: Array = plots[plots.size() / 2]
				ir(meio[0], meio[1], "regador")
				s.definir_area_irrigacao()
			if int(ri.agua) <= int(ri.limite) and s.energy >= int(ri.custo_energia):
				ir(agua[0], agua[1], "regador")
				if s.abastecer_irrigacao().ok:
					gasto += 5.0
		# lavoura
		s.semente_sel = cultura_dia
		if cultiva and est != 3:
			for p in plots:
				ir(p[0], p[1], "mao")
				fazer()                                 # colhe (se madura)
			for p in plots:
				ir(p[0], p[1], "enxada")
				fazer()
				if pode_plantar and (not diversificado or int(s.inv.get(Defs.CROPS[cultura_dia].semente_item, 0)) > 0):
					ir(p[0], p[1], "sementes")
					fazer()
				ir(p[0], p[1], "regador")
				if int(s.water) <= 0:
					ir(agua[0], agua[1], "regador")
					fazer()
					ir(p[0], p[1], "regador")
				fazer()
		elif cultiva:
			for p in plots:                              # inverno: ainda colhe o que sobrou
				ir(p[0], p[1], "mao")
				fazer()
		# pesca com energia restante (sempre acerta a janela: tecto do que um jogador atento faz)
		if pesca:
			ir(agua[0], agua[1], "mao")
			var n: int = 0
			while gasto + 65.0 < ORCAMENTO and s.contexto().ok and s.contexto().tipo == "pescar":
				if not fazer():
					break
				gasto += 57.0
				s.pescar_resolver(true)
				n += 1
		# vende tudo (menos 1 ovo para chocar nao e preciso aqui)
		ir(caixa[0], caixa[1], "mao")
		var plano: Dictionary = {}
		for k in s.remessa_disponiveis():
			if k == "semente_nabo" or k == "racao":
				continue
			plano[k] = int(s.remessa_disponiveis()[k])
		s.configurar_remessa(plano)
		s.dormir(false)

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
