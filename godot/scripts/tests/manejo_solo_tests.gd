extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Manejo = preload("res://scripts/sim/manejo_solo.gd")
const P := Vector2i(8, 13)
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func novo(dia: int = 1, clima: String = "sol") -> Object:
	var s = FarmSim.new()
	s.day = dia
	s.clima = clima
	s.clima_forcado = clima
	s.pos = FarmSim._centro(P - Vector2i.DOWN)
	s.facing = "baixo"
	s.loc = "fazenda"
	return s

func prepara(s: Object, saude: int, ultima: String = "", cultura: String = "nabo", idade: int = 0) -> void:
	s.soil[P] = {"lavrado": true, "molhado": false, "cultura": cultura, "idade": idade, "adubado": false, "saude_solo": saude, "ultima_cultura": ultima, "reserva_umidade": 0}

func rega(s: Object) -> void:
	s.tool_idx = 1
	check(s.usar().ok, "rega pelo comando real")

func rodar() -> void:
	var s = novo()
	s.tool_idx = 0
	check(s.usar().ok and Manejo.saude(s.soil[P]) == 50, "solo novo inicia neutro")
	s.tool_idx = 2
	check(s.usar().ok, "planta nabo")
	rega(s)
	s.dormir(false)
	check(s.soil[P].idade == 1 and not s.soil[P].molhado, "solo normal conserva ritmo anterior")
	s.dormir(false)
	check(s.soil[P].idade == 1, "sem agua nao cresce")
	var bom = novo()
	prepara(bom, 84)
	rega(bom)
	bom.dormir(false)
	check(bom.soil[P].molhado and bom.soil[P].idade == 1 and Manejo.carga(bom.soil[P]) == 0, "solo cuidado guarda agua por uma noite")
	var antes: Dictionary = bom.para_dict().duplicate(true)
	check(bom.contexto().rotulo == "Solo já úmido" and not bom.usar().ok, "rega redundante dispensada")
	check(bom.para_dict() == antes, "rega redundante sem custo")
	check(bom.resumo_lavoura().umidas == 1 and bom.resumo_lavoura().solo_bem_cuidado == 1, "planejador conta canteiro bem cuidado e umido")
	bom.dormir(false)
	check(bom.soil[P].idade == 2 and not bom.soil[P].molhado, "agua retida consumida uma vez")
	bom.dormir(false)
	check(bom.soil[P].idade == 2, "sem agua perpetua")
	var calor = novo(29)
	prepara(calor, 100)
	rega(calor)
	calor.dormir(false)
	check(not calor.soil[P].molhado, "sol de verao nao permite retencao")
	var nublado = novo(29, "nublado")
	prepara(nublado, 100)
	rega(nublado)
	nublado.dormir(false)
	check(nublado.soil[P].molhado, "verao nublado permite retencao")
	var chuva = novo(1, "chuva")
	chuva.tool_idx = 0
	check(chuva.usar().ok and chuva.soil[P].molhado and Manejo.carga(chuva.soil[P]) == 1, "chuva molha solo novo")
	chuva.soil[P].saude_solo = 85
	chuva.tool_idx = 2
	check(chuva.usar().ok, "planta sob chuva")
	chuva.clima_forcado = "sol"
	chuva.dormir(false)
	check(chuva.soil[P].molhado and Manejo.carga(chuva.soil[P]) == 0, "chuva anterior alimenta reserva unica")
	var adubo = novo()
	prepara(adubo, 70)
	adubo.inv.adubo = 1
	adubo.tool_idx = 3
	check(adubo.usar().ok and adubo.inv.adubo == 0, "adubo existente aplicado")
	adubo.dormir(false)
	check(adubo.soil[P].adubado and Manejo.saude(adubo.soil[P]) == 70, "adubo aguarda agua")
	rega(adubo)
	adubo.dormir(false)
	check(adubo.soil[P].idade == 2 and Manejo.saude(adubo.soil[P]) == 82 and adubo.soil[P].molhado and not adubo.soil[P].adubado, "adubo usado melhora solo e preserva crescimento extra")
	var rotacao = novo(29)
	prepara(rotacao, 50, "tomate", "nabo", Defs.CROPS.nabo.dias)
	rotacao.tool_idx = 3
	check(rotacao.usar().ok and Manejo.saude(rotacao.soil[P]) == 46 and Manejo.ultima(rotacao.soil[P]) == "nabo", "rotacao desgasta menos")
	var repeticao = novo(29)
	prepara(repeticao, 50, "nabo", "nabo", Defs.CROPS.nabo.dias)
	repeticao.tool_idx = 3
	check(repeticao.usar().ok and Manejo.saude(repeticao.soil[P]) == 42, "repeticao desgasta mais")
	for i in range(10):
		repeticao.dormir(false)
	check(Manejo.saude(repeticao.soil[P]) == 50, "descanso recupera ate base sem ganho infinito")
	var limite = novo()
	prepara(limite, 2, "nabo", "nabo", Defs.CROPS.nabo.dias)
	limite.tool_idx = 3
	check(limite.usar().ok and Manejo.saude(limite.soil[P]) == 0, "limite inferior")
	var inverno = novo(84)
	prepara(inverno, 90)
	inverno.inv.adubo = 1
	inverno.tool_idx = 3
	check(inverno.usar().ok, "adubo pendente antes da geada")
	inverno.dormir(false)
	check(inverno.soil[P].cultura == "" and not inverno.soil[P].adubado and not inverno.soil[P].molhado, "virada de estacao limpa adubo fantasma")
	var save = novo()
	prepara(save, 87, "tomate")
	rega(save)
	var json: Dictionary = JSON.parse_string(JSON.stringify(save.para_dict()))
	var l = FarmSim.new()
	check(l.de_dict(json) == "" and l.para_dict() == save.para_dict(), "roundtrip v6 preserva solo, historico e reserva")
	var antigo: Dictionary = json.duplicate(true)
	antigo.versao = 5
	antigo.erase("revisoes_salas")
	antigo.erase("manejo_solo")
	check(l.de_dict(antigo) == "" and Manejo.saude(l.soil[P]) == 50 and Manejo.ultima(l.soil[P]) == "" and l.soil[P].molhado, "v5 migra sem perder cultura e rega")
	check(l.de_dict(json) == "", "restaura fixture v6")
	var original: Dictionary = l.para_dict().duplicate(true)
	var ruins: Array = [null, [], [[8,13,101,"tomate",1]], [[8,13,-1,"tomate",1]], [[8,13,50.5,"tomate",1]], [[8,13,50,"fantasma",1]], [[8,13,50,"tomate",2]], [[9,13,50,"tomate",1]], [[8,13,50,"tomate","1"]], [[8,13,50,"tomate",1],[8,13,50,"tomate",1]]]
	for ruim in ruins:
		var bad: Dictionary = json.duplicate(true)
		bad.manejo_solo = ruim
		check(l.de_dict(bad) != "" and l.para_dict() == original, "rejeita manejo invalido atomicamente: " + str(ruim))
	var seco: Dictionary = json.duplicate(true)
	seco.solo[0][3] = 0
	check(l.de_dict(seco) != "" and l.para_dict() == original, "rejeita reserva sem agua")
	var ausente: Dictionary = json.duplicate(true)
	ausente.erase("manejo_solo")
	check(l.de_dict(ausente) != "" and l.para_dict() == original, "v6 exige campo manejo_solo")
	var continua = FarmSim.new()
	check(continua.de_dict(json) == "", "reabre antes da noite")
	continua.clima_forcado = "sol"
	save.dormir(false)
	continua.dormir(false)
	check(continua.para_dict() == save.para_dict(), "mesmo estado apos noite e recarga")
	print("MANEJO_SOLO checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("MANEJO_SOLO_OK")
	quit(0 if falhas == 0 else 1)
