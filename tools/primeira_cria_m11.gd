extends "legado_moinho19.gd"
## Usar uma cópia da casa do dia 72 da M10 em SAVES19. Nenhuma edição no estado inicial.
## ROTA_AVATAR=feminino SAVES19=/pasta/feminino ROTA_CONTROLE=analogico XDG_DATA_HOME="$(mktemp -d)" godot --headless --path godot --resolution 585x270 -s "$PWD/tools/primeira_cria_m11.gd"
## Para o outro save, mudar ROTA_AVATAR e a subpasta de SAVES19 para masculino.
func botao_a(tipo:String):
	assert(s.contexto().tipo==tipo and s.contexto().ok,str([s.day,s.loc,s.celula(),tipo,s.contexto()]))
	tocar(m.touch.rect_a.get_center())
	await passar(18)

func rodar():
	assert(avatar in ["feminino","masculino"])
	root.size=Vector2i(585,270)
	await process_frame
	seed(1912)
	await carregar("casa","casa")
	await ferramenta("mao")
	await sair()
	await loja("mercearia",LUCIA,Vector2i(7,8),481)
	assert(s.contexto().tipo=="catalogo" and s.inv.racao==0)
	tocar(m.touch.rect_a.get_center())
	await process_frame
	for i in 3: await item("racao")
	assert(s.gold==180 and s.inv.racao==18)
	await rua("mercearia",LUCIA)
	var usadas:=0
	for d in 12:
		if s.loc=="casa": await sair()
		await ate(Vector2i(18,10))
		if not s.lay.porteira_aberta:
			tocar(tela(s.lay.PORTEIRA))
			await passar(9)
		assert(s.lay.porteira_aberta)
		await andar(Vector2i(20,10),"fazenda",Vector2i(20,10))
		await andar(Vector2i(20,8),"fazenda",Vector2i(20,8))
		await frente()
		var quantidade:=s.galinhas+s.pintos.size()
		await botao_a("alimentar")
		usadas+=quantidade
		assert(s.inv.racao==18-usadas and s.racao_pendente_aves()==0)
		await andar(Vector2i(18,8),"fazenda",Vector2i(18,8))
		await frente()
		if s.ovos_prontos>0:
			var tinha:int=s.inv.get("ovo",0)
			var qtd:=s.ovos_prontos
			await botao_a("ovos")
			assert(s.ovos_prontos==0 and s.inv.ovo==tinha+qtd)
		if d==1:
			await passar(12)
			await botao_a("chocar")
			assert(s.inv.ovo==0 and s.chocando.size()==1)
		print("DIA ",s.day," ",s.hora_texto()," adultas=",s.galinhas," choque=",s.chocando," crias=",s.pintos," racao=",s.inv.racao," ovos=",s.inv.get("ovo",0)," ouro=",s.gold)
		if d in [1,5,8] or s.galinhas==2:
			var estado:=[s.aves,s.pintos,s.chocando,s.alimentadas,s.pintos_alimentados].duplicate(true)
			await recarregar(false)
			assert(estado==[s.aves,s.pintos,s.chocando,s.alimentadas,s.pintos_alimentados])
		if s.galinhas==2: break
		await andar(Vector2i(18,10),"fazenda",Vector2i(18,10))
		await noite()
	assert(s.galinhas==2 and s.pintos.is_empty() and s.chocando.is_empty() and s.gold==180)
	print("CRIA_NATURAL_OK ",avatar," dia=",s.day," recargas=",recargas," racao_gasta=",usadas," toques=",toques)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
