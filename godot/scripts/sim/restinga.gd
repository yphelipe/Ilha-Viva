extends RefCounted
## Um canteiro à sombra da ráfia, sem alterar a malha navegável.
const MUDA:=Vector2i(26,59)
const CASCA:=Vector2i(31,61)
const LEITO:=Vector2i(46,61)
const PLANTAS:={MUDA:"viveiro_samambaia_26_59",CASCA:"viveiro_cafeeiro_31_61",LEITO:"viveiro_palmeira_rafia_46_61"}
const NOMES:={MUDA:"Samambaia",CASCA:"Cafeeiro",LEITO:"Canteiro da ráfia"}
const BROTO:="restinga_broto"
const COBERTURA:="restinga_casca"
const PLANTIO:="restinga_plantio"
const PODA:="restinga_poda"
const INTERVALO:=3

static func proximo(s:Object)->Vector2i:
	var st:Dictionary=s.prog.stats
	if not st.has(BROTO): return MUDA
	if not st.has(COBERTURA): return CASCA
	return LEITO

static func guiar(s:Object):
	var c:=proximo(s)
	var lado:=Vector2i.UP if c==CASCA else Vector2i.DOWN
	s.guia.marcar(s,c+lado,NOMES[c],"Mão para baixo · cascas" if c==CASCA else "Mão para cima · "+NOMES[c])

static func falta(s:Object)->int:
	var st:Dictionary=s.prog.stats
	if st.has(PODA): return maxi(0,st[PODA]+INTERVALO-s.day)
	return 1 if st.get(PLANTIO,s.day)==s.day else 0

static func contexto(s:Object,c:Vector2i)->Dictionary:
	if s.loc!="fazenda" or s.tool_name()!="mao" or s.lay.objeto_em(c)!=PLANTAS.get(c): return {}
	var alvo:=proximo(s)
	var acao:="guia"
	var texto:String="Restinga · guiar até "+NOMES[alvo]
	if c==alvo:
		match c:
			MUDA:
				acao="broto"
				texto="Separar muda de samambaia"
			CASCA:
				acao="casca"
				texto="Juntar cascas de café para cobertura"
			LEITO:
				if not s.prog.stats.has(PLANTIO):
					acao="plantar"
					texto="Plantar à sombra da ráfia"
				elif falta(s)>0:
					acao="esperar"
					texto="Canteiro · volte amanhã" if falta(s)==1 else "Canteiro · volte em %d dias"%falta(s)
				elif s.composto.residuos>=s.Compostagem.CAP:
					acao="cheio"
					texto="Sem espaço para resíduos"
				else:
					acao="podar"
					texto="Retirar folhas velhas · +1 resíduo"
	return {"tipo":"restinga","ok":true,"acao":acao,"rotulo":texto,"alvo":c,"dia":s.day}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	if ctx.get("tipo")!="restinga" or ctx!=s.contexto() or not s._pe_livre(s.pos):
		return {"tipo":"restinga","ok":false,"motivo":"nada_aqui"}
	var st:Dictionary=s.prog.stats
	var msg:String=ctx.rotulo
	match ctx.acao:
		"broto":
			st[BROTO]=s.day
			msg="Busque cascas sob o cafeeiro a leste"
		"casca":
			st[COBERTURA]=s.day
			msg="Cubra a muda junto à ráfia a leste"
		"plantar":
			st[PLANTIO]=s.day
			msg="Volte amanhã para retirar folhas velhas"
		"podar":
			s.Compostagem.colher(s.composto)
			st[PODA]=s.day
			msg="+1 resíduo na composteira · volte em 3 dias"
		"cheio": msg="Use os resíduos na composteira antes de voltar"
	if ctx.acao in ["broto","casca","guia"]: guiar(s)
	elif ctx.acao in ["plantar","podar"]: s.guia.definir(s,"")
	return {"tipo":"restinga","ok":true,"msg":msg}

static func validar(st:Dictionary,dia:int)->bool:
	var minimo:=1
	for id in [BROTO,COBERTURA,PLANTIO,PODA]:
		if not st.has(id): minimo=dia+1
		else:
			if st[id]<minimo or st[id]>dia: return false
			minimo=int(st[id])+int(id==PLANTIO)
	return true
