extends "lar_m12.gd"
## M10_SLOTS da rota lar_m12 (dia 617). Continuar, passos, botões e saves do jogo.
func preservar():
	assert(s.avatar==avatar and s.carreira.modo==modo and s.day==617)
	assert(s.gold==12300 and s.vagas_galinheiro==6 and s.entregas.is_empty())

func rodar():
	root.size=Vector2i(585,270)
	await process_frame
	seed(1314)
	diretorio=slots
	await carregar(avatar+"_oficina","oficina")
	filme=gravacao
	await documentar("balcao")
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await documentar("obras")
	await item("ampliacao")
	await documentar("ampliacao")
	await escolher("cancelar_reforma")
	assert(s.gold==12300 and s.entregas.is_empty())
	await item("ampliacao")
	var xy:Vector2=m.find_child("confirmar_reforma",true,false).get_global_rect().get_center()
	tocar(xy)
	tocar(xy)
	await process_frame
	assert(s.gold==11700 and s.entregas.ampliacao==1)
	await documentar("pago")
	await escolher("voltar_reforma")
	await item("mel_enxada")
	await documentar("enxada")
	await escolher("cancelar_reforma")
	await rua("oficina",BENTO)
	assert(not m.world.objetos_nodes.v21_reserva_lenha.visible and not s.lay.bloqueada(Vector2i(62,17)))
	await documentar("canteiro")
	await cama()
	await documentar("cama")
	await noite()
	await recarregar(true)
	assert(s.vagas_galinheiro==8 and s.gold==11700 and s.day==618 and s.entregas.is_empty())
	await sair()
	await ate(Vector2i(19,8))
	await documentar("entregue")
	assert(s.lay.bloqueada(Vector2i(62,17)))
	filme=""
	await ate(Vector2i(16,33))
	await frente()
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await registrar(avatar+"_estufa")
	await escolher("fechar")
	assert(s.gold==11700 and not s.obras.has("estufa"))
	print("M13_VISITA_OK ",avatar," ",modo," vagas=8 ouro=",s.gold," dia=",s.day," toques=",toques," quadros=",frames)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
