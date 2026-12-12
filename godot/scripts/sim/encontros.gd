extends RefCounted
## As escolhas são explícitas. Os locais já têm pegada no mapa e ação de leitura.
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const Campo = preload("res://scripts/sim/campo_ria.gd")
const G = preload("res://scripts/sim/gado.gd")
const BANCO := "vbanco1"
const POSTO := "mb_caixote_216"
const DIA := "laco_teo_dia"
const PASSOS := ["laco_teo_banco","laco_teo_namoro","laco_teo_noivado","laco_teo_casamento"]
const AJUDA := "laco_teo_ajuda"
const ULTIMA := "laco_teo_cuidado"
const PRIMEIRA := "viveiro_primeira"
const TROCA := "viveiro_troca"
const FODY := "viveiro_fody"
const ABRIGO := "viveiro_abrigo"
const ESCOLHAS := ["sentar","namorar","noivar","casar"]
const MINIMOS := [100,350,600,850]
const TITULOS := ["O banco gasto","Duas linhas na água","Uma flor na canoa","Votos na praça","Nossa casa"]
const SEMENTES := ["milho","tomate","abobora","batata_doce"]

static func etapa(st: Dictionary) -> int:
	for i in PASSOS.size():
		if not st.has(PASSOS[i]):
			return i
	return PASSOS.size()

static func local(s: Object) -> String:
	if s.carreira.is_empty() or s.loc!="fazenda" or s.tool_name()!="mao":
		return ""
	var c: Vector2i = s.alvo()
	var id: String = s.lay.objeto_em(c)
	# Preserva a placa na metade esquerda e a prioridade das conversas.
	if id not in [BANCO,POSTO] or not s.lay.gatilho(c).is_empty():
		return ""
	return id

static func horario(s: Object) -> String:
	if not s.feira_do_dia().is_empty():
		return "Hoje tem feira. Volte em outro dia."
	if s.clima in ["chuva","neve"]:
		return "Teo está abrigado. Volte em um dia seco."
	if disponivel(s):
		return "Teo já chegou ao poço. Vá até o banco."
	return "Almoço perto do poço. Aguarde Teo na praça."

static func disponivel(s: Object) -> bool:
	if not s.feira_do_dia().is_empty() or not s.vizinhos.presente("teo"):
		return false
	if s.clima in ["chuva","neve"]:
		return false
	# Ao partir ele ainda passa perto do poço. Consulte também a parada vigente.
	var tipo: String = s.vizinhos.estado.teo.get("tipo_rotina","")
	if tipo in ["","feira","abrigo"]:
		return false
	var i: int = s.vizinhos._alvo_wp("teo",tipo,s.minute)
	var destino = s.vizinhos._entradas("teo",tipo)[i].cell
	return destino==[58,21] and s.vizinhos.celula("teo").distance_squared_to(Vector2i(58,21))<=1

static func proximo(s: Object) -> String:
	var n := etapa(s.prog.stats)
	if n==4:
		return "Encontro na praça · Ajuda em casa"
	if s.prog.stats.get(DIA,0)==s.day:
		return "Volte outro dia para continuar."
	if s.vizinhos.amizades.teo.pontos<MINIMOS[n]:
		return "%d de amizade para a próxima conversa." % MINIMOS[n]
	if n==2 and s.inv.get("flor",0)<1:
		return "Traga uma flor para o pedido."
	if n==3:
		if s.prog.nivel_mel("casa")<1:
			return "Combine a ampliação da casa com Bento."
		if s.day-s.prog.stats[PASSOS[2]]<7:
			return "Faltam %d dias para os votos." % (7-s.day+s.prog.stats[PASSOS[2]])
	return ""

static func conversar(s: Object, acao: String) -> String:
	var st: Dictionary = s.prog.stats
	if local(s)!=BANCO or not disponivel(s):
		return ""
	var n := etapa(st)
	if acao=="amizade" and n>=2:
		for i in range(1,PASSOS.size()):
			st.erase(PASSOS[i])
		s.Lar.separar(st)
		s.vizinhos.morar(false)
		st.erase(AJUDA)
		st.erase(ULTIMA)
		st[DIA] = s.day
		return "Teo guarda a aliança de conchas. “Ainda quero dividir este banco com você, como amigo.”"
	if st.get(DIA,0)==s.day:
		return ""
	if acao=="almoco":
		if not Tx.lotes(s,["inv"],[{"laranja":1}],[{}]).ok:
			return ""
		st[DIA] = s.day
		s.vizinhos._ganha("teo",25)
		return "Teo reparte os gomos. “Fica com o último. Gosto de ter companhia enquanto a vila almoça.”"
	if n>=4 or acao!=ESCOLHAS[n] or proximo(s)!="":
		return ""
	if n==2 and not Tx.lotes(s,["inv"],[{"flor":1}],[{}]).ok:
		return ""
	st[PASSOS[n]] = s.day
	if n==3:
		s._ev("votos_praca")
	st[DIA] = s.day
	return [
		"“Meu pai entalhou este banco. Eu passava a tarde contando barcos daqui.” Teo abre espaço ao seu lado.",
		"“Quero, sim. Amanhã trago duas linhas. E se nada morder, a gente conversa.”",
		"“Aceito!” Teo guarda a flor no chapéu. “Vamos contar à vila e escolher um dia daqui a uma semana?”",
		"À sombra da praça, vocês trocam votos. “Quando o vento mudar, vamos remar juntos.” Combinem os cuidados em Diário → Hoje → Vila."
	][n]

static func combinar(s: Object) -> bool:
	var st: Dictionary = s.prog.stats
	if etapa(st)!=4:
		return false
	if st.has(AJUDA):
		st.erase(AJUDA)
	else:
		st[AJUDA] = s.day
	return true

static func amanhecer(s: Object) -> void:
	var st: Dictionary = s.prog.stats
	if not st.has(AJUDA) or not s.feira_do_dia().is_empty() or st.get(ULTIMA,0)==s.day:
		return
	for z in s.gado:
		if G.escovar(z,s.day):
			st[ULTIMA] = s.day
			s.log.append("aviso:Teo escovou "+G.nome(z.id)+" antes de sair para pescar.")
			return

static func semente(s: Object) -> String:
	return SEMENTES[s.estacao()]

static func trocar(s: Object, cultivo: String) -> bool:
	var st: Dictionary = s.prog.stats
	if local(s)!=POSTO or cultivo!=semente(s) or s.day-int(st.get(TROCA,-7))<7:
		return false
	var qtd := 4 if st.has(ABRIGO) else 2
	if not Tx.lotes(s,["inv"],[{"flor":1}],[{"semente_"+cultivo:qtd}]).ok:
		return false
	st[TROCA] = s.day
	if not st.has(PRIMEIRA):
		st[PRIMEIRA] = s.day
	return true

static func instalar(s: Object) -> bool:
	var st: Dictionary = s.prog.stats
	if local(s)!=POSTO or not st.has(PRIMEIRA) or not st.has(Campo.ROTACAO) or st.has(ABRIGO):
		return false
	if not Tx.lotes(s,["inv"],[{"madeira":3,"pedra":2}],[{}]).ok:
		return false
	st[ABRIGO] = s.day
	return true

static func escuta(s: Object) -> String:
	if not s.prog.stats.has(ABRIGO):
		return "Prepare o abrigo."
	if Campo.feito(s,FODY):
		return "Canto anotado nesta estação."
	if s.clima in ["chuva","neve"] or s.minute<420 or s.minute>=600:
		return "Procure o fody das 7h às 10h em tempo seco."
	return ""

static func observar(s: Object) -> bool:
	if local(s)!=POSTO or escuta(s)!="":
		return false
	s.prog.stats[FODY] = s.day
	s.vizinhos._ganha("ria",15)
	return true

static func validar(st: Dictionary, dia: int, carreira: bool) -> bool:
	var chaves := [DIA,AJUDA,ULTIMA,PRIMEIRA,TROCA,ABRIGO,FODY]+PASSOS
	for k in st:
		if k.begins_with("laco_teo_") or k.begins_with("viveiro_"):
			if not carreira or k not in chaves or not Solo.inteiro(st[k],1,dia):
				return false
	var anterior := 0
	for k in PASSOS:
		if st.has(k) and (not st.has(DIA) or st[k]<=anterior or st[k]>st[DIA]):
			return false
		anterior = int(st.get(k,dia))
	if st.has(PASSOS[3]) and st[PASSOS[3]]-st[PASSOS[2]]<7:
		return false
	for k in [AJUDA,ULTIMA]:
		if st.has(k) and (etapa(st)!=4 or st[k]<st[PASSOS[3]]):
			return false
	if st.has(PRIMEIRA)!=st.has(TROCA) or st.get(TROCA,0)<st.get(PRIMEIRA,0):
		return false
	if st.has(FODY) and (not st.has(ABRIGO) or st[FODY]<st[ABRIGO]):
		return false
	if st.has(ABRIGO) and (not st.has(PRIMEIRA) or not st.has(Campo.ROTACAO) or st[ABRIGO]<maxi(st[PRIMEIRA],st[Campo.ROTACAO])):
		return false
	return true
