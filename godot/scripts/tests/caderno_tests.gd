extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = preload("res://scripts/sim/caderno.gd")
const R = preload("res://scripts/sim/receitas.gd")
const UI = preload("res://scripts/ui/mesa_praca_ui.gd")
const Dialogo = preload("res://scripts/ui/dialogo.gd")
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
var erros := 0
var n := 0

func exigir(ok: bool, msg: String) -> void:
	n += 1
	if not ok:
		erros += 1
		push_error(msg)

func frente(x: int,y: int,local: String = "fazenda") -> void:
	s.loc = local
	s.pos = F._centro(Vector2i(x,y))
	s.facing = "cima"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.minute = 600.0
	exigir(s._pe_livre(s.pos),local)

func salvar() -> void:
	var novo = F.new()
	var d: Dictionary = s.para_dict()
	var erro: String = novo.de_dict(JSON.parse_string(JSON.stringify(d)))
	exigir(erro.is_empty() and d == novo.para_dict(),"save "+erro)
	if erro.is_empty():
		s = novo

func toque(tela: Node, nome: String) -> void:
	var b := tela.find_child(nome,true,false)
	exigir(b != null and not b.disabled,nome)
	if b:
		var e := InputEventScreenTouch.new()
		e.pressed = true
		b.gui_input.emit(e)

func foto(id: String) -> void:
	var dir := OS.get_environment("MM28_OUT")
	if dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	await create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	exigir(root.get_texture().get_image().save_png(dir+"/"+id+".png")==OK,"foto")

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	var menu := preload("res://scripts/ui/menu_jogo.gd").new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("amigos")
	toque(menu,"ver_caderno")
	await foto("rotas")
	toque(menu,"rumo_caderno")
	exigir(s.guia.destino == "cozinha","orientação")
	await process_frame
	s.inv.madeira = 3
	exigir(not C.encadernar(s),"reserva remota")
	frente(54,19)
	s.minute = 1080
	exigir(not C.encadernar(s),"fechado")
	s.minute = 600
	s.inv.madeira = 2
	exigir(not C.encadernar(s) and s.inv.madeira == 2,"sem débito parcial")
	s.inv.madeira = 3
	var ui := UI.new()
	root.add_child(ui)
	ui.abrir(s,ThemeDB.fallback_font)
	toque(ui,"caderno")
	toque(ui,"projeto_capa")
	exigir(s.inv.madeira == 3,"confirmar")
	toque(ui,"projeto_capa")
	exigir(s.inv.madeira == 0 and not C.encadernar(s),"uma reserva")
	ui.fechar_menu()
	await process_frame
	salvar()
	frente(2,5,"oficina")
	s.minute = 1080
	exigir(s.contexto().tipo != "capa","torno fechado")
	s.minute = 600
	exigir(s.usar().tipo == "capa" and s.contexto().tipo != "capa","torno")
	salvar()
	exigir(not C.partilhar(s,true) and not C.aprender(s,"intruso"),"progressão")
	for id in ["bento","lucia","teo"]:
		exigir(not R.disponivel(s,"familia_"+id),"técnica bloqueada")
		if id == "bento":
			frente(8,7,"oficina")
		elif id == "lucia":
			frente(4,8,"mercearia")
		else:
			frente(58,22)
			s.vizinhos.estado.teo.presente = true
			s.vizinhos.estado.teo.pos = F._centro(Vector2i(58,21))
		var item: String = C.PAGINAS[id][0]
		s.inv[item] = 0
		exigir(not C.aprender(s,id),"sem item")
		s.inv[item] = 1
		var dlg := Dialogo.new()
		root.add_child(dlg)
		dlg.abrir(s,ThemeDB.fallback_font,id)
		var pts: int = s.vizinhos.amizades[id].pontos
		toque(dlg,"pagina")
		toque(dlg,"aprender")
		exigir(s.vizinhos.amizades[id].pontos == pts+15 and s.inv[item]==0,"encontro "+id)
		exigir(R.disponivel(s,"familia_"+id) and not C.aprender(s,id),"aprendizado único")
		dlg.fechar_menu()
		await process_frame
	frente(54,19)
	salvar()
	ui = UI.new()
	root.add_child(ui)
	ui.abrir(s,ThemeDB.fallback_font)
	toque(ui,"caderno")
	await foto("caderno")
	var antes: int = s.inv.racao
	s.inv.racao = 2147483647
	exigir(not C.partilhar(s,false) and not s.prog.stats.has(C.FIM),"prêmio pendente")
	s.inv.racao = antes
	toque(ui,"projeto_aves")
	toque(ui,"projeto_aves")
	exigir(s.inv.racao == antes+12 and not C.partilhar(s,true),"escolha única")
	ui.fechar_menu()
	await process_frame
	salvar()
	for k in [C.INICIO,C.CAPA,"caderno_lucia"]:
		var d: Dictionary = s.para_dict()
		d.progresso.stats.erase(k)
		exigir(not F.new().de_dict(d).is_empty(),"fraude "+k)
	frente(12,6,"casa")
	for id in C.PAGINAS:
		var receita := R.receita("familia_"+id)
		for k in receita.ing:
			s.inv[k] = receita.ing[k]
		var inicial := int(s.inv.get(receita.saida,0))
		exigir(s.cozinhar(receita.id).ok and s.inv[receita.saida] == inicial+receita.qtd,"fogão "+id)
	salvar()
	print("CADERNO checks=",n," falhas=",erros)
	quit(1 if erros else 0)
