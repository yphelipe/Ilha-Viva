extends "rua_lar_m12.gd"
## Filmar no Godot o mesmo trajeto por toque do AVD. A primeira partida
## vem do slot anterior à última obra de lar_m12. A base antiga grava
## também dois saves reais para a prova de compatibilidade da sucessora.
var origem_antiga:=OS.get_environment("M12_BASE")=="1"

func preservar():
	assert(s.avatar==avatar and s.carreira.modo==modo)
	assert(s.day in [617,618] and s.prog.nivel_mel("cozinha")==2)
	assert(s.lay.mundo.destinos.size()==50 and s._pe_livre(s.pos))

func prova(id:String):
	await registrar(id)
	if not filme.is_empty():
		for i in 34: await foto()

func conferir_amanhecer():
	assert(s.loc=="casa" and s.day==618 and s.gold==3700)
	assert(s.prog.nivel_mel("casa")==3 and s.entregas.is_empty())
	assert(s.inv.nabo==80 and s.inv.ovo==11)
	assert(s.celula()==Vector2i(3,6) and s._pe_livre(s.pos))
	if not origem_antiga: assert(s.lay.ala_despensa() and s.lay.sala_dados("casa").w==21)

func copia(id:String):
	var arq:=diretorio.path_join(avatar+"_"+id+".json")
	assert(not FileAccess.file_exists(arq))
	assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(slot),arq)==OK)

func rodar():
	root.size=Vector2i(585,270)
	await process_frame
	seed(1912)
	await carregar(avatar+"_oficina","oficina")
	assert(s.day==617 and s.gold==12300 and s.prog.nivel_mel("casa")==2)
	await passar(15)
	filme=gravacao
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await item("mel_casa")
	await prova("orcamento")
	await escolher("cancelar_reforma")
	assert(s.gold==12300 and s.entregas.is_empty())
	await item("mel_casa")
	var b:Button=m.find_child("confirmar_reforma",true,false)
	var alvo:=b.get_global_rect().get_center()
	tocar(alvo)
	tocar(alvo)
	await process_frame
	await process_frame
	assert(s.gold==3300 and s.entregas=={"mel_casa":1})
	if origem_antiga:copia("paga")
	await prova("paga")
	await escolher("voltar_reforma")
	await escolher("fechar")
	# Entre o débito e o sono não há recarga, cópia ou edição da partida.
	var porta:Vector2i=s.lay.portal_sala("oficina").entrada
	await andar(porta,"oficina",porta)
	await andar(porta+Vector2i.DOWN,"fazenda",BENTO)
	await cama()
	assert(s.day==617 and s.gold==3300 and s.entregas=={"mel_casa":1})
	await prova("vespera")
	await noite()
	conferir_amanhecer()
	if origem_antiga:copia("entregue")
	await passar(9)
	if origem_antiga:
		# Só o enquadramento do par. A casa antiga não centraliza o anexo.
		m.world.camera.offset.x=40
		m.world.camera.force_update_scroll()
	await prova("manha")
	await recarregar(true)
	conferir_amanhecer()
	await passar(10)
	await prova("recarga")
	if not origem_antiga:
		await andar(Vector2i(12,6),"casa",Vector2i(12,6))
		await arrumar_colheita()
		await prova("lote")
		await recarregar(false)
		assert(s.despensa.nabo==80 and s.inv.nabo==0 and s.celula()==Vector2i(17,5))
		await cruzar_ala(Vector2i(17,9))
		await cruzar_ala(Vector2i(17,7))
		await cruzar_ala(Vector2i(12,7))
		await sair()
		await prova("retorno")
		filme=""
		await carregar(avatar+"_paga","oficina")
		assert(s.day==617 and s.gold==3300 and s.entregas=={"mel_casa":1} and not s.lay.ala_despensa())
		await andar(porta,"oficina",porta)
		await andar(porta+Vector2i.DOWN,"fazenda",BENTO)
		await cama()
		await noite()
		conferir_amanhecer()
		await carregar(avatar+"_entregue","casa")
		conferir_amanhecer()
		await cruzar_ala(Vector2i(17,7))
		await sair()
		assert(s.gold==3700 and s.entregas.is_empty())
		print("M12_LEGADO_OK ",avatar," paga e entregue")
	print("M12_PERCURSO_OK ",avatar," base=",origem_antiga," quadros=",frames)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
