extends SceneTree
## MM09-A: comparar a mesma cesta de ingredientes sem e com cozinha, sem confundir
## recompensa unica de missao com venda recorrente. Nao e bot de producao rural.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const DIRS := {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _novo(dia: int, rec: Dictionary) -> Object:
	var s = FarmSim.new()
	s.day = dia
	s.clima_forcado = "sol"
	s.clima = "sol"
	s.loc = "casa"
	for m in Progresso.MISSOES:
		s.prog.missoes_ok.append(String(m.id))
	for k in rec.ing:
		s.inv[k] = int(rec.ing[k])
	return s

func _ir_caixa(s: Object) -> bool:
	s.loc = "fazenda"
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if String(s.lay.gatilho(c).get("tipo", "")) != "remessa":
				continue
			for d in DIRS:
				var pe: Vector2i = c - DIRS[d]
				if s.lay.dentro(pe) and not s.lay.bloqueada(pe) and s.lay.terreno(pe) != "w":
					s.pos = FarmSim._centro(pe)
					s.facing = String(d)
					return true
	return false

func _vender(s: Object, plano: Dictionary, esperado: int, rotulo: String) -> void:
	check(_ir_caixa(s), rotulo + ": acesso a caixa")
	check(s.cotar_remessa(plano) == esperado, rotulo + ": cotacao real")
	var r: Dictionary = s.configurar_remessa(plano)
	check(r.ok and int(r.get("valor", -1)) == esperado, rotulo + ": remessa real")
	var g0: int = s.gold
	s.dormir(false)
	check(int(s.prog.stats.get("ouro_vendido", 0)) == esperado and s.gold - g0 == esperado, rotulo + ": pagamento real ao dormir")
	check(s.remessa.is_empty(), rotulo + ": nada fica para duplicar venda")
	s.dormir(false)
	check(int(s.prog.stats.get("ouro_vendido", 0)) == esperado and s.gold - g0 == esperado, rotulo + ": segunda noite nao duplica pagamento")

func rodar() -> void:
	var calendario = FarmSim.new()
	var total_cru: int = 0
	var total_cozido: int = 0
	var total_escolha: int = 0
	var oportunidades: int = 0
	var dias_com_oportunidade: Dictionary = {}
	var receitas: int = 0
	for rec in Defs.RECEITAS:
		if String(rec.get("cat", "cozinhar")) != "cozinhar":
			continue
		receitas += 1
		var id: String = String(rec.id)
		var qtd: int = int(rec.get("qtd", 1))
		for d in range(1, 113):
			calendario.day = d
			var q: Dictionary = calendario.cotacao_receita(id)
			var cru: int = 0
			for k in rec.ing:
				cru += calendario.preco_venda(String(k)) * int(rec.ing[k])
			var cozido: int = calendario.preco_venda(id) * qtd
			check(q.insumos == cru and q.venda == cozido and q.delta == cozido - cru, "%s dia %d: cotacao consistente" % [id, d])
			check(q.energia > q.energia_insumos, "%s dia %d: utilidade energetica" % [id, d])
			if calendario.feira_do_dia().is_empty():
				check(cozido <= cru, "%s dia %d: sem lucro automatico" % [id, d])
			else:
				check(cozido * 100 <= cru * 125, "%s dia %d: margem de feira limitada a 25%%" % [id, d])
			if cozido > cru:
				oportunidades += 1
				dias_com_oportunidade[d] = true
			total_cru += cru
			total_cozido += cozido
			total_escolha += maxi(cru, cozido)
		# Uma prova real por receita, no dia comum e em cada feira (5 x 8).
		for dia in [1, 13, 42, 71, 96]:
			var bruto = _novo(dia, rec)
			var chef = _novo(dia, rec)
			var antes: Dictionary = chef.para_dict().duplicate(true)
			var q: Dictionary = chef.cotacao_receita(id)
			check(chef.para_dict() == antes, id + ": consulta sem mutacao")
			var coz: Dictionary = chef.cozinhar(id)
			check(coz.ok and int(chef.inv.get(id, 0)) == qtd and int(chef.xp.culinaria) == 5, id + ": produz e concede XP")
			for k in rec.ing:
				check(int(chef.inv.get(k, 0)) == 0, id + ": consome ingrediente " + String(k))
			check(not chef.cozinhar(id).ok, id + ": sem ingredientes nao repete")
			_vender(bruto, rec.ing.duplicate(), int(q.insumos), "%s dia %d cru" % [id, dia])
			_vender(chef, {id: qtd}, int(q.venda), "%s dia %d cozido" % [id, dia])
	check(receitas == 8, "cobertura de todas as receitas atuais (revisar ao expandir)")
	check(total_cozido < total_cru, "cozinhar tudo durante um ano nao domina vender cru")
	check(oportunidades > 0 and dias_com_oportunidade.size() <= 4, "oportunidade sazonal sem grind diario")
	var s = FarmSim.new()
	var estado: Dictionary = s.para_dict().duplicate(true)
	check(s.cotacao_receita("inexistente").is_empty() and s.cotacao_receita("adubo").is_empty() and s.para_dict() == estado, "consulta desconhecida e fabricacao nao mutam nem viram prato")
	print("CULINARIA_ANO bruto=%d cozido=%d escolha=%d oportunidades=%d dias=%s" % [total_cru, total_cozido, total_escolha, oportunidades, str(dias_com_oportunidade.keys())])
	print("CULINARIA_ECONOMIA checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("CULINARIA_ECONOMIA_OK")
	quit(0 if falhas == 0 else 1)
