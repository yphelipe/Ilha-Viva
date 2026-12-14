extends "vistas_fazenda_mm49.gd"
## Assegurar que a cena usa a trama de terra na entrada, areia no posto
## e apoios físicos reais. As assertivas da rota MM60 são independentes.
func rodar():
	root.add_child(w)
	w.iniciar(s)
	var mapa:Image=w._compoe_grama(s.lay).get_image()
	var areia:Image=w.Art.tex("terrain/coral_mm60/llll").get_image()
	var paleta:={}
	for y in 16:
		for x in 16:
			paleta[areia.get_pixel(x,y).to_rgba32()]=true
	var molhada:=0
	for x in range(98*16,108*16):
		var leito:=0
		for y in range(59*16,62*16):
			var cor:=mapa.get_pixel(x,y)
			if cor.r>cor.g and not paleta.has(cor.to_rgba32()):
				leito+=1
		assert(leito>=5,"Trilha interrompida na coluna "+str(x))
	for y in range(52*16,54*16):
		for x in range(112*16,113*16):
			var cor:=mapa.get_pixel(x,y)
			if paleta.has(cor.to_rgba32()) and cor.g8<=214:
				molhada+=1
	assert(molhada>0)
	for item in w.Restinga.COSTOES:
		assert(s.lay.terreno(Vector2i(item[0],item[1]))=="w")
	for item in w.Restinga.COPAS:
		assert(s.lay.bloqueada(Vector2i(item[0],item[1])))
	var copa:Sprite2D=w.mundo.get_node("CopaRestinga_103_61/Copa")
	assert(copa.scale==Vector2.ONE)
	w.paisagem.atualizar(F._centro(Vector2i(103,60)),true,0.25)
	assert(copa.self_modulate.a<0.4)
	w.paisagem.atualizar(F._centro(Vector2i(103,62)),true,0.25)
	assert(copa.self_modulate.a==1.0)
	print("RESTINGA_G1_OK trilha=160 colunas, apoios=",w.Restinga.COSTOES.size()+w.Restinga.COPAS.size()," oclusao=ok graos=",molhada)
	w.queue_free()
	await process_frame
	quit()
