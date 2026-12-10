extends RefCounted
## Jogador automatico compartilhado (longrun_tests, inicio_sim): joga pela simulacao pura, sem teleporte de estado alem de posicionar o pe.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const DIRS := {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}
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
var reserva: int = 300         # ouro que o bot mantem antes de investir (galinha, reformas)
var max_plots: int = 24
var acerto: float = 1.0        # chance de acertar a janela da pesca (1,0 = teto perfeito; 0,5-0,9 = jogador comum)
var _rng := RandomNumberGenerator.new()
var _viu_teo: bool = false

func _init(sim: Object, pescar: bool, cultivar: bool, limite_canteiros: int = 24, reserva_ouro: int = 300) -> void:
	s = sim
	max_plots = limite_canteiros
	reserva = reserva_ouro
	pesca = pescar
	cultiva = cultivar
	_rng.seed = 17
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
				if t == "f" and lay.objeto_em(c) == "" and plots.size() < max_plots and x >= 9 and x <= 14 and not _tem(c):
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

# Hooks opt-in: baseline histórico continua exatamente com a política anterior.
func _planejar_obras() -> void:
	pass

func _investimento_permitido(_item: Dictionary) -> bool:
	return true

func _operar_obras() -> void:
	pass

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
	_planejar_obras()
	# investimentos (o que um jogador razoavel faria): melhorias de ferramenta, galinhas, ampliacao do galinheiro
	for item in s.catalogo():
		var id: String = String(item.id)
		if id.begins_with("semente_") or id == "racao" or id == "madeira" or id == "pedra" or (id == "mel_irrigacao" and not cultiva):    # H1: materiais de obra nao sao compra cega do bot
			continue
		if _investimento_permitido(item) and s.gold >= int(item.preco) + reserva:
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
	_operar_obras()
	# carreira nova: a vara vem do Teo (a partir do dia 2); a ida ao povoado custa ~2 h de jogo
	if pesca and not s.pesca_liberada() and s.day >= 2:
		gasto += 120.0
		s.conversar_com("teo")
	# pesca com energia restante (acerta a janela com a probabilidade `acerto`; 1,0 = teto de quem joga atento)
	if pesca and s.pesca_liberada():
		ir(agua[0], agua[1], "mao")
		var n: int = 0
		while gasto + 65.0 < ORCAMENTO and s.contexto().ok and s.contexto().tipo == "pescar":
			if not fazer():
				break
			gasto += 57.0
			s.pescar_resolver(acerto >= 1.0 or _rng.randf() < acerto)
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

