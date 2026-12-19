extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const R = preload("res://scripts/sim/receitas.gd")
const Mesa = preload("res://scripts/sim/mesa_praca.gd")
const Paisagem = preload("res://scripts/world/paisagem.gd")
var s = F.new()
var erros := 0
var n := 0

func testar(ok: bool, msg: String) -> void:
	n += 1
	if not ok:
		erros += 1
		push_error(msg)

func frente(x: int,y: int,loc: String = "fazenda") -> void:
	s.loc = loc
	s.pos = F._centro(Vector2i(x,y))
	s.facing = "cima"
	s.tool_idx = D.TOOLS.find("mao")
	s.minute = 600.0
	testar(s._pe_livre(s.pos),"posição "+loc)

func retomar() -> void:
	var novo = F.new()
	var d: Dictionary = s.para_dict()
	var erro: String = novo.de_dict(JSON.parse_string(JSON.stringify(d)))
	testar(erro == "" and novo.para_dict() == d,"retomada dia %d %s" % [s.day,erro])
	s = novo

func recusa(id: String, motivo: String) -> void:
	var antes: Dictionary = s.para_dict()
	testar(not Mesa.servir(s,id) and s.para_dict() == antes,motivo)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	# Oclusão de uma copa real em ambos os sentidos. Sem alterar a pegada.
	# A copa só cobre o jogador numa camada visível da cena, como no mapa.
	var camada := Node2D.new()
	root.add_child(camada)
	var sp := Sprite2D.new()
	camada.add_child(sp)
	sp.texture = load("res://art/sprites/mangueira_f1.png")
	sp.position = Vector2(60,-sp.texture.get_height())
	var paisagem := Paisagem.new()
	paisagem.registrar(sp,100)
	var centro := 60.0+sp.texture.get_width()/2.0
	paisagem.atualizar(Vector2(centro,89),true,0.2)
	testar(sp.self_modulate.a < 0.4,"copa libera o jogador atrás")
	paisagem.atualizar(Vector2(centro,111),true,0.2)
	testar(sp.self_modulate.a == 1.0 and paisagem.atenuadas.is_empty(),"copa opaca na frente")
	paisagem.atualizar(Vector2(centro,89),false,0.2)
	testar(sp.self_modulate.a == 1.0,"sem transparência em sala")
	camada.hide()
	paisagem.atualizar(Vector2(centro,89),true,0.2)
	testar(sp.self_modulate.a == 1.0 and paisagem.atenuadas.is_empty(),"camada oculta não cobre o jogador")
	camada.show()
	paisagem.atualizar(Vector2(centro,89),true,0.2)
	testar(sp.self_modulate.a < 0.4 and paisagem.atenuadas.has(sp),"copa volta a ceder ao reabrir a camada")
	camada.hide()
	paisagem.atualizar(Vector2(centro,89),true,0.2)
	testar(sp.self_modulate.a == 1.0 and paisagem.atenuadas.is_empty(),"ocultar a camada libera a copa")
	camada.free()
	var luz := Paisagem.luz(s.lay)
	testar(luz.get_size() == Vector2i(s.lay.w,s.lay.h),"grade de iluminação")
	testar(luz.get_pixel(110,50).r > luz.get_pixel(20,53).r,"profundidade")
	for o in s.lay.objects:
		if o.tipo in Paisagem.COPAS and not o.has("cond"):
			testar(luz.get_pixel(o.x,o.y).g > 0,"sombra em "+o.id)
	s.inv.ovo = 2
	recusa("lucia","sem serviço remoto")
	frente(54,19)
	testar(s.usar().tipo == "mesa_praca","interação no balcão")
	recusa("intruso","morador inválido")
	s.minute = 1080
	recusa("lucia","fechada")
	s.minute = 479
	recusa("lucia","não abriu")
	s.minute = 600
	s.day = 13
	testar(s.contexto().tipo == "ler","barraca da feira")
	recusa("lucia","reserva da feira")
	s.day = 1
	recusa("bento","sem nabo")
	testar(Mesa.servir(s,"lucia") and s.inv.ovo == 0,"omelete")
	retomar()
	recusa("lucia","duplicação após reabrir")
	s.inv.nabo = 2
	s.inv.ovo = 1
	recusa("bento","uma vez por dia")
	for par in [["mesa_prosa_lucia",2],["mesa_prato_teo",1],["mesa_prato_outro",1],["mesa_prato_lucia",0],["mesa_prato_lucia",2]]:
		var d: Dictionary = s.para_dict()
		var ruim := d.duplicate(true)
		ruim.progresso.stats[par[0]] = par[1]
		testar(s.de_dict(ruim) != "" and d == s.para_dict(),"rejeita "+par[0])
	s.day = 29
	recusa("lucia","conversa pendente")
	frente(4,8,"mercearia")
	var fala: Dictionary = s.conversar_com("lucia")
	testar(fala.texto == Mesa.RECORDACOES.lucia[0] and fala.pontos == 45,"lembrança da estação anterior")
	retomar()
	testar(not s.conversar_com("lucia").get("mesa",false),"sem repetição da prosa")
	ano()
	await cocho()
	print("MESA_PRACA checks=",n," falhas=",erros)
	if erros == 0:
		print("MESA_PRACA_OK")
	quit(int(erros>0))

func ano() -> void:
	# Insumos da mochila controlados. Mede custo de oportunidade, não renda de uma carreira.
	s = F.new()
	var valor := 0
	var pratos := 0
	for dia in range(1,337):
		var i: int = s.dia_da_estacao()-1
		if i < 3:
			frente(54,19)
			var id: String = Mesa.MENU.keys()[i]
			var prato: String = Mesa.MENU[id][s.estacao()]
			for k in R.receita(prato).ing:
				for unidade in int(R.receita(prato).ing[k]):
					testar(s._receber(k,1,k == "nabo"),"insumo "+k)
			valor += int(s.cotacao_receita(prato).insumos)
			var racao: int = s.inv.get("racao",0)
			if i == 2:
				s.inv.racao = 2147483647
				recusa(id,"sem espaço para o prêmio")
				s.inv.racao = racao
			testar(Mesa.servir(s,id),"servir %s dia %d" % [id,dia])
			testar(s.selecionados.is_empty() and s.inv.get("racao",0)==racao+(5 if i==2 else 0),"grau e ração")
			pratos += 1
			if id == "lucia":
				frente(4,8,"mercearia")
			elif id == "bento":
				frente(8,7,"oficina")
			else:
				# Teo junto ao jogador como fixture de diálogo. Caminhada testada em mata_baobas.
				frente(58,22)
				s.vizinhos.estado.teo.presente = true
				s.vizinhos.estado.teo.pos = F._centro(Vector2i(58,21))
			var resposta: Dictionary = s.conversar_com(id)
			testar(resposta.texto == Mesa.RECORDACOES[id][s.estacao()],"memória "+id)
			testar(not s.conversar_com(id).get("mesa",false),"sem bônus duplicado")
		if dia in [28,112,336]:
			testar(Mesa.total(s)==3 and pratos==dia/28*3,"temporada")
			print("MESA dia=",dia," pratos=",pratos," insumos=",valor," ração concedida=",pratos/3*5)
			retomar()
		s.dormir(false)

func toque(tela: Node, id: String) -> void:
	var botao = tela.find_child(id,true,false)
	testar(botao != null and not botao.disabled,"botão "+id)
	if botao != null:
		var evento := InputEventScreenTouch.new()
		evento.pressed = true
		botao.gui_input.emit(evento)

func toque_duplo_cocho(menu: Node) -> void:
	var botao := menu.find_child("ajustar_cocho",true,false) as Button
	testar(botao != null and not botao.disabled,"botão ajustar_cocho")
	if botao == null: return
	var centro := botao.get_global_rect().get_center()
	for i in 2:
		for baixo in [true,false]:
			var evento := InputEventScreenTouch.new()
			evento.position = centro
			evento.pressed = baixo
			root.push_input(evento,true)
	testar(botao.is_inside_tree() and botao.disabled,"bloqueia repetição até sair do despacho")
	await process_frame
	await process_frame

var fundo: Node2D

func foto(nome: String) -> void:
	var pasta := OS.get_environment("MM25_OUT")
	if pasta.is_empty() or DisplayServer.get_name() == "headless":
		return
	if not fundo or fundo.sim != s:
		if fundo:
			fundo.free()
		fundo = preload("res://scripts/world/world_view.gd").new()
		root.add_child(fundo)
		fundo.iniciar(s)
	fundo.mostrar_local(s.loc)
	fundo.atualizar(0.1)
	await create_timer(1.4).timeout
	await RenderingServer.frame_post_draw
	testar(root.get_texture().get_image().save_png(pasta+"/"+nome+".png") == OK,"foto "+nome)

func cocho() -> void:
	const Divisoria = preload("res://scripts/sim/divisoria.gd")
	const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
	const Aves = preload("res://scripts/sim/aves.gd")
	const Obras = preload("res://scripts/sim/obras_prop.gd")
	const Dialogo = preload("res://scripts/ui/dialogo.gd")
	const Menu = preload("res://scripts/ui/menu_jogo.gd")
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	s = F.nova_carreira_configurada(Perfis.criar("vida_livre","classico"))
	frente(8,7,"oficina")
	testar(not Divisoria.disponivel(s),"Bento precisa conhecer seu prato")
	frente(54,19)
	s.inv.nabo = 2
	s.inv.ovo = 1
	testar(Mesa.servir(s,"bento"),"ensopado do Bento")
	frente(8,7,"oficina")
	var tela = Dialogo.new()
	root.add_child(tela)
	tela.abrir(s,ThemeDB.fallback_font,"bento")
	testar(Divisoria.disponivel(s),"encontro na oficina")
	s.inv.madeira = 4
	s.inv.pedra = 0
	testar(not Divisoria.fabricar(s) and s.inv.madeira == 4,"sem débito parcial")
	s.inv.pedra = 1
	s.minute = 1080
	testar(not Divisoria.fabricar(s),"fora de hora")
	s.minute = 610
	toque(tela,"cocho")
	await foto("oficina_divisoria")
	toque(tela,"fabricar_cocho")
	testar(not Divisoria.fabricar(s) and s.inv.pedra == 0 and s.inv.madeira == 0,"fabricação única")
	tela.fechar_menu()
	await process_frame
	retomar()
	testar(not Divisoria.ajustar(s),"não instala de longe")
	frente(18,8)
	s.galinhas = 1
	s.aves = Aves.ajustar([],1)
	s.pintos = [0,0]
	s.alimentadas = 0
	s.inv.racao = 1
	s.bando.sync(1)
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	toque(menu,"aba_aves")
	# Instalar e trocar são duas intenções. A tela só é reconstruída após
	# o despacho do toque. Uma segunda pressão imediata não troca a vez.
	await process_frame
	await toque_duplo_cocho(menu)
	testar(s.prog.stats.has(Divisoria.INSTALADA),"divisória instalada após confirmar")
	testar(not Divisoria.crias_primeiro(s),"instalar não muda a prioridade")
	await toque_duplo_cocho(menu)
	testar(Divisoria.crias_primeiro(s),"segundo gesto alterna a prioridade uma vez")
	await foto("cocho_pintos")
	menu.fechar_menu()
	await process_frame
	retomar()
	testar(s.usar().ok and s.pintos_alimentados==1 and s.alimentadas==0 and s.inv.racao==0,"mochila prioriza pintos")
	var ruim: Dictionary = s.para_dict()
	ruim.progresso.stats.cocho_crias = 2
	testar(F.validar(ruim) != "","prioridade inválida")
	ruim.progresso.stats.erase("cocho_kit")
	testar(F.validar(ruim) != "","instalado sem kit")
	s.obras["celeiro"] = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	s.silo = 1
	testar(Obras.silo_amanhecer(s)==1 and s.pintos_alimentados==2 and s.alimentadas==0 and s.silo==0,"silo prioriza crias")
	testar(Divisoria.ajustar(s) and not Divisoria.crias_primeiro(s) and s.pintos_alimentados==2,"troca não redistribui")
	s.silo = 1
	s.dormir(false)
	testar(s.alimentadas==1 and s.silo==0 and s.pintos==[1,1] and s.ovos_prontos==0,"crescer sem ovos grátis")
