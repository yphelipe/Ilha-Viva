extends RefCounted

const S=preload("res://scripts/sim/secador.gd")
const Insumos=preload("res://scripts/ui/guia_insumos.gd")
const UI=preload("res://scripts/ui/estilo.gd")
const Itens=preload("res://scripts/ui/itens_ui.gd")
const OURO:=Color("ffdf90")
const VERDE:=Color("baf0c5")

static func pista(s:Object) -> String:
	var lado:="esquerda" if S.receita(s)=="milho" else "direita"
	match S.estado(s):
		"inicio": return "Comece à esquerda. Use a mão para baixo com 2 madeiras e 1 pedra."
		"base": return "Siga pela rota da direita. Use a mão para baixo para erguer a cobertura."
		"secando": return "O lote de "+S.receita(s)+" fica pronto amanhã, à "+lado+"."
		"pronto": return "Recolha "+S.RECEITAS[S.receita(s)].produto+" à "+lado+". Use a mão para baixo."
	if s.inv.get("laranja",0)>0 and s.inv.get("milho",0)==0:
		return "Leve sua laranja à direita e use a mão para baixo."
	if s.inv.get("milho",0)>0 and s.inv.get("laranja",0)==0:
		return "Leve seu milho à esquerda e use a mão para baixo."
	return "Use a mão para baixo. Milho à esquerda, laranja à direita."

static func abrir(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var corpo:Control=menu.corpo
	var f:Font=menu.fonte
	var fase:=S.estado(s)
	var etapas:={"inicio":"Assentar a base", "base":"Cobrir as bandejas", "livre":"Bandejas livres", "secando":"Secando", "pronto":"Pronto para recolher"}
	UI.rotulo(corpo,f,Vector2.ZERO,"Secador do cais   ·   "+etapas[fase],OURO).name="fase_secador"
	UI.rotulo(corpo,f,Vector2(0,18),pista(s),VERDE).name="pista_secador"
	UI.rotulo(corpo,f,Vector2(0,42),"Cada etapa da obra usa 2 madeiras e 1 pedra.")
	UI.rotulo(corpo,f,Vector2(0,57),"Na mochila   ·   Madeira  %d     Pedra  %d"%[s.inv.get("madeira",0),s.inv.get("pedra",0)])
	for id in ["milho","laranja"]:
		var x:=0 if id=="milho" else 207
		var img:=TextureRect.new()
		img.texture=Itens.icone(id)
		img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.size=Vector2(31,31)
		img.position=Vector2(x,86)
		img.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		corpo.add_child(img)
		UI.rotulo(corpo,f,Vector2(x+36,84),"Esquerda" if id=="milho" else "Direita",OURO)
		UI.rotulo(corpo,f,Vector2(x+36,99),"1 "+id+" para "+S.RECEITAS[id].produto)
		UI.rotulo(corpo,f,Vector2(x+36,114),"Na mochila   %d"%s.inv.get(id,0))
	UI.rotulo(corpo,f,Vector2(0,141),"Um lote por noite. Volte à mesma bandeja após dormir.")
	UI.botao(corpo,f,Vector2(0,166),Vector2(99,26),"Guiar à esquerda",Insumos.guiar_bandeja.bind(menu,S.ESQ),false).name="guia_secador"
	UI.botao(corpo,f,Vector2(105,166),Vector2(99,26),"Guiar à direita",Insumos.guiar_bandeja.bind(menu,S.DIR),false).name="guia_secador_direita"
	UI.botao(corpo,f,Vector2(210,166),Vector2(80,26),"Insumos",Insumos.abrir.bind(menu),false,true).name="secador_insumos"
	UI.botao(corpo,f,Vector2(296,166),Vector2(114,26),"Voltar às rotas",menu._ir.bind("rotas"),false,true).name="secador_voltar"
	menu.status.text="Lotes recolhidos   %d   ·   Escolha a rota da bandeja que deseja usar."%S.ciclos(s)
