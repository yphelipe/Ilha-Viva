extends "rotina_rural_m10.gd"
## Segunda carreira independente a partir do mesmo balcão. Vender fruta
## até poder lotar os dois abrigos. Reservar ração para o conjunto.
const MINIMO := 6 * 300 + 2 * 1100 + 3 * 24

func vender():
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await rua("mercearia",LUCIA)
	for venda in 12:
		if s.flores_colhidas.has("pomar0") and not s.fruta_disponivel("pomar0"):
			await noite()
			for i in 65:
				if s.fruta_disponivel("pomar0"):break
				await noite()
			await sair()
		for tronco in POMAR:
			await ate(tronco+Vector2i.DOWN)
			await frente()
			assert(s.contexto().tipo=="colher_fruta")
			tocar(m.touch.rect_a.get_center())
			await passar(12)
		await entregar()
		await sair()
		if s.gold>=MINIMO and Farm.clima_do_dia(s.day+1)!="chuva":break
	assert(s.gold>=MINIMO)

func lotar():
	await loja("mercearia",LUCIA,Vector2i(7,8),481)
	var saldo:=s.gold
	tocar(m.touch.rect_a.get_center())
	await process_frame
	for i in 3:await item("racao")
	assert(s.inv.racao==18)
	for id in ["galinha","zebu"]:
		var vagas:=int(s.previa_animal(id).vagas)
		for n in vagas:
			await item(id)
			await escolher("confirmar_animal")
			await escolher("voltar_animal")
			assert(s.previa_animal(id).vagas==vagas-n-1)
	assert(s.gold==saldo-MINIMO)
	assert(s.entregas.galinha==6 and s.entregas.zebu==2)
	await rua("mercearia",LUCIA)
	await noite()
	await recarregar(true)
	assert(s.galinhas==6 and s.gado.size()==2 and s.entregas.is_empty())

## Prova de geometria e compatibilidade só em memória. As duas vagas
## dependem dos apoios do lote ativo. O slot e a cena não são alterados.
func conferir_lotes():
	var copia:=Farm.new()
	for lote in ["sul_a","sul_b","sul_c"]:
		var d:=s.para_dict()
		d.obras.celeiro.lote=lote
		assert(copia.de_dict(d)=="")
		var portas:Array=copia.lay.portal_sala("celeiro").portas
		var baias:Array=copia.rebanho.pontos_abrigo
		assert(baias.size()==2 and portas.size()==2)
		var estado:=copia.status_gado()
		assert(estado.animais.size()==2)
		for a in estado.animais:
			assert(a.celula==baias[d.gado[a.id].baia] and a.rotina=="Descanso")
			assert(a.celula not in portas)
		assert(copia.de_dict(JSON.parse_string(JSON.stringify(copia.para_dict())))=="")
		assert(copia.status_gado()==estado)
		# Não pôr o animal sobre o jogador se a baia estiver ocupada.
		var ocupado:=d.duplicate(true)
		ocupado.loc="fazenda"
		var pe:=Vector2i(baias[0])*Farm.Defs.TILE+Vector2i(8,8)
		ocupado.pos=[pe.x,pe.y]
		assert(copia.de_dict(ocupado)=="")
		assert(copia.pos==Vector2(pe) and copia._pe_livre(copia.pos))
		for a in copia.status_gado().animais:assert(a.celula!=baias[0])
		for z in d.gado:z.erase("baia")
		assert(copia.de_dict(d)=="" and copia.gado.size()==2 and copia.silo==12)
		print("M10_LOTE ",lote," repouso=",baias," portas=",portas," legado e conflito OK")

func rodar():
	slot="user://lotacao_m10_%d.json"%OS.get_process_id()
	seed(10)
	var origem:=OS.get_environment("M10_RETORNO")
	var hash_origem:=FileAccess.get_sha256(origem)
	assert(not hash_origem.is_empty())
	await retomar(origem)
	await vender()
	await lotar()
	await sair()
	await bando()
	await celeiro(true)
	await ate(OBSERVAR)
	assert(s.silo==12)
	await pouso()
	await reabrir_na_cama()
	assert(s.galinhas==6 and s.gado.size()==2 and s.silo==12)
	conferir_lotes()
	assert(hash_origem==FileAccess.get_sha256(origem))
	print("LOTACAO_M10_OK ",avatar," dia=",s.day," passos=",passos+andando," toques=",toques," silo=",s.silo)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
