extends "semana_vila_mm50.gd"
## Caso dirigido para isolar qualidade, horário, lotação, duplicatas e toques.
## A prova sem estoque preparado fica em inicio_oficios.gd.
var imagens:=OS.get_environment("TROCA_VILA")
var provas:=0

func tela(nome:String):
	var caixa:=Rect2(Vector2.ZERO,q.painel.size)
	var zonas:Array[Rect2]=[]
	for item in q.painel.get_children():
		var r:Rect2=item.get_rect()
		assert(caixa.encloses(r),str([nome,item.name,r]))
		if item is Label:
			if item.text.is_empty(): continue
			assert(item.get_line_count()<=2,str([item.text,item.get_line_count()]))
			r.size.y=item.get_line_count()*item.get_line_height()
		if item is TextureRect:
			assert(item.texture and item.size==item.texture.get_size())
		for z in zonas:
			assert(not z.intersects(r),str([nome,item.name,z,r]))
		zonas.append(r)
	if not imagens.is_empty() and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var path:=imagens.path_join("%s_%d.png"%[nome,root.size.x])
		assert(root.get_texture().get_image().save_png(path)==OK)
	provas+=1

func rodar():
	for via in [1,2]:
		root.content_scale_size=Vector2i(480 if via==1 else 585,270)
		root.size=root.content_scale_size*2
		s=F.nova_carreira_configurada(F.Perfis.criar("historia","classico",true))
		assert(not V.trocar(s,via) and V.andamento(s).is_empty())
		quadro()
		assert(not V.trocar(s,0) and not V.trocar(s,via))
		await abrir()
		await tela("01_semana")
		await tocar("semana_troca")
		await tela("02_faltam")
		assert(q.painel.get_node("troca_opcao_1").disabled and q.painel.get_node("troca_opcao_2").disabled)
		await tocar("troca_voltar")
		s.inv.merge({"nabo":10,"flor":4,"carpa":3,"truta":5,"bagre":3},true)
		s.selecionados={"inv":{"nabo":{"selecionado":4}}}
		s.minute=1080
		assert(not V.trocar(s,via))
		s.minute=600
		s.inv.milho=F.EstoqueTx.MAX_PILHA-1
		var cheio:=s.para_dict().duplicate(true)
		assert(not V.trocar(s,via) and cheio==s.para_dict())
		s.inv.milho=0
		var previa:=V.oferta(s,via)
		if via==2:
			assert(previa.sai=={"bagre":3,"carpa":3,"truta":2,"flor":4})
			s.inv.bagre=2
			assert(not V.trocar(s,via,previa))
			s.inv.bagre=3
		else:
			assert(previa.especiais==2)
		var antes:=s.para_dict().duplicate(true)
		var entregas:=salvos
		await tocar("semana_troca")
		await tela("03_escolha")
		await tocar("troca_opcao_"+str(via))
		await tela("04_conferir")
		await tocar("troca_cancelar")
		assert(antes==s.para_dict() and salvos==entregas)
		await tocar("troca_opcao_"+str(via))
		await tocar("troca_confirmar")
		await tela("05_recebida")
		assert(salvos==entregas+1 and s.inv.milho==2 and s.inv.queijo_fresco==1)
		assert(V.estado(s)=="livre" and not V.trocar(s,3-via))
		if via==1:
			assert(s.inv.nabo==2 and s.selecionados.inv.nabo.selecionado==2)
		else:
			assert(s.inv.bagre==0 and s.inv.carpa==0 and s.inv.truta==3 and s.inv.flor==0)
		await tocar("troca_voltar")
		await tocar("semana_rota_2")
		await tela("06_acompanhar")
		assert(V.andamento(s).size()==3 and V.avancos(s.prog.stats)==[0,0])
		q.queue_free()
		await process_frame
		reabrir()
		quadro()
		assert(not V.trocar(s,3-via) and V.estado(s)=="ativo")
		for erro in [0,1,2]:
			var d:=s.para_dict().duplicate(true)
			match erro:
				0: d.progresso.stats[V.TROCA]=s.day+1
				1: d.progresso.stats.erase(V.VIA)
				2: d.progresso.stats[V.VIA]=3
			assert(F.validar(d)!="")
		for i in 6: s.dormir(false)
		assert("excede" in V.andamento(s)[2])
		s.dormir(false)
		quadro()
		assert(V.iniciar(s,1) and not V.trocar(s,3-via))
		reabrir()
	assert(provas==12 and salvos==4)
	print("TROCA_VILA_OK telas=",provas," toques=",toques," recargas=",recargas)
	quit()
