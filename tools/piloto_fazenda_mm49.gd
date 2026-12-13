extends "vistas_fazenda_mm49.gd"
## Uma peça externa sobre a vista indicada. A pasta de originais fica fora de res://.
func rodar():
	var arq:=OS.get_environment("PILOTO49")
	var parte:=OS.get_environment("AREA49")
	var alvo:=Vector2i(int(OS.get_environment("X49")),int(OS.get_environment("Y49")))
	var foco:Vector2={"terreiro":Vector2(304,162),"pomar":Vector2(432,162),"feira":Vector2(816,288)}[parte]
	var pe:Vector2i={"terreiro":Vector2i(19,10),"pomar":Vector2i(26,6),"feira":Vector2i(53,20)}[parte]
	var im:=Image.load_from_file(arq)
	assert(im!=null and not im.is_empty())
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(pe)
	s.facing="cima"
	s.ovos_prontos=2
	s.alimentadas=s.galinhas
	if arq.ends_with("bomba_gotejo_mm49.png"):
		s.prog.melhorias.irrigacao=1
		s.irrigacao.agua=2
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	w.atualizar(0.25)
	var sp:=Sprite2D.new()
	sp.texture=ImageTexture.create_from_image(im)
	sp.centered=false
	sp.position=Vector2(alvo)
	sp.offset=Vector2(-floori(im.get_width()*0.5),-im.get_height())
	# Uma peça presa a um imóvel herda o plano do pé, mesmo no telhado.
	var plano:=OS.get_environment("PLANO49")
	if plano.is_valid_int():
		sp.offset.y+=sp.position.y-int(plano)
		sp.position.y=int(plano)
	w.mundo.add_child(sp)
	var retirar:=OS.get_environment("RETIRAR49")
	if w.objetos_nodes.has(retirar):
		w.objetos_nodes[retirar].hide()
	var nome:=arq.get_file().get_basename()
	if nome=="cavalete_obra_mm49":
		s.gold=600
		sp.hide()
		await foto(nome+"_antes",foco)
		assert(s.comprar("ampliacao").ok and s.gold==0)
		w.atualizar(0.1)
		assert(w._servico.terreiro.obra_ninho.visible)
		sp.show()
		await foto(nome,foco)
		s.dormir(false)
		s.loc="fazenda"
		s.pos=F._centro(pe)
		s.minute=675
		s.facing="cima"
		s.clima="sol"
		w.atualizar(0.1)
		assert(s.vagas_galinheiro==6 and not w._servico.terreiro.obra_ninho.visible)
		sp.visible=w._servico.terreiro.obra_ninho.visible
		assert(not s.lay.bloqueada(Vector2i(21,8)))
		await foto(nome+"_depois",foco)
	elif nome=="calibrador_mm49":
		s.inv.laranja=2
		s.tool_idx=F.Defs.TOOLS.find("mao")
		await foto(nome,foco)
		s.pos=F._centro(F.Frutos.TRIAGEM+Vector2i.DOWN)
		assert(s.contexto().tipo=="frutos_triar" and s.usar().ok)
		assert(s.inv.laranja==0 and F.Frutos.estado(s)=="mesa")
		await foto(nome+"_cheio",foco)
		s.pos=F._centro(F.Frutos.CESTA+Vector2i.DOWN)
		assert(s.contexto().tipo=="frutos_levar" and s.usar().ok)
		await foto(nome+"_retirado",foco)
	elif nome=="incubacao_mm49":
		s.ovos_prontos=0
		s.inv.ovo=1
		s.tool_idx=F.Defs.TOOLS.find("mao")
		s.pos=F._centro(Vector2i(18,8))
		sp.visible=not s.chocando.is_empty()
		await foto(nome+"_antes",foco)
		assert(s.contexto().tipo=="chocar" and s.usar().ok)
		sp.visible=not s.chocando.is_empty()
		assert(s.inv.ovo==0 and sp.visible and not s.usar().ok)
		await foto(nome,foco)
		for i in s.incubacao():
			s.dormir(false)
			s.loc="fazenda"
		assert(s.chocando.is_empty() and s.pintos.size()==1)
		s.pos=F._centro(Vector2i(18,8))
		s.facing="cima"
		s.minute=675
		s.clima="sol"
		sp.visible=not s.chocando.is_empty()
		await foto(nome+"_nascimento",foco)
	else:
		await foto(nome,foco)
	print("PILOTO_MM49_OK ",arq.get_file()," ",im.get_size()," ",alvo)
	w.queue_free()
	await process_frame
	quit()
