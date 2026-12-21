extends SceneTree
## M08 | Entrada pelo atalho do jogo, sem chamar o método do botão.
## COSTA_OUT para capturas em OpenGL. M08_BASE=1 reproduz a ponta 3569c494.
const F=preload("res://scripts/sim/farm_sim.gd")
const Jogo=preload("res://scripts/main.gd")
const Menu=preload("res://scripts/ui/menu_jogo.gd")
var jogo:=Jogo.new()
var menu:Menu
var mapa:Control
var s:F
var pasta:=OS.get_environment("COSTA_OUT")
var antes:=OS.get_environment("M08_BASE")=="1"
var gestos:=0

func _init():
	call_deferred("rodar")

func toque(p:Vector2):
	for baixo in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=p
		e.pressed=baixo
		root.push_input(e,true)
	await process_frame
	await process_frame
	gestos+=1

func botao(id:String):
	var b:Button=menu.find_child(id,true,false)
	assert(b!=null and b.is_visible_in_tree() and not b.disabled,id)
	await toque(b.get_global_rect().get_center())

func foto(id:String):
	if pasta.is_empty() or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.get_size()==root.size)
	assert(img.save_png(pasta.path_join("%s_%s_%d.png"%[id,s.avatar,root.size.x]))==OK)

func abrir():
	await toque(jogo.touch.rect_mapa.get_center())
	assert(jogo.pausado and jogo.tela_aberta and not jogo.touch.ativo)
	if not antes:assert(not jogo.hud.visible and not jogo.touch.visible)
	menu=jogo.get_child(-1)
	mapa=menu.corpo.get_node("MapaIlha")
	await create_timer(0.25).timeout

func medir():
	var limites:=root.get_visible_rect()
	var botoes:Array[Rect2]=[]
	for b in menu.find_children("*","Button",true,false):
		if not b.is_visible_in_tree():continue
		var area:Rect2=b.get_global_rect()
		assert(limites.encloses(area) and area.size.y>=20 and area.size.x>=28,str([b.name,area]))
		for r in botoes:
			assert(not r.intersects(area),str([b.name,area,r]))
		botoes.append(area)
	for l:Label in [mapa.legenda,mapa.localizacao,menu.status]:
		var area:=l.get_global_rect()
		assert(limites.encloses(area) and l.get_line_count()==1,str([l.text,area]))
		for b in botoes:assert(not b.intersects(area),str([l.text,area,b]))
	assert(not mapa.localizacao.get_global_rect().intersects(mapa.legenda.get_global_rect()))
	assert(not mapa.legenda.get_global_rect().intersects(menu.status.get_global_rect()))

func percorrer():
	# O poço e as copas em miniatura precisam vir do mesmo conjunto do cenário.
	var copas:={}
	var poco:=false
	for marco in mapa.marcos:
		var caminho:String=marco[0].resource_path
		if caminho.begins_with("res://art/sprites/r21_copa_"):
			copas[caminho]=true
		if caminho=="res://art/sprites/r21_poco_barro.png":poco=true
		assert(caminho.get_file() not in ["arvore_a.png","pinheiro_a.png","coqueiro_f1.png","baoba_f1.png","poco_praca_1712.png"], caminho)
	assert(poco and copas.size()==45, str(copas.size()))
	print("MAPA_ATLAS copas=",copas.size()," poco=",poco)
	assert(mapa.alvos.size()==52 and s.lay.mundo.destinos.size()==50)
	for id in mapa.alvos:
		await toque(mapa.global_position+mapa.tela(mapa.alvos[id]))
		assert(mapa.previa.destino==id and not mapa.caminho.is_empty(),id)
		assert(mapa.caminho[0]==Vector2(s.celula()) and mapa.caminho[-1]==Vector2(mapa.alvos[id]),id)
		assert(s.guia.destino=="")
		medir()
	await botao("mapa_limpar")
	assert(mapa.alvo.x<0)
	for f in mapa.fachadas:
		await toque(mapa.global_position+f.rect.get_center()*mapa.escala-mapa.origem)
		assert(mapa.alvo==f.c and not mapa.selecionar.disabled,str(f))
	assert(mapa.fachadas.size()>=15)
	print("M08_ALVOS ",mapa.alvos.size()," fachadas=",mapa.fachadas.size())

func recuperar():
	var pos:Vector2=mapa.origem
	await botao("mapa_texto")
	assert(mapa.etiquetas.is_empty())
	await botao("mapa_lista")
	assert(menu.aba=="rotas")
	await botao("rotas_proxima")
	await botao("voltar_rotas")
	mapa=menu.corpo.get_node("MapaIlha")
	assert(mapa.origem==pos and mapa.escala==12 and mapa.previa.destino=="mercearia" and not mapa.nomes)
	await botao("mapa_texto")
	await botao("mapa_menos")
	await botao("mapa_menos")
	await toque(mapa.moldura.get_global_rect().get_center())
	assert(mapa.escala==6 and Rect2(Vector2.ZERO,mapa.size).has_point(mapa.tela(s.celula())))

func rota(tela:Vector2i):
	root.size=tela
	await process_frame
	await process_frame
	var largura:=480 if tela.x==480 else 585
	assert(root.get_visible_rect().size==Vector2(largura,270))
	jogo.world.camera.reset_smoothing()
	jogo.world.camera.force_update_scroll()
	jogo._process(0.0)
	await process_frame
	var salvo:=s.para_dict().duplicate(true)
	await foto("campo")
	await abrir()
	assert(mapa.jogador==s.celula())
	await foto("ilha")
	if not antes:
		medir()
		if tela.x==585:await percorrer()
	await toque(mapa.global_position+mapa.tela(mapa.alvos.mercearia))
	assert(mapa.previa.destino=="mercearia")
	await foto("loja")
	await botao("mapa_mais")
	await foto("zoom")
	await botao("mapa_mais")
	await foto("rua")
	if not antes:await recuperar()
	await botao("fechar")
	assert(not jogo.pausado and jogo.touch.ativo and jogo.hud.visible and jogo.touch.visible and s.para_dict()==salvo)
	if not antes:
		await abrir()
		await toque(mapa.global_position+mapa.tela(mapa.alvos.mercearia))
		await botao("mapa_guiar")
		assert(s.guia.destino=="mercearia" and not jogo.pausado)
		jogo._process(0.0)
		await process_frame
		await foto("guia")
		await abrir()
		await toque(mapa.global_position+mapa.tela(mapa.alvos.moinho))
		assert(s.guia.destino=="mercearia" and mapa.previa.destino=="moinho" and mapa.voltar.text=="Desfazer")
		await botao("mapa_limpar")
		assert(s.guia.destino=="mercearia" and mapa.previa.destino=="mercearia")
		await botao("mapa_limpar")
		await botao("fechar")
		jogo._process(0.0)
		assert(s.guia.destino=="" and s.para_dict()==salvo and not jogo.hud.minimapa.visible)
	print("MAPA_M08 ",s.avatar," ",root.size," ",gestos)

func rodar():
	seed(808)
	if not pasta.is_empty():assert(DirAccess.make_dir_recursive_absolute(pasta)==OK)
	root.size=Vector2i(585,270)
	s=F.nova_carreira_configurada(F.Perfis.criar("historia","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"])
	s.minute=610
	jogo.save_path="user://mapa_m08_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(jogo.save_path) and s.salvar(jogo.save_path))
	root.add_child(jogo)
	jogo.set_process(false)
	await process_frame
	assert(jogo._escolher_titulo(true))
	s=jogo.sim
	await create_timer(0.65).timeout
	for t in [Vector2i(585,270),Vector2i(1170,540),Vector2i(480,270)]:
		await rota(t)
	if OS.has_environment("M08_NATIVO"):await rota(Vector2i(2340,1080))
	if not antes:
		# Posição externa real para a rota em vez das coordenadas internas.
		s.loc="mercearia"
		s.pos=F._centro(Vector2i(s.lay.salas.mercearia.spawn[0],s.lay.salas.mercearia.spawn[1]))
		var pe:Vector2=s.pos
		await abrir()
		assert(mapa.jogador==s.lay.portal_sala(s.loc).retorno)
		await toque(mapa.global_position+mapa.tela(mapa.alvos.casa))
		assert(mapa.caminho[0]==Vector2(mapa.jogador))
		await botao("fechar")
		assert(s.pos==pe and s.loc=="mercearia")
	assert(preload("res://scripts/art.gd").faltando.is_empty())
	print("MAPA_M08_OK ",s.avatar," toques=",gestos," base=",antes)
	await preload("encerrar_m08.gd").liberar(jogo)
	quit()
