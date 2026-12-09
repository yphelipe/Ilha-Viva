extends SceneTree
## Testes da simulação (positivos e negativos). godot --headless --path godot -s res://scripts/tests/sim_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
var falhas: Array = []

func check(c: bool, m: String) -> void:
	if not c:
		falhas.append(m)
		push_error("FALHA: " + m)

func _por(s: Object, cell: Vector2i, facing: String) -> void:
	# posiciona o jogador na célula "cell" olhando para "facing" (alvo = cell + dir)
	s.pos = FarmSim._centro(cell)
	s.facing = facing

func _init() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"                                 # o ciclo agricola basico e testado sem chuva; o clima tem bateria propria abaixo
	var plot := Vector2i(8, 13)
	# ---------- estado inicial
	check(s.day == 1 and s.energy == 100 and s.water == Defs.CAN_CAPACITY and s.inv.semente_nabo == 12, "estado inicial")
	check(s.loc == "fazenda" and not s.bloqueada(s.celula()), "jogador nasce em célula livre")
	# ---------- negativos antes de qualquer preparo
	_por(s, Vector2i(8, 12), "baixo")                       # alvo (8,13) = canteiro
	s.tool_idx = 1                                          # regador em solo não lavrado
	check(not s.usar().ok and s.soil.is_empty(), "regar solo nao lavrado: falha sem mudar estado")
	s.tool_idx = 2
	var r: Dictionary = s.usar()
	check(not r.ok and s.inv.semente_nabo == 12, "plantar sem lavrar: falha, semente preservada")
	s.tool_idx = 3
	check(not s.usar().ok, "colher onde nao ha cultura: falha")
	# enxada fora do canteiro (grama / caminho / água)
	s.tool_idx = 0
	_por(s, Vector2i(8, 9), "baixo")                        # alvo (8,10) = caminho
	check(not s.usar().ok and s.soil.is_empty(), "lavrar caminho: falha")
	_por(s, Vector2i(2, 12), "baixo")                       # grama
	check(not s.usar().ok and s.soil.is_empty(), "lavrar grama: falha")
	# ---------- fluxo completo
	_por(s, Vector2i(8, 12), "baixo")
	check(s.contexto().tipo == "lavrar", "contexto: lavrar")
	check(s.usar().ok and s.soil[plot].lavrado and s.energy == 96, "lavrar consome 4 de energia e lavra")
	check(not s.usar().ok, "lavrar duas vezes a mesma célula: falha")
	s.tool_idx = 2
	check(s.usar().ok and s.soil[plot].cultura == "nabo" and s.inv.semente_nabo == 11, "plantar: cultura criada e semente consumida")
	check(not s.usar().ok, "plantar onde ja ha cultura: falha")
	s.tool_idx = 1
	check(s.usar().ok and s.soil[plot].molhado and s.water == Defs.CAN_CAPACITY - 1, "regar consome 1 de agua")
	check(not s.usar().ok, "regar duas vezes: falha")
	s.tool_idx = 3
	check(not s.usar().ok and s.contexto().rotulo == "Crescendo", "colher cedo: falha ('Crescendo')")
	var ouro0: int = s.gold
	# 3 dias sem regar não cresce; só regado cresce
	for d in range(3):
		s.dormir(false)
	check(s.soil[plot].idade == 1, "so o dia regado conta (idade 1 apos 3 noites, 1 regada)")
	for d in range(4):
		s.tool_idx = 1
		_por(s, Vector2i(8, 12), "baixo")
		s.loc = "fazenda"
		check(s.usar().ok, "regar de novo no dia %d" % s.day)
		s.dormir(false)
	check(s.soil[plot].idade == Defs.CROPS.nabo.dias, "cultura madura para de envelhecer")
	s.loc = "fazenda"
	_por(s, Vector2i(8, 12), "baixo")
	s.tool_idx = 3
	check(s.usar().ok and s.inv.nabo == 1 and s.soil[plot].cultura == "", "colher madura: nabo no inventario, canteiro livre")
	# remessa e venda
	_por(s, Vector2i(4, 11), "cima")                       # alvo (4,10): caixa na area de servico
	check(s.contexto().tipo == "remessa" and s.contexto().ok, "contexto: remessa com item")
	check(s.usar().ok and s.inv.nabo == 1 and s.remessa.is_empty(), "abrir caixa nao despacha")
	check(s.configurar_remessa({"nabo": 1}).ok and s.inv.nabo == 0 and s.remessa.nabo == 1, "confirmar move nabo para remessa")
	check(s.contexto().ok, "caixa pode ser reaberta para retirar produto")
	s.dormir(false)
	check(s.gold >= ouro0 + Defs.CROPS.nabo.venda and s.remessa.is_empty(), "dormir vende a remessa")
	# ---------- energia e água esgotadas
	s.loc = "fazenda"; s.energy = 3; s.tool_idx = 0
	_por(s, Vector2i(9, 12), "baixo")
	var antes: Dictionary = s.para_dict()
	check(not s.usar().ok and s.para_dict() == antes, "sem energia suficiente: falha e estado intacto")
	s.energy = 100; s.water = 0; s.tool_idx = 1
	s.soil[Vector2i(9, 13)] = {"lavrado": true, "molhado": false, "cultura": "", "idade": 0}
	check(not s.usar().ok and s.usar().motivo == "regador_vazio", "regador vazio: falha com motivo")
	# encher na lagoa: alvo = água
	_por(s, Vector2i(27, 14), "dir")
	check(s.lay.terreno(s.alvo()) == "w", "lagoa a leste")
	check(s.contexto().tipo == "encher" and s.usar().ok and s.water == Defs.CAN_CAPACITY, "encher regador na lagoa")
	check(not s.usar().ok, "encher com regador cheio: falha")
	# ---------- ovos
	s.ovos_prontos = 2
	s.pos = FarmSim._centro(Vector2i(18, 8)); s.facing = "cima"
	check(s.lay.gatilho(s.alvo()).get("tipo", "") == "galinheiro", "gatilho do galinheiro conhecido")
	s.pos = FarmSim._centro(Vector2i(18, 8)); s.facing = "cima"          # alvo (18,7) = porta do galinheiro (17+1, base 7)
	check(s.contexto().tipo == "ovos" and s.usar().ok and s.inv.ovo == 2 and s.ovos_prontos == 0, "pegar ovos")
	check(s.contexto().tipo == "alimentar" and s.ovos_prontos == 0, "sem ovos o galinheiro oferece racao (nao ha ovo para pegar)")
	# ---------- movimento e colisão
	var m = FarmSim.new()
	var p0: Vector2 = m.pos
	check(m.mover(Vector2(0, 1), 0.1) and m.pos.y > p0.y, "mover livre")
	# para a casa: de frente para a parede (7,6) por baixo é a porta; ao lado (5,8)->(5,7) é parede
	m.pos = FarmSim._centro(Vector2i(5, 8))
	for i in range(40):
		m.mover(Vector2(0, -1), 0.05)
	check(m.celula().y >= 8, "parede da casa bloqueia (y>=8, está em %s)" % str(m.celula()))
	# lagoa bloqueia
	m.pos = FarmSim._centro(Vector2i(25, 14)); m.loc = "fazenda"
	for i in range(60):
		m.mover(Vector2(1, 0), 0.05)
	check(m.lay.terreno(m.celula()) != "w", "lagoa bloqueia")
	# limites do mapa
	m.pos = FarmSim._centro(Vector2i(2, 12))
	for i in range(200):
		m.mover(Vector2(-1, 0), 0.05)
	check(m.pos.x >= 0.0, "limite oeste respeitado")
	# diagonal desliza no eixo livre
	m.pos = FarmSim._centro(Vector2i(5, 8))
	for i in range(30):
		m.mover(Vector2(0, -1), 0.05)
	var y0: float = m.pos.y
	var x0: float = m.pos.x
	m.mover(Vector2(1, -1), 0.05)
	check(m.pos.x > x0 and absf(m.pos.y - y0) < 0.01, "diagonal contra parede desliza no eixo livre")
	# ---------- porta: entrar/sair
	var h = FarmSim.new()
	h.pos = FarmSim._centro(Vector2i(7, 9))
	for i in range(30):
		h.mover(Vector2(0, -1), 0.05)
		if h.loc == "casa":
			break
	check(h.loc == "casa" and "entrou_casa" in h.log, "andar para a porta entra na casa")
	for i in range(80):
		h.mover(Vector2(0, 1), 0.05)
		if h.loc == "fazenda":
			break
	check(h.loc == "fazenda" and "saiu_casa" in h.log, "andar para a saida volta para a fazenda")
	# ---------- dormir na cama
	var b = FarmSim.new()
	b.loc = "casa"
	b.pos = FarmSim._centro(Vector2i(3, 6)); b.facing = "cima"       # alvo = (3,5) = cama
	check(b.contexto().tipo == "dormir", "contexto: dormir na cama")
	var dia0: int = b.day
	check(b.usar().ok and b.day == dia0 + 1 and b.energy == 100 and b.minute == float(Defs.DAY_START_MIN), "dormir avanca o dia e restaura energia")
	b.loc = "fazenda"; b.minute = 25.0 * 60.0
	b.avancar_minutos(120.0)
	check(b.day == dia0 + 2 and b.energy == 50 and b.dormiu_tarde and b.loc == "casa", "desmaiar as 02:00: energia 50% e acorda em casa")
	# ---------- salvar / carregar
	var sv = FarmSim.new()
	_por(sv, Vector2i(8, 12), "baixo")
	sv.usar(); sv.tool_idx = 2; sv.usar(); sv.tool_idx = 1; sv.usar()
	sv.avancar_minutos(95.0)
	var path := "user://teste_save.json"
	check(sv.salvar(path), "salvar")
	var ld = FarmSim.new()
	check(ld.carregar(path) == "", "carregar")
	check(JSON.stringify(ld.para_dict()) == JSON.stringify(sv.para_dict()), "ida e volta preserva TODO o estado")
	# ---------- saves invalidos: nunca alteram o estado e nunca travam
	var base: Dictionary = sv.para_dict()
	var casos := {"nao objeto": 5, "versao": base.duplicate(), "dia": base.duplicate(), "energia": base.duplicate(), "loc": base.duplicate(), "solo": base.duplicate(), "cultura": base.duplicate(), "campo": base.duplicate(), "pos": base.duplicate()}
	casos["versao"].versao = 99
	casos["dia"].dia = 0
	casos["energia"].energia = 1000
	casos["loc"].loc = "lua"
	casos["solo"].solo = [[1, 2, 3]]
	casos["cultura"].solo = [[8, 13, 1, 1, "mandioca_inventada", 0]]
	casos["campo"].erase("ouro")
	casos["pos"].pos = [1.0]
	for k in casos.keys():
		var t = FarmSim.new()
		var ref: String = JSON.stringify(t.para_dict())
		check(t.de_dict(casos[k]) != "" and JSON.stringify(t.para_dict()) == ref, "save invalido '%s' rejeitado sem alterar o estado" % k)
	var f = FileAccess.open("user://corrompido.json", FileAccess.WRITE)
	f.store_string("{isso nao e json")
	f.close()
	var t2 = FarmSim.new()
	check(t2.carregar("user://corrompido.json") != "" and t2.day == 1, "arquivo corrompido: erro tratado")
	check(t2.carregar("user://nao_existe.json") == "sem save", "sem arquivo: 'sem save'")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://corrompido.json"))
	# ---------- determinismo
	var a1 = FarmSim.new(); var a2 = FarmSim.new()
	for i in range(30):
		a1.mover(Vector2(1, 0.3), 0.04); a2.mover(Vector2(1, 0.3), 0.04)
	check(a1.pos == a2.pos, "determinismo do movimento")
	_calendario_clima()
	_galinhas_e_catalogo()
	_save_v2()
	print("SIM_TESTES ", JSON.stringify({"falhas": falhas.size()}))
	if falhas.is_empty():
		print("SIM_TESTES_OK")
	quit(0 if falhas.is_empty() else 1)

# ---------------------------------------------------------------- calendario, estacoes e clima
func _calendario_clima() -> void:
	var s = FarmSim.new()
	check(s.data_texto() == "Primavera 1" and s.ano() == 1 and s.dia_semana() == "Seg", "dia 1: Primavera 1, ano 1, Seg")
	var casos := {28: [0, 28], 29: [1, 1], 56: [1, 28], 57: [2, 1], 85: [3, 1], 112: [3, 28], 113: [0, 1]}
	for d in casos.keys():
		check(s.estacao(d) == casos[d][0] and s.dia_da_estacao(d) == casos[d][1], "calendario dia %d" % d)
	check(s.ano(112) == 1 and s.ano(113) == 2 and s.dia_semana(8) == "Seg" and s.dia_semana(7) == "Dom", "ano e semana viram corretamente")
	check(FarmSim.clima_do_dia(1) == "sol", "dia 1 sempre sol")
	var igual: bool = true
	for d in range(1, 400):
		igual = igual and FarmSim.clima_do_dia(d) == FarmSim.clima_do_dia(d)
	check(igual, "clima deterministico por dia")
	# distribuicao por estacao (10 anos): neve so no inverno, chuva nunca no inverno, proporcoes perto dos pesos
	for est in range(4):
		var cont := {"sol": 0, "nublado": 0, "chuva": 0, "neve": 0}
		var n: int = 0
		for ano in range(10):
			for dd in range(1, 29):
				var d: int = ano * 112 + est * 28 + dd
				if d == 1:
					continue
				cont[FarmSim.clima_do_dia(d)] += 1
				n += 1
		for i in range(4):
			var peso: int = Defs.PESOS_CLIMA[est][i]
			var obs: float = 100.0 * float(cont[Defs.CLIMAS[i]]) / float(n)
			check(absf(obs - float(peso)) <= 12.0, "estacao %d clima %s: %.0f%% vs peso %d%%" % [est, Defs.CLIMAS[i], obs, peso])
			if peso == 0:
				check(cont[Defs.CLIMAS[i]] == 0, "estacao %d nunca tem %s" % [est, Defs.CLIMAS[i]])
	# chuva rega sozinha (positivo) e sol nao (negativo)
	for modo in ["chuva", "sol"]:
		var r = FarmSim.new()
		r.clima_forcado = modo
		_por(r, Vector2i(8, 12), "baixo")
		r.tool_idx = 0; check(r.usar().ok, "lavrar (%s)" % modo)
		r.tool_idx = 2; check(r.usar().ok, "plantar (%s)" % modo)
		r.dormir(false)
		var molhado: bool = r.soil[Vector2i(8, 13)].molhado
		check(molhado == (modo == "chuva"), "manha de %s: solo molhado=%s" % [modo, str(molhado)])
		if modo == "chuva":
			_por(r, Vector2i(8, 12), "baixo")
			r.tool_idx = 1
			check(not r.contexto().ok and r.contexto().rotulo == "A chuva já regou", "regar sob chuva: dispensado")
			r.dormir(false)
			check(r.soil[Vector2i(8, 13)].idade == 1, "2a noite (solo molhado pela chuva da manha): cresce 1 dia sem regador")
			r.dormir(false)
			check(r.soil[Vector2i(8, 13)].idade == 2, "3a noite: cresce mais 1 dia, sempre sem regador")
		else:
			check(r.soil[Vector2i(8, 13)].idade == 0, "sem regar e sem chuva: nao cresce")
	# inverno: solo congelado (nao lavra), plantio fora de epoca
	var w = FarmSim.new()
	w.day = 85; w.clima_forcado = "neve"
	_por(w, Vector2i(8, 12), "baixo")
	w.tool_idx = 0
	var cw: Dictionary = w.contexto()
	check(not cw.ok and cw.rotulo == "Solo congelado", "inverno: enxada mostra solo congelado")
	var rw: Dictionary = w.usar()
	check(not rw.ok and rw.motivo == "solo_congelado" and w.soil.is_empty() and w.energy == 100, "inverno: lavrar falha sem mudar estado nem gastar energia")
	w.soil[Vector2i(8, 13)] = {"lavrado": true, "molhado": false, "cultura": "", "idade": 0}
	w.tool_idx = 2
	check(not w.contexto().ok and w.contexto().rotulo == "Fora de época", "inverno: sementes fora de epoca")
	var rp: Dictionary = w.usar()
	check(not rp.ok and rp.motivo == "fora_de_epoca" and int(w.inv.semente_nabo) == 12, "inverno: plantar falha e preserva semente")
	# virada de estacao: nabo planta na ultima semana do outono morre ao chegar o inverno; nao morre antes
	var v = FarmSim.new()
	v.clima_forcado = "sol"
	v.day = 83
	v.soil[Vector2i(8, 13)] = {"lavrado": true, "molhado": false, "cultura": "nabo", "idade": 1}
	v.dormir(false)
	check(v.day == 84 and v.soil[Vector2i(8, 13)].cultura == "nabo" and v.perdas_estacao == 0, "dentro do outono: cultura sobrevive")
	v.dormir(false); v.dormir(false)
	check(v.day == 86, "avanca ao inverno")
	var v2 = FarmSim.new()
	v2.clima_forcado = "sol"
	v2.day = 84
	v2.soil[Vector2i(8, 13)] = {"lavrado": true, "molhado": true, "cultura": "nabo", "idade": 3}
	v2.dormir(false)
	check(v2.day == 85 and v2.soil[Vector2i(8, 13)].cultura == "" and v2.perdas_estacao == 1 and "virou_estacao" in v2.log, "virada para inverno: cultura morre e e contada")
	# previsao de amanha = clima real de amanha
	var pv = FarmSim.new()
	pv.day = 40
	var amanha: String = pv.previsao()
	pv.dormir(false)
	check(amanha == pv.clima, "previsao confere com o clima do dia seguinte")

# ---------------------------------------------------------------- galinhas (racao/ovos), catalogo e entregas
func _galinhas_e_catalogo() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	# dia 1: galinhas ja alimentadas -> 2 ovos na manha seguinte; sem alimentar de novo, nao ha ovos novos
	s.dormir(false)
	check(s.ovos_prontos == 2 and s.alimentadas == 0, "alimentadas no dia 1 botam 2 ovos")
	s.dormir(false)
	check(s.ovos_prontos == 2, "sem racao no dia 2: nenhum ovo novo (os 2 antigos ficam)")
	_por(s, Vector2i(18, 8), "cima")
	check(s.contexto().tipo == "ovos" and s.contexto().ok, "coop: ovos prontos tem prioridade")
	check(s.usar().ok and s.inv.ovo == 2 and s.ovos_prontos == 0, "coletar ovos")
	var c: Dictionary = s.contexto()
	check(c.tipo == "alimentar" and c.ok and c.rotulo == "Dar ração (6)", "coop: sem ovos, oferece racao")
	check(s.usar().ok and s.inv.racao == 4 and s.alimentadas == 2, "alimentar gasta 1 racao por galinha")
	check(s.contexto().tipo == "chocar" and s.contexto().ok, "todas alimentadas e com ovos: oferece chocar (um ninho por vez)")
	check(s.usar().ok and s.chocando.size() == 1 and s.inv.ovo == 1, "chocar gasta 1 ovo e ocupa o ninho")
	check(s.contexto().rotulo.begins_with("Galinhas satisfeitas") and not s.contexto().ok, "ninho ocupado: satisfeitas")
	var antes: Dictionary = s.para_dict()
	check(not s.usar().ok and JSON.stringify(s.para_dict()) == JSON.stringify(antes), "alimentar de novo: falha sem mudar estado")
	s.dormir(false)
	check(s.ovos_prontos == 2, "racao dada -> 2 ovos")
	# sem racao: nao alimenta e nao muda estado; racao parcial alimenta so parte
	s.alimentadas = 0; s.ovos_prontos = 0; s.inv.racao = 0
	var sr: Dictionary = s.usar()
	check(not sr.ok and sr.motivo == "sem_racao" and s.alimentadas == 0, "sem racao: falha sem mudar estado")
	s.inv.racao = 1
	check(s.usar().ok and s.alimentadas == 1 and s.inv.racao == 0, "racao parcial alimenta uma galinha")
	# acumulo de ovos tem limite (2 por vaga)
	s.ovos_prontos = 7; s.alimentadas = 2
	s.dormir(false)
	check(s.ovos_prontos == 8, "ovos acumulados respeitam o limite de 2 por vaga")
	# catalogo na placa: contexto, compra, entrega so no dia seguinte
	var k = FarmSim.new()
	k.clima_forcado = "sol"
	_por(k, Vector2i(38, 19), "cima")
	check(k.contexto().tipo == "catalogo" and k.contexto().ok and k.usar().ok, "placa abre o catalogo")
	var ouro: int = k.gold
	check(k.comprar("semente_nabo").ok and k.gold == ouro - 90 and k.inv.semente_nabo == 12 and k.entregas.semente_nabo == 5, "comprar sementes: paga agora, nada no inventario ainda")
	check(not k.comprar("semente_nabo").ok and k.gold == 10 and k.entregas.semente_nabo == 5, "sem moedas: recusa e preserva tudo")
	check(k.comprar("semente_nabo").motivo == "sem_moedas", "motivo sem_moedas")
	check(k.comprar("xyz").motivo == "item_desconhecido" and k.gold == 10, "item desconhecido")
	k.dormir(false)
	check(k.inv.semente_nabo == 17 and k.entregas.is_empty() and "entrega" in k.log, "entrega chega na manha seguinte")
	# galinhas e vagas
	var g = FarmSim.new()
	g.clima_forcado = "sol"; g.gold = 5000
	check(g.comprar("galinha").ok and g.comprar("galinha").ok, "compra 2 galinhas (4 vagas)")
	check(g.comprar("galinha").motivo == "galinheiro_cheio", "vagas contam as entregas pendentes")
	g.dormir(false)
	check(g.galinhas == 4, "galinhas chegam")
	check(g.comprar("galinha").motivo == "galinheiro_cheio" and g.gold == 5000 - 600, "galinheiro cheio recusa e nao cobra")
	check(g.comprar("ampliacao").ok and g.vagas_galinheiro == 4, "ampliacao paga, so vale amanha")
	g.dormir(false)
	check(g.vagas_galinheiro == 6, "ampliacao: 6 vagas")
	g.comprar("ampliacao"); g.dormir(false)
	check(g.vagas_galinheiro == 8, "ampliacao: 8 vagas (maximo)")
	var ouro2: int = g.gold
	check(g.comprar("ampliacao").motivo == "ampliacao_maxima" and g.gold == ouro2, "alem do maximo: recusa sem cobrar")
	check(g.comprar("galinha").ok and g.comprar("galinha").ok, "agora cabem mais galinhas")
	g.dormir(false)
	check(g.galinhas == 6, "6 galinhas")

# ---------------------------------------------------------------- save v2 e migracao do v1
func _save_v2() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"; s.gold = 900
	s.comprar("galinha"); s.alimentadas = 1; s.day = 60
	var d: Dictionary = s.para_dict()
	check(int(d.versao) == Defs.SAVE_VERSION_PLANTAS and d.has("xp") and d.has("amizades") and d.has("alimentadas") and d.has("vagas") and d.entregas.galinha == 1, "save v2 inclui racao/vagas/entregas")
	var t = FarmSim.new()
	check(t.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and t.entregas.galinha == 1 and t.alimentadas == 1 and t.clima == FarmSim.clima_do_dia(60), "roundtrip v2 + clima derivado do dia")
	# migracao v1: sem campos novos
	var v1: Dictionary = d.duplicate(true)
	v1.versao = 1
	v1.erase("revisoes_salas")      # MM15-A: mapa publicado escreve v10; um save v1 legitimo nao tem esse campo
	for k in ["alimentadas", "vagas", "entregas"]:
		v1.erase(k)
	var u = FarmSim.new()
	check(u.de_dict(v1) == "" and u.vagas_galinheiro == 4 and u.alimentadas == u.galinhas and u.entregas.is_empty(), "migra save v1 para os padroes")
	# invalidos: nao tocam o estado
	var base: String = JSON.stringify(u.para_dict())
	for caso in [["vagas", 3], ["vagas", 9], ["alimentadas", 99], ["entregas", {"galinha": -1}], ["entregas", 5], ["galinhas", 20]]:
		var bad: Dictionary = d.duplicate(true)
		bad[caso[0]] = caso[1]
		check(u.de_dict(bad) != "" and JSON.stringify(u.para_dict()) == base, "save invalido recusado: %s=%s" % [caso[0], str(caso[1])])
