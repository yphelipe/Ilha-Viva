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
const BASES:=[A,B]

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

static func validar(st:Dictionary,dia:int)->bool:
	for k in st:
		if String(k).begins_with("semv_") and k not in [R,DIA,A,B,FIM,P]:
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
