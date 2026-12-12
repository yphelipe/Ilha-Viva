extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Lar = F.Lar
const L = F.Encontros
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const World = preload("res://scripts/world/world_view.gd")
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
var w := World.new()
var erros := 0
var n := 0
func _init():
	call_deferred("rodar")

func teste(ok: bool, caso: String):
	n += 1
	if not ok:
		push_error(caso)
		erros += 1

func foto(id: String):
	w.atualizar(0.1)
	if DisplayServer.get_name()=="headless" or OS.get_environment("MM32_OUT")=="":
		return
	await create_timer(0.45).timeout
	await RenderingServer.frame_post_draw
	teste(root.get_texture().get_image().save_png(OS.get_environment("MM32_OUT")+"/"+id+".png")==OK,id)

func salvar():
	var copia := F.new()
	var motivo := copia.de_dict(JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true)))
	teste(motivo=="" and copia.prog.stats==s.prog.stats and copia._pe_livre(copia.pos),"recarga "+motivo)
	teste(copia.vizinhos.em_casal==s.vizinhos.em_casal,"moradia após recarga")

func mesa():
	s.loc = "casa"
	s.pos = F._centro(Vector2i(3,6))
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.facing = "esq"

func botao(menu: Node, id: String):
	var b := menu.find_child(id,true,false) as Button
	teste(b!=null,id)
	if b:
		b.pressed.emit()

func rodar():
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	root.add_child(w)
	w.iniciar(s)
	s.day = 11
	s.prog.melhorias.casa = 1
	mesa()
	salvar()
	teste(Lar.propor(s,"morar")=="","sem votos")
	for i in 4:
		s.prog.stats[L.PASSOS[i]] = [1,2,3,10][i]
	s.prog.stats[L.DIA] = 10
	w.mostrar_local("casa")
	await foto("antes")
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("encontros")
	botao(menu,"familia")
	botao(menu,"lar_morar")
	botao(menu,"adiar")
	teste(not s.prog.stats.has(Lar.MUDANCA),"recusa")
	botao(menu,"lar_morar")
	botao(menu,"lar_morar")
	menu.fechar_menu()
	await process_frame
	salvar()
	s.dormir(false)
	s.clima = "sol"
	teste(s.vizinhos.em_casal and s.vizinhos.residente("teo").is_empty(),"mudou")
	teste(s.vizinhos.residente("casa").get("id")=="teo","presente")
	mesa()
	teste(s.contexto().tipo=="lar" and s.usar().ok,"mesa")
	await foto("juntos")
	teste(w._moradores.teo.no.visible,"Teo visível")
	var r: Dictionary = s.vizinhos.residente("casa")
	s.pos = r.pos+Vector2.DOWN*16
	s.facing = "cima"
	teste(s.contexto().tipo=="conversar" and not s._pe_livre(r.pos),"colisão")
	var dlg := preload("res://scripts/ui/dialogo.gd").new()
	root.add_child(dlg)
	dlg.abrir(s,ThemeDB.fallback_font,"teo")
	await create_timer(1.4).timeout
	await foto("fala")
	botao(dlg,"familia")
	await process_frame
	mesa()
	s.energy -= 30
	s.inv.laranja = 1
	teste(Lar.propor(s,"ceia")!="" and s.inv.laranja==0 and Lar.propor(s,"ceia")=="","refeição")
	salvar()
	var v = s.vizinhos
	for hora in [395,480,730,1150,1250]:
		s.minute = hora
		for i in 900:
			v.tick(0.08,hora,"sol",0,[],{},s.day)
			v.tick_residencias(0.08,hora,s.loc,[s.celula()])
			var casa: Dictionary = v.residente("casa")
			if not casa.is_empty():
				teste(not v.presente("teo") and v._livre_sala("casa",casa.pos,[s.celula()]),"posição")
			if i>80 and not v.andando("teo") and (not casa.is_empty() or v.presente("teo")):
				break
		teste(v.presente("teo")==(hora in [480,730]),"agenda "+str(hora))
		print("HORA ",hora," ",v.residente("casa").get("cell",v.celula("teo")))
	teste(Lar.propor(s,"adotar")=="","aguardar convivência")
	for i in 6:
		s.dormir(false)
	mesa()
	teste(Lar.propor(s,"adotar")!="" and Lar.propor(s,"cancelar")!="","desistência")
	teste(Lar.propor(s,"adotar")!="","pedido")
	salvar()
	for i in 7:
		s.dormir(false)
	teste(s.prog.stats.has("correio_chegou_lucia_mialy"),"carta da família")
	var reacao := {}
	teste(F.Topicos.aplicar(s.prog.stats,"bento",s.day,reacao) and reacao.texto.contains("barquinho") and reacao.expressao=="feliz","Bento lembra da chegada")
	teste(not F.Topicos.aplicar(s.prog.stats,"bento",s.day,reacao),"lembrança única")
	for i in 3:
		mesa()
		teste(Lar.fase(s)==i,"crescimento")
		if i==2:
			s.soil[Vector2i(9,13)] = {"lavrado":true,"molhado":false,"cultura":"milho","idade":0,"adubado":false}
		var painel := Menu.new()
		root.add_child(painel)
		painel.abrir(s,ThemeDB.fallback_font,{})
		painel._ir("lar")
		await foto("familia"+str(i))
		botao(painel,"lar_"+Lar.CUIDADOS[i])
		painel.fechar_menu()
		await process_frame
		teste(s.prog.stats.get(Lar.TEMPO)==s.day and Lar.propor(s,Lar.CUIDADOS[i])=="","uma atividade")
		salvar()
		if i<2:
			for j in 14:
				s.dormir(false)
	teste(Lar.propor(s,"sair")!="" and not s.vizinhos.em_casal and Lar.fase(s)==2,"guarda")
	salvar()
	var invalido: Dictionary = s.para_dict()
	invalido.progresso.stats[Lar.FILHA] = s.day+1
	teste(F.validar(invalido)!="","data futura")
	await rural()
	if DisplayServer.get_name()!="headless":
		await sessao()
	print("MM32 checks=",n," falhas=",erros)
	quit(int(erros>0))

func rural():
	const O = F.ObrasProp
	const C = F.Campo
	s.loc = "fazenda"
	s.clima = "sol"
	s.minute = 780
	w.mostrar_local(s.loc)
	s.inv.adubo = 2
	s.inv.madeira = 4
	for id in C.PONTOS:
		s.prog.stats[C.MARCA+id] = s.day
	teste(C.enviar(s)!="","relatório")
	for id in C.REFUGIOS:
		var xy: Array = s.lay.mundo.destinos[id]
		s.pos = F._centro(Vector2i(xy[0],xy[1]))
		if id=="pomar":
			await foto("pomar_antes")
		teste(C.plantar(s,id) and not C.plantar(s,id),"restauração "+id)
		salvar()
		await foto(id)
		teste(w.refugios[id].size()==3,"flora")
	teste(s.inv.adubo==0 and s.inv.madeira==0 and s.prazo_pomar()==3,"pomar")
	s.clima = "chuva"
	teste(C.pista(s,"pomar").contains("abriga"),"chuva")
	s.clima = "sol"
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("refugios")
	await foto("trilhas")
	menu.fechar_menu()
	s.obras.reforma_cabana = {"estado":"pronta","lote":"","pedido":1,"pronta":4}
	s.pos = F._centro(Vector2i(45,10))
	s.facing = "cima"
	s.inv.mandioca = 11
	teste(O.ben_iniciar(s,"farinha",2).ok and s.inv.mandioca==5,"lotes comuns")
	s.dormir(false)
	s.pos = F._centro(Vector2i(45,10))
	s.facing = "cima"
	teste(s.prog.stats.has("correio_chegou_tovo_trilhas") and s.prog.stats.has("correio_chegou_tovo_pomar"),"cartas de Tovo")
	teste(O.ben_recolher(s).ok and O.insumo(s,"farinha","mandioca",2)==5,"aprendizado")
	teste(O.insumo(s,"fuba","milho",2)==6,"especialidades independentes")
	var maq := preload("res://scripts/ui/beneficio_ui.gd").new()
	root.add_child(maq)
	maq.abrir(s,ThemeDB.fallback_font)
	botao(maq,"bancadas_lotes")
	await foto("bancadas")
	botao(maq,"proc_farinha")
	teste(s.inv.mandioca==0 and s.beneficio.size()==2,"moagem")
	maq.fechar_menu()
	salvar()
	F.Correio.amanhecer(s)
	teste(s.prog.stats.has("correio_chegou_vola_moinho"),"carta de Vola")
	s.obras.estufa = {"estado":"pronta","lote":"sul_b","pedido":1,"pronta":6}
	s.loc = "estufa"
	w.mostrar_local(s.loc)
	s.pos = F._centro(Vector2i(3,8))
	s.facing = "cima"
	s.prog.stats[L.PRIMEIRA] = s.day
	s.prog.stats[L.TROCA] = s.day
	s.prog.stats[L.ABRIGO] = s.day
	s.estufa = [{"c":"tomate","pronto":s.day}]
	teste(O.est_colher(s).ok and O.pode_enraizar(s),"estaca")
	var vasos := preload("res://scripts/ui/estufa_ui.gd").new()
	root.add_child(vasos)
	vasos.abrir(s,ThemeDB.fallback_font)
	await foto("estaca")
	botao(vasos,"enraizar")
	vasos.fechar_menu()
	teste(s.estufa.size()==1 and not O.enraizar(s) and not O.est_colher(s).ok,"uma muda")
	salvar()
	await foto("broto")
	s.day += 6
	teste(O.est_colher(s).ok and not O.pode_enraizar(s),"intervalo semanal")
	s.day += 1
	teste(O.pode_enraizar(s),"estaca fresca")
	s.day += 1
	teste(not O.pode_enraizar(s),"estaca vencida")

func sessao():
	var main := preload("res://scripts/main.gd").new()
	main.save_path = "user://lar_%s.json" % Time.get_ticks_usec()
	root.add_child(main)
	await process_frame
	var titulo: Node
	for filho in main.get_children():
		if filho.has_method("selecionar_dificuldade"):
			titulo = filho
	for acao in ["modo_vida_livre","opcao_intro","avatar_feminino","comecar"]:
		botao(titulo,acao)
	for i in 4:
		await process_frame
	var a = main.sim
	a.prog.melhorias.casa = 1
	a.day = 13
	a.loc = "casa"
	a.clima = "sol"
	a.minute = 360
	for i in 4:
		a.prog.stats[L.PASSOS[i]] = [1,2,3,10][i]
	a.prog.stats[L.DIA] = 10
	a.prog.stats[Lar.MUDANCA] = 11
	a.vizinhos.morar(true)
	a.pos = F._centro(Vector2i(3,6))
	a.facing = "esq"
	a.tool_idx = F.Defs.TOOLS.find("mao")
	a.inv.laranja = 1
	a.energy -= 25
	main.world.mostrar_local(a.loc)
	main.world.atualizar(0.1)
	main._agir()
	teste(main.pausado and main.tela_aberta,"mesa abre em cena")
	botao(main,"lar_ceia")
	await process_frame
	var copia := F.new()
	teste(copia.carregar(main.save_path)=="" and copia.inv.laranja==0 and copia.vizinhos.em_casal,"arquivo da refeição")
	botao(main,"fechar")
	teste(not main.pausado,"devolveu controle")
	await create_timer(0.7).timeout
	main.queue_free()
	await create_timer(0.4).timeout
