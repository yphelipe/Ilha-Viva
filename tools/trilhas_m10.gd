extends "mapa_m08.gd"
## Godot 4.6.3, ROTA_AVATAR=feminino ou masculino, COSTA_OUT opcional.
## O mesmo teste em OpenGL grava a escala nativa e em headless confere os toques.
const T = preload("res://scripts/ui/trilhas_ilha.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")

func carta() -> Control:
	return menu.corpo.get_node("CartaTrilhas")

func conferir(i:int) -> void:
	assert(menu.aba=="trilhas_ilha" and jogo.pausado)
	var quadro:=carta()
	var destino:=T.celula(s,i)
	assert(quadro.alvo==destino and quadro.alvos.size()==8)
	assert(quadro.caminho.size()>0 and quadro.caminho[0]==Vector2(s.celula()), str([i,destino,quadro.caminho.size()]))
	assert(quadro.caminho[-1]==Vector2(destino))
	for j in range(1,quadro.caminho.size()):
		var passo:=Vector2i(quadro.caminho[j])
		assert(Vector2(passo).distance_squared_to(quadro.caminho[j-1])==1)
		assert(not s.lay.bloqueada(passo))
	var botoes:Array[Rect2]=[]
	var limites:=root.get_visible_rect()
	for b:Button in menu.find_children("*","Button",true,false):
		if not b.is_visible_in_tree(): continue
		var area:=b.get_global_rect()
		assert(area.size.x>=28 and area.size.y>=20 and limites.encloses(area),str([b.name,area]))
		assert(not quadro.get_global_rect().intersects(area),str([b.name,area]))
		for r in botoes: assert(not area.intersects(r),str([b.name,area,r]))
		botoes.append(area)
	for l:Label in menu.find_children("*","Label",true,false):
		var area:=l.get_global_rect()
		assert(limites.encloses(area) and l.get_line_count()==1,str([l.text,area]))
		for b in botoes: assert(not area.intersects(b),str([l.text,area,b]))
	for j in T.POLOS.size():
		var ligar:=menu.find_child("ligacao_"+T.POLOS[j],true,false)
		assert((ligar != null)==(j in T.vizinhos(i)))

func testar(tamanho:Vector2i):
	root.size=tamanho
	await process_frame
	await process_frame
	jogo.world.camera.reset_smoothing()
	jogo.world.camera.force_update_scroll()
	jogo._process(0.0)
	await process_frame
	var original:=s.para_dict().duplicate(true)
	var pe:=s.pos
	assert(s.lay.mundo.destinos.size()==50 and s.guia.destino=="")
	await abrir()
	assert(mapa.alvos.size()==52)
	await foto("ilha")
	await botao("mapa_trilhas")
	conferir(0)
	for i in T.POLOS.size():
		await botao("trilha_"+T.POLOS[i])
		conferir(i)
		if i==3:
			assert(carta().previa.etapas.size()==G.NORTE.size()+1)
			for passo in G.NORTE: assert(Vector2(passo) in carta().caminho)
		await foto("trilha_"+T.POLOS[i])
		assert(s.guia.destino=="" and s.pos==pe)
	for i in T.POLOS.size():
		var c:=carta()
		await toque(c.global_position+c.tela(c.alvos[i]))
		conferir(i)
	await botao("trilha_lista")
	assert(menu.aba=="rotas")
	await botao("voltar_rotas")
	mapa=menu.corpo.get_node("MapaIlha")
	await toque(mapa.global_position+mapa.tela(mapa.alvos.moinho))
	await botao("mapa_mais")
	await botao("mapa_texto")
	var origem:Vector2=mapa.origem
	await botao("mapa_lista")
	await botao("trilhas_ilha")
	await botao("trilha_clareira")
	await botao("trilha_mapa")
	mapa=menu.corpo.get_node("MapaIlha")
	assert(mapa.origem==origem and mapa.escala==6 and not mapa.nomes)
	assert(mapa.previa.destino=="moinho" and s.guia.destino=="")
	await botao("mapa_menos")
	await botao("mapa_trilhas")
	await botao("trilha_clareira")
	await botao("ligacao_cume")
	assert(not jogo.pausado and s.guia.destino==G.MARCA and s.guia.marca==T.SERRA)
	assert(s.guia.distancias.has(s.celula()) and s.guia.distancias[T.SERRA]==0)
	await abrir()
	assert(mapa.alvo==T.SERRA)
	await botao("mapa_trilhas")
	await botao("trilha_cume")
	await botao("ligacao_clareira")
	assert(not jogo.pausado and s.guia.destino=="clareira")
	assert("Ponte norte" in s.guia.indicar(s))
	var rota_inicial:Array=s.guia.desvio.duplicate()
	await abrir()
	assert(mapa.caminho.size()==rota_inicial.size())
	for i in rota_inicial.size(): assert(mapa.caminho[i]==Vector2(rota_inicial[i]))
	await foto("rota_norte")
	await botao("mapa_trilhas")
	await botao("trilha_praca")
	await botao("trilha_guiar")
	assert(s.guia.destino=="praca" and s.para_dict()==original)
	for desvio in [[1,"poco",T.POCO],[7,"farol",T.FAROL],[7,"pier",T.PIER]]:
		await abrir()
		await botao("mapa_trilhas")
		await botao("trilha_"+T.POLOS[desvio[0]])
		await botao("trilha_"+desvio[1])
		assert(not jogo.pausado and s.guia.destino==G.MARCA and s.guia.marca==desvio[2])
		assert(s.guia.distancias.has(s.celula()) and s.guia.distancias[desvio[2]]==0)
		await abrir()
		assert(mapa.alvo==desvio[2] and mapa.caminho.size()>1)
		await foto("rota_"+desvio[1])
		await botao("fechar")
		assert(s.pos==pe and s.para_dict()==original)
	await abrir()
	await botao("mapa_trilhas")
	await botao("trilha_nascente")
	await botao("trilha_moinho")
	assert(s.guia.destino=="moinho" and s.para_dict()==original)
	await abrir()
	await botao("mapa_limpar")
	await botao("fechar")
	assert(not jogo.pausado and s.pos==pe and s.guia.destino=="" and s.para_dict()==original)
	print("TRILHAS_TOQUE ",s.avatar," ",root.size," gestos=",gestos)

func rodar():
	seed(808)
	if not pasta.is_empty():assert(DirAccess.make_dir_recursive_absolute(pasta)==OK)
	root.size=Vector2i(585,270)
	s=F.nova_carreira_configurada(F.Perfis.criar("historia","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"])
	s.minute=610
	jogo.save_path="user://trilhas_m10_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(jogo.save_path) and s.salvar(jogo.save_path))
	root.add_child(jogo)
	jogo.set_process(false)
	await process_frame
	assert(jogo._escolher_titulo(true))
	s=jogo.sim
	await create_timer(0.65).timeout
	for t in [Vector2i(585,270),Vector2i(480,270)]:
		await testar(t)
	var faltando := preload("res://scripts/art.gd").faltando
	if not faltando.is_empty():
		push_error("Faltam texturas na cena "+str(faltando))
		quit(1)
		return
	print("TRILHAS_TOQUE_OK ",s.avatar," gestos=",gestos)
	await preload("encerrar_m08.gd").liberar(jogo)
	quit()
