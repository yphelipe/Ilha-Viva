extends SceneTree
const Lab = preload("res://scripts/tests/politica_mm23.gd")
const F = preload("res://scripts/sim/farm_sim.gd")
const POLITICAS := ["aves","plantel","lavoura","manejo","oficina","coleta","pesca","misto"]
var erros := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		push_error(msg)
		erros += 1

func _retomar(lab, d: Dictionary, ctx: String) -> void:
	var t = F.new()
	var motivo: String = t.de_dict(JSON.parse_string(JSON.stringify(d, "", true, true)))
	check(motivo.is_empty(), ctx + motivo)
	if not motivo.is_empty():
		return
	var retomado: Dictionary = t.para_dict()
	for k in d:
		if k == "lagoa_estoque":
			# Populações fracionárias podem arredondar na ida e volta por JSON.
			for especie in d[k]:
				check(is_equal_approx(d[k][especie], retomado[k][especie]), ctx + especie)
			check(d[k].size() == retomado[k].size(), ctx + "espécies")
		else:
			check(d[k] == retomado.get(k), ctx + "retomada " + k)
	check(d.size() == retomado.size(), ctx + "campos")
	lab.s = t

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var inicio := Time.get_ticks_msec()
	var dificuldades := ["classico","tranquilo","desafio"]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dificuldade="):
			var id := arg.get_slice("=",1)
			check(id in dificuldades,"dificuldade desconhecida")
			dificuldades = [id] if id in dificuldades else []
	for dificuldade in dificuldades:
		for chave in [2301,2302]:
			for nome in POLITICAS:
				var lab = Lab.new(nome,dificuldade,chave)
				for dia in range(1,337):
					lab.dia()
					if lab.erro != "":
						check(false,"%s %d %s" % [nome,dia,lab.erro])
						break
					if dia not in [28,112,336]:
						continue
					var r: Dictionary = lab.resumo()
					var d: Dictionary = lab.s.para_dict()
					var ctx := "%s %s %d %d " % [nome,dificuldade,chave,dia]
					check(lab.erro == "" and r.dias == dia,ctx + lab.erro)
					var motivo := F.validar(d)
					check(motivo == "", ctx + motivo)
					check(r.outros_creditos == 0,ctx + "crédito sem origem")
					if dia == 112:
						_retomar(lab,d,ctx)
					check(0 <= r.especiais and r.especiais <= r.safras and r.bonus >= 0,ctx + "qualidade")
					if nome in Lab.PARES:
						check(r.capital == Lab.CAPITAL and r.primeira_ave == 2 and r.ativos.aves == 2 and r.gastos.aves >= 624,ctx + "plantel pago")
					if nome == "aves":
						check(r.primeira_ave > 0 and r.producao.get("ovo",0) > 0,ctx + "capital de entrada")
					if dia == 336:
						match nome:
							"manejo": check(r.selecao.size() > 1 and r.decisoes.get("rotacao",0) > 0 and r.consumo.get("adubo",0) > 0 and r.bonus > 0,ctx + "manejo")
							"lavoura": check(r.decisoes.get("rotacao",0) > 0 and not r.consumo.has("adubo"),ctx + "controle")
							"oficina": check(r.ativos.cabana and r.producao.get("fuba",0) > 0,ctx + "produção")
							"pesca","misto": check(r.receitas.get("peixe",0) > 0,ctx + "pesca")
							"coleta": check(r.producao.get("aloe",0) > 0,ctx + "mata")
					print("MM23_DADOS ",JSON.stringify(r))
	print("ECONOMIA_MM23 ms=",Time.get_ticks_msec()-inicio," falhas=",erros)
	if erros == 0:
		print("ECONOMIA_MM23_OK")
	quit(int(erros > 0))
