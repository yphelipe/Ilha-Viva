extends RefCounted
## Cada entrega dos circuitos abre uma pequena horta. A pessoa da vez traz
## sementes e reveza a rega. O jogador escolhe onde investir o adubo.
const D = preload("res://scripts/sim/defs.gd")
const C = preload("res://scripts/sim/circuitos.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const Lar = preload("res://scripts/sim/lar.gd")
const LOCAIS := {
	"casa":[Vector2i(6,8),"nabo","Teo"],
	"pasto":[Vector2i(23,29),"milho","Vola"],
	"pomar":[Vector2i(19,42),"batata_doce","Soa"],
	"rancho":[Vector2i(44,46),"mandioca","Bento"],
	"cozinha":[Vector2i(51,19),"tomate","Lúcia"],
	"nascente":[Vector2i(66,11),"nabo","Ria"],
	"lago":[Vector2i(108,11),"mandioca","Ria"],
	"clareira":[Vector2i(99,10),"abobora","Tovo"],
	"enseada":[Vector2i(94,27),"batata_doce","Tovo"],
	"acampamento":[Vector2i(116,25),"milho","Soa"]
}
const CALDO := "caldo_partilhado"
const PREFIXO := "horta_vila_"
const CAMPOS := ["inicio","idade","rega","rebrotou","colheita"]

static func chave(id: String, campo: String) -> String:
	return PREFIXO+campo+"_"+id

static func ficha(s: Object,id: String) -> Dictionary:
	if not LOCAIS.has(id) or s.carreira.is_empty() or not s.prog.stats.has(C.CHAVE+id):
		return {}
	var dados: Array=LOCAIS[id]
	var st: Dictionary=s.prog.stats
	var cu: String=dados[1]
	var dias: int=D.CROPS[cu].dias
	var inicio: int=st.get(chave(id,"inicio"),0)
	var idade: int=st.get(chave(id,"idade"),0)
	var parceiro: String="Mialy" if id=="casa" and Lar.fase(s)>=2 else dados[2]
	var vez: bool=inicio>0 and (s.day-inicio)%2==1
	var agua: bool=s.clima=="chuva" or vez or st.get(chave(id,"rega"),0)==s.day
	var etapa: String
	if inicio==0:
		etapa="1 adubo" if s.estacao() in D.CROPS[cu].estacoes else "Fora de época"
	elif idade>=dias:
		etapa="Colher"
	elif not agua:
		etapa="Regar"
	else:
		etapa="Rega de "+parceiro if vez and s.clima!="chuva" else "Regado"
	return {"id":id,"c":dados[0],"cu":cu,"nome":D.CROPS[cu].nome,"parceiro":parceiro,"dias":dias,"idade":idade,"inicio":inicio,"agua":agua,"etapa":etapa}

static func contexto(s: Object,c: Vector2i) -> Dictionary:
	if s.loc!="fazenda" or s.tool_name() not in ["mao","regador"]:
		return {}
	for id in LOCAIS:
		if c!=LOCAIS[id][0]:
			continue
		var f:=ficha(s,id)
		if f.is_empty():
			return {}
		var acao: String=f.etapa
		var dica: String=f.nome+" · "+acao
		var tipo: String="horta_info"
		if acao=="1 adubo" and s.tool_name()=="mao":
			tipo="horta_semear"
			dica="Plantar "+f.nome+" · 1 adubo"
		elif acao=="Colher" and s.tool_name()=="mao":
			tipo="horta_colher"
		elif acao=="Regar" and s.tool_name()=="regador":
			tipo="horta_regar"
		return {"tipo":tipo,"posto":id,"rotulo":dica,"ok":true}
	return {}

static func usar(s: Object,ctx: Dictionary) -> Dictionary:
	var id: String=ctx.posto
	var tipo: String=ctx.tipo
	var f:=ficha(s,id)
	var st: Dictionary=s.prog.stats
	var r: Dictionary={"tipo":tipo,"ok":false,"motivo":"nada_aqui"}
	if f.is_empty() or ctx!=contexto(s,s.alvo()):
		return r
	match tipo:
		"horta_semear":
			if not Tx.lotes(s,["inv"],[{"adubo":1}],[{}]).ok:
				return {"tipo":tipo,"ok":false,"motivo":"horta_adubo"}
			st[chave(id,"inicio")]=s.day
			r.msg=f.parceiro+" trouxe sementes de "+f.nome.to_lower()
			s._ev("semeou_vila")
		"horta_regar":
			var gasto: int=s.custo_energia("regar")
			if s.water<=0 or s.energy<gasto:
				r.motivo="regador_vazio" if s.water<=0 else "sem_energia"
				return r
			s.water-=1
			s.energy-=gasto
			st[chave(id,"rega")]=s.day
			r.msg="Regado · "+str(f.idade+1)+"/"+str(f.dias)
		"horta_colher":
			if not Tx.lotes(s,["inv"],[{}],[{f.cu:1}]).ok:
				r.motivo="limite_quantidade"
				return r
			r.msg="+1 "+f.nome+" · "+f.parceiro
			st[chave(id,"colheita")]=s.day
			if id=="casa" and Lar.fase(s)>=2:
				s.log.append("aviso:Mialy quer trocar um nabo por sementes. Encontre-a à mesa.")
			if f.cu=="tomate" and not st.has(chave(id,"rebrotou")):
				st[chave(id,"rebrotou")]=s.day
				st[chave(id,"idade")]=3
				r.msg="+1 tomate · nova florada"
			else:
				_limpar(st,id)
			s.ganha_xp("agricultura",2)
			s._ev("colheu_vila")
			s._ev("colheu_vila_"+id)
		_:
			r.msg=f.parceiro+" · "+ctx.rotulo
	r.ok=true
	return r

static func _limpar(st: Dictionary,id: String) -> void:
	for campo in ["inicio","idade","rega","rebrotou"]:
		st.erase(chave(id,campo))

static func noite(s: Object) -> void:
	var estacao_seguinte: int=(s.day/D.DIAS_ESTACAO)%4
	for id in LOCAIS:
		var f:=ficha(s,id)
		if f.is_empty() or f.inicio==0:
			continue
		if estacao_seguinte not in D.CROPS[f.cu].estacoes:
			_limpar(s.prog.stats,id)
		elif f.agua and f.idade<f.dias:
			s.prog.stats[chave(id,"idade")]=f.idade+1

static func validar(st: Dictionary,dia: int,carreira: bool) -> bool:
	if st.has(CALDO) and (not carreira or not Solo.inteiro(st[CALDO],1,dia) or int(st[CALDO])%7!=2):
		return false
	var permitidas: Dictionary={}
	for id in LOCAIS:
		for campo in CAMPOS:
			permitidas[chave(id,campo)]=id
	for k in st:
		if not String(k).begins_with(PREFIXO):
			continue
		if not carreira or not permitidas.has(k) or not Solo.inteiro(st[k],1,dia):
			return false
		var id: String=permitidas[k]
		var inicio: int=st.get(chave(id,"inicio"),0)
		var abriu: int=st.get(C.CHAVE+id,dia+1)
		if k==chave(id,"colheita"):
			if st[k]<abriu:
				return false
			continue
		var cu: String=LOCAIS[id][1]
		if inicio<abriu or ((dia-1)/D.DIAS_ESTACAO)%4 not in D.CROPS[cu].estacoes:
			return false
		if k==chave(id,"idade") and (st[k]>D.CROPS[cu].dias or st[k]>dia-inicio):
			return false
		if k==chave(id,"rega") and st[k]<inicio:
			return false
		if k==chave(id,"rebrotou") and (cu!="tomate" or st[k]!=st.get(chave(id,"colheita"),0) or st[k]<inicio+6 or st.get(chave(id,"idade"),0)<3):
			return false
	return true

static func encontro(s: Object,id: String) -> bool:
	if id not in ["lucia","bento"] or s.loc!="fazenda" or s.carreira.is_empty() or not s._perto_do_morador(id):
		return false
	if s.day%7!=2 or s.minute<1220 or s.minute>=1300 or s.clima not in ["sol","nublado"] or not s.feira_evento().is_empty() or s.prog.stats.get(CALDO,0)==s.day:
		return false
	for nome in ["lucia","bento"]:
		if not s.vizinhos.presente(nome) or s.vizinhos.celula(nome).distance_to(Vector2i(54,19))>2:
			return false
	return true

static func servir(s: Object,id: String,cu: String) -> String:
	if cu not in ["milho","tomate","nabo"] or not encontro(s,id):
		return ""
	if not Tx.lotes(s,["inv"],[{cu:1}],[{}]).ok:
		return ""
	s.prog.stats[CALDO]=s.day
	s.energy=mini(s.energy+25,s.energia_max())
	for nome in ["lucia","bento"]:
		s.vizinhos._ganha(nome,15)
	s._ev("jantar_vila")
	if Lar.fase(s)>=2:
		return "Mialy reparte o pão. Bento mede as fatias com os dedos. Ninguém sai perdendo."
	return {"milho":"Lúcia raspa o fundo da panela. É lá que o milho fica mais doce.","tomate":"Bento corta o tomate fino como uma folha. Aprendeu com a avó.","nabo":"Entre um gole e outro, Lúcia ensina a aproveitar até as folhas."}[cu]
