extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const L = F.Encontros
const B = F.Bercario
const World = preload("res://scripts/world/world_view.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Cena = preload("res://scripts/ui/encontro_ui.gd")
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
var mundo := World.new()
var erros := 0
var n := 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	n += 1
	if not ok:
		push_error(msg)
		erros += 1

func foto(id: String) -> void:
	if id in ["mudas","gestacao","vila"]:
		mundo.atualizar(0.1)
	if DisplayServer.get_name()=="headless" or OS.get_environment("MM31_OUT")=="":
		return
	await create_timer(0.45).timeout
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OS.get_environment("MM31_OUT")+"/"+id+".png")==OK,id)

func salvar() -> void:
	var d: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true))
	var rec := F.new()
	var erro := rec.de_dict(d)
	check(erro=="" and rec.prog.stats==s.prog.stats and rec.gado==s.gado,"recarga "+erro)

func botao(ui: Node, id: String) -> void:
	var b := ui.find_child(id,true,false) as Button
	check(b!=null and not b.disabled,id)
	if b and not b.disabled:
		b.pressed.emit()

func ir(rota: String) -> void:
	s.loc = "fazenda"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.guia.definir(s,rota)
	var xy: Array = s.guia.PARADAS[rota]
	s.pos = F._centro(Vector2i(xy[0],xy[1]))
	s.facing = "cima"
	check(s._pe_livre(s.pos) and s.guia.indicar(s).begins_with("Chegou"),rota)
	check(s.contexto().tipo=="encontro" and s.usar().ok,"uso físico "+rota)
	s.pos.x -= 16
	check(s.contexto().tipo=="ler","leitura original")
	s.pos.x += 16
	mundo.atualizar(0.1)

func abrir() -> CanvasLayer:
	var ui := Cena.new()
	root.add_child(ui)
	mundo.atualizar(0.1)
	ui.abrir(s,ThemeDB.fallback_font,mundo.camera)
	return ui

func percurso() -> void:
	var partida = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	partida.tool_idx = F.Defs.TOOLS.find("mao")
	for rota in ["banco_teo","sementes_soa","banco_teo","sementes_soa"]:
		partida.guia.definir(partida,rota)
		var dist: Dictionary = partida.guia.distancias
		var minimo: int = dist.get(partida.celula(),-1)
		var passos := 0
		for i in minimo+30:
			var c: Vector2i = partida.celula()
			if dist.get(c)==0:
				break
			var dica: String = partida.guia.indicar(partida)
			var d: Variant = partida.guia.RUMOS.find_key(dica.get_slice(" · ",1))
			if d==null:
				partida.tick_mundo(0.2)
				continue
			var delta: Vector2 = F._centro(c+d)-partida.pos
			for j in 8:
				partida.tick_mundo(0.03125)
				partida.mover(delta.normalized(),0.03125,delta.length()*4)
			passos += 1
			if partida.loc!="fazenda" or not partida._pe_livre(partida.pos):
				check(false,"colisão ou entrada involuntária")
				return
		partida.mover(Vector2.UP,0.015625,64)
		check(partida.contexto().tipo=="encontro" and dist.get(partida.celula())==0,"caminhada "+rota)
		print("ROTA ",rota," mínimo=",minimo," passos=",passos)

func rodar() -> void:
	percurso()
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	s.clima = "sol"
	s.minute = 720
	root.add_child(mundo)
	mundo.iniciar(s)
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("hoje")
	botao(menu,"vila_mm31")
	await foto("vila")
	menu.fechar_menu()
	await process_frame
	ir("sementes_soa")
	check(not L.instalar(s),"sem pesquisa")
	s.inv.flor = 2
	var ui := abrir()
	await foto("troca")
	botao(ui,"troca")
	check(s.inv.flor==1 and s.inv.get("semente_milho",0)>=2 and not L.trocar(s,"milho"),"troca única")
	ui.fechar_menu()
	await process_frame
	for k in F.Campo.PONTOS:
		s.prog.stats[F.Campo.MARCA+k] = 1
	check(F.Campo.enviar(s)!="","lição")
	s.inv.madeira = 3
	s.inv.pedra = 1
	check(not L.instalar(s) and s.inv.madeira==3,"sem material sem débito")
	s.inv.pedra = 2
	check(L.instalar(s) and not L.instalar(s),"abrigo")
	await foto("mudas")
	check(mundo.mudas_posto.size()==2,"mudas após obra")
	salvar()
	check(not L.observar(s),"fora do horário")
	s.minute = 420
	s.clima = "chuva"
	check(not L.observar(s),"escuta em dia chuvoso")
	s.clima = "sol"
	ui = abrir()
	botao(ui,"escutar")
	await foto("canto")
	ui.fechar_menu()
	await process_frame
	check(s.prog.stats.has(L.FODY) and not L.observar(s),"escuta única")
	# Simula as viradas em uma cópia para não adiantar a carreira usada no banco.
	var copia := F.new()
	check(copia.de_dict(s.para_dict())=="","campo recarregado")
	for est in 4:
		copia.day = 1+est*F.Defs.DIAS_ESTACAO
		copia.minute = 480
		copia.clima = "sol"
		copia.inv.flor = 1
		copia.pos = s.pos
		copia.tool_idx = s.tool_idx
		copia.facing = s.facing
		check(L.semente(copia)==L.SEMENTES[est],"oferta da estação")
		check(not L.trocar(copia,L.SEMENTES[(est+1)%4]) and copia.inv.flor==1,"recusa fora da estação")
		check(L.observar(copia)==(est!=0) and not L.observar(copia),"um registro por estação")
		check(L.trocar(copia,L.semente(copia))==(est!=0),"troca após virada")
	s.minute = 720
	s.day = 8
	var milho: int = s.inv.semente_milho
	check(L.trocar(s,"milho") and s.inv.semente_milho==milho+4,"semanal dobrada")
	ir("banco_teo")
	s.vizinhos.amizades.teo.pontos = 900
	check(L.conversar(s,"sentar")=="","Teo ausente")
	for i in 500:
		s.vizinhos.tick(0.08,720,"sol",0,[s.celula()],{},s.day)
	check(L.disponivel(s),"Teo chegou")
	s.minute = 750
	check(not L.disponivel(s),"Teo saindo do poço")
	s.minute = 720
	s.clima = "chuva"
	check(not L.disponivel(s),"Teo procura abrigo")
	s.clima = "sol"
	ui = abrir()
	await foto("banco")
	botao(ui,"escolher")
	botao(ui,"cancelar")
	check(L.etapa(s.prog.stats)==0,"escolha revogável")
	botao(ui,"escolher")
	botao(ui,"confirmar")
	check(L.etapa(s.prog.stats)==1 and L.conversar(s,"namorar")=="","um passo por dia")
	await foto("memoria")
	ui.fechar_menu()
	await process_frame
	s.day = 9
	s.inv.laranja = 1
	check(L.conversar(s,"almoco")!="" and s.inv.laranja==0 and L.etapa(s.prog.stats)==1,"amizade sem romance")
	s.day = 10
	check(L.conversar(s,"namorar")!="","namoro")
	s.day = 11
	s.inv.flor = 1
	check(L.conversar(s,"noivar")!="" and s.inv.flor==0,"uma flor")
	s.day = 13
	check(L.conversar(s,"casar")=="","sem casamento na feira")
	s.day = 17
	check(L.conversar(s,"casar")=="","esperar sete dias")
	s.day = 18
	check(L.conversar(s,"casar")=="","sem espaço")
	s.prog.melhorias.casa = 1
	ui = abrir()
	botao(ui,"escolher")
	await foto("votos")
	botao(ui,"confirmar")
	ui.fechar_menu()
	await process_frame
	check(L.etapa(s.prog.stats)==4 and L.combinar(s),"acordo")
	salvar()
	await criacao()
	s.clima = "sol"
	s.minute = 720
	ir("banco_teo")
	for i in 500:
		s.vizinhos.tick(0.08,720,"sol",0,[s.celula()],{},s.day)
	check(L.conversar(s,"amizade")!="" and not s.prog.stats.has(L.AJUDA) and L.etapa(s.prog.stats)==1,"separação revoga ajuda")
	salvar()
	mundo.queue_free()
	await process_frame
	if DisplayServer.get_name()!="headless":
		await tela_real()
	print("MM31 checks=",n," falhas=",erros)
	quit(1 if erros else 0)

func criacao() -> void:
	s.obras.celeiro = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	s.gado.append(s.Gado.novo(0,s.day,true))
	s._sincroniza_gado()
	s.gado[0].afeto = 7
	s.dormir(false)
	check(s.gado[0].carinho==s.day and s.gado[0].afeto==8,"escova ao amanhecer")
	s.Gado.alimentar(s.gado[0],s.day)
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("gado")
	botao(menu,"bercario")
	await foto("gestacao")
	menu.fechar_menu()
	await process_frame
	s.gold = 3000
	check(B.reservado(s) and not s.comprar("zebu").ok and s.gold==3000,"baia reservada")
	s.dormir(false)
	s.dormir(false)
	check(s.prog.stats.get(B.NOITES,0)==1,"fome pausa gestação")
	salvar()
	for i in 6:
		s.Gado.alimentar(s.gado[0],s.day)
		s.dormir(false)
	check(s.prog.stats.get(B.NOITES,0)==7 and s.gado.size()==1,"nascimento")
	s.inv.leite = 5
	for i in 5:
		check(B.agir(s,"Dar 1 leite") and not B.agir(s,"Dar 1 leite"),"uma mamada")
		salvar()
		s.dormir(false)
	check(s.inv.leite==0 and s.gado.size()==2 and not B.reservado(s),"crescimento")
	check(s.prog.stats.has("correio_chegou_lucia_cria"),"carta da cria")
	salvar()
	var ruim: Dictionary = s.para_dict()
	ruim.progresso.stats[B.NOITES] = 2
	check(F.validar(ruim)!="","gestação órfã")
	ruim = s.para_dict()
	ruim.progresso.stats[L.PASSOS[3]] = s.day+1
	check(F.validar(ruim)!="","votos futuros")

func tela_real() -> void:
	var main := preload("res://scripts/main.gd").new()
	main.save_path = "user://mm31_%s.json" % Time.get_ticks_usec()
	root.add_child(main)
	await process_frame
	var titulo: Node
	for filho in main.get_children():
		if filho.has_method("selecionar_dificuldade"):
			titulo = filho
	for id in ["modo_vida_livre","opcao_intro","avatar_masculino","comecar"]:
		botao(titulo,id)
	for i in 4:
		await process_frame
	var partida = main.sim
	partida.pos = F._centro(Vector2i(121,24))
	partida.facing = "cima"
	partida.tool_idx = F.Defs.TOOLS.find("mao")
	partida.inv.flor = 1
	main.world.atualizar(0.1)
	var origem: Vector2 = main.world.camera.position
	main._agir()
	check(main.pausado and main.tela_aberta,"encontro pausa o mundo")
	var hora: float = partida.minute
	botao(main,"troca")
	await process_frame
	var rec := F.new()
	check(rec.carregar(main.save_path)=="" and rec.prog.stats.has(L.TROCA) and rec.inv.flor==0,"troca salva em disco")
	check(partida.minute==hora,"tempo de leitura protegido")
	botao(main,"sair")
	check(main.world.camera.position==origem,"interromper movimento de câmera")
	check(not main.pausado and not main.tela_aberta,"controle devolvido")
	await create_timer(0.7).timeout
	main.queue_free()
	await create_timer(0.4).timeout
