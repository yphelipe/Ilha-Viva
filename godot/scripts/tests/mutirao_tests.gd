extends SceneTree
## As posições abaixo são fixtures de atendimento e enquadramento.
## As caminhadas entre destinos ficam em mata_baobas_tests e qa_play.
const F = preload("res://scripts/sim/farm_sim.gd")
const M = preload("res://scripts/sim/mutirao.gd")
const D = preload("res://scripts/sim/defs.gd")
const Dialogo = preload("res://scripts/ui/dialogo.gd")
const Quadro = preload("res://scripts/ui/quadro_povoado.gd")
var falhas := 0
var checks := 0
var s = F.new()
var saida := OS.get_environment("MM24_OUT")

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, texto: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(texto)

func frente(loc: String, x: int, y: int) -> void:
	s.loc = loc
	s.pos = F._centro(Vector2i(x,y))
	s.facing = "cima"
	s.tool_idx = D.TOOLS.find("mao")
	s.minute = 600
	check(s._pe_livre(s.pos),"apoio em "+loc)

func retomar() -> void:
	var t = F.new()
	var d: Dictionary = s.para_dict()
	check(t.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and t.para_dict() == d,"reabertura")
	s = t

func foto(nome: String) -> void:
	if saida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await create_timer(1.4).timeout
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(saida+"/"+nome+".png") == OK,"captura "+nome)

func dialogo(id: String) -> void:
	var tela = Dialogo.new()
	root.add_child(tela)
	tela.abrir(s,ThemeDB.fallback_font,id)
	var toque := InputEventScreenTouch.new()
	toque.pressed = true
	tela.find_child("mutirao",true,false).gui_input.emit(toque)
	await process_frame
	await foto("mutirao_"+id)
	tela.find_child("contribuir",true,false).gui_input.emit(toque)
	await process_frame
	check(not M.disponivel(s,id),"contribuição única "+id)
	tela.fechar_menu()
	await process_frame

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	await process_frame
	rotas()
	frente("mercearia",1,8)
	check(s.contexto().rotulo == "Acesso de serviço","informa acesso restrito")
	s.mover(Vector2.UP,0.25)
	check(s.celula() == Vector2i(1,8),"visitante não invade o estoque")
	frente("mercearia",1,5)
	retomar()
	for i in 3:
		s.mover(Vector2.DOWN,0.25)
	check(s.celula() == Vector2i(1,8),"save antigo tem saída do estoque")
	frente("fazenda",60,19)
	var q = Quadro.new()
	root.add_child(q)
	q.abrir(s,ThemeDB.fallback_font)
	check(q.find_child("objetivo_mutirao",true,false).text.contains("Bento"),"projeto no quadro")
	await foto("mutirao_quadro")
	q.fechar_menu()
	await process_frame
	s.inv.madeira = 4
	s.inv.pedra = 1
	check(not M.contribuir(s,"bento"),"sem entrega remota")
	frente("oficina",8,7)
	var antes: Dictionary = s.para_dict()
	check(not M.contribuir(s,"bento") and s.para_dict() == antes,"sem débito parcial")
	s.inv.pedra = 2
	s.minute = 1080
	check(not M.contribuir(s,"bento"),"oficina fechada")
	s.minute = 600
	await dialogo("bento")
	check(s.inv.madeira == 0 and s.inv.pedra == 0 and s.prog.stats.has(M.OBRA),"recebe suporte")
	retomar()
	frente("mercearia",4,8)
	check(not M.contribuir(s,"lucia"),"sem refeições antes da instalação")
	frente("fazenda",118,22)
	check(s.contexto().tipo == "instalar_suporte" and s.usar().ok and s.contexto().tipo == "ler","instala uma vez e mantém leitura")
	s.tool_idx = D.TOOLS.find("regador")
	s.water = 0
	check(s.usar().ok and s.water == s.capacidade_agua(),"reabastece no acampamento")
	retomar()
	frente("mercearia",4,8)
	s.inv.ovo = 1
	check(s._receber("milho",1,true),"ingrediente especial")
	s.minute = 1200
	check(not M.contribuir(s,"lucia"),"mercearia fechada")
	s.minute = 600
	await dialogo("lucia")
	check(s.inv.ovo == 0 and s.inv.milho == 0 and s.selecionados.is_empty(),"consome grau e insumos")
	retomar()
	var base: Dictionary = s.para_dict()
	for par in [[M.REMESSA,2],[M.OBRA,0],[M.INSTALADO,2],[M.PORCOES,4],[M.PORCOES,1],[M.ULTIMA,2]]:
		var ruim := base.duplicate(true)
		ruim.progresso.stats[par[0]] = par[1]
		check(s.de_dict(ruim) != "" and s.para_dict() == base,"recusa adulteração "+par[0])
	frente("fazenda",114,26)
	s.energy = 40
	check(not s.usar().ok,"não antecipa entrega")
	for i in 3:
		s.dormir(false)
		frente("fazenda",114,26)
		check(not s.usar().ok,"não desperdiça com energia cheia")
		s.energy = 40
		check(s.usar().ok and s.energy == 64 and s.prog.stats[M.PORCOES] == 2-i,"porção diária")
		retomar()
		check(s.contexto().tipo != "refeicao_mata" or not s.usar().ok,"sem duplicar após carregar")
	frente("mercearia",4,8)
	check(M.disponivel(s,"lucia"),"reabastecimento")
	vale()
	print("MUTIRAO checks=",checks," falhas=",falhas)
	if not falhas:
		print("MUTIRAO_OK")
	quit(int(falhas > 0))

func rotas() -> void:
	const Guia = preload("res://scripts/sim/guia_mundo.gd")
	var origem: Vector2 = s.pos
	var d: Dictionary = s.para_dict()
	for id in Guia.NOMES:
		s.pos = origem
		s.guia.definir(s,id)
		var c: Vector2i = s.celula()
		var n: int = s.guia.distancias.get(c,-1)
		check(n > 0,"rota disponível "+id)
		while n > 0:
			# Prova do caminho mínimo sem atores. A circulação real com desvios é testada na MM31.
			var rumo: String = s.guia.indicar(s,false).get_slice(" · ",1)
			var passo = Guia.RUMOS.find_key(rumo)
			if passo == null:
				check(false,"sem passo "+id)
				break
			c += passo
			n -= 1
			var g: String = s.lay.gatilho(c).get("tipo","")
			if s.lay.bloqueada(c) or g == "entrar_casa" or g.begins_with("sala:") or s.guia.distancias.get(c,-1) != n:
				check(false,"passo inválido "+id)
				break
			s.pos = F._centro(c)
		check(s.guia.indicar(s).begins_with("Chegou"),"chegada "+id)
	s.pos = origem
	check(s.para_dict() == d and s.de_dict(d) == "" and s.guia.destino == "","orientação é temporária")

func vale() -> void:
	s = F.new()
	s.day = 31
	s.clima = "sol"
	frente("fazenda",19,41)
	check(s.contexto().tipo == "colher_fruta" and s.usar().ok and not s.usar().ok,"safra sem duplicar")
	frente("fazenda",11,43)
	check(s.contexto().tipo == "ler","orientação antes de plantar")
	frente("fazenda",44,45)
	check(s.contexto().tipo == "conhecer_vale" and s.usar().ok,"início no varal")
	retomar()
	frente("fazenda",11,43)
	s.tool_idx = D.TOOLS.find("regador")
	s.water = 6
	s.inv.madeira = 1
	check(not s.usar().ok and s.water == 6,"madeira insuficiente")
	s.inv.madeira = 6
	s.day = 85
	check(not s.usar().ok and s.inv.madeira == 6,"inverno")
	s.day = 31
	s.water = 0
	s.clima = "sol"
	check(not s.usar().ok and s.inv.madeira == 6,"sem água")
	s.habitats.enseada = {"carpa":0.0,"bagre":0.0,"truta":0.0}
	s.habitats.mata = s.habitats.enseada.duplicate()
	var controle: int = s.previsao_pesca("enseada").amanha
	for ponto in [[11,43,"nascente"],[13,49,"curva"],[20,52,"foz"]]:
		frente("fazenda",ponto[0],ponto[1])
		s.tool_idx = D.TOOLS.find("regador")
		s.clima = "chuva" if ponto[2] == "nascente" else "sol"
		check(s.contexto().tipo == "recuperar_margem" and s.usar().ok,"plantio "+ponto[2])
		check(s.contexto().tipo == "ler" and not s.lay.ativo("vs_"+ponto[2]+"0"),"espera a noite")
		if ponto[2] == "nascente":
			check(s.water == 0,"chuva dispensa rega")
			s.water = 6
	check(s.inv.madeira == 0 and s.water == 0,"custos exatos")
	retomar()
	var base: Dictionary = s.para_dict()
	for par in [["vale_visita",0],["vale_plantio_foz",32],["vale_plantio_falso",31]]:
		var ruim := base.duplicate(true)
		ruim.progresso.stats[par[0]] = par[1]
		check(s.de_dict(ruim) != "" and s.para_dict() == base,"rejeita "+par[0])
	var previsao: int = s.previsao_pesca("enseada").amanha
	s.dormir(false)
	check(previsao > controle and s.previsao_pesca("enseada").hoje == previsao and s.previsao_pesca("mata").hoje == controle,"recuperação apenas na costa")
	for id in ["nascente","curva","foz"]:
		check(s.lay.ativo("vs_"+id+"0"),"margem visível "+id)
	# Pressão fixa por espécie, sem simular venda ou renda de uma carreira.
	const Lagoa = preload("res://scripts/sim/lagoa_peixes.gd")
	const Vale = preload("res://scripts/sim/vale_sul.gd")
	var normal := Lagoa.novo(0)
	var protegido := normal.duplicate()
	var totais := [0,0]
	var limites := true
	for noite in range(1,337):
		for idx in 2:
			var estoque: Dictionary = [normal,protegido][idx]
			for especie in Lagoa.ESPECIES:
				var retirada := mini(2,int(estoque[especie]))
				totais[idx] += retirada
				estoque[especie] -= retirada
			Lagoa.noite(estoque,0)
			if idx == 1:
				Vale.recuperar(estoque,s.prog.stats,s.day+noite)
		for especie in Lagoa.ESPECIES:
			limites = limites and normal[especie] >= 0 and normal[especie] <= Lagoa.capacidade(especie,0) and protegido[especie] >= 0 and protegido[especie] <= Lagoa.capacidade(especie,0)
		if noite in [28,112,336]:
			print("VALE dias=",noite," capturas sem/com recuperação=",totais)
			check(limites and totais[0] <= totais[1] and totais[1] <= 6*noite,"capacidade e pressão em %d dias" % noite)
