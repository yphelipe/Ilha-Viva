extends "legado_moinho19.gd"
## Abra somente cópias dos saves preparados com safras_m12. Na cena
## nenhuma alteração direta do estado ou consulta de debug executa a ação.
const OBRAS := ["casa","cozinha","casa","cozinha","casa"]
var gravacao:=OS.get_environment("M12_FILME")

func preservar():
	assert(s.avatar==avatar and s.carreira.modo==modo)
	assert(s.inv.ovo>=10 and s.gold>=17400 and s.nivel("agricultura")>=6 and s.nivel("culinaria")>=5)
	assert(s.lay.mundo.destinos.size()==50 and s.prog.nivel_mel("casa")==0 and s.prog.nivel_mel("cozinha")==0)

func foto_menu(id:String):
	await registrar(id)
	await ver_painel()

func refeicao(i:int):
	await andar(Vector2i(12,6),"casa",Vector2i(12,6))
	await frente()
	assert(s.contexto().tipo=="cozinhar",str(s.contexto()))
	var ovos:int=s.inv.ovo
	var pratos:int=s.inv.omelete
	tocar(m.touch.rect_a.get_center())
	await process_frame
	var botao_prato:Button=m.find_child("cozinhar_omelete",true,false)
	var posicao:=botao_prato.get_global_rect().get_center()
	tocar(posicao)
	tocar(posicao)
	await process_frame
	await process_frame
	assert(s.inv.ovo==ovos-2 and s.inv.omelete==pratos+1)
	await foto_menu("fogao"+str(i))
	await escolher("fechar")
	var inicial:=s.energy
	var ganho:=s.energia_do_item("omelete")
	assert(inicial<s.energia_max())
	tocar(m.touch.rect_menu.get_center())
	await process_frame
	await process_frame
	await escolher("slot_omelete")
	await escolher("comer_omelete")
	assert(s.inv.omelete==pratos and s.energy==mini(s.energia_max(),inicial+ganho))
	print("OMELETE ",i," ovos=",ovos,"→",s.inv.ovo," ganho=",ganho," energia=",inicial,"→",s.energy)
	await escolher("fechar")

func prova_android(i:int):
	if slots.is_empty() or i!=4:return
	var arq:=slots.path_join(avatar+"_oficina.json")
	assert(s.salvar(arq))

func mesa(i:int):
	await andar(Vector2i(3,6),"casa",Vector2i(3,6))
	var origem:Vector2=m.touch.centro_direcional()
	dedo(origem,true)
	var gesto:=InputEventScreenDrag.new()
	gesto.position=origem+Vector2.LEFT*48
	root.push_input(gesto,true)
	await pulso()
	dedo(origem,false)
	await passar(3)
	assert(s.contexto().tipo=="lar",str([s.celula(),s.contexto()]))
	var saldo:=s.gold
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await process_frame
	assert(m.find_child("etapa_casa",true,false)!=null)
	await foto_menu("mesa"+str(i))
	if i==0:
		await escolher("ir_bento")
		assert(s.guia.destino=="oficina")
	else: await escolher("fechar")
	assert(not m.pausado and s.gold==saldo)

func cruzar_ala(c:Vector2i):
	if controle=="toque":
		await andar(c,"casa",c)
		return
	var origem:Vector2=m.touch.centro_direcional()
	dedo(origem,true)
	for i in 90:
		var gesto:=InputEventScreenDrag.new()
		gesto.position=origem+s.pos.direction_to(Farm._centro(c))*48
		root.push_input(gesto,true)
		await pulso()
		if s.pos.distance_to(Farm._centro(c))<=2:break
	dedo(origem,false)
	await passar(2)
	assert(s.celula()==c and s._pe_livre(s.pos),str([s.celula(),c]))

func arrumar_colheita():
	await ferramenta("mao")
	var c:=Vector2i(17,4)
	assert(s.celula()==Vector2i(12,6))
	if controle=="toque":
		await andar(c,"casa",c+Vector2i.DOWN)
		assert(not m.pausado)
		tocar(tela(c))
	else:
		await cruzar_ala(Vector2i(17,6))
		await cruzar_ala(Vector2i(17,5))
		await frente()
		assert(s.contexto().tipo=="despensa")
		tocar(m.touch.rect_a.get_center())
	await process_frame
	await process_frame
	var quantidade:int=s.inv.nabo
	var guardados:int=s.despensa.get("nabo",0)
	var sementes:int=s.inv.semente_nabo
	assert(quantidade>0)
	await escolher("colheitas")
	await foto_menu("conferir_horta")
	await escolher("cancelar")
	assert(s.inv.nabo==quantidade and s.despensa.get("nabo",0)==guardados)
	await escolher("colheitas")
	var confirmar:Button=m.find_child("confirmar",true,false)
	var toque:=confirmar.get_global_rect().get_center()
	tocar(toque)
	tocar(toque)
	await process_frame
	await process_frame
	assert(s.despensa.nabo==guardados+quantidade and s.inv.nabo==0 and s.inv.semente_nabo==sementes)
	await escolher("fechar")
	await registrar("ala")
	print("M12_ALA ",avatar," ",controle," guardou=",quantidade," sementes=",sementes)

func comprar_obra(i:int):
	var area:String=OBRAS[i]
	var nivel:int=s.prog.nivel_mel(area)
	var id:="mel_"+area
	await sair()
	await loja("oficina",BENTO,Vector2i(12,5),571)
	assert(s.contexto().tipo=="oficina" and s.contexto().ok)
	prova_android(i)
	tocar(m.touch.rect_a.get_center())
	await process_frame
	var saldo:=s.gold
	var ficha:=s.previa_reforma(id)
	assert(ficha.ok)
	if i in [0,3,4]:filme=gravacao
	await item(id)
	await foto_menu("previa"+str(i))
	await escolher("cancelar_reforma")
	assert(s.gold==saldo and s.entregas.is_empty())
	await item(id)
	var pagar:Button=m.find_child("confirmar_reforma",true,false)
	var toque:=pagar.get_global_rect().get_center()
	tocar(toque)
	tocar(toque)
	await process_frame
	await process_frame
	saldo-=ficha.preco
	assert(m.find_child("recibo_reforma",true,false) and s.gold==saldo and s.entregas.get(id)==1)
	await foto_menu("recibo"+str(i))
	await escolher("voltar_reforma")
	assert(not m.find_child("item_"+id,true,false))
	await escolher("fechar")
	filme=""
	await recarregar(true)
	assert(s.gold==saldo and s.entregas.get(id)==1 and s.prog.nivel_mel(area)==nivel)
	var pe:Vector2i=s.lay.portal_sala("oficina").entrada
	await andar(pe,"oficina",pe)
	await andar(pe+Vector2i.DOWN,"fazenda",BENTO)
	await cama()
	await noite()
	await recarregar(true)
	saldo+={0:60,4:400}.get(i,0) # metas Dormir melhor e Lar completo
	assert(s.prog.nivel_mel(area)==nivel+1 and s.gold==saldo and s.entregas.is_empty())
	if i in [0,3,4]:filme=gravacao
	await foto_menu("casa"+str(i))
	await sair()
	await ate(Vector2i(7,9))
	await foto_menu("porta"+str(i))
	await andar(Vector2i(8,11),"fazenda",Vector2i(8,11))
	var c:=Vector2i(8+i,13)
	await ferramenta("mao")
	await andar(c+Vector2i.UP,"fazenda",c+Vector2i.UP)
	await ferramenta("enxada")
	tocar(tela(c))
	await passar(14)
	assert(s.soil[c].lavrado and s.energy<s.energia_max(),str([s.contexto(),s.energy,s.celula()]))
	await ferramenta("mao")
	await cama()
	await refeicao(i)
	if i==4:await arrumar_colheita()
	filme=""
	var guardados:int=s.despensa.get("nabo",0)
	await recarregar(false)
	if i==4:
		assert(s.despensa.nabo==guardados and s.inv.nabo==0 and s.celula()==Vector2i(17,5))
		await cruzar_ala(Vector2i(17,9))
		await cruzar_ala(Vector2i(17,7))
		await cruzar_ala(Vector2i(12,7))
	assert(s.prog.nivel_mel(area)==nivel+1 and s.entregas.is_empty())
	print("M12_ENTREGA ",ficha.nome," dia=",s.day," ouro=",s.gold)

func rodar():
	root.size=Vector2i(585,270)
	await process_frame
	seed(1912)
	await carregar("madura","casa")
	await ferramenta("mao")
	await passar(12)
	await mesa(0)
	for i in OBRAS.size():await comprar_obra(i)
	await mesa(5)
	await noite()
	for id in Farm.REFORMAS:assert(s.previa_reforma(id).is_empty() and not s.comprar(id).ok)
	print("M12_OK ",avatar," ",modo," dia=",s.day," recargas=",recargas," toques=",toques," passos=",passos," quadros=",frames)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
