extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = F.Campo
const Casa = F.Casa
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Lab = preload("res://scripts/tests/politica_mm23.gd")
var falhas := 0
var n := 0
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
var menu := Menu.new()

func exigir(ok: bool, msg: String) -> void:
	n += 1
	if not ok:
		falhas += 1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func foto(nome: String) -> void:
	if DisplayServer.get_name()=="headless" or OS.get_environment("MM30_OUT")=="":
		return
	await create_timer(0.45).timeout
	await RenderingServer.frame_post_draw
	exigir(root.get_texture().get_image().save_png(OS.get_environment("MM30_OUT")+"/"+nome+".png")==OK,nome)

func botao(id: String) -> void:
	var b: Button = menu.find_child(id,true,false)
	exigir(b != null and not b.disabled,id)
	if b and not b.disabled:
		b.pressed.emit()

func recarregar(obj: Object) -> Object:
	var d: Dictionary = obj.para_dict()
	var novo := F.new()
	var erro := novo.de_dict(JSON.parse_string(JSON.stringify(d,"",true,true)))
	var depois := novo.para_dict()
	exigir(erro.is_empty() and d.size()==depois.size(),"persistência "+erro)
	for k in d:
		if k == "lagoa_estoque":
			exigir(d[k].size()==depois[k].size(),"espécies")
			for especie in d[k]:
				exigir(absf(d[k][especie]-depois[k].get(especie,-1.0))<1e-10,"estoque "+especie)
		else:
			exigir(d[k]==depois.get(k),"persistência "+k)
	return novo if erro.is_empty() else obj

func local(id: String) -> void:
	var xy: Array = s.lay.mundo.destinos[id]
	s.pos = F._centro(Vector2i(xy[0],xy[1]))
	s.loc = "fazenda"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	exigir(s._pe_livre(s.pos),"pé livre "+id)

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	var legado: Dictionary = s.para_dict()
	legado.amizades.erase("ria")
	var migrado := F.new()
	exigir(migrado.de_dict(legado)=="" and migrado.vizinhos.amizades.ria.pontos==0,"save anterior")
	s.vizinhos.tick(0.1,600,"sol",0)
	exigir(not s.vizinhos.presente("ria"),"trava de presença")
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("diario")
	botao("abrir_hoje")
	await foto("hoje")
	botao("hoje_ria")
	exigir(menu.aba=="ria","acesso diário")
	menu._ir("amigos")
	await foto("vila")
	botao("abrir_ria")
	await foto("ria")
	botao("escrever_ria")
	await foto("resposta")
	botao("voltar_ria")
	botao("escrever_ria")
	botao("voltar_ria")
	exigir(s.vizinhos.amizades.ria.pontos==20,"amizade diária")
	s.inv.flor = 2
	botao("flor_ria")
	exigir(s.inv.flor==2,"confirmação")
	botao("flor_ria")
	exigir(s.inv.flor==1 and s.vizinhos.amizades.ria.pontos==100,"presente")
	for id in C.PONTOS:
		var p: Array = C.PONTOS[id]
		s.minute = p[1]
		s.clima = "sol"
		exigir(not C.observar(s,id),"distância")
		local(id)
		s.guia.definir(s,id)
		s.minute = p[2]
		exigir(not C.observar(s,id),"horário exclusivo")
		s.minute = p[1]
		if id!="nascente":
			s.clima = "chuva"
			exigir(not C.observar(s,id),"clima")
			s.clima = "sol"
		exigir(s.contexto().tipo=="observar_ria" and s.usar().ok,"interação "+id)
		exigir(not C.observar(s,id) and s.guia.destino=="","registro único")
	menu._ir("ria")
	botao("enviar_campo")
	exigir(C.enviar(s)=="" and s.vizinhos.amizades.ria.pontos==200,"relato único")
	await foto("relato")
	s = recarregar(s)
	var canteiro := Vector2i(8,13)
	s.pos = F._centro(canteiro-Vector2i.DOWN)
	s.facing = "baixo"
	s.soil[canteiro] = {"lavrado":true,"molhado":false,"cultura":"nabo","idade":F.Defs.CROPS.nabo.dias,"ultima_cultura":"mandioca","saude_solo":83}
	exigir(F.ManejoSolo.planejar(s.soil[canteiro],"nabo",true).perda==0,"previsão de rotação")
	exigir(s.usar().ok and s.soil[canteiro].saude_solo==83 and s.soil[canteiro].ultima_cultura=="nabo","colheita alternada")
	exigir(F.ManejoSolo.planejar(s.soil[canteiro],"nabo",true).perda==8,"monocultura")
	s.day = 13
	s.minute = 600
	local("praca")
	exigir(C.feira(s) and not C.feira(s),"exposição diária")
	s.day = 14
	s.vizinhos.amizades.ria.pontos = 300
	s.clima_forcado = "sol"
	s.soil[Vector2i(9,13)] = {"lavrado":true,"cultura":"nabo","idade":0,"molhado":false}
	menu.sim = s
	menu._ir("visitas")
	botao("combinar_visita")
	botao("combinar_visita")
	exigir(not s.prog.stats.has(Casa.CONVITE),"convite revogável")
	botao("combinar_visita")
	await foto("visita")
	s = recarregar(s)
	s.clima_forcado = "sol"
	s.dormir(false)
	exigir(s.soil[Vector2i(9,13)].molhado and s.prog.stats.get(Casa.VISITA)==15,"rega depois da noite")
	exigir(not Casa.combinar(s),"intervalo entre visitas")
	menu.sim = s
	var qtd := int(s.inv.get("semente_mandioca",0))
	menu._ler_carta("ria_folha")
	await foto("folha")
	menu._ler_carta("ria_folha")
	exigir(s.inv.get("semente_mandioca",0)==qtd+2 and s.prog.stats.has("correio_chegou_bento_margem"),"cartas da visita e da feira")
	botao("ria_abrir")
	exigir(menu.aba=="planejar","acesso à rotação")
	s = recarregar(s)
	var ruim: Dictionary = s.para_dict()
	ruim.progresso.stats[Casa.VISITA] = s.day+1
	exigir(F.validar(ruim)!="","visita futura")
	s.day = 29
	exigir(C.total(s)==0,"renovação da estação")
	s.day = 64
	s.vizinhos.novo_dia(s.day)
	exigir(s.presentear("ria","flor").get("aniversario",false),"8 de outono")
	menu.queue_free()
	await process_frame
	ninho()
	primavera()
	print("MM30 checks=",n," falhas=",falhas)
	quit(0 if falhas==0 else 1)

func ninho() -> void:
	var h = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	h.galinhas = 1
	h.aves = F.Aves.ajustar([],1)
	h.pos = F._centro(Vector2i(18,8))
	h.facing = "cima"
	h.tool_idx = F.Defs.TOOLS.find("mao")
	h.inv.ovo = 1
	h.alimentadas = 1
	h.aves[0].vinculo = 9
	exigir(h.incubacao()==4 and h.cuidar_ave(0).ok and h.incubacao()==3,"cuidado")
	exigir(h.usar().ok and h.chocando==[3],"incubação")
	for i in 3:
		h.dormir(false)
	exigir(h.pintos==[0],"nascimento")
	h.dormir(false)
	exigir(h.pintos==[0],"sem ração")
	for i in 5:
		h.alimentar_bando(2)
		h.dormir(false)
	exigir(h.pintos.is_empty() and h.galinhas==2,"crescimento")

func primavera() -> void:
	for nome in ["aves","misto","coleta","oficina"]:
		var lab := Lab.new(nome,"classico",3030)
		for dia in 28:
			lab.dia()
			exigir(lab.erro=="" and lab.s.day==dia+2,nome)
			if dia%7==6:
				lab.s = recarregar(lab.s)
		var r := lab.resumo()
		exigir(lab.erro=="" and r.minimo>=0 and lab.s.estacao()==1,"virada "+nome)
		print("PRIMAVERA ",nome," mínimo=",r.minimo," caixa=",r.caixa," dias sem ações=",lab.sem_atividade)
