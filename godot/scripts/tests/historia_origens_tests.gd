extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const O = preload("res://scripts/sim/origens.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Correio = preload("res://scripts/sim/correio.gd")
const D = preload("res://scripts/sim/defs.gd")
const Mundo = preload("res://scripts/world/world_view.gd")
const Carta = preload("res://scripts/ui/historia.gd")
const Cena = preload("res://scripts/ui/cena_view.gd")
const Criacao = preload("res://scripts/ui/criacao.gd")
var total := 0
var erros := 0
var pasta := OS.get_environment("HISTORIA_OUT")

func _init():
	call_deferred("rodar")

func teste(ok: bool, caso: String) -> void:
	total += 1
	if not ok:
		push_error(caso)
		erros += 1

func foto(id: String) -> void:
	if pasta.is_empty() or DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	teste(root.get_texture().get_image().save_png(pasta.path_join(id+".png"))==OK,id)

func apresentar(s: Object) -> void:
	var w := Mundo.new()
	root.add_child(w)
	w.iniciar(s)
	w.atualizar(0.1)
	var h := Carta.new()
	root.add_child(h)
	var pags := []
	for p in Progresso.paginas_historia(s,"intro_recuperacao"):
		pags.append({"quem":p.quem,"texto":p.texto.replace("{nome}",s.nome).replace("{fazenda}",s.fazenda)})
	h.abrir(ThemeDB.fallback_font,pags,true)
	await process_frame
	teste(h.quem.text.contains(O.TITULOS[s.avatar]),"Título próprio da carta")
	await foto("abertura_"+s.avatar)
	for i in pags.size():
		teste(h.texto.get_line_count()*h.texto.get_line_height() <= 46,"Página cabe na carta")
		h.avancar()
		await process_frame
	s.prog.historia_vista.append("intro")
	var cena := Cena.new()
	root.add_child(cena)
	var dados := Cena.carregar("chegada_teo")
	var antes := dados.duplicate(true)
	teste(cena.iniciar(s,w,ThemeDB.fallback_font,dados)=="","Cena ao ar livre")
	var n := 0
	for i in 450:
		if not cena.ativa:
			break
		cena.atualizar(0.1)
		w.atualizar(0.1)
		if cena._aguarda_fala and cena._tempo_fala>=0.3:
			teste(cena.texto.text==O.ROTAS[s.avatar].chegada[n],"Fala certa em "+s.avatar)
			teste(cena.texto.get_line_count()*cena.texto.get_line_height()<=30,"Fala cabe no diálogo")
			if n==0:
				await foto("chegada_"+s.avatar)
			n+=1
			cena.confirmar()
	teste(n==3 and s.cena_vista("chegada_teo") and antes==dados,"Três falas sem modificar a outra rota")
	w.free()
	await process_frame

func ler_local(s: Object,id: String) -> bool:
	s.loc="fazenda"
	s.tool_idx = D.TOOLS.find("mao")
	for o in s.lay.objects:
		if o.id != id:
			continue
		for g in o.gatilhos:
			var c := Vector2i(int(o.x+g.dx),int(o.y+g.dy))
			for lado in D.DIRS:
				s.pos=F._centro(c-Vector2i(D.DIRS[lado]))
				s.facing=lado
				if s._pe_livre(s.pos) and s.contexto().tipo=="ler" and s.lay.gatilho(c).get("obj")==id:
					return s.usar().ok
	return false

func caminho(avatar: String) -> void:
	var s = F.nova_carreira_configurada(P.criar("historia","classico"))
	s.avatar=avatar
	s.nome="Ina" if avatar=="feminino" else "Ivo"
	s.fazenda="Boa Vista"
	var outro := "masculino" if avatar=="feminino" else "feminino"
	var prefixo := "origem_lua_" if avatar=="feminino" else "origem_banca_"
	teste(s.prog.ativas(s)[0].titulo==O.ROTAS[avatar].objetivo,"Objetivo do Diário")
	await apresentar(s)
	s._ev("entrou_casa")
	teste(s.prog.historia_pendente("hist_chegada"),"Casa revela a pista")
	s.prog.concluir_historia("hist_chegada")
	teste(ler_local(s,O.PISTAS[outro]) and not s.prog.historia_pendente("lembranca_origem"),"Lugar da outra história ainda é acessível")
	teste(ler_local(s,O.PISTAS[avatar]) and s.prog.historia_pendente("lembranca_origem"),"Pista física abre a lembrança")
	var t = F.new()
	teste(t.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="" and t.avatar==avatar and t.prog.historia_pendente("lembranca_origem"),"Retoma a descoberta da pessoa certa")
	t.prog.concluir_historia("lembranca_origem")
	teste(ler_local(t,O.PISTAS[avatar]) and not t.prog.historia_pendente("lembranca_origem"),"Releitura não duplica")
	t.dormir(false)
	teste(t.prog.stats.has(Correio.CHEGOU+prefixo+"pista"),"Primeira carta no amanhecer")
	teste(not t.ler_carta(prefixo+"fim").ok,"Sem desfecho antecipado")
	if avatar=="feminino":
		t.conversar_com("teo")
		t.pos = F._centro(Vector2i(27,14))
		t.facing = "dir"
		teste(t.contexto().tipo=="pescar" and t.usar().ok and t.pescar_resolver(true).ok,"Pista do barco e pesca real")
	else:
		t.day=13
		t.remessa={"nabo":1}
	t.dormir(false)
	teste(not t.prog.stats.has(Correio.CHEGOU+prefixo+"fim"),"Sem desfecho antes de ler a pista")
	var ouro: int = t.gold
	var inv: Dictionary = t.inv.duplicate(true)
	teste(t.ler_carta(prefixo+"pista").nova and not t.ler_carta(prefixo+"pista").nova,"Leitura da pista é persistente")
	Correio.amanhecer(t)
	teste(not t.prog.stats.has(Correio.CHEGOU+prefixo+"fim"),"Aguardar uma nova manhã")
	teste(ouro==t.gold and t.inv==inv,"Sem prêmio econômico exclusivo")
	t.dormir(false)
	teste(t.ler_carta(prefixo+"fim").ok,"Desfecho desbloqueado após a atividade")
	var cartas: Array = t.correspondencias().filter(func(c): return c.has("origem"))
	teste(cartas.size()==2 and cartas.all(func(c): return c.origem==avatar),"Apenas as duas cartas da pessoa escolhida")
	var u=F.new()
	var dado: Dictionary = JSON.parse_string(JSON.stringify(t.para_dict()))
	teste(u.de_dict(dado)=="" and not u.ler_carta(prefixo+"fim").nova,"Desfecho continua lido no save")
	dado.progresso.stats.erase(Correio.LIDA+prefixo+"pista")
	teste(F.validar(dado)!="","Recusa desfecho sem pista")
	var livre=F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	livre.avatar=avatar
	teste(ler_local(livre,O.PISTAS[avatar]),"Local também em Vida livre")
	livre.dormir(false)
	teste(not livre.prog.historia_pendente("lembranca_origem") and not livre.ler_carta(prefixo+"pista").ok,"Vida livre preservada")

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	var criacao := Criacao.new()
	root.add_child(criacao)
	criacao.abrir(ThemeDB.fallback_font,"Nome","Fazenda")
	for avatar in O.ROTAS:
		criacao.escolher_avatar(avatar)
		teste(criacao._origem.text.contains(O.TITULOS[avatar]),"Seletor mostra a história")
	criacao.selecionar_modo("vida_livre")
	teste(not criacao._origem.visible,"Sem anúncio de história em Vida livre")
	criacao.free()
	for avatar in O.ROTAS:
		await caminho(avatar)
	print("HISTORIA_ORIGENS checks=",total," falhas=",erros)
	if erros==0:
		print("HISTORIA_ORIGENS_OK")
	quit(1 if erros else 0)
