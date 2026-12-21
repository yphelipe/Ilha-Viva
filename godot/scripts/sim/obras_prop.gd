extends RefCounted
## MM17-H1 | Obras da propriedade (dados em data/projetos_propriedade.json). Um projeto tem custo unico (moedas + materiais do
## inventario), prazo em dias, local fixo ou lote reservado no layout e uma funcao que so existe depois de pronto.
## Estado persistente: `obras` = {id: {estado: "andamento"|"pronta", lote, pedido, pronta}}. A encomenda e atomica: toda a validacao
## vem antes de cobrar; recusa nunca altera moedas, inventario ou mapa. Estruturas e colisoes sao reconstruidas do estado (condicoes do layout).
const Defs = preload("res://scripts/sim/defs.gd")
const EstoqueTx = preload("res://scripts/sim/estoque_tx.gd")
const CAMINHO := "res://data/projetos_propriedade.json"
const ESTADOS := ["andamento", "pronta"]
const MATERIAIS := ["madeira", "pedra"]
static var _cache: Dictionary = {}

# As duas bancadas dão acesso à mesma fila da fachada. O anexo começa
# um degrau abaixo do salão e termina antes da saída, sem criar um atalho.
const SALA := {
	"nome":"Casa de Beneficiamento", "w":16, "h":11, "fora":[46,10],
	"spawn":[7,9],"saida":[[6,10],[7,10]],"abre":0,"fecha":1600,
	"arte":"sprites/r92_conservas_sala",
	"rows":["################","################","################","################",
		"#fffffffff######","#ffffffffffffff#","#ffffffffffffff#","#ffffffffffffff#",
		"#ffffffffffffff#","#fffffffff######","######ff########"],
	"objetos":[
		{"id":"pilao","x":2,"y":4,"bloqueia":[[0,0],[1,0],[2,0]]},
		{"id":"caçarola","x":6,"y":4,"bloqueia":[[0,0],[1,0],[2,0]]},
		{"id":"expedicao","x":11,"y":5,"bloqueia":[[0,0],[1,0],[2,0]]}],
	"gatilhos":[{"tipo":"beneficio","cells":[[2,4],[3,4],[4,4],[6,4],[7,4],[8,4],[11,5],[12,5],[13,5]]}]
}

static func alvo_bancada(c:Vector2i)->Vector2i:
	for obj in SALA.objetos:
		if c.x>=obj.x and c.x<obj.x+obj.bloqueia.size() and c.y>=obj.y-1 and c.y<=obj.y:
			return Vector2i(c.x,obj.y)
	return Vector2i(-1,-1)

static func dados() -> Dictionary:
	if _cache.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		if d is Dictionary:
			var erro: String = ben_validar_catalogo(d.get("beneficio"))
			if erro == "":
				_cache = d
			else:
				push_error("Beneficiamento: " + erro)
	return _cache

static func ids() -> Array:
	return dados().get("projetos", {}).keys()

static func projeto(id: String) -> Dictionary:
	return dados().get("projetos", {}).get(id, {})

static func projetos_do_lote(lote: String) -> Array:
	var out: Array = []
	for id in ids():
		if String(projeto(id).get("local", "")) == "lote" and lote in projeto(id).get("lotes", []):
			out.append(id)
	return out

static func pronta(obras: Dictionary, id: String, lote: String = "") -> bool:
	var o: Variant = obras.get(id, null)
	return o is Dictionary and String(o.estado) == "pronta" and (lote == "" or String(o.lote) == lote)

static func em_andamento(obras: Dictionary, id: String, lote: String = "") -> bool:
	var o: Variant = obras.get(id, null)
	return o is Dictionary and String(o.estado) == "andamento" and (lote == "" or String(o.lote) == lote)

## Lote usado por alguma obra (qualquer estado); "" se livre.
static func lote_ocupado_por(obras: Dictionary, lote: String) -> String:
	for id in obras.keys():
		if String(obras[id].lote) == lote:
			return String(id)
	return ""

## Condicao de objeto do layout: "obra:ID[@LOTE]" (pronta), "!obra:ID" (nao pronta), "andamento:ID[@LOTE]", "livre:LOTE" (lote sem obra).
static func cond(obras: Dictionary, c: String) -> bool:
	var neg: bool = c.begins_with("!")
	var s: String = c.substr(1) if neg else c
	var partes: PackedStringArray = s.split(":", false, 1)
	if partes.size() != 2:
		return false
	var alvo: PackedStringArray = partes[1].split("@", false, 1)
	var id: String = alvo[0]
	var lote: String = alvo[1] if alvo.size() > 1 else ""
	var v: bool = false
	if partes[0] == "livre":
		v = lote_ocupado_por(obras, id) == ""
	elif partes[0] == "obra":
		v = pronta(obras, id, lote)
	elif partes[0] == "andamento":
		v = _andamento_no_lote(obras, lote) if id == "*" else em_andamento(obras, id, lote)
	return not v if neg else v

## "andamento:*@LOTE": qualquer projeto em obra naquele lote (canteiro e placa de obra servem a todos os projetos de lote).
static func _andamento_no_lote(obras: Dictionary, lote: String) -> bool:
	for id in obras.keys():
		if String(obras[id].estado) == "andamento" and String(obras[id].lote) == lote:
			return true
	return false

static func custo_texto(id: String) -> String:
	var c: Dictionary = projeto(id).get("custo", {})
	var t: Array = ["%d moedas" % int(c.get("ouro", 0))]
	for m in MATERIAIS:
		if int(c.get(m, 0)) > 0:
			t.append("%d %s" % [int(c[m]), m])
	return ", ".join(t)

## As duas últimas linhas do lote são o patamar e a trilha. Projetar
## as portas da planta final, ignorando só a placa que sai com a entrega.
static func acesso(s: Object, id: String, lote: String) -> Dictionary:
	var r: Array = s.lay.lotes[lote].rect
	var portas := []
	var livres := 0
	var area := Rect2i()
	for o in s.lay.objects:
		if o.id != id + "_" + lote:
			continue
		var base := Vector2i(o.x,o.y)
		for b in o.bloqueia:
			var c := base + Vector2i(b[0],b[1])
			area = area.merge(Rect2i(c,Vector2i.ONE)) if area.has_area() else Rect2i(c,Vector2i.ONE)
		for gat in o.gatilhos:
			if gat.tipo != "sala:" + id:
				continue
			var porta := base + Vector2i(gat.dx,gat.dy)
			portas.append(porta)
			var obstaculo: String = s.lay.objeto_em(porta)
			if s.lay.bloqueada(porta) and obstaculo != "placa_lote_" + lote.right(1):
				continue
			if porta.y+1==int(r[3]) and not s.lay.bloqueada(porta+Vector2i.DOWN):
				livres+=1
		break
	return {"area":area,"portas":portas,"livres":livres}

## Motivo que impede a encomenda ("" = pode). Ordem fixa: o primeiro motivo vence, sem efeito colateral.
static func bloqueio(s: Object, id: String, lote: String) -> String:
	var p: Dictionary = projeto(id)
	if p.is_empty():
		return "projeto_desconhecido"
	if s.obras.has(id):
		return "ja_encomendada"
	var local: String = String(p.local)
	if local == "fixo":
		if lote != "":
			return "lote_invalido"
	else:
		if not lote in p.get("lotes", []) or not s.lay.lotes.has(lote):
			return "lote_invalido"
		if lote_ocupado_por(s.obras, lote) != "":
			return "lote_ocupado"
	var pre: Dictionary = p.get("pre", {})
	if s.day < int(pre.get("dia_min", 0)):
		return "pre_dia"
	if s.vagas_galinheiro < int(pre.get("vagas_min", 0)):
		return "pre_vagas"
	if local == "lote":
		if acesso(s,id,lote).livres==0:
			return "sem_acesso"
		var r: Array = s.lay.lotes[lote].rect
		for c in s.soil.keys():
			if c.x >= int(r[0]) and c.x <= int(r[2]) and c.y >= int(r[1]) and c.y <= int(r[3]) and (bool(s.soil[c].get("lavrado", false)) or String(s.soil[c].get("cultura", "")) != ""):
				return "terreno_ocupado"
		for mid in s.vizinhos.estado.keys():
			if s.vizinhos.presente(mid):
				var cm: Vector2i = s.vizinhos.celula(mid)
				if cm.x >= int(r[0]) and cm.x <= int(r[2]) and cm.y >= int(r[1]) and cm.y <= int(r[3]):
					return "morador_no_terreno"
		var pe: Vector2i = s.celula()
		if s.loc == "fazenda" and pe.x >= int(r[0]) and pe.x <= int(r[2]) and pe.y >= int(r[1]) and pe.y <= int(r[3]) - 2:
			return "jogador_no_terreno"      # as 2 ultimas linhas do lote sao a calcada de acesso: ficar nelas nao bloqueia
	var c: Dictionary = p.get("custo", {})
	if s.gold < int(c.get("ouro", 0)):
		return "sem_moedas"
	for m in MATERIAIS:
		if int(s.inv.get(m, 0)) < int(c.get(m, 0)):
			return "sem_" + m
	return ""

static func encomendar(s: Object, id: String, lote: String = "", salvar := Callable()) -> Dictionary:
	var g: Dictionary = s.lay.gatilho(s.alvo())
	if s.loc != "fazenda" or not String(g.get("tipo", "")) in ["obra", "obra_lote"]:
		return {"ok": false, "motivo": "longe_da_obra"}
	var m: String = bloqueio(s, id, lote)
	if m != "":
		return {"ok": false, "motivo": m}
	var p: Dictionary = projeto(id)
	# O pedido precisa corresponder ao ponto físico de atendimento que o
	# jogador está usando, não apenas a qualquer placa de obra do mapa.
	var local: String = String(p.local)
	if local == "fixo":
		if String(g.get("tipo", "")) != "obra" or String(g.get("projeto", "")) != id:
			return {"ok": false, "motivo": "obra_local_incorreto"}
	else:
		if String(g.get("tipo", "")) != "obra_lote" or String(g.get("lote", "")) != lote:
			return {"ok": false, "motivo": "obra_local_incorreto"}
	var c: Dictionary = p.custo
	var custo: Dictionary = {}
	for mat in MATERIAIS:
		if int(c.get(mat, 0)) > 0:
			custo[mat] = c[mat]
	var itens: Dictionary = s.inv.duplicate()
	var graus: Dictionary = s.selecionados.duplicate(true)
	var saldo: int = s.gold
	var progresso: Dictionary = s.prog.para_dict()
	var premios: Array = s.prog.premios.duplicate()
	var n: int = s.log.size()
	var tx: Dictionary = EstoqueTx.lotes(s, ["inv"], [custo], [{}])
	if not tx.ok:
		return tx
	s.gold -= int(c.get("ouro", 0))
	s.prog.somar("gasto_obra", int(c.get("ouro", 0)))
	s.obras[id] = {"estado": "andamento", "lote": lote, "pedido": s.day, "pronta": s.day + int(p.prazo)}
	s._ev("obra_encomendada")
	if salvar.is_valid() and not salvar.call():
		s.obras.erase(id)
		s.gold = saldo
		s.inv.assign(itens)
		s.selecionados = graus
		s.prog.de_dict(progresso)
		s.prog.premios = premios
		s.log.resize(n)
		return {"ok":false,"motivo":"falha_save"}
	return {"ok": true, "motivo": ""}

## Chamado ao virar o dia (depois de day += 1): conclui o que venceu. Devolve os ids concluidos.
static func avancar(obras: Dictionary, dia: int) -> Array:
	var prontos: Array = []
	for id in obras.keys():
		var o: Dictionary = obras[id]
		if String(o.estado) == "andamento" and dia >= int(o.pronta):
			o.estado = "pronta"
			prontos.append(String(id))
	return prontos

## Validacao do bloco `obras` do save (tipos, estados, prazo, lote unico, projeto existente). "" = ok.
static func validar(o: Variant) -> String:
	if not o is Dictionary:
		return "obras invalido"
	var usados: Dictionary = {}
	for id in o.keys():
		var p: Dictionary = projeto(String(id))
		if p.is_empty():
			return "obra desconhecida: " + str(id)
		var e: Variant = o[id]
		if not e is Dictionary or not e.has("estado") or not e.has("lote") or not e.has("pedido") or not e.has("pronta"):
			return "obra incompleta: " + str(id)
		if not String(e.estado) in ESTADOS or not e.lote is String:
			return "obra com estado invalido: " + str(id)
		if not (e.pedido is int or e.pedido is float) or not (e.pronta is int or e.pronta is float):
			return "obra com prazo invalido: " + str(id)
		if int(e.pedido) < 1 or int(e.pronta) < int(e.pedido) or int(e.pronta) > int(e.pedido) + 400:
			return "obra com prazo fora de faixa: " + str(id)
		if String(p.local) == "fixo" and String(e.lote) != "":
			return "obra fixa com lote: " + str(id)
		if String(p.local) == "lote":
			if not String(e.lote) in p.get("lotes", []):
				return "lote invalido na obra: " + str(id)
			if usados.has(String(e.lote)):
				return "lote duplicado: " + String(e.lote)
			usados[String(e.lote)] = true
	return ""

static func normalizar(o: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for id in o.keys():
		var e: Dictionary = o[id]
		out[String(id)] = {"estado": String(e.estado), "lote": String(e.lote), "pedido": int(e.pedido), "pronta": int(e.pronta)}
	return out

# ---------------------------------------------------------------- Casa de Beneficiamento (maquina generica: entrada, tempo, saida, capacidade)
## Contrato de produção: catálogo verificável, sem código arbitrário, com dependências acíclicas.
static func ben_inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= minimo and float(v) <= maximo

static func _ben_ciclo(rs: Dictionary, id: String, visitando: Dictionary, vistos: Dictionary) -> bool:
	if visitando.has(id):
		return true
	if vistos.has(id):
		return false
	visitando[id] = true
	for k in rs[id].ing:
		if rs.has(k) and _ben_ciclo(rs, String(k), visitando, vistos):
			return true
	visitando.erase(id)
	vistos[id] = true
	return false

static func ben_validar_catalogo(d: Variant) -> String:
	if not d is Dictionary or not ben_inteiro(d.get("capacidade"), 1, 32) or not d.get("receitas") is Dictionary or d.receitas.is_empty():
		return "catálogo de produção inválido"
	var rs: Dictionary = d.receitas
	for id in rs:
		if not id is String or not Defs.ITENS.has(id) or String(Defs.ITENS[id].tipo) != "processado":
			return "saída desconhecida: " + str(id)
		var r: Variant = rs[id]
		if not r is Dictionary or not r.get("rotulo") is String or String(r.rotulo).strip_edges().is_empty():
			return "receita inválida: " + String(id)
		if not ben_inteiro(r.get("qtd"), 1, 100) or not ben_inteiro(r.get("dias"), 1, 28) or not r.get("ing") is Dictionary or r.ing.is_empty():
			return "quantidade, duração ou ingredientes inválidos: " + String(id)
		for k in r.ing:
			if not k is String or not Defs.ITENS.has(k) or not ben_inteiro(r.ing[k], 1, 100):
				return "ingrediente inválido: " + str(k)
			if String(Defs.ITENS[k].tipo) == "processado" and not rs.has(k):
				return "dependência sem receita: " + String(k)
	var vistos: Dictionary = {}
	for id in rs:
		if _ben_ciclo(rs, String(id), {}, vistos):
			return "ciclo de produção: " + String(id)
	return ""

## Planejamento puro de lotes para pedidos. Um slot ocupado pode ser liberado
## no dia em que fica pronto. Produtos acabados na fila contam antes de
## iniciar novos lotes. Aloca novos lotes o mais tarde possível para maximizar
## o prazo de obtenção de ingredientes; não promete que o jogador os coletará.
static func ben_planejar(fila: Array, rid: String, falta: int, dia: int, prazo: int) -> Dictionary:
	var nao := {"viavel": false}
	var r: Dictionary = receitas().get(rid, {})
	if r.is_empty() or falta < 0 or prazo < 0 or prazo > 100000 or dia < 1 or ben_validar(fila) != "":
		return nao
	var limite: int = dia + prazo
	var dias: int = int(r.dias)
	var qtd: int = int(r.qtd)
	var disponivel: Array[int] = []
	for e in fila:
		var pronto: int = int(e.pronto)
		disponivel.append(maxi(dia, pronto))
		if String(e.r) == rid and pronto <= limite:
			falta -= ben_saida(e)
	if falta <= 0:
		return {"viavel": true, "lotes": 0, "ingredientes": {}, "prazo_ingredientes": prazo}
	while disponivel.size() < capacidade_beneficio():
		disponivel.append(dia)
	var lotes: int = ceili(float(falta) / float(qtd))
	# Evita laços desnecessários quando nem a capacidade teórica é suficiente.
	if lotes > capacidade_beneficio() * (prazo / dias):
		return nao
	var ultimos: Array[int] = []
	for _i in disponivel:
		ultimos.append(limite - dias)
	var primeiro: int = limite
	for _lote in range(lotes):
		var melhor: int = -1
		for i in range(disponivel.size()):
			if ultimos[i] >= disponivel[i] and (melhor == -1 or ultimos[i] > ultimos[melhor]):
				melhor = i
		if melhor == -1:
			return nao
		primeiro = mini(primeiro, ultimos[melhor])
		ultimos[melhor] -= dias
	var ing: Dictionary = {}
	for k in r.ing:
		ing[k] = int(r.ing[k]) * lotes
	return {"viavel": true, "lotes": lotes, "ingredientes": ing, "prazo_ingredientes": primeiro - dia}

static func receitas() -> Dictionary:
	return dados().get("beneficio", {}).get("receitas", {})

static func capacidade_beneficio() -> int:
	return int(dados().get("beneficio", {}).get("capacidade", 1))

## Lotes anteriores à v20 têm o rendimento original do catálogo.
static func ben_saida(lote: Dictionary) -> int:
	return int(lote.get("qtd", receitas()[String(lote.r)].qtd))

## Duas bancadas moem juntas depois de quatro unidades recolhidas do mesmo produto.
static func insumo(s: Object, rid: String, item: String, lotes: int) -> int:
	var qtd := int(receitas()[rid].ing[item])*lotes
	if rid in ["farinha","fuba"] and lotes==2 and s.prog.stats.get("beneficiou_"+rid,0)>=4:
		return qtd-1
	return qtd

static func ben_motivo(s: Object, rid: String, lotes: Variant = 1) -> String:
	if not ben_inteiro(lotes, 1, capacidade_beneficio()):
		return "quantidade_invalida"
	var r: Dictionary = receitas().get(rid, {})
	if r.is_empty():
		return "receita_desconhecida"
	var acesso:=ben_acesso(s)
	if acesso!="": return acesso
	if s.beneficio.size() + int(lotes) > capacidade_beneficio():
		return "maquina_cheia"
	for k in r.ing.keys():
		if int(s.inv.get(k, 0)) < insumo(s,rid,String(k),int(lotes)):
			return "faltam_ingredientes"
	return ""

## Plano misto: cada lote ocupa uma bancada; valida o débito agregado
## antes de reservar qualquer vaga. O catálogo e os rendimentos não mudam.
static func ben_acesso(s: Object) -> String:
	if not pronta(s.obras, "reforma_cabana"):
		return "casa_fechada"
	if not s._pe_livre(s.pos): return "longe_da_maquina"
	if s.loc=="beneficiamento":
		if s.lay.sala_gatilho(s.alvo(),s.loc)!="beneficio": return "longe_da_maquina"
	elif s.loc!="fazenda" or s.lay.gatilho(s.alvo()).get("tipo","")!="beneficio":
		return "longe_da_maquina"
	return ""

static func ben_plano_misto(s: Object, pedidos: Variant) -> Dictionary:
	var falha := {"ok":false,"motivo":"quantidade_invalida"}
	if not pedidos is Dictionary or pedidos.is_empty() or pedidos.size()>capacidade_beneficio():
		return falha
	var acesso := ben_acesso(s)
	if acesso!="":
		falha.motivo=acesso
		return falha
	var catalogo: Dictionary = receitas()
	var total := 0
	var saidas := {}
	var reserva := {}
	var fila: Array = []
	var ultima: int = int(s.day)
	for rid in pedidos:
		if not rid is String or not catalogo.has(rid):
			falha.motivo="receita_desconhecida"
			return falha
		if not ben_inteiro(pedidos[rid],1,capacidade_beneficio()):
			return falha
		total += int(pedidos[rid])
		if total+s.beneficio.size()>capacidade_beneficio():
			falha.motivo="maquina_cheia"
			return falha
	# A ordem do catálogo mantém a mesma fila independentemente da ordem dos toques.
	for rid in catalogo:
		if not pedidos.has(rid):
			continue
		var r: Dictionary = catalogo[rid]
		var n: int = int(pedidos[rid])
		for item in r.ing:
			reserva[item]=int(reserva.get(item,0))+insumo(s,String(rid),String(item),n)
		saidas[rid]=int(r.qtd)*n
		var data: int = s.day+int(r.dias)
		if data>100000:
			falha.motivo="prazo_invalido"
			return falha
		ultima=maxi(ultima,data)
		for _i in range(n):
			fila.append({"r":rid,"pronto":data,"qtd":int(r.qtd)})
	var faltam := {}
	for item in reserva:
		var n: int = int(reserva[item])-int(s.inv.get(item,0))
		if n>0:
			faltam[item]=n
	var p := {"ok":faltam.is_empty(),"motivo":"" if faltam.is_empty() else "faltam_ingredientes","reserva":reserva,"saidas":saidas,"fila":fila,"faltam":faltam,"lotes":total,"pronto":ultima}
	if p.ok:
		var tx: Dictionary = EstoqueTx.lotes(s,["inv"],[reserva],[{}],false,false,false)
		if not tx.ok:
			p.ok=false
			p.motivo=tx.motivo
	return p

static func ben_iniciar_misto(s: Object,pedidos: Variant) -> Dictionary:
	var p := ben_plano_misto(s,pedidos)
	if not p.ok:
		return p
	var tx: Dictionary = EstoqueTx.lotes(s,["inv"],[p.reserva],[{}])
	if not tx.ok:
		return tx
	s.beneficio.append_array(p.fila)
	for _i in range(int(p.lotes)):
		s._ev("beneficio_iniciado")
	return p

static func ben_iniciar(s: Object, rid: String, lotes: Variant = 1) -> Dictionary:
	var m: String = ben_motivo(s, rid, lotes)
	if m != "":
		return {"ok": false, "motivo": m}
	var p := ben_iniciar_misto(s,{rid:int(lotes)})
	if not p.ok:
		return p
	return {"ok":true,"motivo":"","qtd":int(p.saidas[rid]),"pronto":int(p.pronto)}

static func ben_prontos(s: Object) -> int:
	var n: int = 0
	for e in s.beneficio:
		if int(e.pronto) <= s.day:
			n += ben_saida(e)
	return n

## Coleta por seleção de bancadas: todas as selecionadas são uma transação;
## as outras continuam exatamente como estavam, inclusive quando prontas.
static func ben_recolher_selecao(s: Object,indices: Variant) -> Dictionary:
	var acesso := ben_acesso(s)
	if acesso!="":
		return {"ok":false,"motivo":acesso}
	if not indices is Array or indices.is_empty() or indices.size()>s.beneficio.size():
		return {"ok":false,"motivo":"selecao_invalida"}
	var escolhidos := {}
	for v in indices:
		if not ben_inteiro(v,0,s.beneficio.size()-1) or escolhidos.has(int(v)):
			return {"ok":false,"motivo":"selecao_invalida"}
		var i: int = int(v)
		if int(s.beneficio[i].pronto)>s.day:
			return {"ok":false,"motivo":"nada_pronto"}
		escolhidos[i]=true
	var resto: Array = []
	var total := {}
	for i in range(s.beneficio.size()):
		var e: Dictionary = s.beneficio[i]
		if escolhidos.has(i):
			total[String(e.r)]=int(total.get(String(e.r),0))+ben_saida(e)
		else:
			resto.append(e)
	var tx: Dictionary = EstoqueTx.lotes(s,["inv"],[{}],[total])
	if not tx.ok:
		return tx
	for k in total:
		s.prog.somar("beneficiou_"+String(k),int(total[k]))
	s.beneficio=resto
	s._ev("beneficio_recolhido")
	return {"ok":true,"motivo":"","itens":total}

static func ben_recolher(s: Object) -> Dictionary:
	var acesso := ben_acesso(s)
	if acesso!="":
		return {"ok":false,"motivo":acesso}
	var indices: Array = []
	for i in range(s.beneficio.size()):
		if int(s.beneficio[i].pronto)<=s.day:
			indices.append(i)
	if indices.is_empty():
		return {"ok":false,"motivo":"nada_pronto"}
	return ben_recolher_selecao(s,indices)

static func ben_validar(b: Variant) -> String:
	if not b is Array:
		return "beneficio invalido"
	if b.size() > capacidade_beneficio():
		return "beneficio acima da capacidade"
	for e in b:
		if not e is Dictionary or not e.get("r") is String or not receitas().has(e.r):
			return "beneficio: entrada invalida"
		if e.has("qtd") and (not ben_inteiro(e.qtd, 1, 100) or int(e.qtd) != int(receitas()[e.r].qtd)):
			return "beneficio: rendimento invalido"
		if not ben_inteiro(e.get("pronto"), 1, 100000):
			return "beneficio: prazo invalido"
	return ""

# ---------------------------------------------------------------- Silo do celeiro
static func silo_cap() -> int:
	return int(dados().get("silo", {}).get("capacidade", 0))

static func silo_motivo(s: Object) -> String:
	if not pronta(s.obras, "celeiro"):
		return "sem_celeiro"
	if tipo_alvo(s) != "silo":
		return "longe_do_silo"
	if int(s.inv.get("racao", 0)) <= 0:
		return "sem_racao"
	if s.silo >= silo_cap():
		return "silo_cheio"
	return ""

static func silo_abastecer(s: Object) -> Dictionary:
	var m: String = silo_motivo(s)
	if m != "":
		return {"ok": false, "motivo": m}
	var n: int = mini(int(s.inv.racao), silo_cap() - s.silo)
	if not s._gastar("racao", n):
		return {"ok": false, "motivo": "sem_item"}
	s.silo += n
	s._ev("silo_abastecido")
	return {"ok": true, "motivo": "", "qtd": n}

## Todas as manhãs: o silo usa a mesma regra do galinheiro.
## Retorna porções consumidas (adultos e, nas novas carreiras, crias).
static func silo_amanhecer(s: Object) -> int:
	if not pronta(s.obras, "celeiro") or s.silo <= 0:
		return 0
	var gasto: int = s.alimentar_bando(s.silo)
	s.silo -= gasto
	return gasto / Defs.RACAO_POR_GALINHA


## Tipo funcional da celula visada: no exterior vem dos gatilhos do layout, nas salas (estufa/celeiro) dos gatilhos da propria planta.
static func tipo_alvo(s: Object) -> String:
	if s.loc == "fazenda":
		return String(s.lay.gatilho(s.alvo()).get("tipo", ""))
	return s.lay.sala_gatilho(s.alvo(), s.loc)

# ---------------------------------------------------------------- Estufa de mudas (lote): vasos independentes de estacao, sem regar
const CORTE := "estaca_corte"
const ENRAIZOU := "estaca_enraizou"

static func pode_enraizar(s: Object) -> bool:
	var st: Dictionary = s.prog.stats
	return st.has(CORTE) and s.day-st[CORTE] in [0,1] and s.day-st.get(ENRAIZOU,-7)>=7 and pronta(s.obras,"estufa") and tipo_alvo(s)=="estufa" and s.estufa.size()<est_cap()

static func enraizar(s: Object) -> bool:
	if not pode_enraizar(s):
		return false
	s.estufa.append({"c":"tomate","pronto":s.day+int(Defs.CROPS.tomate.dias)})
	s.prog.stats[ENRAIZOU] = s.day
	s._ev("primeira_estaca")
	s._ev("estufa_plantada")
	return true

static func estaca_valida(st: Dictionary, dia: int) -> bool:
	for k in [CORTE,ENRAIZOU]:
		if st.has(k) and not ben_inteiro(st[k],1,dia):
			return false
	if st.has(CORTE) and (not st.has("viveiro_abrigo") or st[CORTE]<st.viveiro_abrigo):
		return false
	return not st.has(ENRAIZOU) or (st.has(CORTE) and st[ENRAIZOU]<=st[CORTE]+1 and st[ENRAIZOU]>=st.viveiro_abrigo)

static func est_cap() -> int:
	return int(dados().get("estufa", {}).get("capacidade", 0))

static func est_motivo(s: Object, cultura: String) -> String:
	if not pronta(s.obras, "estufa"):
		return "estufa_fechada"
	if not Defs.CROPS.has(cultura):
		return "cultura_desconhecida"
	if tipo_alvo(s) != "estufa":
		return "longe_da_estufa"
	if s.estufa.size() >= est_cap():
		return "estufa_cheia"
	if int(s.inv.get(String(Defs.CROPS[cultura].semente_item), 0)) <= 0:
		return "sem_sementes"
	return ""

static func est_plantar(s: Object, cultura: String) -> Dictionary:
	var m: String = est_motivo(s, cultura)
	if m != "":
		return {"ok": false, "motivo": m}
	var sid: String = String(Defs.CROPS[cultura].semente_item)
	if not s._gastar(sid):
		return {"ok": false, "motivo": "sem_item"}
	s.estufa.append({"c": cultura, "pronto": s.day + int(Defs.CROPS[cultura].dias)})
	s.ganha_xp("agricultura", 1)
	s._ev("estufa_plantada")
	return {"ok": true, "motivo": ""}

static func est_prontos(s: Object) -> int:
	var n: int = 0
	for e in s.estufa:
		if int(e.pronto) <= s.day:
			n += 1
	return n

static func est_colher(s: Object) -> Dictionary:
	if tipo_alvo(s) != "estufa":
		return {"ok": false, "motivo": "longe_da_estufa"}
	var resto: Array = []
	var prontos: Array = []
	var total: Dictionary = {}
	for e in s.estufa:
		if int(e.pronto) <= s.day:
			var it: String = String(Defs.CROPS[String(e.c)].item)
			total[it] = int(total.get(it, 0)) + 1
			prontos.append(e)
		else:
			resto.append(e)
	if total.is_empty():
		return {"ok": false, "motivo": "nada_pronto"}
	var tx: Dictionary = EstoqueTx.lotes(s, ["inv"], [{}], [total])
	if not tx.ok:
		return tx
	s.estufa = resto
	if total.has("tomate") and s.prog.stats.has("viveiro_abrigo"):
		s.prog.stats[CORTE] = s.day
		if pode_enraizar(s):
			s.log.append("aviso:Soa guardou uma estaca. Abra os vasos até amanhã para enraizar.")
	for e in prontos:
		s.prog.somar("colheu_estufa_" + String(e.c), 1)
		s.ganha_xp("agricultura", 3)
	s._ev("estufa_colhida")
	return {"ok": true, "motivo": "", "itens": total}

static func est_validar(b: Variant) -> String:
	if not b is Array:
		return "estufa invalida"
	if b.size() > est_cap():
		return "estufa acima da capacidade"
	for e in b:
		if not e is Dictionary or not e.has("c") or not e.has("pronto") or not Defs.CROPS.has(String(e.c)):
			return "estufa: vaso invalido"
		if not EstoqueTx.quantidade_valida(e.pronto) or int(e.pronto) < 1 or int(e.pronto) > 100000:
			return "estufa: prazo invalido"
	return ""
