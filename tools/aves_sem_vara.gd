extends "rota_pesqueiro.gd"
## Repete as compras abrindo o catálogo físico da loja.
func comprar_aves(cedo:bool,so_racao:=false):
	assert(cedo)
	await trecho(Vector2i(50,18))
	esperar(481)
	await entrar("mercearia",8)
	await eixo(Vector2.LEFT,7)
	await comprar("racao" if so_racao else "galinha",24 if so_racao else 300)
	var o:Dictionary=s.Primeiros.orcamento(s)
	if so_racao:
		assert(s.gold==226 and o.total==300 and o.falta==74)
		m._abrir_menu("diario")
		await create_timer(0.3).timeout
		await gravar("racao_primeiro")
		m.get_child(-1).fechar_menu()
		await quadros(10)
	else:
		assert(o.total==0 and s.entregas.galinha==1)
	assert(s.inv.racao==6 and s.galinhas==0)
	reabrir()
	await eixo(Vector2.RIGHT,8)
	await rua()

func comprar(item:String,custo:int):
	await mirar()
	var antes:int=s.gold
	acao()
	await quadros(8)
	var menu=m.get_child(-1)
	assert(menu.modo=="mercearia")
	for pagina in 8:
		var comprar_item:Button=menu.find_child("item_"+item,true,false)
		if comprar_item!=null:
			assert(comprar_item.is_visible_in_tree() and not comprar_item.disabled)
			comprar_item.pressed.emit()
			if item == "galinha":
				await quadros(2)
				assert(s.gold == antes)
				var confirmar:Button = menu.find_child("confirmar_animal",true,false)
				assert(confirmar != null and not confirmar.disabled)
				confirmar.pressed.emit()
			break
		var seguinte:Button=menu.find_child("seguinte",true,false)
		assert(seguinte and not seguinte.disabled)
		seguinte.pressed.emit()
		await quadros(5)
	await quadros(12)
	assert(s.gold==antes-custo)
	await gravar(item)
	print("BALCAO ",item," pagina=",menu.pagina+1," saldo=",s.gold)
	menu.fechar_menu()
	await quadros(8)
	assert(not m.tela_aberta)
