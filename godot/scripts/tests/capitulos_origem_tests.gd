extends SceneTree
## Os pontos do mapa são verificados pelo grafo real e pelo uso da ferramenta.
## Este ensaio posiciona os pés em cada ponto. Não mede tempo de caminhada.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const O = preload("res://scripts/sim/origens.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Caixa = preload("res://scripts/ui/historia.gd")
var slot := "user://teste_capitulos_origem_%d_%d.json" % [OS.get_process_id(), int(Time.get_unix_time_from_system()*1000000)]
var checks := 0
var falhas := 0

func _init() -> void:
	call_deferred("rodar")

func testar(ok: bool, motivo: String) -> void:
	checks+=1
	if not ok:
		falhas+=1
		push_error(motivo)

func aproximar(s: Object, c: Vector2i, lado: String="cima", tool: String="mao", local: String="fazenda") -> void:
	s.loc=local
	s.pos=F._centro(c)
	s.facing=lado
	s.tool_idx=D.TOOLS.find(tool)
	testar(s._pe_livre(s.pos),"Ponto de uso livre "+str(c))

func ler(s: Object, c: Vector2i) -> void:
	aproximar(s,c)
	testar(s.contexto().tipo=="ler" and s.usar().ok,"Ler no mapa "+str(c))

func conferir_trilha(s: Object, n: int, opcoes: int) -> Array:
	var antes: Dictionary = s.para_dict().duplicate(true)
	var t := O.continuacao(s)
	testar(t.get("atual",-1)==n and t.get("meta",0)==4,"Etapa "+str(n))
	testar(s.prog.ativas(s).filter(func(m):return m.id=="capitulo_origem").size()==1,"Um objetivo no Diário")
	var alvos: Array = t.get("alvos",[])
	testar(alvos.size()==opcoes and O.legado(s).is_empty(),"Opções sem desfecho antecipado")
	for a in alvos:
		var g := G.new()
		g.marcar(s,a.celula,a.nome,a.chegada)
		testar(g.distancias.has(s.lay.spawn) and not a.chegada.is_empty(),"Guia encontra "+a.nome)
	testar(antes==s.para_dict(),"Consulta não escolhe uma pista")
	return alvos

func recarregar(s: Object) -> Object:
	testar(s.salvar(slot),"Gravar slot")
	var t := F.new()
	var erro := t.carregar(slot)
	testar(erro=="","Carregar slot da história "+erro)
	return t if erro=="" else s

func ler_cena(s: Object, id: String) -> Object:
	testar(s.prog.historia_pendente(id),"Cena inédita "+id)
	testar(O.continuacao(s).is_empty() and O.legado(s).is_empty(),"Aguardar a leitura "+id)
	var t := recarregar(s)
	testar(t.prog.historia_pendente(id),"Retomar cena pendente "+id)
	var pags := Progresso.paginas_historia(t,id)
	testar(not pags.is_empty(),"Cena com páginas")
	var caixa := Caixa.new()
	root.add_child(caixa)
	caixa.abrir(ThemeDB.fallback_font,pags)
	for pagina in pags:
		await process_frame
		testar(not caixa.texto.text.contains("{") and caixa.texto.get_line_count()*caixa.texto.get_line_height()<=46,"Texto cabe no diálogo "+id)
		caixa.avancar()
	testar(t.prog.concluir_historia(id) and not t.prog.concluir_historia(id),"Fechar uma única vez")
	return t

func primeira_parte(avatar: String) -> Object:
	var s = F.nova_carreira_configurada(P.criar("historia","classico",true))
	s.avatar=avatar
	var ela := avatar=="feminino"
	var pista := Vector2i(67,11) if ela else Vector2i(44,18)
	ler(s,Vector2i(49,45) if ela else Vector2i(73,15))
	testar(O.continuacao(s).is_empty(),"A visita antes do epílogo não antecipa o capítulo")
	s._ev("entrou_casa")
	s.prog.concluir_historia("hist_chegada")
	ler(s,pista)
	s.prog.concluir_historia("lembranca_origem")
	s.dormir(false)
	testar(s.ler_carta(O.CARTAS[avatar]+"pista").ok,"Ler pista da MM35")
	if ela:
		s.conversar_com("teo")
		s.prog.concluir_historia("teo_pesca")
		aproximar(s,Vector2i(27,14),"dir")
		testar(s.usar().ok and s.pescar_resolver(true).ok,"Pescar na lagoa")
	else:
		s.day=13
		s.inv.nabo=1
		aproximar(s,Vector2i(4,11))
		testar(s.usar().ok and s.configurar_remessa({"nabo":1}).ok,"Enviar o produto")
	s.dormir(false)
	testar(s.ler_carta(O.CARTAS[avatar]+"fim").ok,"Receber a resposta")
	ler(s,pista)
	testar(O.continuacao(s).is_empty() and s.prog.historia_pendente("epilogo_origem"),"O epílogo ainda está aberto")
	s.prog.concluir_historia("epilogo_origem")
	return recarregar(s)

func invalido(s: Object, dado: Dictionary, caso: String) -> void:
	var antes: Dictionary = s.para_dict().duplicate(true)
	testar(s.de_dict(dado)!="" and s.para_dict()==antes,"Recusar sem mexer no save "+caso)

func reencontrar(s: Object) -> void:
	s.minute=620
	s.clima="sol" # Dia comum para não sobrepor a fala de chuva nem de feira.
	var id := "lucia" if s.avatar=="masculino" and s.prog.stats.saga_escolha==1 else "teo"
	var resposta := O.Capitulos.reacao(s,id)
	testar(resposta!="","Morador conhece o legado")
	aproximar(s,Vector2i(7,10))
	s.conversar_com(id)
	testar(not s.prog.stats.has(O.Capitulos.COMENTARIO),"A conversa remota não dispara o encontro")
	if id=="lucia":
		aproximar(s,Vector2i(4,8),"cima","mao","mercearia")
	else:
		aproximar(s,Vector2i(61,17))
		s.vizinhos.estado.teo.presente=true
		s.vizinhos.estado.teo.pos=F._centro(Vector2i(61,16))
	testar(s.contexto().tipo=="conversar" and s.contexto().morador==id,"Encontro presencial em posição real")
	testar(s.conversar_com(id).texto==resposta,"Resposta individual "+id)
	var t := recarregar(s)
	testar(t.prog.stats.has(O.Capitulos.COMENTARIO) and O.Capitulos.reacao(t,id).is_empty(),"O encontro não entra em repetição")

func verificar_final(s: Object, banco: Vector2i, titulo: String) -> void:
	var t := recarregar(s)
	var fim := O.legado(t)
	testar(O.continuacao(t).is_empty() and fim.get("titulo","")==titulo,"Legado da escolha "+titulo)
	var economia := [t.inv.duplicate(true),t.gold,t.energy]
	ler(t,banco)
	testar(t.contexto().get("boletim",false) and fim.texto.ends_with(t.contexto().texto),"Consulta viva no banco")
	testar(economia==[t.inv,t.gold,t.energy] and not t.prog.historia_pendente(O.Capitulos.ORDEM[t.avatar].back()),"Reler sem custo nem cena repetida")
	var d: Dictionary=t.para_dict()
	d.progresso.stats.saga_escolha=3
	invalido(t,d,"escolha inexistente")
	d=t.para_dict()
	d.progresso.historia.erase(O.Capitulos.ORDEM[t.avatar][1])
	invalido(t,d,"pular uma etapa")
	d=t.para_dict()
	d.progresso.stats["saga_"+O.Capitulos.ORDEM[t.avatar][0]]=t.day+1
	invalido(t,d,"data no futuro")
	d=t.para_dict()
	d.progresso.stats["saga_fora_do_catalogo"]=1
	invalido(t,d,"marco desconhecido")
	d=t.para_dict()
	d.progresso.historia.append(O.Capitulos.ORDEM[t.avatar][0])
	invalido(t,d,"marco duplicado")
	d=t.para_dict()
	d.progresso.stats[Progresso.HISTORIA_PENDENTE+O.Capitulos.ORDEM[t.avatar][0]]=1
	invalido(t,d,"decisão antes do diálogo")
	d=t.para_dict()
	d.progresso.stats.erase("encher" if t.avatar=="feminino" else "cozinhou_omelete")
	invalido(t,d,"ação ausente")
	d=t.para_dict()
	d.progresso.stats["saga_prato_nabo"]=1
	invalido(t,d,"produto não cozido")
	t.dormir(false)
	testar(O.legado(recarregar(t)).titulo==titulo,"Legado atravessa a noite")
	reencontrar(t)

func medir(s: Object,c: Vector2i) -> void:
	var lado := "esq" if c.x==12 else "baixo"
	aproximar(s,c,lado,"regador")
	testar(s.contexto().get("medicao",false) and s.usar().ok and s.water==s.capacidade_agua(),"Leitura mesmo com regador cheio em "+str(c))
	testar(not s.contexto().get("medicao",false) and not s.usar().ok,"Medição não dispara duas vezes")

func agua(op: int) -> void:
	var s := primeira_parte("feminino")
	ler(s,conferir_trilha(s,0,1)[0].celula)
	s=await ler_cena(s,"lua_casco")
	var escolha := conferir_trilha(s,1,2)
	aproximar(s,Vector2i(27,14),"dir","regador")
	s.water=1
	testar(s.usar().ok and O.continuacao(s).atual==1,"Encher na fazenda não mede o rio")
	medir(s,escolha[op].celula)
	s=await ler_cena(s,"lua_medida")
	testar(Progresso.paginas_historia(s,"lua_medida")[0].quem==("Mapa da Curva" if op==0 else "Mapa da Foz"),"Nome da margem certa")
	var outro := conferir_trilha(s,2,1)
	testar(outro[0]==escolha[1-op],"O mapa aponta para a outra margem")
	s.day=90
	s.water=0
	medir(s,outro[0].celula)
	s=await ler_cena(s,"lua_corrente")
	var fim: Vector2i = conferir_trilha(s,3,1)[0].celula
	ler(s,fim)
	s=await ler_cena(s,"lua_caderno")
	testar(O.Capitulos.reacao(s,"teo").contains("Curva" if op==0 else "foz"),"Teo comenta a margem escolhida")
	verificar_final(s,fim,"Mapa da Curva" if op==0 else "Mapa da Foz")

func banca(op: int) -> void:
	var s := primeira_parte("masculino")
	ler(s,conferir_trilha(s,0,1)[0].celula)
	s=await ler_cena(s,"banca_molde")
	conferir_trilha(s,1,1)
	aproximar(s,Vector2i(12,6),"cima","mao","casa")
	testar(s.contexto().tipo=="cozinhar" and not s.cozinhar("omelete").ok and O.continuacao(s).atual==1,"Faltam ingredientes")
	s.inv.ovo=4
	s.inv.flor=2
	testar(s.cozinhar("adubo").ok and O.continuacao(s).atual==1,"Fabricar não publica receita")
	s.inv.ovo=4
	testar(s.cozinhar("omelete",2).ok and s.inv.ovo==0 and s.inv.omelete==2,"Lotes com um único marco e os débitos normais")
	s=await ler_cena(s,"banca_receita")
	var escolha := conferir_trilha(s,2,2)
	ler(s,escolha[op].celula)
	s=await ler_cena(s,"banca_convite")
	ler(s,escolha[1-op].celula)
	testar(s.prog.stats.saga_escolha==op+1 and s.inv.omelete==2,"O outro varal não muda a escolha nem debita o prato")
	var fim: Vector2i = conferir_trilha(s,3,1)[0].celula
	ler(s,fim)
	s=await ler_cena(s,"banca_mesa")
	testar(O.Capitulos.reacao(s,"lucia" if op==0 else "teo").contains("omelete"),"A conversa lembra a receita")
	verificar_final(s,fim,"Caderno da mercearia" if op==0 else "Caderno do cais")

func rodar() -> void:
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	for op in 2:
		await agua(op)
		await banca(op)
	for s in [F.new(),F.nova_carreira_configurada(P.criar("vida_livre","classico",true))]:
		for c in [Vector2i(49,45),Vector2i(73,15)]:
			ler(s,c)
			testar(O.continuacao(s).is_empty() and O.legado(s).is_empty(),"Sem arco guiado em legados ou Vida livre")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
	print("CAPITULOS_ORIGEM checks=",checks," falhas=",falhas)
	if falhas==0:
		print("CAPITULOS_ORIGEM_OK")
	quit(0 if falhas==0 else 1)
