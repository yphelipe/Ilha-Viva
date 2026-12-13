extends RefCounted
## Desafio opcional no quadro. Estatísticas cumulativas só contam a partir da inscrição.
const Coop=preload("res://scripts/sim/cooperativa_vila.gd")
const Solo=preload("res://scripts/sim/manejo_solo.gd")
const Q=preload("res://scripts/sim/queijaria.gd")
const S=preload("res://scripts/sim/secador.gd")
const DIAS:=7
const ROTAS:={
	1:{"nome":"Horta da vila","metas":[["plantar",4,"Plantios"],["colher",4,"Colheitas"]],
		"dica":"O nabo precisa de quatro noites com rega. Confira a estação."},
	2:{"nome":"Do vale ao cais","metas":[[Q.TOTAL,1,"Queijo entregue"],[S.TOTAL,2,"Lotes recolhidos no cais"]],
		"dica":"Use Mapa e Lista. A cura leva duas noites e cada lote leva uma."}}
const PREMIOS:={1:["adubo",3,"3 adubos"],2:["racao",8,"8 rações"]}
const R:="semv_rota"
const DIA:="semv_dia"
const A:="semv_a"
const B:="semv_b"
const FIM:="semv_conclusao"
const P:="semv_premio"
const COMENTARIO:="semv_comentario"
const BASES:=[A,B]
const AUTORES:={1:"lucia",2:"bento"}
const REACOES:={
	1:{
		1:"Quatro colheitas e mais adubo! Vou reservar uma página só pra você no meu caderno.",
		2:"Quatro colheitas e ração! Quando a vó sacudia a lata, eu corria junto com as galinhas."
	},
	2:{
		1:"Depois da prensa e do cais, adubo? Meu pai também trocava o formão pela enxada.",
		2:"A prensa range, o cais estala. Mas é a lata de ração que põe o terreiro inteiro de pé!"
	}
}

static func avancos(st:Dictionary)->Array:
	var rota:Dictionary=ROTAS[int(st[R])]
	var valores:=[]
	for i in 2:
		var meta:Array=rota.metas[i]
		valores.append(int(st.get(meta[0],0))-int(st[BASES[i]]))
	return valores

static func cumpriu(st:Dictionary)->bool:
	var v:=avancos(st)
	var m:Array=ROTAS[int(st[R])].metas
	return v[0]>=m[0][1] and v[1]>=m[1][1]

static func estado(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if not st.has(R):
		return "livre"
	var passou:bool=s.day>=st[DIA]+DIAS
	if st.has(P):
		return "livre" if passou else "recebido"
	if st.has(FIM):
		return "premio"
	if passou:
		return "expirou"
	return "premio" if cumpriu(st) else "ativo"

static func iniciar(s:Object,id:int)->bool:
	if not ROTAS.has(id) or s.day>100000-DIAS+1 or estado(s) not in ["livre","expirou"] or not Coop.acesso(s):
		return false
	var st:Dictionary=s.prog.stats
	st[R]=id
	st[DIA]=s.day
	for i in 2:
		st[BASES[i]]=int(st.get(ROTAS[id].metas[i][0],0))
	st.erase(FIM)
	st.erase(P)
	st.erase(COMENTARIO)
	return true

## Preserva o direito ao prêmio mesmo que o quadro esteja fechado no último dia.
static func ao_dormir(s:Object)->void:
	var st:Dictionary=s.prog.stats
	if not st.has(R) or st.has(FIM) or s.day>=st[DIA]+DIAS:
		return
	if cumpriu(st):
		st[FIM]=s.day
		s.log.append("aviso:Desafio cumprido! Escolha o prêmio no quadro.")
	elif s.day==st[DIA]+DIAS-1:
		s.log.append("aviso:Prazo encerrado. Tente de novo no quadro.")
	else:
		s.log.append("aviso:"+resumo(s))

static func resumo(s:Object)->String:
	var st:Dictionary=s.prog.stats
	var rota:Dictionary=ROTAS[int(st[R])]
	var v:=avancos(st)
	return "%s · %d/%d e %d/%d · dia %d de 7"%[rota.nome,mini(v[0],rota.metas[0][1]),rota.metas[0][1],mini(v[1],rota.metas[1][1]),rota.metas[1][1],s.day-st[DIA]+1]

static func retirar(s:Object,id:int)->bool:
	if not PREMIOS.has(id) or estado(s)!="premio" or not Coop.acesso(s):
		return false
	var p:Array=PREMIOS[id]
	if not s._receber(p[0],p[1]):
		return false
	var st:Dictionary=s.prog.stats
	if not st.has(FIM):
		st[FIM]=s.day
	st[P]=id
	return true

## O bilhete pode ser relido. A conversa vem uma vez por prêmio, mesmo
## com resgate tardio, se ainda não houve outra inscrição.
static func comentar(s:Object,id:String,fala:Dictionary,texto_base:String)->void:
	var st:Dictionary=s.prog.stats
	if not st.has(P) or st.has(COMENTARIO) or AUTORES[int(st[R])]!=id:
		return
	# Só há espaço no diálogo cotidiano. Não consumir a reação ao adiá-la.
	if fala.texto!=texto_base or fala.get("mesa",false) or s.feira_aberta() or not s._perto_do_morador(id):
		return
	if s.vizinhos.amizades[id].conversas<=1 or s.prog.proxima_historia()!="":
		return
	if fala.pontos>0 and s.vizinhos.DADOS[id].aniversario==[s.estacao(),s.dia_da_estacao()]:
		return
	var pedido:Dictionary=s.pedido_ativo()
	if not pedido.is_empty() and s.dono_pedido(pedido)==id and pedido.prazo==s.day:
		return
	fala.texto=REACOES[int(st[R])][int(st[P])]
	fala.expressao="feliz"
	fala.semana=true
	st[COMENTARIO]=s.day


## Uma única permuta em toda a partida, independente da semana escolhida.
## A prévia mostra exatamente quais peixes e quantos nabos selecionados saem.
const TROCA:="semv_troca_dia"
const VIA:="semv_troca_via"
const PEIXES:=["bagre","carpa","truta"]
const CESTO:={"queijo_fresco":1,"milho":2}
const NABOS:=8
const PESCA:=8
const FLORES:=4

static func oferta(s:Object,id:int)->Dictionary:
	var sai:={}
	var falta:=0
	var especiais:=0
	if id==1:
		sai={"nabo":NABOS}
		var estoque:=int(s.inv.get("nabo",0))
		falta=maxi(0,NABOS-estoque)
		especiais=maxi(0,mini(estoque,NABOS)-(estoque-Coop.Tx.quantidade(s.selecionados,"inv","nabo")))
	elif id==2:
		sai={"flor":FLORES}
		falta=PESCA
		for peixe in PEIXES:
			var quantidade:=mini(falta,int(s.inv.get(peixe,0)))
			if quantidade>0:
				sai[peixe]=quantidade
				falta-=quantidade
	else:
		return {}
	var motivo:=""
	if s.prog.stats.has(TROCA):
		motivo="Você já recebeu a cesta da vila."
	elif not Coop.acesso(s):
		motivo="Use o quadro das 8h às 18h, fora da feira."
	elif id==1 and falta>0:
		motivo="Nabos na mochila   %d de %d"%[NABOS-falta,NABOS]
	elif id==2 and (falta>0 or s.inv.get("flor",0)<FLORES):
		motivo="Peixes   %d de %d     Flores   %d de %d"%[PESCA-falta,PESCA,mini(FLORES,int(s.inv.get("flor",0))),FLORES]
	elif not Coop.Tx.lotes(s,["inv"],[sai],[CESTO],false,false,false).ok:
		motivo="Confira o espaço na mochila."
	return {"sai":sai,"especiais":especiais,"motivo":motivo,"dia":s.day}

static func trocar(s:Object,id:int,previa:Dictionary={})->bool:
	var atual:=oferta(s,id)
	if atual.is_empty() or atual.motivo!="" or (not previa.is_empty() and previa!=atual):
		return false
	if not Coop.Tx.lotes(s,["inv"],[atual.sai],[CESTO]).ok:
		return false
	s.prog.stats[TROCA]=s.day
	s.prog.stats[VIA]=id
	return true

static func validar(st:Dictionary,dia:int)->bool:
	if st.has(TROCA)!=st.has(VIA):
		return false
	if st.has(TROCA) and (not Solo.inteiro(st[TROCA],1,dia) or not Solo.inteiro(st[VIA],1,2)):
		return false
	for k in st:
		if String(k).begins_with("semv_") and k not in [R,DIA,A,B,FIM,P,COMENTARIO,TROCA,VIA]:
			return false
	if st.has(COMENTARIO) and (not st.has(P) or not Solo.inteiro(st.get(FIM),1,dia) or not Solo.inteiro(st[COMENTARIO],int(st[FIM]),dia)):
		return false
	if not st.has(R):
		return not (st.has(DIA) or st.has(A) or st.has(B) or st.has(FIM) or st.has(P))
	if not Solo.inteiro(st[R],1,2) or not Solo.inteiro(st.get(DIA),1,mini(dia,100000-DIAS+1)):
		return false
	for i in 2:
		var chave:String=ROTAS[int(st[R])].metas[i][0]
		if not Solo.inteiro(st.get(BASES[i]),0,int(st.get(chave,0))):
			return false
	if st.has(P) and (not st.has(FIM) or not Solo.inteiro(st[P],1,2)):
		return false
	return not st.has(FIM) or (Solo.inteiro(st[FIM],int(st[DIA]),mini(dia,int(st[DIA])+DIAS-1)) and cumpriu(st))

## O quadro acompanha a produção, inclusive quando uma máquina já estava
## trabalhando antes da inscrição. Só a entrega e as retiradas dão pontos.
static func andamento(s:Object)->Array[String]:
	var st:Dictionary=s.prog.stats
	if estado(s)!="ativo" or st[R]!=2:
		return []
	var v:=avancos(st)
	var cura:=Q.estado(s)
	var secagem:=S.estado(s)
	var queijo:="Queijo entregue."
	var noites_q:=0
	if v[0]<1:
		noites_q=Q.NOITES
		match cura:
			"cesta":
				noites_q=0
				queijo="Leve o queijo à mercearia ou ao rancho."
			"pronto":
				noites_q=0
				queijo="Retire o queijo na prensa ao lado da oficina."
			"curando":
				noites_q=int(st[Q.INICIO])+Q.NOITES-s.day
				queijo="Queijo em cura. Volte amanhã." if noites_q==1 else "Queijo em cura. Faltam duas noites."
			_:
				queijo="Leve o queijo à prensa junto à oficina." if s.inv.get(Q.QUEIJO,0)>0 else "Falta queijo fresco. Veja a cabana ou a Troca da vila."
				if st.has(TROCA) and s.inv.get(Q.QUEIJO,0)==0:
					queijo="Processe dois leites na cabana para fazer o queijo."
	var cais:="Dois lotes já recolhidos."
	var noites_s:=maxi(0,2-int(v[1]))
	if noites_s>0:
		var lado:="à direita" if S.receita(s)=="laranja" else "à esquerda"
		match secagem:
			"pronto":
				noites_s-=1
				cais="No cais, retire o lote "+lado+"."
			"secando": cais="Amanhã, retire o lote "+lado+" no cais."
			"inicio": cais="Monte o secador no cais com 4 madeiras e 2 pedras."
			"base": cais="Cubra o lado direito com 2 madeiras e 1 pedra."
			_: cais="Seque um milho à esquerda ou uma laranja à direita."
	var disponiveis:=int(st[DIA])+DIAS-1-int(s.day)
	var minimo:=maxi(noites_q,noites_s)
	var prazo:="Volte ao quadro quando concluir as duas metas."
	if minimo>disponiveis:
		prazo="O tempo de preparo excede o prazo. Tente na próxima semana."
	elif minimo==disponiveis and minimo>0:
		prazo="Prazo justo. Mantenha as máquinas em uso nesta noite."
	return [queijo,cais,prazo]
