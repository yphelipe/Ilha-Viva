extends RefCounted
## Vigia das correntes. Cada etapa registra o dia da ação, nunca uma contagem de visitas.
const Ponta=preload("res://scripts/sim/ponta_costa.gd")
const Redes=preload("res://scripts/sim/casa_redes.gd")
const Mares=preload("res://scripts/sim/feira_mares.gd")
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const Solo=preload("res://scripts/sim/manejo_solo.gd")
const POSTO:=Vector2i(112,51)
const INICIO:="vigia_baixa"
const OBRA:="vigia_bento"
const ALTA:="vigia_alta"
const FIM:="vigia_teo"
const PAUSA:="vigia_pausa"
const PEDIDO:={"madeira":2,"aloe":1}

static func fase(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if st.has(FIM):
		return "aberta"
	if st.has(ALTA):
		return "volta"
	if st.has(OBRA):
		return "obra" if s.day==st[OBRA] else "livro"
	return "marca" if st.has(INICIO) else "inicio"

static func entrega(st:Dictionary)->bool:
	return st.has(OBRA) and int(st.get(Redes.ULTIMA,0))>int(st[OBRA])

static func pista(s:Object)->String:
	var st:Dictionary=s.prog.stats
	match fase(s):
		"inicio":
			if Ponta.lidas(st)<3:
				return "Leia as placas do caminho, do mirante e do bosque."
			return "Registre a baixa no extremo norte do mirante."
		"marca":
			if st[INICIO]==s.day:
				return "Durma. Amanhã, procure Bento com 2 madeiras e 1 aloe."
			return "Leve 2 madeiras e 1 aloe a Bento. Escolha Vigia."
		"obra":
			return "Bento monta a mesa. Prepare peixe na Casa das Redes."
		"livro":
			return "Volte na alta e anote a nova linha da água."
		"volta":
			if not entrega(st):
				return "Entregue peixe seco no secador da Casa das Redes."
			return "Converse com Teo e escolha Vigia para abrir o livro."
	return "Descanse no mirante uma vez por dia para recuperar 12 de energia."

static func contexto(s:Object)->Dictionary:
	if s.loc!="fazenda" or s.tool_name()!="mao" or s.facing!="cima" or s.alvo()!=POSTO:
		return {}
	var st:Dictionary=s.prog.stats
	var alta:=Mares.alta(s)
	var r:={"ok":false,"tipo":"vigia_info","rotulo":"Vigia das correntes","detalhe_hud":pista(s)}
	match fase(s):
		"inicio":
			if Ponta.lidas(st)==3:
				if alta:
					r.rotulo="Baixa às 6h e às 18h"
				else:
					return {"ok":true,"tipo":"vigia_baixa","rotulo":"Marcar a baixa","detalhe_hud":"Iniciar Vigia das correntes"}
		"livro":
			if alta:
				return {"ok":true,"tipo":"vigia_alta","rotulo":"Registrar a alta","detalhe_hud":"Compare a água com a marca"}
			r.rotulo="Alta do meio-dia às 18h"
		"aberta":
			if st.get(PAUSA,0)==s.day:
				r.rotulo="Novo descanso amanhã"
			elif s.energy>=s.energia_max():
				r.rotulo="Energia completa"
			else:
				return {"ok":true,"tipo":"vigia_pausa","rotulo":"Descansar na Vigia","detalhe_hud":"Até +12 energia · uma vez ao dia"}
			r.detalhe_hud="Maré alta" if alta else "Maré baixa"
	return r

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	if not ctx.ok or contexto(s)!=ctx or s.contexto()!=ctx or not s._pe_livre(s.pos):
		return {"ok":false,"tipo":ctx.tipo,"motivo":"nada_aqui"}
	var r:={"ok":true,"tipo":ctx.tipo}
	match ctx.tipo:
		INICIO:
			r.msg="Baixa marcada · Bento amanhã"
		ALTA:
			r.msg="Alta anotada · procure Teo" if entrega(s.prog.stats) else "Alta anotada · entregue peixe seco"
		PAUSA:
			var ganho:=mini(12,s.energia_max()-s.energy)
			s.energy+=ganho
			r.msg="Brisa do mar · +%d energia"%ganho
	s.prog.stats[ctx.tipo]=s.day
	return r

static func presente(s:Object,id:String)->bool:
	return id in ["teo","bento","lucia"] and s.prog.stats.has(INICIO) and s._perto_do_morador(id) and (s.loc!="fazenda" or not s.vizinhos.andando(id))

static func pode(s:Object,id:String)->bool:
	if not presente(s,id):
		return false
	var st:Dictionary=s.prog.stats
	if id=="bento" and fase(s)=="marca" and s.day>st[INICIO]:
		return s.inv.get("madeira",0)>=2 and s.inv.get("aloe",0)>=1
	return id=="teo" and fase(s)=="volta" and entrega(st)

static func fala(s:Object,id:String)->String:
	var f:=fase(s)
	var ela:bool=s.avatar=="feminino"
	if id=="bento":
		if pode(s,id):
			return "Tua ideia de riscar o nível no esteio é boa. Faço a mesa até amanhã com 2 madeiras e 1 aloe. Combinado?"
		if f=="marca":
			return "O gel da aloe assenta as fibras. Procure galhos na areia. "+pista(s)
		if f=="obra":
			return "Já prendi a primeira tábua. Deixa o trançado secar até amanhã."
		return "Passei a marcar as alturas no esteio. O sal não apaga um entalhe."
	if id=="lucia":
		if f=="aberta":
			return "Agora leio a maré antes de pôr água no fogo. A turma chega do cais com o caldo no ponto."
		return "O peixe leva uma noite no secador, mesmo com chuva. Entregue ali depois que a mesa ficar pronta."
	if pode(s,id):
		return "A linha do sal e o dia da entrega, juntos! Posso deixar teu registro aberto para os outros barcos?"
	if f=="aberta":
		return "Vi pegadas miúdas ao lado das nossas. Alguém já veio consultar o livro."
	if f=="marca":
		return "Você leu a água pelas folhas boiando. Meu pai usava uma lasca de casco." if ela else "Você contou o intervalo entre as ondas. Meu pai contava as batidas no casco."
	return "Leve uma captura à Casa das Redes. "+pista(s)

static func confirmar(s:Object,id:String)->String:
	if not pode(s,id):
		return ""
	if id=="bento":
		if not Tx.lotes(s,["inv"],[PEDIDO],[{}]).ok:
			return ""
		s.prog.stats[OBRA]=s.day
		return "Vou levar as tábuas até a ponta. A partir de amanhã, registre a alta no livro entre meio-dia e 18h."
	s.prog.stats[FIM]=s.day
	s.vizinhos._ganha("teo",10)
	s._eventos_amizade()
	var marca:="Desenhei tua folha na capa." if s.avatar=="feminino" else "Anotei teu compasso na capa."
	return marca+" +10 amizade. Descanse na Vigia uma vez por dia para recuperar até 12 de energia."

static func validar(st:Dictionary,dia:int)->bool:
	var ordem:=[INICIO,OBRA,ALTA,FIM,PAUSA]
	for k in st:
		if String(k).begins_with("vigia_") and k not in ordem:
			return false
	var minimo:=1
	for chave in ordem:
		if not st.has(chave):
			minimo=dia+1
			continue
		if not Solo.inteiro(st[chave],minimo,dia):
			return false
		minimo=int(st[chave])+int(chave in [INICIO,OBRA])
	if st.has(INICIO):
		for id in Ponta.NOTAS:
			if not Solo.inteiro(st.get("memoria_lugar_"+id),1,int(st[INICIO])):
				return false
	if st.has(FIM):
		return entrega(st) and int(st.get(Redes.PRIMEIRA,dia+1))<=int(st[FIM])
	return true
