extends RefCounted
## Laboratório isolado. Somente a posição de trabalho e o capital dos controles
## são preparados diretamente. Produzir, investir e liquidar passam pela FarmSim.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const O = preload("res://scripts/sim/obras_prop.gd")
const PARES := ["plantel", "lavoura", "manejo"]
const AVES := ["aves", "plantel", "lavoura", "manejo", "misto"]
const ROTACAO := [["nabo","milho"], ["mandioca","tomate"], ["batata_doce","abobora"]]
const CULTIVOS := [Vector2i(9,13), Vector2i(10,13), Vector2i(11,13)]
const CAIXA := Vector2i(4,10)
const GALINHEIRO := Vector2i(18,7)
const LAGOA := Vector2i(28,13)
const RESERVA := 24
const CAPITAL := 648
const CABANA := "reforma_cabana"
const ORCAMENTO := 1100.0

var s: Object
var estrategia: String
var dedicacao := RandomNumberGenerator.new()
var habilidade := RandomNumberGenerator.new()
var alcancaveis := {}
var flores := []
var mata := []
var frutas := []
var preco := {}
var origem: int
var minimo: int
var primeira_ave := 0
var sem_atividade := 0
var minutos := 0.0
var minutos_dia := 0.0
var acoes := 0
var energia := 0
var custos := {}
var producao := {}
var consumo := {}
var decisoes := {}
var safras := 0
var especiais := 0
var selecao := {}
var premio_qualidade := 0
var oportunidade := 0
var cotado := 0
var erro := ""

func _init(nome: String, dificuldade: String, chave: int) -> void:
	estrategia = nome
	s = F.nova_carreira_configurada(P.criar("vida_livre", dificuldade))
	if nome in PARES:
		s.gold = CAPITAL
	origem = s.gold
	minimo = origem
	dedicacao.seed = chave
	habilidade.seed = chave + 1000
	for e in D.CATALOGO:
		preco[e.id] = int(e.preco)
	for o in s.lay.objects:
		var c := Vector2i(o.x, o.y)
		if o.tipo == "flor" and c.x < 30:
			flores.append(c)
		elif o.tipo == "aloe":
			mata.append([c, o.id])
		elif o.tipo == "pomar":
			frutas.append(c)
	_mapear()

## Conectividade estática conservadora. Cada apoio testa ainda a pegada atual.
## Não substitui a passagem em cena com joystick, portas e atores móveis.
func _mapear() -> void:
	var fila := [s.lay.spawn]
	alcancaveis = {s.lay.spawn: true}
	var cursor := 0
	while cursor < fila.size():
		var c: Vector2i = fila[cursor]
		cursor += 1
		for delta in D.DIRS.values():
			var v: Vector2i = c + delta
			if not alcancaveis.has(v) and s.lay.dentro(v) and not s.lay.bloqueada(v):
				alcancaveis[v] = true
				fila.append(v)

func _somar(conta: Dictionary, item: String, n: int = 1) -> void:
	conta[item] = int(conta.get(item, 0)) + n

func _viagem(origem_pe: Vector2i, destino_pe: Vector2i) -> float:
	var delta := (destino_pe - origem_pe).abs()
	return 1.2 * (delta.x + delta.y)

# A coleta agora alcança a Ponta. Planejar a volta ao mesmo primeiro apoio
# usado por _ir(CAIXA), incluindo o tempo de efetivar a remessa.
func _retorno_caixa(de: Vector2i) -> float:
	for dir in D.DIRS:
		var pe: Vector2i = CAIXA - D.DIRS[dir]
		if alcancaveis.has(pe) and s._pe_livre(F._centro(pe)):
			return _viagem(de, pe) + 5.0
	return INF

func _ir(alvo: Vector2i, ferramenta: String = "mao", com_retorno: bool = false) -> bool:
	for dir in D.DIRS:
		var pe: Vector2i = alvo - D.DIRS[dir]
		if not alcancaveis.has(pe) or not s._pe_livre(F._centro(pe)):
			continue
		var custo := _viagem(s.celula(), pe)
		var volta := _retorno_caixa(pe) if com_retorno else 0.0
		if minutos_dia + custo + 5.0 + volta > ORCAMENTO:
			return false
		minutos_dia += custo
		s.facing = dir
		s.pos = F._centro(pe)
		s.tool_idx = D.TOOLS.find(ferramenta)
		return true
	return false

func _acao(tipo: String, tempo: float = 5.0) -> void:
	minutos_dia += tempo
	acoes += 1
	_somar(decisoes, tipo)

func _usar(tipo: String) -> bool:
	if s.contexto().tipo != tipo:
		return false
	var r: Dictionary = s.usar()
	if r.ok:
		_acao(tipo)
	return r.ok

func _comprar(item: String, rubrica: String, reserva: int = RESERVA) -> bool:
	if s.gold < preco[item] + reserva:
		_somar(decisoes, "adiar_" + item)
		return false
	if not s.comprar(item).ok:
		erro = "compra recusada " + item
		return false
	_somar(custos, rubrica, preco[item])
	_acao("compra_" + item)
	return true

func _aves() -> void:
	if s.galinhas > 0 and _ir(GALINHEIRO):
		if s.ovos_prontos > 0:
			var n: int = s.ovos_prontos
			if _usar("ovos"):
				_somar(producao, "ovo", n)
		if s.racao_pendente_aves() > 0:
			var antes: int = s.inv.racao
			if _usar("alimentar"):
				_somar(consumo, "racao", antes - int(s.inv.racao))
		if estrategia in ["manejo","misto"]:
			if s.recolher_composto().ok:
				_somar(producao, "adubo", s.status_composto().rendimento)
				_acao("recolher_composto")
			if s.iniciar_composto().ok:
				_somar(consumo,"cama",s.status_composto().custo)
				_somar(consumo,"residuos",s.status_composto().custo)
				_acao("iniciar_composto")
	var aves: int = s.galinhas
	while aves < 2:
		var guardar := RESERVA + (int(preco.racao) if s.inv.racao < aves+1 else 0)
		if not _comprar("galinha","aves",guardar):
			break
		aves += 1
	if s.inv.racao < aves:
		_comprar("racao","aves",0)

func _coletar(c: Vector2i, tipo: String, item: String) -> bool:
	var n := int(s.inv.get(item,0))
	if _ir(c, "mao", true) and _usar(tipo):
		_somar(producao,item,int(s.inv[item])-n)
		return true
	return false

func _coleta() -> void:
	var colhidas := 0
	for c in flores:
		if s.flor_disponivel(s.lay.flor_em(c)) and _coletar(c, "colher_flor", "flor"):
			colhidas += 1
			if colhidas == 8:
				break
	if estrategia != "coleta":
		return
	for c in frutas:
		if s.fruta_disponivel(s.lay.fruta_em(c)):
			_coletar(c, "colher_fruta", "laranja")
	for alvo in mata:
		if s.recurso_disponivel(alvo[1]):
			_coletar(alvo[0], "coletar_recurso", "aloe")

func _lavoura() -> void:
	if s.estacao() == 3:
		return
	for c in CULTIVOS:
		var planta: Dictionary = s.soil.get(c, {})
		var id: String = planta.get("cultura", "")
		if id != "" and int(planta.idade) >= int(D.CROPS[id].dias):
			var antes: int = s.selecionados_em("inv",id)
			if not _ir(c) or not _usar("colher"):
				continue
			safras += 1
			var grau: int = s.selecionados_em("inv",id) - antes
			if grau > 0:
				_somar(selecao,id,grau)
				especiais += grau
			_somar(producao,id)
			id = ""
		if id == "":
			var opcoes: Array = ROTACAO[s.estacao()]
			var anterior: String = planta.get("ultima_cultura","")
			id = "milho" if estrategia == "oficina" and s.estacao() < 2 else opcoes[int(anterior == opcoes[0])]
			if s.previsao_plantio(id).estado != "seguro":
				continue
			var sid: String = D.CROPS[id].semente_item
			if int(s.inv.get(sid,0)) == 0:
				if not s.entregas.has(sid) and s.previsao_plantio(id,s.day+1).estado == "seguro":
					_comprar(sid,"culturas")
				continue
			if not planta.get("lavrado",false) and (not _ir(c,"enxada") or not _usar("lavrar")):
				continue
			s.semente_sel = id
			if not _ir(c,"sementes") or not _usar("plantar"):
				continue
			_somar(consumo,sid)
			if anterior != "" and anterior != id:
				_somar(decisoes,"rotacao")
		if estrategia in ["manejo","misto"] and int(s.inv.get("adubo",0)) > 0 and _ir(c) and _usar("adubar"):
			_somar(consumo,"adubo")
		if not s.soil[c].molhado and _ir(c,"regador") and _usar("regar"):
			_somar(consumo,"agua")

func _oficina() -> void:
	var custo: Dictionary = O.projeto(CABANA).custo
	if not s.obras.has(CABANA):
		if s.gold < custo.ouro + RESERVA:
			return
		for mat in ["madeira","pedra"]:
			if int(s.inv.get(mat,0)) < custo[mat]:
				_comprar(mat, "oficina", int(custo.ouro) + RESERVA)
		if _ir(Vector2i(46,8)) and O.encomendar(s,CABANA).ok:
			_somar(custos,"oficina",int(custo.ouro))
			for mat in ["madeira","pedra"]:
				_somar(consumo,mat,int(custo[mat]))
			_acao("reformar")
		return
	if not O.pronta(s.obras,CABANA) or (s.beneficio.is_empty() and int(s.inv.get("milho",0)) < 3):
		return
	if not _ir(Vector2i(45,9)):
		return
	if O.ben_prontos(s) > 0:
		var r: Dictionary = O.ben_recolher(s)
		if r.ok:
			_somar(producao,"fuba",int(r.itens.fuba))
			_acao("retirar")
	var n: int = mini(O.capacidade_beneficio(),int(s.inv.get("milho",0)) / 3)
	if n == 0:
		return
	var valor: int = s.cotar_remessa({"milho":n*3})
	if O.ben_iniciar(s,"fuba",n).ok:
		oportunidade += valor
		_somar(consumo,"milho",n*3)
		_acao("moer")

func _pescar() -> void:
	if s.day < 2:
		return
	if not s.pesca_liberada():
		s.conversar_com("teo")
		_acao("visitar_teo",120)
	if not _ir(LAGOA):
		return
	for i in range(3 if estrategia == "misto" else 5):
		if minutos_dia > 900 or not _usar("pescar"):
			break
		minutos_dia += 60
		var r: Dictionary = s.pescar_resolver(habilidade.randf() < 0.65)
		if r.ok:
			_somar(producao,r.peixe)

func _vender() -> void:
	var plano: Dictionary = s.remessa_disponiveis()
	if estrategia == "oficina" and O.pronta(s.obras,CABANA):
		plano.erase("milho")
	if plano.is_empty():
		return
	if not _ir(CAIXA):
		erro = "sem apoio na caixa"
		return
	var total: int = s.cotar_remessa(plano)
	if total < 0 or not s.configurar_remessa(plano).ok:
		erro = "remessa inválida"
		return
	cotado += total
	for id in plano:
		total -= s.valor_item(id,int(plano[id]))
	premio_qualidade += total
	_acao("remessa")

func dia() -> void:
	minutos_dia = 0
	acoes = 0
	var antes: int = s.energy
	# Compromissos essenciais continuam em dias de dedicação reduzida.
	if estrategia in AVES:
		_aves()
	var livre := dedicacao.randf() >= 0.1
	if livre or s.day == 1:
		if estrategia == "coleta" or (estrategia == "aves" and s.galinhas < 2) or (estrategia == "oficina" and not s.obras.has(CABANA)):
			_coleta()
		if estrategia in ["lavoura","manejo","misto","oficina"]:
			_lavoura()
		if estrategia == "oficina":
			_oficina()
		if estrategia in ["pesca","misto"]:
			_pescar()
	_vender()
	if acoes == 0:
		sem_atividade += 1
	minutos += minutos_dia
	energia += antes - s.energy
	minimo = mini(minimo,s.gold)
	if s.gold < 0 or s.energy < 0 or minutos_dia > ORCAMENTO:
		erro = "limite diário"
	s.dormir(false)
	if primeira_ave == 0 and s.galinhas > 0:
		primeira_ave = s.day

func resumo() -> Dictionary:
	var receitas := {}
	var gastos := 0
	var vendas := 0
	for k in custos:
		gastos += int(custos[k])
	var auditado := 0
	for k in s.prog.stats:
		if k.begins_with("receita_"):
			receitas[k.substr(8)] = int(s.prog.stats[k])
			vendas += int(s.prog.stats[k])
		elif k.begins_with("gasto_"):
			auditado += int(s.prog.stats[k])
	if gastos != auditado or vendas != cotado or vendas != int(s.prog.stats.get("ouro_vendido",0)):
		erro = "divergência entre compras, cotação e liquidação"
	# A lavoura recebe o preço do milho na data da moagem. A oficina assume
	# o mesmo custo de oportunidade, sem duplicá-lo no resultado consolidado.
	var retorno := receitas.duplicate()
	_somar(retorno,"animal",-int(custos.get("aves",0)))
	_somar(retorno,"cultura",oportunidade-int(custos.get("culturas",0)))
	_somar(retorno,"processado",-oportunidade-int(custos.get("oficina",0)))
	return {"retorno":retorno, "selecao":selecao, "qualidade_pct":snappedf(100.0*especiais/maxi(1,safras),0.01), "politica":estrategia, "dificuldade":s.carreira.dificuldade, "seed":dedicacao.seed,
		"dias":s.day-1, "capital":origem, "caixa":s.gold, "minimo":minimo, "reserva":RESERVA,
		"gastos":custos, "receitas":receitas, "liquido":vendas-gastos, "outros_creditos":s.gold-origem-vendas+gastos,
		"ativos":{"aves":s.galinhas, "a_receber":s.entregas, "composto":s.composto, "obras":s.obras, "cabana":O.pronta(s.obras,CABANA), "estoque":s.inv, "fila":s.beneficio},
		"primeira_ave":primeira_ave, "producao":producao, "consumo":consumo, "xp":s.xp,
		"minutos":snappedf(minutos,0.1), "energia":energia, "dias_sem_acao":sem_atividade, "decisoes":decisoes,
		"safras":safras, "especiais":especiais, "bonus":premio_qualidade, "milho_alternativo":oportunidade}
