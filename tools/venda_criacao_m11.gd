extends "legado_moinho19.gd"
## SAVES19 deve conter cópias de dois jogos do mesmo avatar.
## ovo.json depois da prova de aves e leite.json depois da prova bovina.
func preservar():
	assert(s.avatar==avatar and s.carreira.modo==modo and s.remessa.is_empty())
	assert((s.day==82 and s.galinhas==2 and s.inv.ovo==9) or (s.day==91 and s.gado.size()==2 and s.inv.leite==24))
func cotacao(produto:String):
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await process_frame
	await escolher("tudo_"+produto)
	assert(m.find_child("tudo_"+produto,true,false).disabled)
func vender(produto:String):
	await carregar(produto,"casa" if produto=="leite" else "fazenda")
	await ferramenta("mao")
	if s.loc=="casa":
		await sair()
	else:
		if not s.lay.porteira_aberta:
			tocar(tela(s.lay.PORTEIRA))
			await passar(9)
		assert(s.lay.porteira_aberta)
		await andar(Vector2i(18,10),"fazenda",Vector2i(18,10))
	await ate(Vector2i(4,11))
	await frente()
	var qtd:=int(s.inv[produto])
	var dinheiro:=s.gold
	var total:=s.cotar_remessa({produto:qtd})
	assert(total>0)
	await cotacao(produto)
	await escolher("cancelar")
	assert(s.inv[produto]==qtd and s.remessa.is_empty() and s.gold==dinheiro)
	await cotacao(produto)
	await registrar(avatar+"_"+produto)
	await escolher("confirmar")
	assert(s.remessa[produto]==qtd and s.inv.get(produto,0)==0 and s.gold==dinheiro)
	await recarregar(false)
	assert(s.remessa[produto]==qtd and s.gold==dinheiro)
	await noite()
	print("VENDA ",avatar," ",produto," ",qtd," dia=",s.day," antes=",dinheiro," cotacao=",total," depois=",s.gold)
	assert(s.gold==dinheiro+total and s.remessa.is_empty())
	await recarregar(true)
	assert(s.gold==dinheiro+total and s.remessa.is_empty() and s.inv.get(produto,0)==0)
	await registrar(avatar+"_"+produto+"_pago")
	await noite()
	assert(s.gold==dinheiro+total and s.remessa.is_empty())
	print("PAGAMENTO_UNICO ",produto," dia=",s.day," saldo=",s.gold)
func rodar():
	root.size=Vector2i(585,270)
	await process_frame
	seed(1912)
	await vender("ovo")
	await vender("leite")
	print("VENDA_OK ",avatar," recargas=",recargas," toques=",toques)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
