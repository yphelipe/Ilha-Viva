extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = F.Circuitos
const World = preload("res://scripts/world/world_view.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
var w := World.new()
var erros := 0
var n := 0
var pasta := OS.get_environment("MM34_OUT")

func _init():
	call_deferred("rodar")

func teste(ok: bool, caso: String):
	n += 1
	if not ok:
		push_error(caso)
		erros += 1

const H=F.Hortas
const Dialogo=preload("res://scripts/ui/dialogo.gd")
var filme:=OS.get_environment("FILME34")
var indice:=0

func foto(id: String):
	if pasta=="" or DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var caminho:=pasta+"/"+id
	if id=="":
		if filme=="":
			return
		caminho=filme+"/%04d"%indice
		indice+=1
	teste(root.get_texture().get_image().save_png(caminho+".png")==OK,"captura "+id)

func salvar(rotulo: String):
	var copia:=F.new()
	var motivo:=copia.de_dict(JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true)))
	teste(motivo=="" and copia.prog.stats==s.prog.stats,"recarga "+rotulo+" "+motivo)

func mirar(c: Vector2i):
	s.loc="fazenda"
	for lado in F.Defs.DIRS:
		var p:=F._centro(c-F.Defs.DIRS[lado])
		if s._pe_livre(p):
			s.pos=p
			s.facing=lado
			return
	teste(false,"sem acesso "+str(c))

func usar(ferramenta: String,tipo: String):
	s.tool_idx=F.Defs.TOOLS.find(ferramenta)
	var ctx: Dictionary=s.contexto()
	teste(ctx.tipo==tipo and ctx.ok,"%s alvo %s contexto %s"%[tipo,s.alvo(),ctx])
	if ctx.tipo==tipo:
		teste(s.usar().ok,"ação "+tipo)

func tela(id: String):
	w.foco_camera=s.pos
	w.mostrar_local(s.loc)
	w.redesenhar()
	w.atualizar(0.1)
	await foto(id)

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	root.add_child(w)
	w.iniciar(s)
	s.minute=700
	s.clima_forcado="sol"
	s.clima="sol"
	var cobertura: Array=[]
	for estacao in 4:
		s.day=1+estacao*28
		w._vegetacao_sazonal(true)
		cobertura.append(w.bordas.values().filter(func(no): return no.visible).size())
	teste(cobertura[3]<cobertura[2] and cobertura[2]<cobertura[1],"cobertura sazonal "+str(cobertura))
	print("BORDAS ",cobertura)
	s.day=1
	for id in H.LOCAIS:
		var c: Vector2i=H.LOCAIS[id][0]
		teste(not s.lay.bloqueada(c) and s.lay.gatilho(c).is_empty() and s.lay.terreno(c)=="g","solo livre "+id)
		teste(H.ficha(s,id).is_empty(),"bloqueio "+id)
		s.prog.stats[C.CHAVE+id]=1
	for id in H.LOCAIS:
		mirar(H.LOCAIS[id][0])
		s.guia.definir(s,id,true)
		teste(s.guia.indicar(s,false).begins_with("Horta"),"guia "+id)
	s.guia.definir(s,"")
	s.inv.adubo=10
	for id in H.LOCAIS:
		var c: Vector2i=H.LOCAIS[id][0]
		var cu: String=H.LOCAIS[id][1]
		s.day=1+28*F.Defs.CROPS[cu].estacoes[0]
		mirar(c)
		usar("mao","horta_semear")
		usar("regador","horta_regar")
		teste(s.contexto().tipo=="horta_info","sem rega dupla "+id)
		s.prog.stats.erase(H.chave(id,"inicio"))
		s.prog.stats.erase(H.chave(id,"rega"))
	teste(s.inv.adubo==0,"custo dos dez")
	s.day=29
	mirar(H.LOCAIS.cozinha[0])
	s.tool_idx=F.Defs.TOOLS.find("mao")
	teste(not s.usar().ok,"sem adubo")
	s.inv.adubo=1
	usar("mao","horta_semear")
	s.water=0
	s.tool_idx=F.Defs.TOOLS.find("regador")
	teste(not s.usar().ok and not H.ficha(s,"cozinha").agua,"sem água")
	s.water=s.capacidade_agua()
	await tela("semente")
	for noite in 6:
		if noite%2==0:
			usar("regador","horta_regar")
		else:
			teste(H.ficha(s,"cozinha").agua,"turno de Lúcia")
		s.dormir(false)
		mirar(H.LOCAIS.cozinha[0])
		salvar("noite "+str(noite))
		if noite==3:
			await tela("florada")
	await tela("frutos")
	var antes: int=s.inv.get("tomate",0)
	usar("mao","horta_colher")
	teste(s.inv.tomate==antes+1 and H.ficha(s,"cozinha").idade==3,"fruto retirado")
	await tela("rebrota")
	salvar("rebrota")
	for i in 3:
		s.clima="chuva"
		s.dormir(false)
		mirar(H.LOCAIS.cozinha[0])
	usar("mao","horta_colher")
	teste(s.inv.tomate==antes+2 and H.ficha(s,"cozinha").inicio==0,"fim da segunda safra")
	var ruim: Dictionary=s.para_dict().duplicate(true)
	ruim.progresso.stats.horta_vila_idade_lago=1
	teste(F.validar(ruim)!="","idade sem cultivo")
	s.day=84
	s.inv.adubo=1
	usar("mao","horta_semear")
	s.dormir(false)
	teste(H.ficha(s,"cozinha").etapa=="Fora de época","inverno")
	salvar("inverno")
	s.day=113
	s.prog.stats[F.Lar.FILHA]=85
	s.inv.adubo=1
	mirar(H.LOCAIS.casa[0])
	usar("mao","horta_semear")
	for i in 4:
		s.clima="chuva"
		s.dormir(false)
		mirar(H.LOCAIS.casa[0])
	usar("mao","horta_colher")
	var menu:=Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("vola")
	await foto("roteiro")
	menu.find_child("posto_casa",true,false).pressed.emit()
	teste(s.guia.caderno=="horta" and s.guia.destino=="casa","guia do menu")
	s.loc="casa"
	s.pos=F._centro(Vector2i(3,6))
	s.facing="esq"
	w.mostrar_local(s.loc)
	w.atualizar(0.1)
	menu=Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("lar")
	await create_timer(0.55).timeout
	await foto("troca")
	var sementes: int=s.inv.get("semente_nabo",0)
	var troca:=menu.find_child("lar_trocar",true,false) as Button
	teste(troca!=null,"opção de troca")
	if troca:
		s.inv.nabo=0
		teste(F.Lar.propor(s,"trocar")=="" and F.Lar.pode_trocar(s),"sem nabo preserva cuidado")
		s.inv.nabo=1
		troca.pressed.emit()
		teste(s.inv.nabo==0 and s.inv.semente_nabo==sementes+2 and not F.Lar.pode_trocar(s),"troca")
		salvar("família")
		s.day+=1
		teste(not F.Lar.pode_trocar(s),"uma troca por safra")
	menu.fechar_menu()
	s=F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	w.queue_free()
	await process_frame
	w=World.new()
	root.add_child(w)
	w.iniciar(s)
	s.day=2
	s.clima="sol"
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(54,20))
	s.facing="cima"
	w.foco_camera=s.pos
	w.mostrar_local(s.loc)
	s.minute=1070
	s.tick_mundo(0.1)
	teste(not s.vizinhos.presente("bento"),"Bento na oficina")
	await tela("praca")
	for etapa in [1110,1200,1220]:
		s.minute=etapa
		for i in 60:
			var anteriores: Dictionary={}
			for id in ["lucia","bento"]:
				if s.vizinhos.presente(id):
					anteriores[id]=s.vizinhos.estado[id].pos
			s.tick_mundo(0.1)
			for id in anteriores:
				teste(anteriores[id].distance_to(s.vizinhos.estado[id].pos)<3.41,"passo "+id)
			teste(s._pe_livre(s.pos),"colisão")
			w.atualizar(0.1)
			if filme!="":
				await foto("")
			if i==11:
				await foto("caminho_"+str(etapa))
	teste(s.vizinhos.residente("oficina").is_empty(),"sem Bento duplicado")
	await foto("encontro")
	w.foco_camera=s.vizinhos.estado.lucia.pos
	w.atualizar(0.1)
	await foto("visitas")
	s.clima="chuva"
	teste(not H.encontro(s,"lucia"),"sem caldo na chuva")
	s.clima="sol"
	teste(H.encontro(s,"lucia"),"dois no jantar")
	teste(H.servir(s,"lucia","nabo")=="","sem nabo")
	s.inv.nabo=2
	s.energy=3
	var conversa:=Dialogo.new()
	root.add_child(conversa)
	conversa.abrir(s,ThemeDB.fallback_font,"lucia")
	var botao:=conversa.find_child("caldo",true,false) as Button
	teste(botao!=null,"botão no diálogo")
	if botao:
		botao.pressed.emit()
		await create_timer(1.1).timeout
		await foto("caldo")
		conversa.find_child("caldo_nabo",true,false).pressed.emit()
		teste(s.energy==28 and s.inv.nabo==1 and H.servir(s,"lucia","nabo")=="","uma partilha")
		salvar("jantar")
	conversa.fechar_menu()
	s.minute=1320
	for i in 130:
		s.tick_mundo(0.1)
	teste(not s.vizinhos.presente("bento") and not s.vizinhos.presente("lucia"),"volta às casas")
	var hud:=preload("res://scripts/ui/hud.gd").new()
	root.add_child(hud)
	hud.iniciar(s,ThemeDB.fallback_font)
	s.gold=5000
	s.obras.celeiro={"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	teste(s.comprar("zebu").ok,"encomendar")
	teste(s.comprar("galinha").ok,"encomendar ave")
	s.dormir(false)
	s.clima="sol"
	s.minute=690
	s.tick_mundo(0.1)
	var z: Dictionary=s.rebanho.donos[0]
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(Vector2(z.pos)/16)+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	var ctx: Dictionary=s.contexto()
	teste(ctx.tipo=="escovar_zebu" and hud.estado_manejo(ctx)!="","estado físico "+str(ctx))
	await tela("porte")
	hud.atualizar(ctx,Vector2(240,136))
	await tela("manejo")
	teste(s.manejar_zebu(0).ok and not s.manejar_zebu(0).ok,"limite escovação")
	s.minute=1380
	for i in 200:
		s.tick_mundo(0.1)
	teste(hud.estado_manejo({"ave":0})=="Dormindo","descanso no abrigo")
	hud.queue_free()
	w.queue_free()
	await process_frame
	print("MM34 checks=",n," falhas=",erros)
	quit(int(erros>0))
