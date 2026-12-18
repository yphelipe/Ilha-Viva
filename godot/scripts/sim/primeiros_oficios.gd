extends RefCounted
## O mesmo lote de aves, ovos e ração atende o pátio e o abrigo.
const SALA = {
	"nome":"Casa das Poedeiras","w":16,"h":11,"fora":[18,8],"spawn":[7,9],
	"abre":0,"fecha":1600,"saida":[[7,10]],
	"rows":["################","################","################",
		"#ffffffffffffff#","#ffffffffffffff#","#ffffffffffffff#",
		"#ffffffffffffff#","#ffffffffffffff#","###ffffffffff###",
		"###ffffffffff###","#######f########"],
	"objetos":[
		{"id":"ninhos","x":2,"y":3,"bloqueia":[[0,0],[1,0],[2,0]]},
		{"id":"poleiro","x":10,"y":3,"bloqueia":[[0,0],[1,0],[2,0],[3,0]]},
		{"id":"graos","x":6,"y":6,"bloqueia":[[0,0],[1,0],[2,0]]},
		{"id":"sacos","x":5,"y":3,"bloqueia":[[0,0]]},
		{"id":"barril","x":7,"y":3,"bloqueia":[[0,0]]}]
}
const PECAS = ["ninhos","poleiro","graos"]
const PISTA = "pedi_vara"
const OVO = "ovo_do_terreiro"
const LANCE = "pescaria_inaugural"
const PEDIDO = "pedido_do_trapiche"

static func contexto(s:Object,c:Vector2i)->Dictionary:
	if s.tool_name()=="mao":
		var id:int = s.ave_no_alvo()
		if id>=0 and c==s.alvo():
			return s.cuidado_no_alvo(id)
		if c.y==3 and c.x in [2,3,4]:
			if s.ovos_prontos>0:
				return {"tipo":"ovos","ok":true,"rotulo":"Recolher %d · ninho"%s.ovos_prontos}
			if not s.chocando.is_empty():
				return ler("Ninhos", "Eclosão em %s. Reserve ração para as crias." % noites(s.chocando.min()))
			return ler("Ninhos",aves(s))
		if c.y==6 and c.x in [6,7,8]:
			if s.racao_pendente_aves()>0:
				return {"tipo":"alimentar","ok":int(s.inv.get("racao",0))>=s.Defs.RACAO_POR_GALINHA,
					"rotulo":"Servir ração · %d na mochila"%int(s.inv.get("racao",0))}
			if not s.pintos.is_empty() and not s.carreira.is_empty():
				var faltam:int = s.status_crias().noites_ate_adulto
				return ler("Cocho · crias alimentadas",
					"A próxima cria cresce em %s com ração." % noites(faltam))
			return ler("Cocho",aves(s))
		if c.y==3 and c.x in [10,11,12,13]:
			var qtd:int=s.galinhas+s.pintos.size()
			var dentro:=0
			for b in s.bando.birds:
				if b.abrigada: dentro+=1
			return ler("Poleiro · %d/%d vagas usadas"%[qtd,s.vagas_galinheiro],
				"%d no poleiro · %d por alimentar · %d chocando"%[dentro,s.racao_pendente_aves(),s.chocando.size()] if qtd else aves(s))
	return {"tipo":"nada","ok":false,"rotulo":""}

static func noites(n:int)->String:
	return "1 noite" if n==1 else "%d noites"%n

static func ler(t:String,msg:String)->Dictionary:
	return {"tipo":"ler","ok":true,"rotulo":t,"texto":msg}

static func orcamento(s:Object)->Dictionary:
	var ave:=0
	var pacote:=0
	for item in s.catalogo_mercearia():
		if item.id=="galinha": ave=item.preco
		if item.id=="racao": pacote=item.preco
	var comprar_ave:bool=s.galinhas+s.pintos.size()+s.chocando.size()+int(s.entregas.get("galinha",0))==0
	var comprar_racao:bool=int(s.inv.get("racao",0))+int(s.entregas.get("racao",0))<s.Defs.RACAO_POR_GALINHA
	var total:=ave*int(comprar_ave)+pacote*int(comprar_racao)
	return {"total":total,"falta":maxi(0,total-s.gold),"ave":ave,"racao":pacote if comprar_racao else 0}

static func aves(s:Object)->String:
	if s.ovos_prontos: return "Ninho à esquerda · venda os ovos na remessa."
	if s.galinhas+s.pintos.size()==0:
		if s.entregas.get("galinha",0):
			var pendente:=orcamento(s)
			if not pendente.racao: return "A ave chega amanhã · ração em estoque."
			return "Ave amanhã · ração %d na mercearia"%pendente.racao+(" · faltam %d"%pendente.falta if pendente.falta else "")
		if not s.chocando.is_empty(): return "Ovo chocando · compre ração com Lúcia."
		var o:=orcamento(s)
		var itens:String="Galinha %d + ração %d = %d"%[o.ave,o.racao,o.total] if o.racao else "Galinha %d · ração em estoque"%o.ave
		return "Mercearia · "+itens+(" · faltam %d"%o.falta if o.falta else " · já pode comprar")
	if s.racao_pendente_aves(): return "Ração na mercearia · sirva no cocho central."
	return "Bando alimentado · confira o ninho pela manhã."

static func local_teo(s:Object)->Vector2i:
	if s.vizinhos.presente("teo"): return s.vizinhos.celula("teo")
	return Vector2i(60,12)

static func onde(s:Object)->String:
	var local:String = s.lay.regiao(local_teo(s)).get("nome","na rua") if s.vizinhos.presente("teo") else "em casa"
	return "Vara a partir do dia 2 · Teo agora · "+local

static func guiar(s:Object):
	s.guia.marcar(s,local_teo(s),"Teo","Fale com Teo" if s.vizinhos.presente("teo") else "Entre na casa de Teo")
	s.guia.caderno="primeira_vara"

static func pesca(s:Object)->String:
	if not s.pesca_liberada(): return onde(s)
	if not s.prog.stats.has(LANCE): return "Mão na margem da lagoa · A para lançar a linha."
	if not s.prog.stats.get("receita_peixe",0): return "Deposite o peixe na remessa e durma para receber."
	if s.prog.stats.has(PEDIDO) and not s.pedido_ativo().is_empty() and s.pedido.dia==s.prog.stats[PEDIDO]:
		return "Teo quer %d × %s · entregue até o dia %d"%[s.pedido.qtd,s.Defs.ITENS[s.pedido.item].nome,s.pedido.prazo]
	return ""

## Pedido introdutório de uma unidade da espécie que o jogador já trouxe.
## Usa a mesma vaga, prazo e pagamento da vila sem antecipar as ofertas por perícia.
static func encomenda(s:Object)->bool:
	var st:Dictionary=s.prog.stats
	if not st.has(LANCE) or not st.get("receita_peixe",0) or st.has(PEDIDO): return false
	for item in ["carpa","bagre","truta"]:
		if not st.has("venda_cais_"+item) or not st.has("pescou_"+item) or not s.pedido_viavel(item,1): continue
		s.pedido={"item":item,"qtd":1,"dia":s.day,"prazo":s.day+s.Defs.PEDIDO_PRAZO_DIAS,"feito":false}
		st[PEDIDO]=s.day
		s.log.append("pedido_novo")
		s.log.append("aviso:"+pesca(s))
		return true
	return false
