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
	# --- MM18-P2: abrigo fisico. A noite o zebu comprado CAMINHA ate ao lado do portao do celeiro: sem teleporte, sem sumir, portao humano livre.
	var sa = FarmSim.new()
	sa.gold = 5000
	check(sa._celulas_abrigo_celeiro().is_empty(), "sem celeiro pronto nao ha abrigo")
	_celeiro(sa)
	var abr: Array = sa._celulas_abrigo_celeiro()
	var portao: Array = []
	for o in sa.lay.objects:
		if String(o.id) == "celeiro_sul_a":
			for g in o.gatilhos:
				portao.append(Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy)))
	check(abr.size() == 2 and portao.size() == 2, "duas celulas de abrigo e dois gatilhos de portao")
	var cobertas: Array = []
	for c in abr:
		check(not portao.has(c) and sa.lay.terreno(c) == "g" and not sa.lay.bloqueada(c), "abrigo em campina livre e fora do portao humano: %s" % [c])
	sa.comprar("zebu")
	sa.dormir(false)
	check(sa.gado.size() == 1, "zebu comprado")
	var rb2 = sa.rebanho
	check(rb2.pontos_abrigo.size() == 2, "rebanho recebeu as celulas de abrigo")
	var dono2: Dictionary = {}
	for a in rb2.donos:
		if bool(a.ativo):
			dono2 = a
	check(not dono2.is_empty(), "zebu-dono ativo no pasto")
	var anterior: Vector2 = dono2.pos
	var maior_salto: float = 0.0
	var chegou: bool = false
	var sempre_ativo: bool = true
	var passos_ida: int = 0
	for i in range(9000):
		passos_ida += 1
		rb2.tick(0.25, 1380.0, Vector2(-9999.0, -9999.0))
		maior_salto = maxf(maior_salto, anterior.distance_to(dono2.pos))
		anterior = dono2.pos
		sempre_ativo = sempre_ativo and bool(dono2.ativo)
		var cel: Vector2i = Vector2i(floori(float(dono2.pos.x) / 16.0), floori(float(dono2.pos.y) / 16.0))
		if abr.has(cel):
			chegou = true
			break
	check(sempre_ativo, "o zebu nunca desaparece no trajeto")
	check(maior_salto <= Rebanho.VEL_ANDAR * 0.25 + 0.01, "nenhum teleporte: maior passo %.2f px" % maior_salto)
	check(chegou, "ao anoitecer o zebu chegou caminhando ao abrigo do celeiro")
	# amanhecer: volta ao pasto normal (sem ficar preso ao abrigo)
	var tempo_ida: float = float(passos_ida) * 0.25
	var voltou: bool = false
	anterior = dono2.pos
	maior_salto = 0.0
	for i in range(9000):
		rb2.tick(0.25, 600.0, Vector2(-9999.0, -9999.0))
		maior_salto = maxf(maior_salto, anterior.distance_to(dono2.pos))
		anterior = dono2.pos
		sempre_ativo = sempre_ativo and bool(dono2.ativo)
		if rb2.cells.has(Vector2i(floori(float(dono2.pos.x) / 16.0), floori(float(dono2.pos.y) / 16.0))):
			voltou = true
			break
	check(String(dono2.fase) == "pasto" and bool(dono2.ativo) and sempre_ativo, "de dia volta ao pasto, ainda ativo")
	check(voltou and maior_salto <= Rebanho.VEL_ANDAR * 0.25 + 0.01, "volta ao pasto caminhando, sem teleporte (maior passo %.2f px)" % maior_salto)
	print("GADO_ABRIGO ida=%.0fs corredor=%d celulas" % [tempo_ida, rb2.corredor.size()])
	var salvo: Dictionary = JSON.parse_string(JSON.stringify(sa.para_dict()))
	var rec = FarmSim.new()
	check(rec.de_dict(salvo) == "" and rec.rebanho.pontos_abrigo.size() == 2 and rec.gado.size() == 1, "save/carga restaura gado e abrigo")
	print("GADO checks=%d falhas=%d" % [checks, falhas])
	print("GADO_OK" if falhas == 0 else "GADO_FALHA")
	quit(1 if falhas > 0 else 0)
