extends SceneTree
## Amostra determinística. Caixa líquido exclui prêmios, inclui investimento
## e insumos ainda não usados. Gasto do bot estima deslocamento e ações.
const F = preload("res://scripts/sim/farm_sim.gd")
const Bot = preload("res://scripts/tests/bot_jogador.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")

func _init() -> void:
	call_deferred("rodar")

const D = preload("res://scripts/sim/defs.gd")

## Experimento fora do runtime. Um único segundo corte, sem nova semente.
## A cada dia seco a data prevista é adiada. Não sobreviver ao inverno.
func segunda_colheita(s: Object, dia: int, umidade: Array) -> int:
	var faltam := 4
	for molhado in umidade:
		dia += 1
		if not s.estacao(dia) in D.CROPS.tomate.estacoes:
			return -1
		if molhado:
			faltam -= 1
		if faltam == 0:
			return dia
	return -1

func rodar() -> void:
	var campo = F.new()
	var regas := [true,true,true,true]
	if segunda_colheita(campo,35,regas) != 39 or segunda_colheita(campo,35,[false]+regas) != 40 or segunda_colheita(campo,81,regas) != -1:
		push_error("Previsão experimental inconsistente")
		quit(1)
		return
	for id in D.CROPS:
		var cultura: Dictionary = D.CROPS[id]
		var semente := 0.0
		for e in D.CATALOGO:
			if e.id == cultura.semente_item:
				semente = float(e.preco)/float(e.qtd)
		var margem: float = campo.valor_item(id,1) - semente
		print("CULTIVO %s margem=%.1f por_noite=%.2f" % [id,margem,margem/int(cultura.dias)])
		if id == "tomate":
			print("HIPOTESE segundo corte por_noite=%.2f" % [(margem + campo.valor_item(id,1))/(int(cultura.dias)+4)])
	for estrategia in ["aves","lavoura","mista","pesca"]:
		var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
		var bot = Bot.new(s, estrategia in ["mista","pesca"], estrategia in ["lavoura","mista"], 12)
		bot.diversificado = estrategia == "mista"
		bot.acerto = 0.65
		bot._rng.seed = 2203
		var inicio: int = s.gold
		var minutos := 0.0
		for dia in range(1,337):
			bot.dia()
			minutos += bot.gasto
			if dia in [28,112,336]:
				var erro := F.validar(s.para_dict())
				if erro != "" or s.day != dia + 1 or minutos <= 0:
					push_error("Amostra rural inválida " + erro)
					quit(1)
					return
				var gasto := 0
				for k in s.prog.stats:
					if k.begins_with("gasto_"):
						gasto += int(s.prog.stats[k])
				var venda := int(s.prog.stats.get("ouro_vendido",0))
				print("RURAL %s dias=%d vendas=%d gastos=%d liquido=%d delta_caixa=%d minutos=%.1f" % [estrategia,dia,venda,gasto,venda-gasto,s.gold-inicio,minutos])
	print("BALANCO_RURAL_OK")
	quit()
