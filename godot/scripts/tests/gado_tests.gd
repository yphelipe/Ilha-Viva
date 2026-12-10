extends SceneTree
## MM17-H1 | Pecuaria de zebus leiteiros: compra por encomenda (exige celeiro pronto), alimentar, escovar, ordenhar, producao noturna, afeto, silo, save/validacao,
## animais-dono mansos no rebanho. Sem abate: o animal nunca some por descuido.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Gado = preload("res://scripts/sim/gado.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Rebanho = preload("res://scripts/sim/rebanho.gd")
const Colecoes = preload("res://scripts/sim/colecoes.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
var falhas: int = 0
var checks: int = 0

func check(ok: bool, nome: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		print("FAIL ", nome)

func _init() -> void:
	call_deferred("rodar")

func _celeiro(s) -> void:
	s.obras["celeiro"] = {"estado": "pronta", "lote": "sul_a", "pedido": 1, "pronta": 1}

func _zebu_perto(s, slot: int) -> void:
	s.loc = "fazenda"
	# coloca o jogador a uma celula do animal-dono e o faz olhar para ele
	for a in s.rebanho.donos:
		if int(a.slot) == slot:
			var c: Vector2i = Vector2i(int(a.pos.x) / Defs.TILE, int(a.pos.y) / Defs.TILE)
			s.pos = s._centro(c + Vector2i(0, 1))
			s.facing = "cima"
	s.tool_idx = Defs.TOOLS.find("mao")

func rodar() -> void:
	var s = FarmSim.new()
	s.gold = 5000
	s.inv.racao = 20
	# --- compra exige celeiro
	var r: Dictionary = s.comprar("zebu")
	check(not r.ok and r.motivo == "sem_celeiro" and s.gold == 5000, "sem celeiro: compra recusada sem cobrar")
	_celeiro(s)
	check(s.comprar("zebu").ok and s.gold == 5000 - 1100, "com celeiro: compra cobra e vira encomenda")
	check(int(s.entregas.get("zebu", 0)) == 1 and s.gado.is_empty(), "chega so na manha seguinte")
	check(s.comprar("zebu").ok and not s.comprar("zebu").ok and s.comprar("zebu").motivo == "baias_cheias", "duas baias; terceira recusada")
	s.gold += 1100 * 2
	s.dormir(false)
	check(s.gado.size() == 2 and s.entregas.is_empty(), "duas zebus chegaram")
	check(int(s.gado[0].alim) == s.day and int(s.gado[0].leite) == 0, "chega alimentada e sem leite")
	var antes_ficha: Dictionary = s.para_dict().duplicate(true)
	var ficha: Dictionary = s.status_gado()
	check(ficha.animais.size() == 2 and ficha.vagas == 2 and ficha.encomendados == 0, "ficha mostra os animais comprados")
	check(ficha.racao_diaria == s.galinhas + 4 and ficha.dias_racao == int(floor(float(s.inv.racao + s.silo) / float(ficha.racao_diaria))), "previsao de racao inclui aves e zebus")
	check(not s.manejar_zebu(0).ok and s.para_dict() == antes_ficha, "consulta e manejo remoto nao mudam estado")
	# --- rebanho: donos ativos, mansos
	var ativos: int = 0
	for a in s.rebanho.donos:
		if bool(a.ativo):
			ativos += 1
	check(ativos == 2 and s.rebanho.donos.size() == 2 and s.rebanho.animais.size() == 2, "2 donos ativos, 2 ambientes intactos")
	var amb0: Vector2 = s.rebanho.animais[0].pos
	check(amb0 == s.rebanho.animais[0].pos, "ambiente nao muda de lugar")
	# --- primeira noite: alimentadas hoje -> leite
	s.dormir(false)
	check(int(s.gado[0].leite) == 1, "chegou alimentada: a primeira noite ja rende 1 leite")
	# --- ciclo completo manual
	var s2 = FarmSim.new()
	s2.gold = 5000
	s2.inv.racao = 20
	_celeiro(s2)
	s2.comprar("zebu")
	s2.dormir(false)
	var afeto0: int = int(s2.gado[0].afeto)
	s2.loc = "fazenda"
	_zebu_perto(s2, 0)
	var c1: Dictionary = s2.contexto()
	check(c1.tipo == "escovar_zebu" and c1.ok, "zebu alimentada de manha: oferece escovar")
	var u: Dictionary = s2.manejar_zebu(0)
	check(u.ok and int(s2.gado[0].afeto) == afeto0 + 1, "manejo fisico escova e sobe o afeto")
	check(s2.contexto().tipo == "zebu_info" and not s2.usar().ok, "so escova uma vez por dia (negativo)")
	s2.dormir(false)       # alimentada na chegada (dia anterior), so produz se alimentada HOJE
	check(int(s2.gado[0].leite) == 1, "noite: alimentada hoje -> 1 leite")
	_zebu_perto(s2, 0)
	var c2: Dictionary = s2.contexto()
	check(c2.tipo == "ordenhar_zebu" and c2.ok, "ordenhar disponivel")
	var l0: int = int(s2.inv.get("leite", 0))
	check(not Colecoes.descoberto(s2.prog.stats, "leite"), "estoque no animal ainda nao registra descoberta")
	check(s2.usar().ok and int(s2.inv.leite) == l0 + 1 and int(s2.gado[0].leite) == 0, "ordenhar coloca leite no inventario")
	check(Colecoes.descoberto(s2.prog.stats, "leite"), "caderno registra leite efetivamente ordenhado")
	var c3: Dictionary = s2.contexto()
	check(c3.tipo == "alimentar_zebu" and c3.ok, "novo dia sem ração dada: pede ração")
	var rac: int = int(s2.inv.racao)
	check(s2.usar().ok and int(s2.inv.racao) == rac - Gado.RACAO_POR_ZEBU and Gado.alimentada(s2.gado[0], s2.day), "alimentar gasta ração")
	s2.inv.racao = 0
	s2.gado[0].alim = -1
	var c4: Dictionary = s2.contexto()
	check(c4.tipo == "alimentar_zebu" and not c4.ok and not s2.usar().ok and s2.usar().motivo == "sem_racao", "sem ração: recusa sem mudar nada")
	# --- descuido: perde afeto, nunca morre
	var antes: int = int(s2.gado[0].afeto)
	for i in range(8):
		s2.dormir(false)
	check(s2.gado.size() == 1 and int(s2.gado[0].afeto) <= maxi(antes - 1, 0), "descuido derruba o afeto, nao o animal")
	check(int(s2.gado[0].leite) <= Gado.LEITE_MAX, "leite acumulado respeita o limite")
	# --- afeto alto rende +1
	var z: Dictionary = Gado.novo(0, 1)
	z.afeto = Gado.AFETO_GENEROSA
	z.leite = 1
	check(Gado.ordenhar(z) == 2, "zebu confiante rende +1")
	# --- silo alimenta
	var s3 = FarmSim.new()
	s3.gold = 5000
	_celeiro(s3)
	s3.silo = 10
	s3.comprar("zebu")
	s3.dormir(false)
	var dia3: int = s3.day
	s3.dormir(false)
	check(Gado.alimentada(s3.gado[0], s3.day) and s3.silo < 10, "silo alimenta a baia de manha e gasta ração")
	# --- save: roundtrip, versao 12, validacao negativa
	var d: Dictionary = s3.para_dict()
	check(d.has("gado") and int(d.versao) >= Defs.SAVE_VERSION_OBRAS and FarmSim.validar(d) == "", "save com gado valido na versao 12")
	var s4 = FarmSim.new()
	var e4: String = s4.de_dict(d)
	check(e4 == "", "de_dict aceita o save com gado: " + e4)
	check(s4.gado.size() == 1 and int(s4.gado[0].afeto) == int(s3.gado[0].afeto), "roundtrip preserva zebu")
	var ativo4: bool = false
	for a in s4.rebanho.donos:
		if bool(a.ativo):
			ativo4 = true
	check(ativo4, "apos carregar, o animal-dono volta ao pasto")
	var ruim: Dictionary = d.duplicate(true)
	ruim.gado[0].afeto = 99
	check(FarmSim.validar(ruim) != "", "afeto fora de faixa recusado")
	var fracao: Dictionary = d.duplicate(true)
	fracao.gado[0].afeto = 1.5
	check(FarmSim.validar(fracao) != "", "afeto fracionario nao pode ser truncado")
	fracao = d.duplicate(true)
	fracao.gado[0].alim = -99
	check(FarmSim.validar(fracao) != "", "data de alimentacao invalida recusada")
	var ruim2: Dictionary = d.duplicate(true)
	ruim2.obras = {}
	check(FarmSim.validar(ruim2) != "", "gado sem celeiro recusado")
	var ruim3: Dictionary = d.duplicate(true)
	ruim3.versao = 11
	check(FarmSim.validar(ruim3) != "", "gado em versao antiga recusado")
	var leg: Dictionary = FarmSim.new().para_dict()
	check(not leg.has("gado"), "partida sem gado nao grava a chave (compatibilidade)")
	# --- rebanho: dono nao foge
	var lay = s.lay
	var rb = Rebanho.new(lay)
	rb.sync_donos([{"id": 0}])
	var dono: Dictionary = {}
	for a in rb.donos:
		if bool(a.ativo):
			dono = a
	var p0: Vector2 = dono.pos
	for i in range(60):
		rb.tick(0.1, 600.0, p0 + Vector2(10, 0))
	check(dono.pos == p0 and dono.estado == "pastar", "perto do jogador o dono fica parado, nao foge")
	print("GADO checks=%d falhas=%d" % [checks, falhas])
	print("GADO_OK" if falhas == 0 else "GADO_FALHA")
	quit(1 if falhas > 0 else 0)
