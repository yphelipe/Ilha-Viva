extends RefCounted
## O segundo capítulo usa o diário e a fila de cenas já persistidos pela carreira.
## A decisão é feita no mundo. Consultar o mapa ou abrir o diário nunca a registra.
const Defs = preload("res://scripts/sim/defs.gd")
const ORDEM := {
	"feminino": ["lua_casco","lua_medida","lua_corrente","lua_caderno"],
	"masculino": ["banca_molde","banca_receita","banca_convite","banca_mesa"]
}
const TITULOS := {"feminino":"As duas margens","masculino":"Receita de porta em porta"}
const ESCOLHA := "saga_escolha"
const COMENTARIO := "saga_comentario"
const RECEITA := "saga_prato_"
const OBJETOS := {
	"vs_barco":["Barco do rancho",Vector2i(49,45),"Ler o bilhete do casco"],
	"vs_descanso":["Banco da foz",Vector2i(41,48),"Terminar o mapa"],
	"vlenha1":["Lenha de Bento",Vector2i(73,15),"Procurar o molde"],
	"vvaral":["Varal de Lúcia",Vector2i(53,14),"Escolher a mercearia"],
	"vrack":["Secador de Teo",Vector2i(55,9),"Escolher os pescadores"],
	"vbanco2":["Banco da loja",Vector2i(51,18),"Abrir o livro da banca"]
}
const PONTOS := [
	{"nome":"Curva do rio","celula":Vector2i(12,47),"chegada":"Regador para a esquerda"},
	{"nome":"Foz do rio","celula":Vector2i(20,53),"chegada":"Regador para baixo"}
]
const ROTEIRO := {
	"lua_casco":["vs_barco"], "lua_caderno":["vs_descanso"],
	"banca_molde":["vlenha1"], "banca_convite":["vvaral","vrack"], "banca_mesa":["vbanco2"]
}

static func _ativo(s: Object) -> bool:
	return not s.carreira.is_empty() and ORDEM.has(s.avatar) and s.historia_guiada() and "epilogo_origem" in s.prog.historia_vista and not s.prog.historia_pendente("epilogo_origem")

static func _proximo(s: Object) -> String:
	if not _ativo(s):
		return ""
	for id in ORDEM[s.avatar]:
		if s.prog.historia_pendente(id):
			return ""
		if not id in s.prog.historia_vista:
			return id
	return ""

static func _opcao(s: Object) -> int:
	return int(s.prog.stats.get(ESCOLHA,0))

static func _prato(s: Object) -> String:
	for item in Defs.ITENS:
		if s.prog.stats.has(RECEITA+item):
			return String(Defs.ITENS[item].nome).to_lower()
	return "prato"

static func continuacao(s: Object) -> Dictionary:
	var chave := _proximo(s)
	if chave.is_empty():
		return {}
	var alvos := []
	var dica := ""
	for obj in ROTEIRO.get(chave,[]):
		var ref: Array = OBJETOS[obj]
		alvos.append({"nome":ref[0],"celula":ref[1],"chegada":"Mão para cima"})
	match chave:
		"lua_casco":
			dica = "No Rancho da Foz, examine o barco com a mão livre."
		"lua_medida":
			dica = "Use o regador na curva ou na foz. O primeiro ponto dá nome ao mapa."
			alvos = PONTOS.duplicate(true)
		"lua_corrente":
			var outro: Dictionary = PONTOS[2-_opcao(s)]
			dica = "Compare a outra margem. %s · %s." % [outro.nome,outro.chegada]
			alvos.append(outro.duplicate())
		"lua_caderno":
			dica = "Abra o mapa no banco perto do rancho com a mão livre."
		"banca_molde":
			dica = "Examine a pilha de lenha de Bento, ao lado da oficina."
		"banca_receita":
			dica = "Cozinhe um prato no fogão de casa. A receita vai para o livro."
			var casa: Array = s.lay.mundo.destinos.casa
			alvos.append({"nome":"Casa","celula":Vector2i(casa[0],casa[1]),"chegada":"Entre e use o fogão"})
		"banca_convite":
			dica = "Publique a receita no varal de Lúcia ou no secador de Teo com a mão livre."
		"banca_mesa":
			dica = "Leia a resposta no banco à direita da porta da mercearia."
	return {"id":"capitulo_origem","titulo":TITULOS[s.avatar],"texto":dica,
		"atual":ORDEM[s.avatar].find(chave),"meta":ORDEM[s.avatar].size(),"alvos":alvos}

static func _pronto(s: Object) -> bool:
	if not _ativo(s):
		return false
	var fim: String = ORDEM[s.avatar].back()
	return fim in s.prog.historia_vista and not s.prog.historia_pendente(fim)

## A anotação do banco continua mudando com a ilha. Projeções usam as mesmas
## consultas da pesca, das vendas e do calendário. Nenhum prêmio extra.
static func _boletim(s: Object) -> String:
	if s.avatar == "feminino":
		if _opcao(s) == 1:
			return "Curva · Amanhã, %s. Depois, %s." % [s.previsao(),s.clima_do_dia(s.day+2)]
		var p: Dictionary = s.previsao_pesca("enseada")
		return "Foz · %d peixes hoje. Previsão de %d amanhã." % [p.hoje,p.amanha]
	if _opcao(s) == 1:
		var f: Dictionary = s.proxima_feira()
		var quando := "hoje" if f.dias==0 else "em %d dia%s" % [f.dias,"" if f.dias==1 else "s"]
		return "Feira %s · +%d%% em %s." % [quando,f.feira.bonus,f.feira.premia]
	var peixe: Dictionary = s.previsao_pesca("enseada")
	return "Pescadores · " + ("sem pesca por ora." if peixe.comum=="" else "%s em alta na enseada. Preço de venda %d." % [Defs.ITENS[peixe.comum].nome,s.valor_item(peixe.comum,1)])

static func legado(s: Object) -> Dictionary:
	if not _pronto(s):
		return {}
	var primeira := _opcao(s)==1
	var titulo := "Mapa da Curva" if primeira else "Mapa da Foz"
	var texto := "As crianças marcam a chuva." if primeira else "As crianças contam os peixes."
	if s.avatar == "masculino":
		titulo = "Caderno da mercearia" if primeira else "Caderno do cais"
		texto = "Primeira receita da banca, %s." % _prato(s)
	return {"titulo":titulo,"texto":texto+" "+_boletim(s)}

static func _registrar(s: Object, id: String, escolha: int=0) -> void:
	if not s.prog.enfileirar_historia(id):
		return
	s.prog.stats["saga_"+id] = s.day
	if escolha:
		s.prog.stats[ESCOLHA] = escolha
	s.log.append("evento:"+id)

static func leitura(s: Object, obj: String, ctx: Dictionary) -> void:
	if s.tool_name()!="mao" or not OBJETOS.has(obj) or not _ativo(s):
		return
	var chave := _proximo(s)
	if obj in ROTEIRO.get(chave,[]):
		ctx.rotulo = OBJETOS[obj][2]
		if chave=="banca_convite":
			ctx.detalhe_hud = "Decide quem recebe a receita"
		return
	if obj==ROTEIRO[ORDEM[s.avatar].back()][0] and _pronto(s):
		ctx.rotulo = "Consultar o caderno"
		ctx.texto = _boletim(s)
		ctx["boletim"] = true

static func observar(s: Object, c: Vector2i) -> void:
	if s.loc!="fazenda" or s.tool_name()!="mao" or c!=s.alvo():
		return
	var obj: String = s.lay.gatilho(c).get("obj","")
	var chave := _proximo(s)
	if not obj in ROTEIRO.get(chave,[]) or not s._pe_livre(s.pos):
		return
	_registrar(s,chave,ROTEIRO[chave].find(obj)+1 if chave=="banca_convite" else 0)

## Aceita também as casas vizinhas da margem indicada. Não exige esvaziar
## o regador de propósito e não rouba o abastecimento de quem precisa dele.
static func margem(s: Object, c: Vector2i) -> int:
	if s.avatar!="feminino" or s.loc!="fazenda" or s.tool_name()!="regador" or s.alvo()!=c:
		return 0
	if not _proximo(s) in ["lua_medida","lua_corrente"] or s.lay.habitat(c)!="enseada":
		return 0
	var trecho := 0
	if Rect2i(10,46,3,4).has_point(c):
		trecho = 1
	elif Rect2i(18,53,6,2).has_point(c):
		trecho = 2
	return trecho if trecho!=_opcao(s) and s._pe_livre(s.pos) else 0

static func medir(s: Object, c: Vector2i) -> void:
	var trecho := margem(s,c)
	if trecho:
		_registrar(s,_proximo(s),trecho if _opcao(s)==0 else 0)

static func receita(s: Object, item: String) -> void:
	if _proximo(s)!="banca_receita" or Defs.ITENS.get(item,{}).get("tipo")!="prato":
		return
	if s.loc!="casa" or not s.lay.sala_fogao(s.alvo()) or not s._pe_livre(s.pos):
		return
	_registrar(s,"banca_receita")
	s.prog.stats[RECEITA+item] = s.day

static func reacao(s: Object, id: String) -> String:
	if not _pronto(s) or s.prog.stats.has(COMENTARIO):
		return ""
	if s.avatar=="feminino" and id=="teo":
		return "O mapa da Curva já ganhou a primeira mancha de chuva. A turma fez questão de guardar." if _opcao(s)==1 else "Hoje vi três crianças de cócoras na foz. Estavam contando os peixes do seu mapa."
	if s.avatar=="masculino":
		if _opcao(s)==1 and id=="lucia":
			return "Quem entra aqui pede duas coisas. Uma sacola e a sua receita de %s." % _prato(s)
		if _opcao(s)==2 and id=="teo":
			return "Ontem o cais inteiro cheirava a %s. Cada barco trouxe uma versão da sua receita." % _prato(s)
	return ""

static func paginas(s: Object, id: String, base: Array) -> Array:
	if not id in ORDEM.get(s.avatar,[]):
		return base
	var primeira := _opcao(s)==1
	var out := base.duplicate(true)
	if id=="lua_medida" and not primeira:
		out[0].quem = "Mapa da Foz"
	for pagina in out:
		if pagina.has("alternativa"):
			if not primeira:
				pagina.texto = pagina.alternativa
			pagina.erase("alternativa")
		if pagina.texto.contains("{prato}"):
			pagina.texto = pagina.texto.replace("{prato}",_prato(s))
	return out

## Os IDs seguem a fila de histórias da versão antiga. Datas e escolha viajam
## nas estatísticas. O save anterior não cria uma decisão ao ser carregado.
static func valido(prog: Dictionary, dia: int, avatar: String, inicio: int) -> bool:
	var st: Dictionary = prog.get("stats",{})
	var hist: Array = prog.get("historia",[])
	var ids: Array = ORDEM.get(avatar,[])
	var itens := []
	var n := 0
	var ultimo := hist.find("epilogo_origem")
	var anterior := inicio
	for chave in ORDEM:
		for id in ORDEM[chave]:
			var indice := hist.find(id)
			if indice<0:
				continue
			if chave!=avatar or not inicio or ultimo<0 or indice<=ultimo or hist.count(id)!=1 or ids.find(id)!=n:
				return false
			if st.has("narrativa_pendente:"+hist[ultimo]) or int(st.get("saga_"+id,-1))<anterior:
				return false
			ultimo = indice
			anterior = int(st["saga_"+id])
			if anterior>dia:
				return false
			n += 1
	for k in st:
		if not k.begins_with("saga_"):
			continue
		if k==ESCOLHA:
			if not int(st[k]) in [1,2]:
				return false
		elif k==COMENTARIO:
			if n!=4 or st.has("narrativa_pendente:"+hist[ultimo]) or int(st[k])<anterior or int(st[k])>dia:
				return false
			var vizinho := "lucia" if avatar=="masculino" and int(st.get(ESCOLHA,0))==1 else "teo"
			if int(st.get("conversou_"+vizinho,0))<1:
				return false
		elif k.begins_with(RECEITA):
			var item: String = k.trim_prefix(RECEITA)
			if Defs.ITENS.get(item,{}).get("tipo")!="prato" or int(st.get("cozinhou_"+item,0))<1 or int(st[k])!=int(st.get("saga_banca_receita",-1)):
				return false
			itens.append(item)
		elif not k.trim_prefix("saga_") in ids or not k.trim_prefix("saga_") in hist:
			return false
	if st.has(ESCOLHA)!=(n>=(2 if avatar=="feminino" else 3)):
		return false
	if avatar=="masculino":
		return itens.size()==(1 if n>=2 else 0) and (n==0 or (int(st.get("memoria_lugar_vlenha1",0))>=1 and int(st.memoria_lugar_vlenha1)<=int(st.saga_banca_molde)))
	if not itens.is_empty() or n>0 and (int(st.get("memoria_lugar_vs_barco",0))<1 or int(st.memoria_lugar_vs_barco)>int(st.saga_lua_casco)):
		return false
	if n>=2 and int(st.get("encher",0))<mini(2,n-1):
		return false
	return n<4 or (int(st.get("memoria_lugar_vs_descanso",0))>=1 and int(st.memoria_lugar_vs_descanso)<=int(st.saga_lua_caderno))
