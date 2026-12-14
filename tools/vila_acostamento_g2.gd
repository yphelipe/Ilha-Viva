extends "vistas_fazenda_mm49.gd"
## Verifica o shader estatico do acostamento e gera evidencias visuais
## no proprio Godot, com a mesma camera do G1.
func rodar():
	var l:=s.lay
	var sonda:=Image.create(l.w*16,l.h*16,false,Image.FORMAT_RGBA8)
	sonda.fill(Color.BLACK)
	var modificado:int=w.VilaAcostamento.compor(l,sonda)
	assert(modificado>100,"Nenhum acabamento de rua aplicado")
	# A pedra da loja é aplicada depois do acostamento. Abaixo dela e na
	# junta com a rua não pode haver uma segunda borda de grama.
	for c in [Vector2i(49,17),Vector2i(50,17),Vector2i(49,18)]:
		var mascara:int=w.VilaAcostamento.beiradas(l,c)
		print("JUNTA ",c," mascara=",mascara)
		if mascara!=0:
			push_error("Grama sob a entrada da mercearia em "+str(c))
			quit(1)
			return
	var bordas:=0
	var caminhos:=0
	var materializados:=0
	for y in range(8,24):
		for x in range(40,79):
			var c:=Vector2i(x,y)
			var m:int=w.VilaAcostamento.beiradas(l,c)
			if l.terreno(c)=="p" and m!=0:
				bordas+=1
				# Mesmo tile irregular deve manter o miolo de passagem.
				assert(sonda.get_pixel(x*16+8,y*16+8)==Color.BLACK,"Eixo da rua coberto: "+str(c))
				caminhos+=1
			if l.terreno(c)=="p" and l.material_terreno(c)=="praca":
				assert(sonda.get_pixel(x*16+8,y*16+8)==Color.BLACK,"Praca alterada: "+str(c))
				materializados+=1
	assert(bordas>=50 and caminhos>=50 and materializados>=10,"Amostra da vila inesperada")
	root.content_scale_size=Vector2i(576,324)
	s.day=7
	s.minute=600
	s.clima="sol"
	s.pos=F._centro(Vector2i(60,19))
	s.facing="baixo"
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	for destino in ["vila","mercado","oficina","acesso"]:
		var pontos:Dictionary={
			"vila":Vector2i(60,19),
			"mercado":Vector2i(50,18),
			"oficina":Vector2i(69,19),
			"acesso":Vector2i(57,21)
		}
		s.pos=F._centro(pontos[destino])
		assert(s._pe_livre(s.pos),"Destino bloqueado: "+destino)
		await foto(destino,s.pos)
	w.queue_free()
	await process_frame
	print("VILA_G2_OK beiradas=",bordas," pixels=",modificado," praca=",materializados)
	quit()
