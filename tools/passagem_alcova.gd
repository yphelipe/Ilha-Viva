extends "rota_tramas.gd"
## O ensaio começa na rua para isolar a porta e o vão. Cada passo após a entrada
## usa o vetor do controle tátil, inclusive a tentativa de atravessar a cama.

func gravar_passo():
	m._process(0.05)
	assert(s._pe_livre(s.pos))
	await RenderingServer.frame_post_draw
	var tela:=root.get_texture().get_image()
	assert(tela.get_size()==Vector2i(1170,540))
	assert(tela.save_png(saida.path_join("%04d.png"%indice))==OK)
	indice+=1

func passo_ate(alvo:Vector2i):
	var eixo_alvo:Vector2i=alvo-s.celula()
	assert(eixo_alvo.x*eixo_alvo.y==0 and eixo_alvo!=Vector2i.ZERO)
	var dir:=Vector2(eixo_alvo.sign())
	analogico(dir)
	for i in 64:
		if (F._centro(alvo)-s.pos).dot(dir)<1.7: break
		await gravar_passo()
	soltar()
	assert(s.loc=="teo" and s.celula()==alvo and s._pe_livre(s.pos),str([s.loc,s.pos,alvo]))
	print("ALCOVA ",s.avatar," ",alvo," ",s.pos)

func rodar():
	seed(80)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo="user://alcova.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	s.loc="fazenda"
	s.minute=500
	s.clima="sol"
	s.clima_forcado="sol"
	s.pos=F._centro(Vector2i(60,12))
	await quadros(10)
	await entrar("teo",7)
	await create_timer(0.5).timeout
	for c in [Vector2i(9,7),Vector2i(9,6),Vector2i(13,6)]:
		await passo_ate(c)
	analogico(Vector2.RIGHT)
	for i in 6: await gravar_passo()
	soltar()
	assert(s.celula()==Vector2i(13,6) and s.contexto().tipo=="ler",str(s.contexto()))
	assert("Cama" in s.contexto().texto)
	acao()
	# A descrição da cama é um aviso transitório, ao contrário de uma placa.
	var apareceu:=false
	for i in 18:
		await gravar_passo()
		for texto in m.hud.raiz.get_children():
			if texto is Label and texto.is_visible_in_tree() and "Cama arrumada" in texto.text:
				assert(Rect2(Vector2.ZERO,m.hud.raiz.size).encloses(texto.get_rect()))
				apareceu=true
	assert(apareceu)
	conferir_save()
	for c in [Vector2i(9,6),Vector2i(9,7),Vector2i(4,7)]:
		await passo_ate(c)
	await rua()
	print("ALCOVA_OK ",s.avatar," ",indice," quadros ",s.pos)
	await encerrar()
	quit()
