extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const UI=preload("res://scripts/ui/menu_jogo.gd")
const G=preload("res://scripts/sim/guia_mundo.gd")
var s=F.new()
var menu:=UI.new()
var erros:=0
var testes:=0
var pasta:=OS.get_environment("MAPA_OUT")

func _init():
	call_deferred("rodar")

func conferir(v:bool,t:String):
	testes+=1
	if not v:
		erros+=1
		push_error(t)

func foto(id:String):
	if pasta!="" and DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
		conferir(root.get_texture().get_image().save_png(pasta.path_join(id+".png"))==OK,id)

func toque(m:Control, ponto:Vector2) -> void:
	for iniciar in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.position=ponto
		ev.pressed=iniciar
		ev.index=0
		m._gui_input(ev)

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu.find_child("aba_mapa",true,false).pressed.emit()
	var m:=menu.corpo.get_node("MapaIlha")
	await create_timer(0.25).timeout
	var anteriores: Dictionary=m.alvos.duplicate()
	var costa: Dictionary=s.lay.mundo.destinos.duplicate()
	var mudas:={"estufim":Vector2i(30,59),"entreposto":Vector2i(82,16)}
	for id in mudas:
		conferir(m.alvos.get(id)==mudas[id] and anteriores.erase(id) and costa.erase(id),"Mudas "+id)
	conferir(anteriores.size()==50 and costa.size()==48,"Encosta antes da Rota das Mudas")
	var encosta:={"orquideas":Vector2i(101,17),"cura":Vector2i(109,19),"terreiro_cura":Vector2i(113,18)}
	for id in encosta:
		conferir(m.alvos.get(id)==encosta[id] and anteriores.erase(id) and costa.erase(id),"Baunilha "+id)
	conferir(anteriores.size()==47 and costa.size()==45,"Serra antes da encosta")
	var alto:={"cume":Vector2i(88,15),"colmeias":Vector2i(89,12),"apiario":Vector2i(98,10)}
	for id in alto:
		conferir(m.alvos.get(id)==alto[id] and anteriores.erase(id) and costa.erase(id),"Serra "+id)
	conferir(anteriores.size()==44 and costa.size()==42,"Raízes da Foz")
	for id in ["mangue","salina"]:
		var destino:=Vector2i(14,57) if id=="mangue" else Vector2i(6,61)
		conferir(m.alvos.get(id)==destino and anteriores.erase(id) and costa.erase(id),"Foz "+id)
	conferir(anteriores.size()==42 and costa.size()==40,"Rua dos ofícios")
	for id in ["padaria","moinho"]:
		var ponto:=Vector2i(58,28) if id=="padaria" else Vector2i(75,8)
		conferir(m.alvos.get(id)==ponto and anteriores.erase(id) and costa.erase(id),"Ofício "+id)
	conferir(anteriores.size()==40 and costa.size()==38,"Caminho dos Pescadores")
	for id in ["ponte_fibras","trancado","secagem","juncal"]:
		conferir(m.alvos.has(id) and anteriores.erase(id) and costa.erase(id),"Enseada "+id)
	conferir(anteriores.size()==36 and costa.size()==34,"Destinos da integração")
	conferir(m.alvos.get("tinturaria")==Vector2i(101,42) and anteriores.erase("tinturaria") and costa.erase("tinturaria"),"Tinturaria")
	conferir(m.alvos.get("cabo")==Vector2i(120,48) and anteriores.erase("cabo") and costa.erase("cabo"),"Cabo das Flores")
	for id in ["ponta","mirante","bosque_ponta"]:
		var c: Vector2i = Vector2i(s.lay.mundo.destinos[id][0],s.lay.mundo.destinos[id][1])
		conferir(m.alvos.get(id)==c and anteriores.erase(id) and costa.erase(id),"MM56 destino "+id)
	conferir(m.alvos.get("secador")==Vector2i(70,64) and anteriores.erase("secador") and costa.erase("secador"),"posição do secador")
	conferir(m.alvos.get("casa_redes")==Vector2i(88,63) and anteriores.erase("casa_redes") and costa.erase("casa_redes"),"posição da Casa das Redes")
	conferir(costa.size()==27 and anteriores.size()==29 and anteriores.has_all(costa.keys()),"27 destinos e as duas paradas de leitura")
	for nome in ["baixio","banca_mares","mesa_mares"]:
		conferir(anteriores.erase(nome) and costa.erase(nome), "destino da feira "+nome)
	conferir(costa.size()==24 and anteriores.size()==26 and anteriores.has_all(costa.keys()),"24 destinos e as duas paradas de leitura")
	for novo in ["travessia","viveiro","entregas"]:
		conferir(anteriores.erase(novo), "destino da costa "+novo)
	conferir(anteriores.size()==23 and anteriores.has_all(G.PARADAS.keys()),"21 destinos e as duas paradas de leitura")
	conferir(s.lay.mundo.destinos.size()==40+2+3+3+2 and m.alvos.size()==42+2+3+3+2 and m.alvos.size()==G.NOMES.size(),"40 destinos, dois do mangue, três da serra, três da encosta, dois da rota das mudas e as duas paradas de leitura")
	conferir(m.jogador==s.celula() and m.base!=null,"posição real")
	var espacos: Array[Rect2]=[]
	for aba in UI.ABAS:
		var b:Button=menu.find_child("aba_"+aba[0],true,false)
		for r in espacos:
			conferir(not b.get_global_rect().intersects(r),"abas sobrepostas "+aba[0])
		espacos.append(b.get_global_rect())
	await foto("ilha")
	conferir(m.pista.x<0 and menu.find_child("mapa_pista",true,false)==null,"sem pista antes da história")
	for f in m.fachadas:
		toque(m, f.rect.get_center()*m.escala-m.origem)
		conferir(m.alvo==f.c and not m.selecionar.disabled and not s.lay.bloqueada(m.alvo),"Fachada acessível "+str(f))
	conferir(m.fachadas.size()>=6,"Casa, galinheiro, ruína e três fachadas da vila")
	var de:Vector2=s.pos
	for id in m.alvos:
		toque(m,m.tela(m.alvos[id]))
		conferir(m.previa.destino==id and not m.selecionar.disabled,"alvo "+id)
		conferir(m.caminho.size()==m.previa.distancias.get(s.celula(),-1)+1,"distância "+id)
		for i in range(1,m.caminho.size()):
			var c:=Vector2i(m.caminho[i])
			conferir(not s.lay.bloqueada(c) and m.caminho[i-1].distance_to(m.caminho[i])==1.0,"trajeto "+id)
	conferir(s.pos==de and s.guia.destino=="","prévia sem deslocar ou mudar guia")
	toque(m,m.tela(m.alvos.mercearia))
	await foto("rota")
	m.aproximar.pressed.emit()
	conferir(m.escala==6 and Rect2(Vector2.ZERO,m.size).has_point(m.tela(m.alvos.mercearia)),"zoom no destino")
	await foto("detalhe")
	var anterior: Vector2i=m.alvo
	var inicio: Vector2=m.origem
	var down:=InputEventScreenTouch.new()
	down.index=3
	down.position=Vector2(100,70)
	down.pressed=true
	m._gui_input(down)
	var mover:=InputEventScreenDrag.new()
	mover.index=3
	mover.position=Vector2(58,70)
	m._gui_input(mover)
	down.position=mover.position
	down.pressed=false
	m._gui_input(down)
	conferir(m.alvo==anterior and m.origem!=inicio,"Arraste não dispara marcação")
	down.pressed=true
	m._gui_input(down)
	m._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	down.pressed=false
	m._gui_input(down)
	conferir(m.alvo==anterior and m.dedo == -2,"Perda de foco cancela o gesto")
	m.centrar()
	conferir(Rect2(Vector2.ZERO,m.size).has_point(m.tela(s.celula())),"localizar jogador")
	m.zoom(0.5)
	m.escolher(Vector2i(-1,-1))
	conferir(m.selecionar.disabled,"fora da ilha")
	m.escolher(Vector2i(7,8))
	conferir(not m.selecionar.disabled and m.previa.destino==G.MARCA,"marca livre")
	m.selecionar.pressed.emit()
	conferir(s.guia.destino==G.MARCA and s.pos==de,"guia da marca")
	s.day+=1
	conferir(s.guia.indicar(s,false)!="" and s.guia.marca==Vector2i(7,8),"recalcula de manhã")
	s.loc="casa"
	menu=UI.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("mapa")
	m=menu.corpo.get_node("MapaIlha")
	conferir(m.jogador==s.lay.portal_sala("casa").retorno,"posição externa da casa")
	m.parar()
	conferir(s.guia.destino=="" and m.caminho.is_empty(),"cancelar")
	menu.find_child("mapa_lista",true,false).pressed.emit()
	var botoes: Array[Rect2] = []
	for id in G.NOMES:
		var b: Button = menu.find_child("rota_"+id,true,false)
		if b == null:
			var proximo: Button = menu.find_child("rotas_proxima",true,false)
			conferir(proximo != null and not proximo.disabled, "paginação acessível "+id)
			if proximo == null or proximo.disabled:
				continue
			proximo.pressed.emit()
			botoes.clear()
			b = menu.find_child("rota_"+id,true,false)
		conferir(b != null, "botão presente "+id)
		if b == null:
			continue
		var r := b.get_rect()
		conferir(not b.disabled and Rect2(Vector2.ZERO,menu.corpo.size).encloses(r),"Botão de destino "+id)
		for outro in botoes:
			conferir(not r.intersects(outro),"Sem sobreposição na lista "+id)
		botoes.append(r)
	await foto("lista")
	menu.find_child("voltar_rotas",true,false).pressed.emit()
	conferir(menu.aba=="mapa","Lista volta ao mapa")
	menu._ir("rotas")
	# A pagina da lista e preservada ao sair. A oficina esta na primeira.
	# Voltar por botoes reais antes de testar a selecao antiga.
	for i in range(20):
		var anterior_pagina: Button = menu.find_child("rotas_anterior",true,false)
		if anterior_pagina==null or anterior_pagina.disabled:
			break
		anterior_pagina.pressed.emit()
	var oficina: Button = menu.find_child("rota_oficina",true,false)
	conferir(oficina!=null and not oficina.disabled,"rota da oficina na pagina inicial")
	if oficina!=null:
		oficina.pressed.emit()
	conferir(s.guia.destino=="oficina","lista de rotas preservada")
	await process_frame
	const O=preload("res://scripts/sim/origens.gd")
	const Perfis=preload("res://scripts/sim/perfis_carreira.gd")
	for avatar in O.PISTAS:
		var j=F.nova_carreira_configurada(Perfis.criar("historia","classico"))
		j.avatar=avatar
		j._ev("entrou_casa")
		j.prog.concluir_historia("hist_chegada")
		menu=UI.new()
		root.add_child(menu)
		menu.abrir(j,ThemeDB.fallback_font,{})
		menu._ir("mapa")
		m=menu.corpo.get_node("MapaIlha")
		var botao: Button=menu.find_child("mapa_pista",true,false)
		conferir(botao!=null,"Atalho da pista "+avatar)
		if botao==null:
			continue
		botao.pressed.emit()
		conferir(not m.caminho.is_empty() and j.guia.destino=="","prévia da pista "+avatar)
		var pe: Vector2i=m.alvo
		conferir(j.lay.gatilho(pe+Vector2i.UP).get("obj","")==O.PISTAS[avatar],"Chega ao lado de leitura "+avatar)
		await create_timer(0.2).timeout
		await foto("pista_"+avatar)
		m.selecionar.pressed.emit()
		j.pos=F._centro(pe)
		j.facing="cima"
		j.tool_idx=j.Defs.TOOLS.find("mao")
		conferir(j.guia.indicar(j,false)=="Chegou · Mão para cima" and j.contexto().tipo=="ler","Leitura disponível com a guia "+avatar)
		await process_frame
	print("MAPA_ILHA checks=",testes," falhas=",erros)
	if erros==0:
		print("MAPA_ILHA_OK")
	quit(1 if erros>0 else 0)
