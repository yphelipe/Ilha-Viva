extends "vistas_fazenda_mm49.gd"
## A lógica da encomenda é exercitada em rota_feira_mm49. Aqui medimos a
## exposição por unidade, o recuo atrás do toldo e os acessos originais.
const FV=preload("res://scripts/sim/frutos_vila.gd")
const CAM=Vector2(51*16,18*16)

func sem_sobreposicao(no:Node2D,base:Sprite2D):
	if no is Sprite2D:
		var im:Rect2=no.get_rect()
		im.position+=no.global_position
		var banco:=base.get_rect()
		banco.position+=base.global_position
		var area:=Rect2i(im.intersection(banco))
		for y in range(area.position.y,area.end.y):
			for x in range(area.position.x,area.end.x):
				var ponto:=Vector2(x+0.5,y+0.5)
				assert(not (no.is_pixel_opaque(no.to_local(ponto)) and base.is_pixel_opaque(base.to_local(ponto))),"Sobreposição de %s em %s com %s"%[no,ponto,base])
	for filho in no.get_children():
		sem_sobreposicao(filho,base)

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(Vector2i(53,20))
	s.facing="cima"
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	var calibre:Sprite2D=w.triagem.calibrador
	assert(calibre.texture.get_size()==Vector2(33,19))
	assert(calibre.global_position+Vector2(0,19)==w.triagem.base.global_position+Vector2(2,0))
	assert(calibre.get_index()<w.triagem.base.get_index())
	var feira=w.feira_vila
	assert(feira!=null)
	assert(feira.banca.texture.get_size()==Vector2(42,40))
	assert(feira.cobertura.texture.get_size()==Vector2(46,14))
	assert(feira.cobertura.global_position==Vector2(53*16+3,19*16-46))
	assert(feira.caixa.global_position==Vector2(44*16,18*16-23))
	assert(w.objetos_nodes.vcaixote1.get_node("Sombra").global_position==Vector2(718,279))
	assert(feira.caixa.get_node("PeDaBanca").global_position==Vector2(720,287))
	assert(feira.placa_oeste==w.objetos_nodes.placa_povoado.get_child(-1))
	assert(feira.estandarte.texture.get_size()==Vector2(21,34))
	assert(feira.estandarte.global_position+Vector2(19,34)==Vector2(744,384))
	for id in ["vbanco2","vpoco"]:
		sem_sobreposicao(feira.banca,w.objetos_nodes[id].get_child(-1))
	for x in range(53,56):
		assert(s.lay.bloqueada(Vector2i(x,18)))
		assert(not s.lay.bloqueada(Vector2i(x,19)))
	for x in [44,45]:
		assert(s.lay.bloqueada(Vector2i(x,17)))
		assert(not s.lay.bloqueada(Vector2i(x,18)))
	var st:Dictionary=s.prog.stats
	var cenas:=["livre","cheia","ultima","esgotada","geleia","costas","chuva","noite"]
	for cena in cenas:
		match cena:
			"cheia":
				st[FV.INICIO]=s.day
				st[FV.FASE]=FV.Etapa.DUAS
			"ultima":
				st[FV.FASE]=FV.Etapa.UMA
			"esgotada":
				st.erase(FV.INICIO)
				st.erase(FV.FASE)
				st[FV.FIM]=s.day
				st[FV.MODO]=FV.Destino.VAREJO
			"geleia":
				st[FV.MODO]=FV.Destino.LUCIA
				s.day+=1
			"costas":
				s.pos=F._centro(Vector2i(53,17))
			"chuva":
				s.pos=F._centro(Vector2i(53,19))
				s.clima="chuva"
				s.mercado.milho=3
			"noite":
				s.minute=1280
		w.atualizar(0.25)
		var n:=2 if cena=="cheia" else 1 if cena=="ultima" else 0
		assert(feira.laranjas[0].visible==(n>0) and feira.laranjas[1].visible==(n==2))
		assert(feira.estandarte.is_visible_in_tree()==(n>0))
		assert(feira.placa_oeste.is_visible_in_tree()==(n==0))
		var poste:=Vector2i(46,23)
		assert(s.lay.objeto_em(poste)=="placa_povoado" and s.lay.bloqueada(poste))
		assert(s.lay.gatilho(poste).is_empty())
		for direcao in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			assert(not s.lay.bloqueada(poste+direcao))
		assert(feira.cesta.visible==(cena!="esgotada"))
		assert(feira.pote.visible==(n==2))
		# Com o café de Lúcia, a vitrine recolhe o pote ao meio-dia.
		assert(feira.geleia.visible==(s.day==69 and s.minute>=360 and s.minute<720))
		if cena=="noite":
			assert(not feira.geleia.is_visible_in_tree())
		assert(feira.luz.enabled==(cena=="noite"))
		assert(feira.produtos.milho.visible==(cena in ["chuva","noite"]))
		assert((feira.banca.modulate.a<0.5)==(cena=="costas"))
		if not pasta.is_empty():
			await foto("vila_"+cena,CAM)
	# A passagem sob o pano a oeste é livre e o corpo reaparece diante
	# da placa. O estoque continua intacto ao passar pelo marco.
	s.pos=F._centro(Vector2i(45,23))
	st[FV.INICIO]=s.day
	st[FV.FASE]=FV.Etapa.UMA
	w.atualizar(0.25)
	assert(s._pe_livre(s.pos) and feira.estandarte.modulate.a<0.5)
	s.pos=F._centro(Vector2i(46,24))
	w.atualizar(0.25)
	assert(s._pe_livre(s.pos) and feira.estandarte.modulate.a==1.0)
	assert(FV.estoque(s)==1)
	st.erase(FV.INICIO)
	st.erase(FV.FASE)
	# As frutas e o pedido ficam inteiros sobre as duas faixas de toque ao
	# sul. A edificação não muda com o estado da venda.
	for p in feira.laranjas:
		assert(Rect2(53*16,17*16,16,32).encloses(Rect2(p.global_position,p.region_rect.size)))
	assert(Rect2(55*16,17*16,16,32).encloses(Rect2(feira.pote.global_position,feira.pote.texture.get_size())))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.clima="sol"
	s.minute=675
	s.mercado.clear()
	s.pos=F._centro(Vector2i(44,18))
	assert(s.contexto().tipo=="ler" and not feira.placa.visible)
	assert(s.usar().ok)
	# Voltar no próximo ano evita recuar o relógio de um estado salvo.
	for estacao in 4:
		s.day=113+estacao*F.Defs.DIAS_ESTACAO
		w.atualizar(0.25)
		assert(feira.placa.visible and not feira.geleia.visible)
		var escolhido:String=["nabo","milho","abobora",""][estacao]
		for produto in feira.produtos:
			assert(feira.produtos[produto].visible==(produto==escolhido))
		if not pasta.is_empty():
			await foto("vila_caixote_%d"%estacao,CAM)
	feira.atualizar(s,false)
	assert(not feira.luz.enabled)
	w.queue_free()
	await process_frame
	print("FEIRA_VILA_MM49_OK")
	quit()
