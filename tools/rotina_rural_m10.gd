extends "carreira_m10.gd"
## M10 · Dia de trabalho com as duas encomendas. Requer um slot de carreira_m10.gd.
## Uma cópia de entrada, nenhuma edição de estoque, relógio, atores ou terreno.
## M10_OUT e M10_FILME são opcionais. Resolução lógica 585×270, 20 imagens/s.
const Pegada = preload("res://scripts/sim/pegada.gd")
const OBSERVAR := Vector2i(8,34)
const SUL := Vector2i(8,33)

func parada(rotulo:String):
	await passar(8)
	await registrar(avatar+"_"+rotulo)
	print("M10_PARADA ",rotulo," quadro=",frames," hora=",s.hora_texto()," local=",s.loc," pe=",s.celula()," alvo=",s.alvo()," acao=",s.contexto())
	await passar(9)

func horta():
	var sementes:int=s.inv.semente_nabo
	var agua:=s.water
	for c in LINHA:
		await andar(c+Vector2i.UP,"fazenda",c+Vector2i.UP)
		for tipo in ["lavrar","plantar","regar"]:
			await ferramenta(FERRAMENTAS[tipo])
			assert(s.contexto_canteiro(c).ok)
			tocar(tela(c))
			await passar(16)
			assert(not m.world.acao_ativa() and s.soil[c].lavrado)
		assert(s.soil[c].cultura=="nabo" and s.soil[c].molhado)
	assert(s.inv.semente_nabo==sementes-3 and s.water==agua-3)
	await ferramenta("mao")
	await parada("horta")

func bando():
	assert(s.bando.acesso==Vector2i(21,8) and s.bando.touceiras.size()==8)
	for c in [Vector2i(19,8),Vector2i(20,8),Vector2i(20,9),Vector2i(20,10)]:
		assert(not s.bando.allowed.has(c) and not s.lay.bloqueada(c))
	await ate(Vector2i(18,10))
	await parada("porteira")
	assert(not s.lay.porteira_aberta and s.lay.bloqueada(s.lay.PORTEIRA))
	tocar(tela(s.lay.PORTEIRA))
	await passar(7)
	assert(s.lay.porteira_aberta and not s.lay.bloqueada(s.lay.PORTEIRA))
	await andar(Vector2i(20,10),"fazenda",Vector2i(20,10))
	await andar(Vector2i(20,8),"fazenda",Vector2i(20,8))
	await frente()
	await parada("cocho")
	var racao:=int(s.inv.racao)
	var falta:=s.racao_pendente_aves()
	assert(falta==s.galinhas and racao>=falta)
	assert(s.contexto().tipo=="alimentar" and s.contexto().ok)
	tocar(m.touch.rect_a.get_center())
	await passar(15)
	assert(s.racao_pendente_aves()==0 and s.inv.racao==racao-falta)
	await andar(Vector2i(20,10),"fazenda",Vector2i(20,10))
	await andar(Vector2i(18,10),"fazenda",Vector2i(18,10))

func celeiro(servir:bool):
	var p:Dictionary=s.lay.portal_sala("celeiro")
	await ate(SUL)
	await frente()
	await parada("entrada" if servir else "portao_noite")
	await andar(Vector2i(8,32),"celeiro",p.entrada)
	await andar(Vector2i(2,7),"celeiro",Vector2i(2,7))
	await frente()
	await parada("silo" if servir else "silo_noite")
	if servir:
		var restante:=int(s.inv.racao)
		assert(restante>0 and s.contexto().tipo=="silo" and s.contexto().ok)
		tocar(m.touch.rect_a.get_center())
		await passar(15)
		assert(s.silo==restante and s.inv.racao==0)
	else:
		assert(s.contexto().tipo=="silo_info" and s.silo>0)
	await andar(Vector2i(8,9),"fazenda",p.retorno)
	assert(s.celula()==SUL)

func pasto():
	await ate(Vector2i(68,20))
	await parada("campina")
	var z:Dictionary=s.rebanho.donos[0]
	await ate(Vector2i(int(z.pos.x)/16-2,20))
	var origem:Vector2=m.touch.centro_direcional()
	dedo(origem,true)
	for t in 25:
		var e:=InputEventScreenDrag.new()
		e.position=origem+s.pos.direction_to(z.pos)*48
		root.push_input(e,true)
		await pulso()
		if s.contexto().tipo=="escovar_zebu":break
	dedo(origem,false)
	print("M10_PASTO ",z.pos," pe=",s.pos," ",s.contexto())
	assert(s.contexto().tipo=="escovar_zebu")
	tocar(m.touch.rect_a.get_center())
	await parada("mimosa")
	var flores: Array[Sprite2D]=[]
	for folha in m.world.paisagem.atenuadas:
		if folha.get_meta("tipo")=="girassol" and folha.self_modulate.a<=0.16:
			flores.append(folha)
	assert(flores.size()==2)
	print("M10_CAMPINA girassois_atenuados=",flores.size()," pe=",s.pos," casco=",z.pos)
	assert(s.gado[0].carinho==s.day and s.gado[0].afeto==1)
	await andar(Vector2i(75,19),"fazenda",Vector2i(75,19))
	await andar(Vector2i(66,20),"fazenda",Vector2i(66,20))
	await andar(Vector2i(60,20),"fazenda",Vector2i(60,20))
	for f in flores:assert(f.self_modulate.a==1.0)
	filme=""
	await ate(OBSERVAR)

func pouso():
	var dia:=s.day
	var cont:=0
	# A segunda zebu contorna a primeira já recolhida para alcançar o lado oeste.
	var verificar:=1340 if s.gado.size()>1 else 1330
	while s.minute < verificar:
		marcha()
		cont+=1
		for z in s.rebanho.donos:
			if not z.ativo:continue
			assert(s.rebanho._mov_livre(z,z.pos) and not Pegada.zebu(z.pos).intersects(Pegada.humano(s.pos)))
		if cont%160==0:await process_frame
	await parada("pouso")
	var baias:=[]
	for z in s.rebanho.donos:
		if not z.ativo:continue
		var c:=Vector2i(z.pos)/Farm.Defs.TILE
		print("M10_NOITE ",c," pos ",z.pos," alvo ",z.get("alvo_descanso")," origem ",s.rebanho.pontos_abrigo," estado ",s.rebanho.estado_rotina(z))
		assert(c in s.rebanho.pontos_abrigo and c not in baias)
		assert(s.rebanho.estado_rotina(z)=="Descanso")
		baias.append(c)
	assert(baias.size()==s.gado.size())
	for a in s.bando.birds:assert(a.abrigada)
	await celeiro(false)
	# A baia oeste está ocupada com lotação completa. Contornar pela estrada ao sul.
	if s.gado.size()>1:await andar(Vector2i(3,33),"fazenda",Vector2i(3,33))
	await ate(Vector2i(7,9))
	await parada("casa_noite")
	await cama()
	assert(s.loc=="casa" and s.contexto().tipo=="dormir" and s.day==dia)
	print("M10_POUSO ",s.hora_texto()," baias=",baias," aves=",s.galinhas)

func reabrir_na_cama():
	var antes:=s.status_gado()
	assert(s.contexto().tipo=="dormir" and s.loc=="casa")
	await recarregar(false)
	for animal in antes.animais:
		assert(animal.rotina=="Descanso" and animal.celula in s.rebanho.pontos_abrigo)
	assert(s.status_gado()==antes)
	print("M10_REPOUSO ",s.hora_texto()," ",s.status_gado().animais)
	# Não aplicar o ensaio de validação ao slot nem à simulação em andamento.
	var copia:=s.para_dict()
	for z in copia.gado:assert(z.has("baia"))
	for valor in [-1,2,0.5,"1",null,[11,32]]:
		copia.gado[0].baia=valor
		assert(Farm.validar(copia)=="baia de repouso inválida")
	if copia.gado.size()==2:
		copia.gado[0].baia=copia.gado[1].baia
		assert(Farm.validar(copia)=="baia de repouso inválida")
	for z in copia.gado:z.erase("baia")
	assert(Farm.validar(copia)=="")

func rodar():
	var origem:=OS.get_environment("M10_RETORNO")
	var hash_origem:=FileAccess.get_sha256(origem)
	assert(not hash_origem.is_empty())
	seed(10)
	slot="user://rotina_m10_%d.json"%OS.get_process_id()
	filme=""
	await retomar(origem)
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await encomendar("galinha",300,"Galinheiro")
	await encomendar("zebu",1100,"Celeiro")
	await escolher("fechar")
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await item("racao")
	assert(s.inv.racao==6 and s.gold==228)
	await rua("mercearia",LUCIA)
	await noite()
	await recarregar(true)
	checar_entrega(72,228)
	filme=OS.get_environment("M10_FILME")
	await parada("casa")
	await sair()
	await parada("varanda")
	await horta()
	var plantio:=s.soil.duplicate(true)
	await bando()
	await celeiro(true)
	await pasto()
	await pouso()
	assert(plantio==s.soil)
	await reabrir_na_cama()
	# A representação interna do solo muda ao ler a versão serializada.
	# recarregar já compara o solo serializado inteiro antes e depois.
	assert(s.galinhas==1 and s.gado.size()==1 and s.silo==5)
	for c in LINHA:assert(s.soil[c].cultura=="nabo" and s.soil[c].molhado)
	assert(hash_origem==FileAccess.get_sha256(origem))
	print("ROTINA_M10_OK ",avatar," passos=",passos+andando," toques=",toques," horta=",s.soil.size()," silo=",s.silo," quadros=",frames)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
