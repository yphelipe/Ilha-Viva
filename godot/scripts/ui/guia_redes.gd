extends RefCounted
## As marcações são apenas orientação. O uso de cada posto continua
## dependendo da posição, do estoque e da ação com a mão em campo.
const UI=preload("res://scripts/ui/estilo.gd")
const TITULOS:={"terreno":"Terreno","obra":"Em obras","aberta":"Em operação","ampliando":"Em ampliação","ampliada":"Ampliada"}
const OURO:=Color("ffd674")
const VERDE:=Color("a8f0e4")

static func pista(s:Object) -> String:
	match s.Redes.estado(s):
		"terreno": return "Leve 2 madeiras e 1 pedra. No terreno, use a mão para cima."
		"obra","ampliando": return "Obra em curso. Volte depois de dormir."
	return "Veja os postos em Lista > Casa das Redes. Use a mão para cima."

static func _destino(menu:CanvasLayer,alvo:Vector2i,nome:String) -> void:
	menu.sim.guia.marcar(menu.sim,alvo+Vector2i.DOWN,nome,"Chegou · Mão para cima")
	menu.fechar_menu()

static func _linha(menu:CanvasLayer,n:int,id:String,nome:String,alvo:Vector2i,texto:String,detalhe:String) -> void:
	var y:=44+n*32
	var botao:=UI.botao(menu.corpo,menu.fonte,Vector2(0,y),Vector2(130,26),"Guiar · "+nome,_destino.bind(menu,alvo,nome),false)
	botao.name="redes_"+id
	UI.rotulo(menu.corpo,menu.fonte,Vector2(142,y),texto,VERDE)
	UI.rotulo(menu.corpo,menu.fonte,Vector2(142,y+13),detalhe)

static func abrir(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var r=s.Redes
	var estado:String=r.estado(s)
	var entregas:int=r.entregas(s)
	var lote:String=r.lote(s)
	UI.rotulo(menu.corpo,menu.fonte,Vector2.ZERO,"Casa das Redes   ·   "+TITULOS[estado],OURO).name="redes_estado"
	UI.rotulo(menu.corpo,menu.fonte,Vector2(0,16),"Madeira %d  ·  Pedra %d  ·  Entregas %d"%[s.inv.get("madeira",0),s.inv.get("pedra",0),entregas])
	UI.botao(menu.corpo,menu.fonte,Vector2(208,0),Vector2(86,25),"Guiar · Baixio",menu._guiar.bind("baixio"),false).name="redes_baixio"
	UI.botao(menu.corpo,menu.fonte,Vector2(300,0),Vector2(110,25),"Voltar às rotas",menu._ir.bind("rotas"),false).name="redes_voltar"
	var obra:="Construir o galpão"
	var prazo:="2 madeiras e 1 pedra. Fica pronto amanhã."
	match estado:
		"obra","ampliando":
			obra="Obra em andamento"
			prazo="Durma uma noite e volte ao galpão."
		"aberta":
			obra="Ampliar o galpão"
			if entregas==0:
				prazo="Primeiro, entregue um lote de peixe seco."
		"ampliada":
			obra="Galpão ampliado"
			prazo="Cada entrega deixa sobras para o bando."
	_linha(menu,0,"obra","Galpão",r.ALVO,obra,prazo)
	menu.status.text="Guiar não gasta nada. Ao chegar, use a mão para cima."
	if estado in ["terreno","obra"]:
		UI.rotulo(menu.corpo,menu.fonte,Vector2(0,88),"Depois da obra",OURO)
		UI.rotulo(menu.corpo,menu.fonte,Vector2(0,107),"Venda o peixe fresco na hora ou deixe um peixe secando por uma noite.")
		UI.rotulo(menu.corpo,menu.fonte,Vector2(0,125),"Entregue o lote seco para receber mais 24 moedas e 1 adubo.")
		UI.rotulo(menu.corpo,menu.fonte,Vector2(0,143),"O baixio fica a oeste. Na maré alta, leve a vara de Teo.")
		return
	var fresco:String=r.Mesa.peixe(s)
	var venda:="Traga um peixe na mochila."
	var detalhe:="Deixe um peixe aqui durante a noite."
	if fresco!="":
		var valor:int=s.preco_base_venda(fresco)
		venda="%s · %d moedas agora"%[s.Defs.ITENS[fresco].nome,s.valor_item(fresco,1)]
		detalhe="%s · %d moedas e 1 adubo amanhã"%[s.Defs.ITENS[fresco].nome,valor+r.BONUS]
	_linha(menu,1,"venda","Venda",r.VENDA,"Vender fresco",venda)
	var secar:="Secar para a feira"
	if lote!="vazio":
		var atual:String=r.ESPECIES[int(s.prog.stats[r.PEIXE])-1]
		secar=s.Defs.ITENS[atual].nome+(" em secagem" if lote=="secando" else " já pode ser entregue")
		detalhe="Pronto amanhã, mesmo com chuva." if lote=="secando" else "Entregue aqui por %d moedas e 1 adubo."%(s.preco_base_venda(atual)+r.BONUS)
	_linha(menu,2,"secagem","Secagem",r.SECAGEM,secar,detalhe)
	var feira:bool=s.Mares.estado(s) not in ["inicio","fim"]
	var banca:="Recebe um lote depois da secagem."
	if feira:
		banca="Entregue o peixe no secador."
	elif lote=="pronto":
		banca="Entregue o lote aqui ou no secador."
	_linha(menu,3,"banca","Banca",r.BANCA,"Banca ocupada pela feira" if feira else "Ponto de entrega",banca)
	if estado=="ampliada":
		var dica:String="Recolha a ração na ponta direita." if r.sobras(s)>0 else "Entregue peixe seco para obter ração."
		_linha(menu,4,"coleta","Prensa",r.COLETA,"Ração disponível   ·   %d"%r.sobras(s),dica)
	else:
		_linha(menu,4,"coleta","Prensa",r.COLETA,"Espaço da prensa","A ampliação aproveita as aparas do peixe.")
