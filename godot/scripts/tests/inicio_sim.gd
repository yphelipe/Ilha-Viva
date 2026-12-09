extends SceneTree
## MM16-E | Simulacao comparativa de aberturas de carreira (perfil x estrategia) pela simulacao pura, 3 anos.
## godot --headless --path godot -s res://scripts/tests/inicio_sim.gd -- --perfil=recuperacao --estrategia=mista [--dias=336]
## Saida: uma linha "INICIO_SIM {json}" com marcos (dia 7, 28, 112, 336), primeira venda/colheita/animal/reforma, minimo de ouro, energia e estoque.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Bot = preload("res://scripts/tests/bot_jogador.gd")
const ESTRATEGIAS := {
	"novato6": {"pesca": false, "cultiva": true, "canteiros": 6, "reserva": 300},
	"novato12": {"pesca": false, "cultiva": true, "canteiros": 12, "reserva": 300},
	"agricultor": {"pesca": false, "cultiva": true, "canteiros": 24, "reserva": 300},
	"pescador": {"pesca": true, "cultiva": false, "canteiros": 0, "reserva": 300},
	"mista": {"pesca": true, "cultiva": true, "canteiros": 24, "reserva": 300},
}

func _init() -> void:
	call_deferred("rodar")

func _arg(nome: String, padrao: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + nome + "="):
			return a.substr(nome.length() + 3)
	return padrao

var m_acerto: float = 1.0

func rodar() -> void:
	var perfil: String = _arg("perfil", "classico")
	var estr: String = _arg("estrategia", "mista")
	var dias: int = int(_arg("dias", "336"))
	var cenario: String = _arg("cenario", "")          # "tardio": so comeca a plantar no dia 3 | "perde_colheita": toda a lavoura some no dia 7 (chuva de granizo, descuido)
	var e: Dictionary = ESTRATEGIAS[estr]
	var acerto: float = float(_arg("acerto", "1.0"))
	var s
	if ":" in perfil:                                      # MM17: "modo:dificuldade" = carreira por perfil (mercado com saturacao, pesca pelo Teo)
		var pp: PackedStringArray = perfil.split(":")
		s = FarmSim.nova_carreira_configurada(Perfis.criar(pp[0], pp[1]))
	else:
		s = FarmSim.nova_carreira(perfil)
	var bot = Bot.new(s, bool(e.pesca), bool(e.cultiva), int(e.canteiros), int(e.reserva))
	bot.acerto = acerto
	m_acerto = acerto
	var m: Dictionary = {"perfil": perfil, "estrategia": estr, "ouro": {}, "dia_primeira_venda": -1, "dia_primeira_colheita": -1, "dia_primeiro_animal": -1,
		"dia_primeira_reforma": -1, "dia_primeira_galinha_comprada": -1, "minimo_ouro": 999999, "dias_ouro_abaixo_30": 0, "dia_ouro_zero_sem_sementes": -1}
	if s.galinhas > 0:
		m.dia_primeiro_animal = 1
	var trilha: Array = []
	var cultiva_final: bool = bool(e.cultiva)
	for i in range(dias):
		var d0: int = s.day
		if cenario == "tardio":
			bot.cultiva = cultiva_final and s.day >= 3
		if cenario == "perde_colheita" and s.day == 7:
			for c in s.soil.keys():
				var cel: Dictionary = s.soil[c]
				cel.cultura = ""
				cel.idade = 0
				s.soil[c] = cel
		bot.dia()
		if trilha.size() < 28:
			trilha.append(s.gold)
		var d: int = s.day
		if int(s.prog.stats.get("ouro_vendido", 0)) > 0 and m.dia_primeira_venda < 0:
			m.dia_primeira_venda = d
		if int(s.prog.stats.get("colher", 0)) > 0 and m.dia_primeira_colheita < 0:
			m.dia_primeira_colheita = d0
		if s.galinhas > 0 and m.dia_primeiro_animal < 0:
			m.dia_primeiro_animal = d
		if m.dia_primeira_reforma < 0:
			for k in s.prog.melhorias.keys():
				if int(s.prog.melhorias[k]) > 0:
					m.dia_primeira_reforma = d
		m.minimo_ouro = mini(int(m.minimo_ouro), s.gold)
		if s.gold < 30:
			m.dias_ouro_abaixo_30 += 1
		if s.gold < 30 and int(s.inv.semente_nabo) + int(s.entregas.get("semente_nabo", 0)) == 0 and bool(e.cultiva) and m.dia_ouro_zero_sem_sementes < 0 and s.estacao() != 3:
			m.dia_ouro_zero_sem_sementes = d
		if d in [8, 29, 113, 337, 225]:
			m.ouro[str(d - 1)] = s.gold
	m.trilha28 = trilha
	m.cenario = cenario
	m.ouro_final = s.gold
	m.dia_final = s.day
	m.galinhas = s.galinhas
	m.nivel_agri = s.nivel("agricultura")
	m.nivel_pesca = s.nivel("pesca")
	m.missoes = s.prog.missoes_ok.size()
	m.melhorias = s.prog.melhorias.duplicate()
	m.colhidas = int(s.prog.stats.get("colher", 0))
	m.ouro_vendido = int(s.prog.stats.get("ouro_vendido", 0))
	m.acerto = m_acerto
	m.receita = {}
	for k in s.prog.stats.keys():
		if String(k).begins_with("receita_") or String(k).begins_with("gasto_"):
			m.receita[k] = int(s.prog.stats[k])
	m.pescas = int(s.prog.stats.get("pescar", 0))
	m.save_valido = FarmSim.validar(s.para_dict()) == ""
	print("INICIO_SIM " + JSON.stringify(m))
	quit(0)
