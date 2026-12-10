extends "res://scripts/tests/bot_jogador.gd"
## MM17: política opt-in para medir obras e cadeias produtivas no FarmSim real.
## Preserva o baseline. Como BotJogador, estima viagens externas; nunca injeta
## moedas, colheitas, entregas ou conclusão de obra. Na estufa usa portal e
## caminhada real na sala. Não é teste de UX, relógio ou desempenho humano.
const Obras = preload("res://scripts/sim/obras_prop.gd")
var alvos: Array[String] = []
var indicadores: Dictionary = {"pedidos":{},"materiais_gasto":0,"obras_gasto":0,"sementes_estufa_gasto":0,"lotes_processados":0,"processados_recolhidos":0,"vasos_plantados":0,"vasos_colhidos":0,"tempo_servicos":0.0,"dias_fila_cheia":0,"dias_estufa_cheia":0,"falhas_rotas":0,"margem_cotada_processamento":0,"colheitas_estufa":{}}

func _init(sim: Object, pescar: bool, cultivar: bool, limite_canteiros: int = 24, reserva_ouro: int = 300) -> void:
	super(sim,pescar,cultivar,limite_canteiros,reserva_ouro)

func _pendente() -> String:
	for id in alvos:
		if not s.obras.has(id):
			return id
	return ""

func _investimento_permitido(_item: Dictionary) -> bool:
	# Escolha explícita: poupar para a próxima obra antes de melhorias/aves.
	# Não muda os custos nem o comportamento dos bots sem alvos.
	return _pendente().is_empty()

func _item_catalogo(id: String) -> Dictionary:
	for item in s.catalogo():
		if String(item.id) == id:
			return item
	return {}

func _escolher_lote(id: String) -> String:
	for lote in Obras.projeto(id).get("lotes", []):
		if s.lay.lotes.has(lote) and Obras.lote_ocupado_por(s.obras,String(lote)) == "":
			return String(lote)
	return ""

func _posto(tipo: String, campo: String = "", valor: String = "") -> Dictionary:
	# Consulta o layout ativo, não congela coordenadas de uma arte antiga.
	for o in s.lay.objects:
		if not s.lay.ativo(String(o.id)):
			continue
		for g in o.get("gatilhos", []):
			if String(g.tipo) != tipo or (campo != "" and String(g.get(campo,"")) != valor):
				continue
			var alvo := Vector2i(int(o.x)+int(g.dx),int(o.y)+int(g.dy))
			var frente: Vector2i = alvo+Vector2i.DOWN
			if not s.lay.bloqueada(frente):
				return {"cell":frente,"dir":"cima"}
	return {}

func _compras_para(custo: Dictionary) -> Dictionary:
	var out: Dictionary = {"ok":true,"total":int(custo.get("ouro",0)),"packs":[]}
	for mat in Obras.MATERIAIS:
		var falta: int = maxi(0,int(custo.get(mat,0))-int(s.inv.get(mat,0))-int(s.entregas.get(mat,0)))
		if falta == 0:
			continue
		var item: Dictionary = _item_catalogo(mat)
		if item.is_empty() or int(item.qtd)<=0:
			return {"ok":false}
		var n: int = ceili(float(falta)/float(item.qtd))
		out.total += n*int(item.preco)
		out.packs.append({"id":mat,"n":n,"preco":int(item.preco)})
	return out

func _planejar_obras() -> void:
	var id: String = _pendente()
	if id == "":
		return
	var p: Dictionary = Obras.projeto(id)
	if p.is_empty() or s.day < int(p.get("pre",{}).get("dia_min",0)):
		return
	var lote: String = ""
	var posto: Dictionary
	if String(p.local) == "lote":
		lote = _escolher_lote(id)
		if lote == "":
			return
		posto = _posto("obra_lote","lote",lote)
	else:
		posto = _posto("obra","projeto",id)
	if posto.is_empty():
		return
	var c: Dictionary = _compras_para(p.custo)
	if not c.ok or s.gold < int(c.total)+reserva:
		return
	for pack in c.packs:
		for i in range(int(pack.n)):
			if gasto+5.0 >= ORCAMENTO:
				return
			var ouro0: int = s.gold
			if not s.comprar(String(pack.id)).ok:
				return
			gasto += 5.0
			indicadores.materiais_gasto += ouro0-s.gold
	# Materiais comprados pelo catálogo chegam amanhã. Não adiantar entrega.
	for mat in Obras.MATERIAIS:
		if int(s.inv.get(mat,0)) < int(p.custo.get(mat,0)):
			return
	ir(Vector2i(posto.cell),String(posto.dir),"mao")
	if gasto+5.0 >= ORCAMENTO:
		return
	var ouro0: int = s.gold
	var r: Dictionary = Obras.encomendar(s,id,lote)
	if r.ok:
		gasto += 5.0
		indicadores.obras_gasto += ouro0-s.gold
		indicadores.pedidos[id] = s.day

func _melhor_receita() -> Dictionary:
	var melhor: Dictionary = {}
	var margem: int = 0
	for rid in Obras.receitas():
		var r: Dictionary = Obras.receitas()[rid]
		var cru: int = 0
		var tem: bool = true
		for k in r.ing:
			if int(s.inv.get(k,0)) < int(r.ing[k]):
				tem = false
				break
			cru += s.valor_item(String(k),int(r.ing[k]))
		if not tem:
			continue
		var delta: int = s.valor_item(String(rid),int(r.qtd))-cru
		if delta > margem:
			melhor = {"id":String(rid),"margem":delta}
			margem = delta
	return melhor

func _beneficiar() -> void:
	if not Obras.pronta(s.obras,"reforma_cabana"):
		return
	if Obras.ben_prontos(s)==0 and (s.beneficio.size()>=Obras.capacidade_beneficio() or _melhor_receita().is_empty()):
		return
	var posto: Dictionary = _posto("beneficio")
	if posto.is_empty():
		indicadores.falhas_rotas += 1
		return
	ir(Vector2i(posto.cell),String(posto.dir),"mao")
	if gasto+5.0 >= ORCAMENTO:
		return
	if Obras.ben_prontos(s)>0:
		var r: Dictionary = Obras.ben_recolher(s)
		if r.ok:
			gasto += 5.0
			for n in r.itens.values():
				indicadores.processados_recolhidos += int(n)
	while s.beneficio.size()<Obras.capacidade_beneficio() and gasto+5.0<ORCAMENTO:
		var r: Dictionary = _melhor_receita()
		if r.is_empty() or not Obras.ben_iniciar(s,String(r.id)).ok:
			break
		gasto += 5.0
		indicadores.lotes_processados += 1
		indicadores.margem_cotada_processamento += int(r.margem)

func _cultura_estufa() -> String:
	var melhor: String = ""
	var margem: float = 0.0
	for cid in Defs.CROPS:
		var cr: Dictionary = Defs.CROPS[cid]
		var item: Dictionary = _item_catalogo(String(cr.semente_item))
		if item.is_empty() or int(item.qtd)<=0:
			continue
		var ganho: float = (float(s.valor_item(String(cr.item),1))-float(item.preco)/float(item.qtd))/float(cr.dias)
		if ganho>margem:
			margem=ganho
			melhor=String(cid)
	return melhor

func _comprar_sementes_estufa(cid: String, livres: int) -> void:
	if cid == "" or livres<=0:
		return
	var sid: String = String(Defs.CROPS[cid].semente_item)
	var item: Dictionary = _item_catalogo(sid)
	if item.is_empty():
		return
	var falta: int = maxi(0,livres-int(s.inv.get(sid,0))-int(s.entregas.get(sid,0)))
	while falta>0 and s.gold>=int(item.preco)+reserva and gasto+5.0<ORCAMENTO:
		var antes: int = s.gold
		if not s.comprar(sid).ok:
			break
		indicadores.sementes_estufa_gasto += antes-s.gold
		gasto += 5.0
		falta -= int(item.qtd)

func _andar_ate(c: Vector2i, loc_origem: String) -> bool:
	var destino: Vector2 = FarmSim._centro(c)
	for i in range(80):
		if s.loc != loc_origem:
			return true
		var delta: Vector2 = destino-s.pos
		if delta.length()<=0.05:
			return true
		var dt: float = minf(0.1,delta.length()/70.0)
		if not s.mover(delta.normalized(),dt):
			return false
		gasto += dt*s.minutos_por_segundo()
	return false

func _rota_sala(destino: Vector2i) -> bool:
	var local: String = s.loc
	var inicio: Vector2i = s.celula()
	var fila: Array[Vector2i] = [inicio]
	var pai: Dictionary = {inicio:inicio}
	var i: int = 0
	while i<fila.size() and not pai.has(destino):
		var c: Vector2i = fila[i]
		i += 1
		for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var n: Vector2i = c+dir
			if not pai.has(n) and not s.lay.sala_bloqueada(n,local) and (n==destino or not s.lay.sala_saida(n,local)):
				pai[n]=c
				fila.append(n)
	if not pai.has(destino):
		return false
	var caminho: Array[Vector2i] = []
	var c: Vector2i = destino
	while c!=inicio:
		caminho.push_front(c)
		c=pai[c]
	for passo in caminho:
		if not _andar_ate(passo,local):
			return false
		if s.loc != local:
			return passo==destino
	return true

func _posto_interno(tipo: String) -> Dictionary:
	var loc: String = s.loc
	var sd: Dictionary = s.lay.sala_dados(loc)
	for y in range(int(sd.h)):
		for x in range(int(sd.w)):
			var alvo := Vector2i(x,y)
			if s.lay.sala_gatilho(alvo,loc)!=tipo:
				continue
			for d in DIRS.keys():
				var frente: Vector2i = alvo-Vector2i(DIRS[d])
				if not s.lay.sala_bloqueada(frente,loc) and not s.lay.sala_saida(frente,loc):
					return {"cell":frente,"dir":String(d)}
	return {}

func _estufa() -> void:
	if not Obras.pronta(s.obras,"estufa"):
		return
	var livres: int = Obras.est_cap()-s.estufa.size()+Obras.est_prontos(s)
	var cid: String = _cultura_estufa()
	_comprar_sementes_estufa(cid,livres)
	var tem: bool = cid!="" and int(s.inv.get(String(Defs.CROPS[cid].semente_item),0))>0
	if Obras.est_prontos(s)==0 and (livres<=0 or not tem):
		return
	# Reservar tempo para deslocamento, operações e saída da sala.
	if gasto+180.0>=ORCAMENTO:
		return
	var p: Dictionary = s.lay.portal_sala("estufa")
	if p.is_empty():
		indicadores.falhas_rotas += 1
		return
	ir(Vector2i(p.retorno),"cima","mao")
	if not _andar_ate(Vector2i(p.portas[0]),"fazenda") or s.loc!="estufa":
		indicadores.falhas_rotas += 1
		return
	var posto: Dictionary = _posto_interno("estufa")
	if not posto.is_empty() and _rota_sala(Vector2i(posto.cell)) and s.loc=="estufa":
		s.facing=String(posto.dir)
		if Obras.est_prontos(s)>0:
			var r: Dictionary = Obras.est_colher(s)
			if r.ok:
				gasto+=5.0
				for k in r.itens:
					var n: int = int(r.itens[k])
					indicadores.vasos_colhidos+=n
					indicadores.colheitas_estufa[k]=int(indicadores.colheitas_estufa.get(k,0))+n
		while cid!="" and gasto+30.0<ORCAMENTO and Obras.est_motivo(s,cid)=="":
			if not Obras.est_plantar(s,cid).ok:
				break
			gasto+=5.0
			indicadores.vasos_plantados+=1
	else:
		indicadores.falhas_rotas += 1
	if s.loc=="estufa":
		var saida: Vector2i = Vector2i(p.saidas[0])
		if not _rota_sala(saida) or s.loc!="fazenda":
			indicadores.falhas_rotas+=1
	# O teste exige retorno físico. Não mascarar erro teleportando loc.
	_ultimo=s.celula()

func _operar_obras() -> void:
	var antes: float = gasto
	if "reforma_cabana" in alvos:
		_beneficiar()
	if "estufa" in alvos:
		_estufa()
	indicadores.tempo_servicos += gasto-antes
	if s.beneficio.size()>=Obras.capacidade_beneficio():
		indicadores.dias_fila_cheia+=1
	if s.estufa.size()>=Obras.est_cap():
		indicadores.dias_estufa_cheia+=1
