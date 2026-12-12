extends RefCounted
## Calendário autoral: uma projeção somente de leitura do estado real.
## Não avança o relógio, não entrega presentes nem reserva insumos.
const D = preload("res://scripts/sim/defs.gd")
const M = preload("res://scripts/sim/moradores.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")

static func absoluto(ano: int, estacao: int, dia: int) -> int:
	if ano < 1 or estacao < 0 or estacao >= D.ESTACOES.size() or dia < 1 or dia > D.DIAS_ESTACAO:
		return -1
	return ((ano-1)*D.ESTACOES.size()+estacao)*D.DIAS_ESTACAO+dia

static func info(s: Object, data: int) -> Dictionary:
	if data < 1:
		return {}
	var est: int = s.estacao(data)
	var dia: int = s.dia_da_estacao(data)
	var aniversarios: Array[String] = []
	for id in M.DADOS:
		if id == "ria" and s.carreira.is_empty():
			continue
		var morador: Dictionary = M.DADOS[id]
		if int(morador.aniversario[0]) == est and int(morador.aniversario[1]) == dia:
			aniversarios.append(String(morador.nome))
	var prazo := ""
	var pedido: Dictionary = s.pedido_ativo()
	if not pedido.is_empty() and int(pedido.prazo) == data:
		var id: String = s.dono_pedido(pedido)
		prazo = "%s: %dx %s" % [M.DADOS[id].nome,int(pedido.qtd),D.ITENS[String(pedido.item)].nome]
	var oficina: Array[String] = []
	for id in s.prog.servicos:
		var servico: Dictionary = s.prog.servicos[id]
		if int(servico.pronto) == data:
			oficina.append(String(D.MELHORIAS[id].niveis[int(servico.nivel)].nome))
	var producao: Dictionary = {}
	for e in s.beneficio:
		# Produtos que ficaram prontos antes e ainda não foram recolhidos aparecem hoje.
		if maxi(s.day,int(e.pronto))==data:
			producao[e.r]=int(producao.get(e.r,0))+Obras.ben_saida(e)
	var seguras: Array[String] = []
	for id in D.CROPS:
		var p: Dictionary = s.previsao_plantio(String(id),data)
		if p.estado == "seguro":
			seguras.append(String(D.CROPS[id].nome))
	return {"data":data,"estacao":est,"dia":dia,"ano":s.ano(data),"semana":s.dia_semana(data),"hoje":data==s.day,
		"feira":s.feira_do_dia(data).duplicate(true),"aniversarios":aniversarios,
		"prazo":prazo,"oficina":oficina,"seguras":seguras,"producao":producao}

static func marcas(d: Dictionary) -> String:
	var tags := ""
	if not d.feira.is_empty():
		tags += "F"
	if not d.aniversarios.is_empty():
		tags += "A"
	if not String(d.prazo).is_empty():
		tags += "P"
	if not d.oficina.is_empty():
		tags += "O"
	if not d.get("producao",{}).is_empty():
		tags += "B"
	return tags

static func hora(minuto: int) -> String:
	return "%02d:%02d" % [minuto/60,minuto%60]
