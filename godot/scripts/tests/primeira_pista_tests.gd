extends SceneTree
## MM39A. Percurso a pé no mesmo exterior da MM38, com o guia do menu.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const O = preload("res://scripts/sim/origens.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Caixa = preload("res://scripts/ui/historia.gd")
const RUMOS = {"Norte":Vector2.UP, "Sul":Vector2.DOWN, "Leste":Vector2.RIGHT, "Oeste":Vector2.LEFT}
var completos := 0
var total := 0
var erros := 0
var saida := OS.get_environment("DIARIO_OUT")
var slot := "user://pista_39a_%d.json" % OS.get_process_id()

func _init():
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> bool:
	total += 1
	if not ok:
		erros += 1
		push_error(caso)
	return ok

func foto(id: String):
	await process_frame
	if saida!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		conferir(root.get_texture().get_image().save_png(saida.path_join(id+".png"))==OK, id)

func ver(s: Object, voltar: bool) -> bool:
	var m := Menu.new()
	root.add_child(m)
	m.abrir(s, ThemeDB.fallback_font, {})
	var antes: Dictionary = s.para_dict()
	var destino: String = s.guia.destino
	m._ir("diario")
	m.corpo.get_node("abrir_origem").pressed.emit()
	var rotulo: Label = m.corpo.get_node("dica_origem")
	await foto(("volta_" if voltar else "partida_")+s.avatar)
	conferir(rotulo.get_line_count()*rotulo.get_line_height()<=30, "Dica dentro da área")
	if not conferir(m.corpo.has_node("origem_alvo_0") and m.corpo.has_node("origem_alvo_1")!=voltar, "Alternativas "+s.avatar):
		m.free()
		return false
	m.corpo.get_node("origem_alvo_0").pressed.emit()
	var mapa = m.corpo.get_node("MapaIlha")
	var casa: Array = s.lay.mundo.destinos.casa
	var pe := Vector2i(casa[0],casa[1])
	if not voltar:
		var alvo: Vector2i = mapa.alvo
		conferir(s.lay.gatilho(alvo+Vector2i.UP).get("obj")==O.PISTAS[s.avatar], "Destino pessoal")
		m.corpo.get_node("mapa_pista2").pressed.emit()
		conferir(mapa.alvo==pe and not mapa.caminho.is_empty(), "Alternativa pela porta")
		m.corpo.get_node("mapa_pista").pressed.emit()
		conferir(mapa.alvo==alvo, "Rever sem decidir")
	else:
		conferir(mapa.alvo==pe, "Voltar à casa")
	await foto(("porta_" if voltar else "guia_")+s.avatar)
	conferir(s.guia.destino==destino and s.para_dict()==antes, "As prévias não alteram a carreira")
	conferir(not mapa.caminho.is_empty(), "Percurso conectado")
	mapa.selecionar.pressed.emit()
	await process_frame
	return true

func andar(s: Object) -> bool:
	var passos := 0
	while s.celula()!=s.guia.marca and passos<180:
		var dica: String = s.guia.indicar(s)
		var partes := dica.split(" · ")
		if not conferir(partes.size()>=3 and RUMOS.has(partes[1]), "Guia sem direção em %s: %s" % [s.celula(),dica]):
			return false
		var ini: Vector2i = s.celula()
		var rumo: Vector2 = RUMOS[partes[1]]
		for i in 8:
			s.tick_mundo(1.0/32.0)
			s.mover(rumo,1.0/32.0,64)
		if not conferir(s.loc=="fazenda" and s.celula()==ini+Vector2i(rumo) and s._pe_livre(s.pos), "Passo livre em "+str(ini)):
			return false
		passos+=1
	print("TRAJETO ",s.avatar," ",s.guia.nome()," passos=",passos," destino=",s.celula())
	return conferir(s.celula()==s.guia.marca, "Chegar a pé")

func percurso(avatar: String) -> void:
	var s = Farm.nova_carreira_configurada(Perfis.criar("historia","classico",true))
	s.avatar=avatar
	var dinheiro: int = s.gold
	if not await ver(s,false) or not andar(s):
		return
	s.facing="cima"
	s.tool_idx=s.Defs.TOOLS.find("mao")
	conferir(s.contexto().tipo=="ler" and s.usar().ok,"Leitura com a mão")
	conferir(s.prog.proxima_historia()=="rastro_origem" and not s.prog.cumprida("chegada") and s.gold==dinheiro,"Cena opcional sem pagar visita")
	conferir(s.salvar(slot),"Salvar com a cena pendente")
	var t=Farm.new()
	conferir(t.carregar(slot)=="" and t.prog.proxima_historia()=="rastro_origem","Retomar a pista")
	var pags: Array = t.Progresso.paginas_historia(t,"rastro_origem")
	if not conferir(pags.size()==2 and pags[0].texto.contains("lua" if avatar=="feminino" else "bolinhos"),"Cena do perfil"):
		return
	var h:=Caixa.new()
	root.add_child(h)
	h.abrir(ThemeDB.fallback_font,pags)
	for p in pags:
		await process_frame
		conferir(h.texto.get_line_count()*h.texto.get_line_height()<=46, "Texto cabe")
		h.avancar()
	t.prog.concluir_historia("rastro_origem")
	conferir(t.usar().ok and t.prog.proxima_historia()=="" and t.gold==dinheiro,"Releitura não duplica cena ou dinheiro")
	# Na MM38, a memória do local podia existir antes de entrar em casa.
	var anterior: Dictionary = t.para_dict()
	anterior.progresso.historia.erase("rastro_origem")
	var antigo := Farm.new()
	conferir(antigo.de_dict(anterior)=="" and antigo.prog.proxima_historia()=="","Memória prévia sem repetir cena nova")
	conferir(O.pontos_iniciais(antigo).size()==1 and O.pontos_iniciais(antigo)[0].nome=="Casa","Guia para a gaveta no legado")
	antigo._ev("entrou_casa")
	conferir(antigo.Progresso.paginas_historia(antigo,"hist_chegada")[0].texto==O.ROTAS[avatar].hist_chegada,"Página original no legado")
	var invalido:Dictionary=t.para_dict()
	invalido.progresso.stats.erase(t.MemoriasLugar.PREFIXO+O.PISTAS[avatar])
	conferir(Farm.validar(invalido)!="","Recusar cena sem descoberta")
	if not await ver(t,true) or not andar(t):
		return
	for i in 8:
		t.mover(Vector2.UP,1.0/32.0,64)
		if t.loc=="casa":
			break
	conferir(t.loc=="casa" and t.prog.proxima_historia()=="hist_chegada" and t.gold==dinheiro+20,"A porta conclui a missão original")
	conferir(t.Progresso.paginas_historia(t,"hist_chegada")[0].texto==O.ROTAS[avatar].reencontro,"A nova página responde ao que foi lido")
	t.prog.concluir_historia("hist_chegada")
	conferir(t.prog.proxima_historia()=="lembranca_origem","A pista encontra a gaveta")
	t.prog.concluir_historia("lembranca_origem")
	t.dormir(false)
	conferir(t.ler_carta(O.CARTAS[avatar]+"pista").ok,"Carta na manhã seguinte")
	conferir(t.salvar(slot) and s.carregar(slot)=="" and s.prog.proxima_historia()=="","Salvar após reunir as pistas")

	completos+=1

func rodar() -> void:
	for avatar in ["feminino","masculino"]:
		await percurso(avatar)
		var livre=Farm.nova_carreira_configurada(Perfis.criar("vida_livre","classico",true))
		livre.avatar=avatar
		var menu:=Menu.new()
		root.add_child(menu)
		menu.abrir(livre,ThemeDB.fallback_font,{})
		menu._ir("mapa")
		conferir(not menu.corpo.has_node("mapa_pista"),"Vida livre sem objetivos de origem")
		menu.free()
	for sufixo in ["",".tmp",".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+sufixo))
	conferir(completos == 2, "As duas carreiras concluíram o percurso")
	print("PRIMEIRA_PISTA checks=",total," falhas=",erros)
	if not erros:
		print("PRIMEIRA_PISTA_OK")
	quit(1 if erros else 0)
