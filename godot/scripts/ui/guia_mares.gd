extends RefCounted
## O caderno lê o mesmo estado que a interação em campo. Abrir ou consultar
## a página não aceita pedidos, reserva ingredientes nem desloca o jogador.
const UI=preload("res://scripts/ui/estilo.gd")
const Guia=preload("res://scripts/sim/guia_mundo.gd")
const Mesa=preload("res://scripts/sim/mesa_mares.gd")
const OURO:=Color("ffd674")
const AGUA:=Color("a8f0e4")

static func mare(s:Object) -> String:
	var hora:=int(s.minute/60.0)%24
	var ate:int=[6,12,18,0][int(hora/6)]
	return ("Maré alta" if s.Mares.alta(s) else "Maré baixa")+" até %02dh"%ate

static func pista(s:Object,id:String) -> String:
	match id:
		"baixio":
			return mare(s)+"   ·   Examine na baixa e pesque na alta. Use a mão para cima."
		"mesa_mares":
			return "Mesa ao norte   ·   Leve 1 peixe e 1 ovo na mochila. Use a mão para cima."
	return "Banca ao norte   ·   Abasteça a feira ou recolha o pedido com a mão para cima."

static func passo(s:Object) -> Array:
	match s.Mares.estado(s):
		"inicio":
			return ["Ler a maré","Examine a água do baixio na maré baixa.","baixio"]
		"pesca":
			if not s.pesca_liberada():
				return ["Pedir uma vara","Converse com Teo a partir do segundo dia.","teo"]
			return ["Pescar no baixio","Fisgue um peixe na maré alta. Guarde um para o caldo.","baixio"]
		"mudas":
			match s.Viveiro.estado(s):
				"fechado":
					return ["Abrir o viveiro","Abra a passagem na travessia alta. Depois, semeie a oeste.","travessia"]
				"aberto":
					return ["Preparar o canteiro","Semeie no viveiro da Foz e deixe as mudas crescerem uma noite.","viveiro"]
			return ["Deixar as mudas crescerem","Volte amanhã com peixe e ovo. Mantenha o canteiro intacto.","casa"]
		"cozinha":
			if Mesa.peixe(s)=="":
				return ["Fazer o caldo","Falta um peixe na mochila. Pesque durante a maré alta.","baixio"]
			if int(s.inv.get("ovo",0))==0:
				return ["Buscar um ovo","Recolha no galinheiro. Alimente as galinhas no dia anterior.","casa"]
			return ["Fazer o caldo","Deixe as mudas no viveiro e cozinhe na mesa da maré.","mesa_mares"]
		"escolha":
			return ["Escolher o destino","Cada opção usa o caldo e as mudas. Decida no local com a mão.","mesa_mares","banca_mares"]
		"espera":
			return ["Aguardar a encomenda","O pedido estará na banca amanhã.","casa"]
		"premio":
			return ["Passar pela banca","O pedido está pronto. Recolha a recompensa na banca.","banca_mares"]
	return ["Encomenda concluída","Outra rodada começa amanhã no baixio, na maré baixa.","casa"]

static func abrir(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var p:=passo(s)
	var corpo:Control=menu.corpo
	var fonte:Font=menu.fonte
	UI.rotulo(corpo,fonte,Vector2.ZERO,"Feira das Marés   ·   "+mare(s),OURO).name="horario_mares"
	UI.rotulo(corpo,fonte,Vector2(0,15),"Baixa das 6h às 12h e das 18h à meia-noite. Alta nos demais horários.")
	UI.rotulo(corpo,fonte,Vector2(0,38),p[0],AGUA).name="etapa_mares"
	UI.rotulo(corpo,fonte,Vector2(0,53),p[1])
	var id:=Mesa.peixe(s)
	var peixe:String="falta peixe" if id=="" else s.Defs.ITENS[id].nome
	var ovo:String="1 ovo" if s.inv.get("ovo",0)>0 else "falta ovo"
	var etapa:String=s.Mares.estado(s)
	if etapa=="escolha":
		UI.rotulo(corpo,fonte,Vector2(0,77),"Caldo pronto e mudas no viveiro",OURO)
		UI.rotulo(corpo,fonte,Vector2(0,92),"Guarde o caldo na mochila até decidir onde servir.")
	elif etapa in ["espera","premio","fim"]:
		UI.rotulo(corpo,fonte,Vector2(0,77),"Pedido da comunidade",OURO)
		var premio:="3 rações na primeira feira. Depois, 1 por rodada."
		UI.rotulo(corpo,fonte,Vector2(0,92),premio)
	else:
		UI.rotulo(corpo,fonte,Vector2(0,77),"Caldo na mesa   ·   1 peixe e 1 ovo da mochila",OURO)
		UI.rotulo(corpo,fonte,Vector2(0,92),"Para a panela   ·   "+peixe+"   ·   "+ovo+"   ·   Caldos prontos   %d"%s.inv.get("caldo_peixe",0))
	var opcao:String=s.Mares.escolha(s)
	var texto:="Mesa · +2 sementes para casa. Banca · +1 adubo ao servir a vila."
	if opcao!="" and etapa in ["espera","premio","fim"]:
		texto="Colheita reservada em casa." if opcao=="casa" else "Feira abastecida."
	UI.rotulo(corpo,fonte,Vector2(0,112),texto,AGUA)
	UI.rotulo(corpo,fonte,Vector2(0,129),"Rodadas concluídas   %d"%s.Mares.ciclos(s))
	for i in range(p.size()-2):
		var destino:String=p[2+i]
		UI.botao(corpo,fonte,Vector2(i*145,161),Vector2(140,28),"Guiar · "+Guia.NOMES[destino],menu._guiar.bind(destino),false).name="mares_"+destino
	UI.botao(corpo,fonte,Vector2(301,161),Vector2(108,28),"Voltar às rotas",menu._ir.bind("rotas"),false).name="mares_voltar"
	menu.status.text="Guiar mostra o caminho. A escolha só acontece ao usar a mão no local."
