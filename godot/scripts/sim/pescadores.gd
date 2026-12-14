extends RefCounted
## A malha e a corda pertencem ao barco, sem criar estoque negociável.
const CHAVE:="rede_do_teo"
const MARGEM:=Vector2i(93,28)
const PAGA:=45
enum {CONVITE,CARTA,RECOLHER,CORDA,REMENDAR,ENTREGA,FEITO}
const PASSOS:=["Fale com Teo junto ao barco de manhã","Leia a carta na mesa do Teo",
	"Siga a areia a leste e recolha a rede na água","Porta à esquerda do fogão · pegue a corda no cesto",
	"Galpão · remende a rede na bancada","Leve a rede a Teo","Rede entregue ao Teo"]
const ROTULOS:=["","Seguir a carta","Puxar a rede","Separar corda","Remendar a rede","",""]

static func fase(s:Object)->int:
	return int(s.prog.stats.get(CHAVE,0))

static func validar(st:Dictionary)->bool:
	return not st.has(CHAVE) or (typeof(st[CHAVE]) in [TYPE_INT,TYPE_FLOAT] and st[CHAVE]==int(st[CHAVE]) and st[CHAVE]>=CARTA and st[CHAVE]<=FEITO)

static func falar(s:Object,esperada:int)->String:
	if fase(s)!=esperada or not s._perto_do_morador("teo"): return ""
	if esperada==CONVITE:
		s.prog.stats[CHAVE]=CARTA
		return "A corrente levou a rede do meu pai. Marquei a curva na carta, na mesa de casa. Dou 45 moedas pelo conserto."
	if esperada==ENTREGA:
		if not s._cabe_ouro(PAGA): return "Guardo as 45 moedas até caberem na sua bolsa."
		s.prog.stats[CHAVE]=FEITO
		s.gold+=PAGA
		return "Esse nó duplo… meu pai fazia igual. A rede já pode voltar ao mar! Aqui vão 45 moedas."
	return PASSOS[esperada]+"."

static func contexto(s:Object,c:Vector2i)->Dictionary:
	var f:=fase(s)
	var acao:=-1
	if s.loc=="teo" and c.y==6 and c.x in range(3,7):
		acao=CARTA
	elif s.loc=="remendos":
		if c.y==4 and c.x in [1,2]: acao=CORDA
		if c.y==6 and c.x in range(4,10): acao=REMENDAR
	elif s.loc=="fazenda" and c==MARGEM and f==RECOLHER:
		acao=RECOLHER
	if acao<0: return {}
	if acao!=f or s.tool_name()!="mao":
		var titulo:String={CARTA:"Carta náutica",REMENDAR:"Bancada de redes",CORDA:"Cesto de cordas",RECOLHER:"Rede do Teo"}[acao]
		var pista:String=PASSOS[f]
		if f==CONVITE and acao==CARTA: pista+=". Galpão pela porta à esquerda"
		if f==acao: pista="Use a mão. "+pista
		return {"tipo":"ler","ok":true,"rotulo":titulo,"texto":pista+".","faixa":true}
	return {"tipo":"reparo","ok":true,"rotulo":ROTULOS[f],"etapa":f,"alvo":c,"local":s.loc}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	if ctx.get("tipo")!="reparo" or ctx!=s.contexto() or not s._pe_livre(s.pos):
		return {"tipo":"reparo","ok":false,"motivo":"nada_aqui"}
	s.prog.stats[CHAVE]=fase(s)+1
	if OS.has_feature("android") and OS.is_debug_build() and fase(s)==ENTREGA:
		print("ILHA_VIVA_PESCADORES rede remendada")
	return {"tipo":"reparo","ok":true,"msg":PASSOS[fase(s)]}
