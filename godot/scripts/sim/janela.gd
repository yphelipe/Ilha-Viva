extends RefCounted
## Dois vasos de Almir. As datas guardam as regas reais, não o tempo
## decorrido. Ausência, chuva ou sono extra não regam o vaso dentro de casa.
const D = preload("res://scripts/sim/defs.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
# Índices estáveis no save, independentes da ordem do catálogo.
const CULTURAS := ["nabo","milho","tomate","mandioca","batata_doce","abobora"]
const LIVRO := "janela_colecao"
const LOTE := 3

static func ao_alcance(s: Object) -> bool:
	return s.loc=="casa" and s.tool_name()=="mao" and s.celula() in [Vector2i(7,4),Vector2i(8,4)] and s._pe_livre(s.pos)

static func perto(s: Object) -> bool:
	return s.facing=="cima" and ao_alcance(s)

static func chave(i:int) -> String:
	return "janela_%d_" % i

static func cultura(s:Object,i:int) -> String:
	var n := int(s.prog.stats.get(chave(i)+"tipo",0))
	return CULTURAS[n-1] if n>0 and n<=CULTURAS.size() else ""

static func estado(s:Object,i:int) -> String:
	var k:=chave(i)
	var st:Dictionary=s.prog.stats
	if not st.has(k+"tipo"):
		return "vazio"
	if st.has(k+"rega"):
		return "pronto" if s.day>int(st[k+"rega"]) else "brotou"
	return "seco" if s.day>int(st[k+"inicio"]) else "regado"

static func guardou(s:Object,cu:String) -> bool:
	var idx:=CULTURAS.find(cu)
	return idx>=0 and (int(s.prog.stats.get(LIVRO,0)) & (1<<idx))!=0

static func total(s:Object) -> int:
	var n:=0
	for cu in CULTURAS:
		if guardou(s,cu):
			n+=1
	return n

# Exigir o estado exibido pelo botão evita colher e replantar com um toque repetido.
static func agir(s:Object,i:int,esperado:String,cu:String) -> String:
	if i not in [0,1] or not perto(s) or cu not in CULTURAS or esperado!=estado(s,i):
		return "Aproxime-se da janela e confira o vaso."
	var st:Dictionary=s.prog.stats
	var k:=chave(i)
	var n:=CULTURAS.find(cu)
	if esperado!="vazio" and cultura(s,i)!=cu:
		return "Confira a planta deste vaso."
	match esperado:
		"vazio":
			if s.water<1:
				return "Encha o regador no poço."
			var custo:Dictionary={}
			custo[cu]=1
			if not Tx.lotes(s,["inv"],[custo],[{}]).ok:
				return "Falta uma unidade na mochila."
			st[k+"tipo"]=n+1
			st[k+"inicio"]=s.day
			s.water-=1
		"seco":
			if s.water<1:
				return "Encha o regador no poço."
			s.water-=1
			st[k+"rega"]=s.day
		"pronto":
			var entrada:Dictionary={}
			entrada[D.CROPS[cu].semente_item]=LOTE
			if not Tx.lotes(s,["inv"],[{}],[entrada]).ok:
				return "Abra espaço na mochila. As sementes ficam aqui."
			st[LIVRO]=int(st.get(LIVRO,0)) | (1<<n)
			for campo in ["tipo","inicio","rega"]:
				st.erase(k+campo)
		_:
			return "A terra ainda está úmida."
	return ""

static func validar(st:Dictionary,dia:int) -> bool:
	var permitidos:=[LIVRO]
	if int(st.get(LIVRO,0)) >= (1<<CULTURAS.size()):
		return false
	for i in 2:
		var k:=chave(i)
		permitidos.append_array([k+"tipo",k+"inicio",k+"rega"])
		if not st.has(k+"tipo"):
			if st.has(k+"inicio") or st.has(k+"rega"):
				return false
			continue
		var inicio:=int(st.get(k+"inicio",0))
		if int(st[k+"tipo"])>CULTURAS.size() or inicio<=0 or inicio>dia:
			return false
		if st.has(k+"rega") and (int(st[k+"rega"])<=inicio or int(st[k+"rega"])>dia):
			return false
	for k in st:
		if String(k).begins_with("janela_") and (k not in permitidos or not Tx.quantidade_valida(st[k]) or int(st[k])<1):
			return false
	return true
