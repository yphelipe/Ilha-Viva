extends SceneTree
## M08 | Menu real sobre a fazenda. MENU_M08 escolhe uma pasta de capturas.
## MENU_M08_BASE=1 reproduz a versão 3569c494 antes dos ajustes de leitura.
const F=preload("res://scripts/sim/farm_sim.gd")
const Jogo=preload("res://scripts/main.gd")
const Menu=preload("res://scripts/ui/menu_jogo.gd")
var jogo:=Jogo.new()
var menu:Menu
var s:F
var pasta:=OS.get_environment("MENU_M08")
var base:=OS.get_environment("MENU_M08_BASE")=="1"
var toques:=0

func _init():
	call_deferred("rodar")

func tocar(id:String, ponto:=Vector2.ZERO):
	var alvo:Button=menu.find_child(id,true,false)
	assert(alvo!=null and alvo.is_visible_in_tree() and not alvo.disabled,id)
	var r:=alvo.get_global_rect()
	if ponto==Vector2.ZERO: ponto=r.get_center()
	assert(r.has_point(ponto),str([id,ponto,r]))
	for baixo in [true,false]:
		var evento:=InputEventScreenTouch.new()
		evento.position=ponto
		evento.pressed=baixo
		root.push_input(evento,true)
	await process_frame
	await process_frame
	toques+=1

func foto(id:String):
	if pasta.is_empty() or DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.get_size()==root.size)
	assert(img.save_png(pasta.path_join("%s_%d.png"%[id,root.size.x]))==OK)

func conferir_abas():
	var abas:Array[Rect2]=[]
	for id in Menu.ABAS:
		var b:Button=menu.find_child("aba_"+id[0],true,false)
		assert(b.button_pressed==(id[0]==menu.aba))
		assert(b.size.y>=20 and b.size.x>=36)
		var r:=b.get_global_rect()
		assert(root.get_visible_rect().encloses(r))
		for outro in abas: assert(not r.intersects(outro))
		abas.append(r)

func conferir_mochila():
	conferir_abas()
	var nome:Label=menu.corpo.get_node("mochila_nome")
	var fazenda:Label=menu.corpo.get_node("mochila_fazenda")
	var estado:Label=menu.corpo.get_node("mochila_estado")
	assert(nome.text==s.nome and fazenda.text==s.fazenda)
	assert(not nome.get_rect().intersects(fazenda.get_rect()),str([nome.get_rect(),fazenda.get_rect()]))
	assert(not fazenda.get_rect().intersects(estado.get_rect()))
	for l:Label in [nome,fazenda,estado]:
		assert(menu.corpo.get_global_rect().encloses(l.get_global_rect()))
		assert(l.get_minimum_size().x<=l.size.x)
	await tocar("mochila_seguinte")
	assert(menu.mochila_pagina==1)
	await tocar("mochila_anterior")
	await tocar("mochila_grupo_2")
	await tocar("slot_nabo")
	assert(menu.sel_item=="nabo" and "Lúcia" in menu.status.text)
	assert("4x Nabo" in menu.status.text and "224 moedas" in menu.status.text)
	assert(menu.corpo.get_node("slot_nabo/abreviado").text=="999+")
	assert(str(s.inv.nabo) in menu.corpo.get_node("info_titulo").text)
	await foto("pedido")
	await tocar("mochila_grupo_0")

func conferir(tela:Vector2i):
	root.size=tela
	await process_frame
	await process_frame
	var largura:=int(root.get_visible_rect().size.x)
	assert(largura==(480 if tela.x==480 else 585),str([tela,largura]))
	jogo.world.camera.force_update_scroll()
	var centro:=largura*0.5
	var anterior:=s.para_dict().duplicate(true)
	jogo._abrir_menu()
	menu=jogo.get_child(-1)
	await create_timer(0.24).timeout
	assert(menu.aba=="mochila" and jogo.pausado)
	await foto("mochila")
	if not base: await conferir_mochila()
	await tocar("aba_diario",Vector2(centro-138,21))
	assert(menu.aba=="diario")
	await foto("diario")
	if not base:
		conferir_abas()
		var prazo:Label=menu.find_child("diario_pedido",true,false)
		assert(prazo.get_rect().end.x<315 and "7 de Primavera" in prazo.text)
		await tocar("ver_prazo")
		assert(menu.aba=="calendario" and menu.cal_dia==7)
		await tocar("cal_voltar")
	await tocar("abrir_colecoes",Vector2(centro+164,43))
	assert(menu.aba=="colecoes")
	await tocar("abrir_memorias",Vector2(centro+70,44))
	await tocar("vigia_abrir",Vector2(centro+78,44))
	assert(menu.aba=="vigia")
	await tocar("vigia_voltar")
	await tocar("memorias_voltar")
	await tocar("colecoes_voltar")
	assert(menu.aba=="diario")
	await tocar("abrir_calendario")
	assert(menu.aba=="calendario")
	await tocar("cal_dia_7")
	await foto("calendario")
	if not base:
		var painel:ScrollContainer=menu.corpo.get_node("DetalhesDaData")
		assert(painel.get_child(0).get_child(1).text=="Pedido: Lúcia: 4x Nabo")
	await tocar("cal_voltar")
	await tocar("aba_mochila")
	await tocar("fechar")
	assert(not jogo.pausado and s.para_dict()==anterior)
	print("MENU_M08 ",tela," lógico=",largura," toques=",toques)

func extremos():
	# Alta densidade sintética de prazos. A data vira o ano, depois
	# "hoje" e finalmente expira. A consulta não entrega a encomenda.
	s.nome="W".repeat(F.NOME_MAX)
	s.fazenda="M".repeat(F.NOME_MAX)
	s.day=112
	s.pedido={"dia":107,"prazo":113,"morador":"bento","item":"broa_flor","qtd":20,"feito":false}
	for id in F.Defs.MELHORIAS:
		s.prog.servicos[id]={"nivel":0,"pronto":113}
	jogo._abrir_menu()
	menu=jogo.get_child(-1)
	await create_timer(0.18).timeout
	for chave in ["mochila_nome","mochila_fazenda"]:
		var l:Label=menu.corpo.get_node(chave)
		assert(menu.corpo.get_global_rect().encloses(l.get_global_rect()))
	await tocar("aba_diario")
	var prazo:Label=menu.find_child("diario_pedido",true,false)
	assert("amanhã, 1 de Primavera" in prazo.text and prazo.get_rect().end.x<315,prazo.text)
	await tocar("ver_prazo")
	assert(menu.cal_ano==2 and menu.cal_est==0 and menu.cal_dia==1)
	var detalhe:ScrollContainer=menu.corpo.get_node("DetalhesDaData")
	for l:Label in detalhe.get_child(0).get_children():
		assert(l.get_rect().end.x<=detalhe.size.x)
		assert(not "…" in l.text and l.get_visible_line_count()==l.get_line_count())
	assert(detalhe.get_v_scroll_bar().visible)
	detalhe.scroll_vertical=999
	await process_frame
	assert(detalhe.scroll_vertical>0)
	s.day=113
	await tocar("cal_voltar")
	assert("hoje, 1 de Primavera" in menu.find_child("diario_pedido",true,false).text)
	s.day=114
	await tocar("aba_diario")
	assert(not menu.find_child("ver_prazo",true,false) and not s.pedido.feito)
	await tocar("fechar")

func rodar():
	seed(808)
	if not pasta.is_empty(): assert(DirAccess.make_dir_recursive_absolute(pasta)==OK)
	s=F.nova_carreira_configurada(F.Perfis.criar("historia","classico",true))
	s.nome="Maximiliano Sá"
	s.fazenda="Morro das Aves"
	assert(F.nome_valido(s.nome)==s.nome and F.nome_valido(s.fazenda)==s.fazenda)
	jogo.save_path="user://menu_m08_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(jogo.save_path) and s.salvar(jogo.save_path))
	root.add_child(jogo)
	jogo.set_process(false)
	await process_frame
	assert(jogo._escolher_titulo(true))
	s=jogo.sim
	await create_timer(0.65).timeout
	# Estado denso só na memória, para provar que ler e filtrar não consome itens.
	s.pedido={"dia":1,"prazo":7,"morador":"lucia","item":"nabo","qtd":4,"feito":false}
	assert(F.valida_pedido(s.pedido)=="")
	for id in F.Defs.ITENS: s.inv[id]=99
	s.inv.nabo=F.EstoqueTx.MAX_PILHA-1
	for tela in [Vector2i(585,270),Vector2i(1170,540),Vector2i(480,270)]:
		await conferir(tela)
	if not base: await extremos()
	assert(toques==(36 if base else 62),str(toques))
	print("MENU_M08_OK toques=",toques)
	for voz:AudioStreamPlayer in jogo.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	jogo.queue_free()
	await process_frame
	await process_frame
	quit()
