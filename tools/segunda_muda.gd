extends "rota36.gd"
## Segundo lote desde o plantio. Duas sementes e duas coletas na baixa em dias distintos.
func vizinho():
	var c:=Vector2i(10,13)
	await trecho(c+Vector2i.DOWN)
	await mirar()
	if s.day==1:
		await ferramenta("enxada","lavrar")
		m._selecionar_ferramenta(F.Defs.TOOLS.find("sementes"))
		await quadros(4)
		assert(s.semente_sel=="nabo" and s.contexto().tipo=="plantar")
		acao()
		await quadros(18)
		m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	assert(s.soil[c].cultura=="nabo")
	if s.day>=7: await ferramenta("mao","colher")
	elif not s.soil[c].molhado: await ferramenta("regador","regar")
	reabrir()

func emitir(dia:int):
	await trecho(Vector2i(82,16))
	await entrar("entreposto",9)
	await caminhar(Vector2i(15,8),true)
	await limite()
	assert(s.inv.nabo==1)
	var saldo:int=s.gold
	await tocar_posto(1,"expedir")
	acao()
	await quadros(20)
	reabrir()
	assert(s.inv.nabo==0 and s.gold==saldo+R.PRECO and s.prog.stats[R.ENVIO]==dia)
	assert(s.prog.stats[R.PRIMEIRA]==5 and R.vaso(s)==(dia>5))
	await caminhar(Vector2i(5,9),true)
	await rua()

func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://segundo_lote.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	for dia in range(1,8):
		assert(s.day==dia)
		if dia<=5: await horta_nabo()
		if dia<=4: await vizinho()
		match dia:
			1: await estufa_rio()
			2: await levar_muda()
			5: await emitir(5)
			6:
				await trecho(Vector2i(14,56))
				await manejar("cortar")
				await trecho(Vector2i(30,59))
				await entrar("estufim",10)
				await caminhar(Vector2i(4,7),true)
				await limite()
				await tocar_posto(0,"estaquia")
				await caminhar(Vector2i(11,8),true)
				await caminhar(Vector2i(13,6),true)
				await limite()
				await tocar_posto(1,"irrigar")
				await eixo(Vector2.DOWN,8)
				await eixo(Vector2.LEFT,8)
				await eixo(Vector2.DOWN,10)
				await rua()
				await visita_lucia()
			7:
				await levar_muda()
				await vizinho()
				await emitir(7)
		await dormir()
		await sair()
	await trecho(Vector2i(50,18))
	esperar(481)
	await quadros(10)
	var vaso=m.world.quintais.quadra.vaso
	assert(vaso.is_visible_in_tree())
	var total:=0
	for obj in vaso.get_parent().get_children():
		if obj is Sprite2D and obj.texture==vaso.texture: total+=1
	assert(total==1 and s.gold==600)
	await comparar_hud("segunda")
	await entrar("mercearia",8)
	await eixo(Vector2.LEFT,4)
	await mirar()
	assert(s._perto_do_morador("lucia") and "salicórnia da Foz" not in s.conversar_com("lucia").texto)
	reabrir()
	assert(s.day==8 and s.prog.stats[R.PRIMEIRA]==5 and s.prog.stats[R.ENVIO]==7 and s.prog.stats[R.COMENTARIO]==6)
	print("SEGUNDA_OK ",s.avatar," vasos=",total," saldo=",s.gold," nabo=",s.inv.nabo)
	await encerrar()
	quit()
