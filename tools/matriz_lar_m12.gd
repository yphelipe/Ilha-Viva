extends "carreira_m10.gd"
## Ensaio isolado. Percurso e compras sem edição de estado em lar_m12.gd.
## Cruzar os níveis independentes em ordens diferentes, inclusive nos saves
## que compraram só a cozinha antes da atualização.
func piso(sala: Object) -> Array:
	var mapa: Array = []
	for y in 12:
		for x in 16:
			mapa.append(sala._pe_livre(Farm._centro(Vector2i(x,y))))
	return mapa

func validar_oclusao(q: Object) -> int:
	# Comparar o índice espacial com os limites físicos, inclusive ao
	# abandonar um setor sem passar pelas outras células do mesmo setor.
	var amostras:=0
	s.loc="fazenda"
	for grupo in [q.bancadas,q.anteparos,q.jardim]:
		for sp:Sprite2D in grupo:
			var canto:Vector2=sp.position+sp.get_parent().position
			var centro:=canto+sp.texture.get_size()*0.5
			var pe:Vector2=sp.get_parent().position if grupo==q.bancadas else canto+Vector2(0,sp.texture.get_height())
			var limite:float=6.0 if grupo==q.bancadas else (5.0 if grupo==q.anteparos else 4.0)
			for x in [centro.x,canto.x-limite+1,2*centro.x-canto.x+limite-1]:
				s.pos=Vector2(x,pe.y-1)
				q.atualizar(s)
				assert(sp.modulate.a<0.5,str([s.pos,canto,pe,sp.texture.resource_path]))
				s.pos=Vector2(8,8)
				q.atualizar(s)
				assert(is_equal_approx(sp.modulate.a,1.0))
				amostras+=1
	return amostras

func rodar():
	await criar_matriz()
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()

func criar_matriz():
	root.size=Vector2i(585,270)
	await process_frame
	await criar()
	var ocultos:=validar_oclusao(m.world.quintais.quadra)
	s.loc="casa"
	s.pos=Farm._centro(Vector2i(7,7))
	m.world.mostrar_local("casa")
	var mapa:=piso(s)
	assert(mapa[6*16+3] and mapa[6*16+12])
	var r: Object=m.world.reformas
	assert(r.partes.size()==24)
	var combinacoes:=0
	for cozinha in [2,0,1]:
		for casa in [0,3,1,2]:
			var dados:Dictionary=s.para_dict().duplicate(true)
			dados.progresso.melhorias.casa=casa
			dados.progresso.melhorias.cozinha=cozinha
			var salvo=Farm.new()
			assert(salvo.de_dict(JSON.parse_string(JSON.stringify(dados,"",true,true)))=="")
			var esperado:=mapa.duplicate()
			if casa==3:
				for y in [6,7]:esperado[16*y+15]=true
			assert(salvo.loc=="casa" and piso(salvo)==esperado)
			for y in 12:
				for x in range(16,22):
					var c:=Vector2i(x,y)
					assert(salvo._pe_livre(Farm._centro(c))==(casa==3 and x<20 and y>=5 and y<=9))
					assert(salvo.lay.sala_despensa(c)==(casa==3 and x<20 and y==4))
			if casa==3:
				salvo.pos=Farm._centro(Vector2i(18,5))
				salvo.facing="cima"
				assert(salvo.contexto().tipo=="despensa")
				var novo=Farm.new()
				assert(novo.de_dict(salvo.para_dict())=="" and novo.pos==salvo.pos and novo._pe_livre(novo.pos))
			var antes:Dictionary=salvo.para_dict().duplicate(true)
			r.atualizar(salvo)
			for parte in r.partes:
				assert(parte[0].visible==(parte[2]<=(casa if parte[1]=="casa" else cozinha)))
				assert(parte[0].scale==Vector2.ONE)
			assert(salvo.para_dict()==antes)
			combinacoes+=1
	print("M12_MATRIZ_OK ",avatar," combinacoes=",combinacoes," celulas=",mapa.size()," oclusoes=",ocultos)
