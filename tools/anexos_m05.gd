extends "soleiras_m05.gd"
## Cenários isolados. O estoque e o histórico da etapa são preparados
## antes da porta, sem simular uma carreira inteira. Dentro do prédio só
## o trajeto da mão livre move o corpo. A ação é a mesma de A/Espaço.
const R = F.Natureza.R
const V = F.Natureza.V
const CAD = {
	"tinturaria": [[2,7,"tinturaria"]],
	"secagem": [[10,6,"fibras"]],
	"trancado": [[3,6,"fibras"]],
	"apiario": [[4,5,"extrair"],[12,5,"envasar"]],
	"cura": [[6,5,"escaldar"],[13,5,"abafar"]],
	"estufim": [[4,6,"estaquia"],[13,5,"irrigar"]],
	"entreposto": [[5,4,"pesar"],[15,7,"expedir"]],
	"estufa": [[3,7,"estufa"]],
	"celeiro": [[2,6,"silo"]]
}
var acoes := 0
var retomadas := 0

## Medição da planta estática. Não conta atores transitórios e não
## usa uma saída como atalho para ligar alas separadas.
func planta(s: Object, id: String, inicio: Vector2i) -> void:
	var sala: Dictionary = s.lay.sala_dados(id)
	var livres := 0
	for y in int(sala.h):
		for x in int(sala.w):
			if not s.lay.sala_bloqueada(Vector2i(x,y),id): livres += 1
	var fila := [inicio]
	var vistos := {inicio:true}
	while not fila.is_empty():
		var c: Vector2i = fila.pop_back()
		if s.lay.sala_saida(c,id): continue
		for d: Vector2i in F.Defs.DIRS.values():
			var v := c+d
			if vistos.has(v) or s.lay.sala_bloqueada(v,id): continue
			vistos[v] = true
			fila.append(v)
	conferir(vistos.size()==livres,"piso isolado")
	print("PLANTA ",id," ",sala.w,"x",sala.h," livres=",livres," ligadas=",vistos.size())

func posicionar(s: Object, alvo: Vector2i) -> bool:
	var trajeto := Caminho.new()
	var frente := alvo + Vector2i.DOWN
	trajeto.planejar(s, frente)
	if not andar(s, trajeto, s.loc, frente): return false
	s.facing = "cima"
	return conferir(s.alvo() == alvo and s._pe_livre(s.pos), "mira ou apoio " + str(alvo))

func servir(avatar: String, id: String) -> void:
	caso = avatar + " " + id
	var s := preparar(avatar, id, "sul_a" if id in ["estufa","celeiro"] else "")
	s.day = 5
	var p: Dictionary = s.lay.portal_sala(id)
	var st: Dictionary = s.prog.stats
	var ouro: int = s.gold
	if avatar=="feminino": planta(s,id,p.entrada)
	match id:
		"tinturaria": s.inv.flor = 1
		"secagem","trancado":
			var datas: Array = [1,1] if id=="secagem" else [1,1,1,2,2]
			for i in datas.size(): st[F.Fibras.MARCOS[i]] = datas[i]
		"apiario":
			st[F.Natureza.VISTA] = 1
			s.inv.favo_serra = 2
		"cura": s.inv.vagem_verde = 1
		"estufim","entreposto":
			st[R.Horto.ABERTURA] = 1
			if id=="estufim": s.inv.salicornia = 1
			else:
				s.inv.muda_salina = 1
				s.inv.nabo = 1
		"estufa": s.inv.semente_nabo = 1
		"celeiro": s.inv.racao = 3
	if not cruzar(s,p.portas[0],id,p.entrada): return
	for passo in CAD[id]:
		var alvo := Vector2i(passo[0],passo[1])
		if not posicionar(s,alvo): return
		var ctx: Dictionary = s.contexto()
		if not conferir(ctx.ok and ctx.get("op",ctx.tipo)==passo[2],str([alvo,ctx])): return
		var r: Dictionary = s.usar()
		if not conferir(r.ok,str(r)): return
		if id=="estufa" and not conferir(F.ObrasProp.est_plantar(s,"nabo").ok,"vaso"): return
		if passo[2]=="extrair":
			s.minute += 30 # avançar apenas o prazo da centrífuga
		acoes += 1
	var volta := F.new()
	var erro: String = volta.de_dict(s.para_dict())
	if not conferir(erro=="" and volta.loc==id and volta.celula()==s.celula(), "retomada " + erro): return
	retomadas += 1
	st = volta.prog.stats
	match id:
		"tinturaria": conferir(F.Tinturaria.fase(volta)==1 and volta.inv.get("flor",0)==0, "semeadura")
		"secagem": conferir(F.Fibras.fase(volta)==F.Fibras.MOLHADA, "tendal")
		"trancado": conferir(F.Fibras.fase(volta)==F.Fibras.TROCAR, "faixa")
		"apiario": conferir(volta.inv.get("mel_serra",0)==1 and volta.inv.get("favo_serra",0)==0,"mel")
		"cura": conferir(st.get(V.ARCA)==volta.day and not st.has(V.TINA),"arca")
		"estufim": conferir(st.get(R.REGA)==volta.day and st.has(R.CORTE),"estaca")
		"entreposto": conferir(volta.gold==ouro+R.PRECO and not st.has(R.PESO) and st.get(R.ENVIO)==volta.day,"despacho")
		"estufa": conferir(volta.estufa.size()==1 and volta.estufa[0].c=="nabo","plantio")
		"celeiro": conferir(volta.silo==3 and volta.inv.get("racao",0)==0,"ração")
	if not cruzar(volta,p.saidas[0],"fazenda",p.retorno): return
	print("ANEXO ",caso," ",p.retorno," ",CAD[id])

func ruina(avatar: String) -> void:
	for etapa in ["ruina","andamento","pronta"]:
		caso = avatar + " cabana " + etapa
		var s := F.new()
		s.avatar = avatar
		s.tool_idx = F.Defs.TOOLS.find("mao")
		if etapa!="ruina":
			s.obras.reforma_cabana = {"estado":etapa,"lote":"","pedido":1,"pronta":4}
			s.day = 4 if etapa=="pronta" else 3
		s.pos = F._centro(Vector2i(48,10))
		if not conferir(s._pe_livre(s.pos),"travessa da loja"): continue
		var alvo := Vector2i(46,9 if etapa=="pronta" else 8)
		if not posicionar(s,alvo): continue
		var ctx: Dictionary = s.contexto()
		var esperado: String = {"ruina":"obra","andamento":"obra_info","pronta":"beneficio"}[etapa]
		if not conferir(ctx.tipo==esperado,str(ctx)): continue
		var ouro: int = s.gold
		if etapa=="ruina":
			conferir(F.ObrasProp.bloqueio(s,ctx.projeto,ctx.lote)=="pre_dia","trava do dia 1")
		if etapa=="andamento": conferir(ctx.rotulo.contains("amanhã"),"prazo")
		conferir(s.usar().ok==(etapa!="andamento") and s.loc=="fazenda","serviço no exterior")
		conferir(s.gold==ouro,"cobrança na consulta")
		var caminho := Caminho.new()
		caminho.planejar(s,Vector2i(48,10))
		if not andar(s,caminho,"fazenda",Vector2i(48,10)): continue
		print("CABANA ",caso," ",ctx.rotulo)

func _init() -> void:
	for avatar in ["feminino","masculino"]:
		for id in CAD: servir(avatar,id)
		ruina(avatar)
	conferir(acoes==26 and retomadas==18 and trocas==36,"cobertura incompleta")
	print("ANEXOS_M05 acoes=",acoes," recargas=",retomadas," trocas=",trocas," quadros=",quadros," falhas=",falhas)
	if falhas==0: print("ANEXOS_M05_OK")
	quit(int(falhas>0))
