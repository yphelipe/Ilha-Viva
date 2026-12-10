extends SceneTree
## MM17-H1 | Estoque finito de peixes da lagoa: esgota com pesca abusiva, rebrota logistica sem extincao, save/validacao, saves antigos, sorteio inalterado com lagoa cheia.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Lagoa = preload("res://scripts/sim/lagoa_peixes.gd")
var falhas := 0

func ok(c: bool, m: String) -> void:
	if not c:
		falhas += 1
		print("FALHA: ", m)

func _sim() -> FarmSim:
	var s: FarmSim = FarmSim.new()
	return s

func _init() -> void:
	# 1) matematica pura
	var e: Dictionary = Lagoa.novo(0)
	ok(Lagoa.cheio(e, 0) and Lagoa.total_pescavel(e) == 24 + 14 + 16, "lagoa nova cheia: 54 peixes pescaveis")
	ok(Lagoa.capacidade("carpa", 2) > Lagoa.capacidade("carpa", 0), "manejo aumenta a capacidade")
	for i in range(24):
		Lagoa.retira(e, "carpa")
	ok(Lagoa.fracao(e, "carpa", 0) == 0.0 and Lagoa.pesos([50, 20, 30], e, 0)[0] == 0, "carpa esgotada: peso zero")
	var n := 0
	while float(e.carpa) < Lagoa.capacidade("carpa", 0) - 0.01 and n < 400:
		Lagoa.noite(e, 0)
		n += 1
	ok(n > 5 and n < 400, "esgotada nao recupera de imediato nem nunca (levou %d noites)" % n)
	var zero: Dictionary = {"carpa": 0.0, "truta": 0.0, "bagre": 0.0}
	Lagoa.noite(zero, 0)
	ok(float(zero.carpa) > 0.0, "imigracao: estoque zerado volta a subir (sem extincao definitiva)")
	var alto: Dictionary = {"carpa": 9999.0, "truta": 1.0, "bagre": 1.0}
	Lagoa.noite(alto, 0)
	ok(float(alto.carpa) <= Lagoa.capacidade("carpa", 0) + 0.0001, "nunca passa de K")
	ok(Lagoa.validar({"carpa": -1.0}, 2) != "" and Lagoa.validar({"peixe_x": 1.0}, 2) != "" and Lagoa.validar({"carpa": 999.0}, 2) != "" and Lagoa.validar({"carpa": NAN}, 2) != "" and Lagoa.validar("x", 2) != "", "validacao recusa negativo, especie estranha, acima de K, NaN e tipo errado")
	ok(Lagoa.validar({"carpa": 3.5, "truta": 0.0}, 2) == "", "validacao aceita estoque legitimo")
	# 2) integracao: sorteio igual ao anterior com a lagoa cheia
	var a: FarmSim = _sim()
	var b: FarmSim = _sim()
	b.lagoa_estoque = {}
	var iguais := 0
	for seed in range(0, 4000, 37):
		if a.peixe_sorteado(seed) == b.peixe_sorteado(seed):
			iguais += 1
	ok(iguais == len(range(0, 4000, 37)), "sorteio determinista")
	# 3) pesca abusiva esgota; vazia = sem acao e sem lancar
	var s: FarmSim = _sim()
	s.lagoa_estoque = {"carpa": 0.0, "truta": 0.0, "bagre": 0.0}
	ok(s.lagoa_pescavel() == 0 and s.peixe_sorteado(1234) == "", "lagoa vazia: nenhum peixe sorteado")
	var r: Dictionary = s.pescar_resolver(true)
	ok(not r.ok and String(r.motivo) == "lagoa_vazia" and int(s.inv.get("carpa", 0)) == 0, "lagoa vazia: pescar_resolver nao entrega nada")
	# 4) captura retira exatamente 1 do estoque da especie; fuga nao retira
	var t: FarmSim = _sim()
	t._pesca_seed = 777
	var esp: String = t.peixe_da_linha()
	var antes: float = t.lagoa_peixes(esp)
	t.pescar_resolver(false)
	ok(t.lagoa_peixes(esp) == antes, "peixe que escapa nao reduz o estoque")
	t.pescar_resolver(true)
	ok(absf(t.lagoa_peixes(esp) - (antes - 1.0)) < 0.0001 and int(t.inv.get(esp, 0)) == 1, "captura retira 1 do estoque da especie")
	# 5) dormir rebrota
	t.dormir(false)
	ok(t.lagoa_peixes(esp) > antes - 1.0, "dormir rebrota a lagoa")
	# 6) save: round-trip + saves antigos (sem o campo = cheio) + validacao
	var d: Dictionary = t.para_dict()
	ok(d.has("lagoa_estoque"), "save grava o estoque")
	var u: FarmSim = _sim()
	var msg: String = FarmSim.validar(d)
	ok(msg == "", "save valido: " + msg)
	u.de_dict(d)
	ok(absf(u.lagoa_peixes(esp) - t.lagoa_peixes(esp)) < 0.0001, "round-trip do estoque")
	var velho: Dictionary = d.duplicate(true)
	velho.erase("lagoa_estoque")
	var v: FarmSim = _sim()
	v.de_dict(velho)
	ok(Lagoa.cheio(v._lagoa(), 0) or v.lagoa_pescavel() >= 54, "save sem o campo: lagoa cheia")
	var ruim: Dictionary = d.duplicate(true)
	ruim.lagoa_estoque = {"carpa": -5.0}
	ok(FarmSim.validar(ruim) != "", "save adulterado (estoque negativo) recusado")
	# 7) economia (336 dias): ritmo sustentavel nao esgota; abuso do limite diario rende menos e deixa a lagoa vazia (consequencia ecologica)
	for cfg in [[3, 0], [6, 0]]:
		var w: FarmSim = _sim()
		var pegos := 0
		var dias_vazios := 0
		for dia in range(336):
			var lancadas := 0
			while lancadas < int(cfg[0]) and w.lagoa_pescavel() > 0:
				w._pesca_seed = (dia * 7919 + lancadas * 104729 + 11) & 0x7fffffff
				if w.pescar_resolver(true).ok:
					pegos += 1
				lancadas += 1
			if w.lagoa_pescavel() == 0:
				dias_vazios += 1
			w.dormir(false)
		print("lagoa 336 dias, %d lancamentos/dia: peixes=%d (media %.2f/dia), dias terminando vazia=%d" % [int(cfg[0]), pegos, float(pegos) / 336.0, dias_vazios])
		if int(cfg[0]) == 3:
			ok(float(pegos) / 336.0 > 2.9 and dias_vazios == 0, "3 lancamentos/dia e sustentavel (lagoa selvagem)")
		else:
			ok(float(pegos) / 336.0 < 2.8 and dias_vazios > 100, "abusar do limite (6/dia) esgota a lagoa e rende menos que o ritmo sustentavel")
	print("lagoa_estoque: falhas=%d" % falhas)
	quit(1 if falhas > 0 else 0)
