extends "vistas_fazenda_mm49.gd"
## QA de paleta e agrupamento da Ponta. Usa a cena real.
## A conferência de cor em sprite não substitui as capturas de gameplay.
func rodar():
	root.add_child(w)
	w.iniciar(s)
	var esperadas:Dictionary={
		"pc_placa_ponta":Color(0.68,0.76,0.55),
		"pc_placa_mirante":Color(0.64,0.73,0.52),
		"pc_placa_bosque":Color(0.67,0.75,0.54)
	}
	for id in esperadas:
		assert(w.objetos_nodes.has(id),"Placa de exploracao ausente: "+id)
		var sinal:Sprite2D=w.objetos_nodes[id].get_child(-1)
		var atual:Color=sinal.self_modulate
		var alvo:Color=esperadas[id]
		assert(absf(atual.r-alvo.r)<0.001 and absf(atual.g-alvo.g)<0.001 and absf(atual.b-alvo.b)<0.001,"Cor divergente: "+id)
	var posicoes:Dictionary={}
	for folha in w.Restinga.FOLHAS:
		var pos:=Vector2i(folha[0],folha[1])
		assert(not posicoes.has(pos),"Sobreposicao de folhagem decorativa no bloco "+str(pos))
		posicoes[pos]=true
	assert(posicoes.size()==19,"Revisar o lote de folhagem caso a composicao mude")
	print("PLACAS_RESTINGA_G1_OK placas=",esperadas.size()," folhagem=",posicoes.size())
	w.queue_free()
	await process_frame
	quit()
