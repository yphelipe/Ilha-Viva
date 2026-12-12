extends SceneTree
## Ensaio externo com o motor de residência. Não instala plantas no save.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
var erros := 0
var quadros := {}
const World = preload("res://scripts/world/world_view.gd")

func exterior() -> void:
	var s := Farm.new()
	s.minute = 780
	s.clima = "sol"
	var mundo := World.new()
	root.add_child(mundo)
	mundo.iniciar(s)
	for local in ["oficina","cozinha_comunitaria"]:
		s.pos = Farm._centro(Vector2i(66,18) if local=="oficina" else Vector2i(54,19))
		mundo.foco_camera = s.pos + Vector2.UP*32
		mundo.atualizar(0.1)
		await create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		quadros[local+"_rua"] = root.get_texture().get_image()
	mundo.queue_free()
	await process_frame

func comparar() -> void:
	# Mesmo zoom e recorte de jogo nas quatro vistas, sem HUD ou legendas.
	var prancha := Image.create(1920,1080,false,Image.FORMAT_RGB8)
	for i in 2:
		var local := "oficina" if i==0 else "cozinha_comunitaria"
		for j in 2:
			var foto: Image = quadros[local+("_rua" if j==0 else "_sala")]
			foto.convert(Image.FORMAT_RGB8)
			prancha.blit_rect(foto,Rect2i(0,146,960,540),Vector2i(i*960,j*540))
	verificar(prancha.save_png(OS.get_environment("MM28_OUT")+"/prancha.png")==OK,"prancha")

func verificar(ok: bool, descricao: String) -> void:
	if not ok:
		erros += 1
		push_error(descricao)

func simular(p: Dictionary, id: String, sequencia: Array) -> void:
	var s := Farm.new()
	# Um único turno isolado, sem duplicar o mesmo morador em dois imóveis.
	s.lay.salas.clear()
	s.loc = p.id
	var pontos: Dictionary = p.postos
	var sala := p
	s.pos = Farm._centro(Vector2i(p.spawn[0],p.spawn[1]))
	s.facing = "cima"
	s.minute = 600
	if p.has("luzes"):
		sequencia = ["arquivo","estoque","madeira","apoio","ferragens","bancada","torno","prensa","morsa","ferramentas","mesa","balcao"] if id == "bento" else ["farinha","caixas","prateleira","agua","preparo","forno","fogao","louca","servir","balcao","mesa_entrada","mesa_sul","mesa_janela","balcao"]
	var rotina := []
	for tarefa in sequencia:
		rotina.append({"de":420+rotina.size()*60,"cell":pontos[tarefa]})
	sala.residente = {"id":id,"rotina":rotina,"lugares":[pontos.balcao]}
	s.lay.salas[s.loc] = sala
	var v = s.vizinhos
	v.estado[id].presente = false
	v.preparar_residencia(s.loc)
	var cliente := Vector2i(p.cliente[0],p.cliente[1])
	var trajeto := [Vector2.LEFT,Vector2.UP] if id=="bento" else [Vector2.UP,Vector2.LEFT,Vector2.UP]
	for direcao in trajeto:
		verificar(s.mover(direcao,0.25,64),"caminhada no salão")
	verificar(s.pos == Farm._centro(cliente),"entrada até o balcão")
	s.mover(Vector2.UP,0.25,64)
	verificar(s.celula()==cliente,"barreira física do balcão")
	s.pos = Farm._centro(cliente)
	verificar(s._pe_livre(s.pos),"cliente")
	if p.has("migracoes_planta"):
		var migracao = preload("res://scripts/sim/sala_save.gd")._migrar(s.lay,s.loc,1,Farm._centro(Vector2i(3,4)))
		verificar(migracao.erro=="" and migracao.pos==s.pos,"migração ao lado público")
		var oficina: bool = p.id=="oficina"
		s.minute = p.fecha
		verificar(not s.contexto().ok,"fim do atendimento")
		s.minute = p.abre
		verificar(s.contexto().ok and s.contexto().tipo==("oficina" if oficina else "mesa_praca"),"início do atendimento")
		if oficina:
			s.gold = 500
			verificar(s.comprar_servico("madeira","oficina").ok and s.gold < 500,"venda")
		else:
			s.inv.ovo = 4
			verificar(Farm.Mesa.servir(s,"lucia") and s.inv.ovo==2,"prato")
			verificar(not Farm.Mesa.servir(s,"lucia") and s.inv.ovo==2,"não duplicar prato")
		s.minute = 600
	for porta in p.estrutura.portas_internas:
		var de := Vector2i(porta.frente[0],porta.frente[1])
		var destino := Vector2i(porta.cells[-1][0],porta.cells[-1][1])
		verificar(s.lay.entrada_servico(s.loc,de,destino),"portão")
		s.pos = Farm._centro(de)
		s.mover(Vector2(destino-de),0.25,64)
		verificar(s.celula()==de,"visitante na área pública")
	s.pos = Farm._centro(cliente)
	s.facing = "cima"
	var mundo := World.new()
	root.add_child(mundo)
	mundo.iniciar(s)
	mundo.mostrar_local(s.loc)
	mundo.foco_camera = Vector2(p.w*8,p.h*8)

	for nome in p.get("luzes",[]):
		var luz := PointLight2D.new()
		var pos = mundo.LuzesLocais.ancora(s.lay,s.loc,nome,"")
		verificar(pos != null,"âncora de luz")
		luz.position = Vector2(pos) + Vector2.UP*12
		luz.texture = mundo.LuzesLocais.textura()
		var fonte: Dictionary = p.luzes[nome] if p.luzes is Dictionary else {}
		luz.color = Color.from_string(fonte.get("cor","ffbf78"),Color.WHITE)
		luz.energy = fonte.get("energia",0.26)
		mundo.add_child(luz)
	var passos := 0.0
	for a in rotina:
		var fim := Vector2i(a.cell[0],a.cell[1])
		var inicio: Vector2 = v.residente(s.loc).pos
		# Se o posto está ocupado a equipe espera, sem saltar para o alvo.
		if inicio != Farm._centro(fim):
			for i in 30:
				v.tick_residencias(0.05,a.de,s.loc,[cliente,fim])
			verificar(inicio == v.residente(s.loc).pos,"espera "+str(fim))
		for i in 900:
			var antes: Vector2 = v.residente(s.loc).pos
			v.tick_residencias(0.05,a.de,s.loc,[cliente])
			var depois: Vector2 = v.residente(s.loc).pos
			verificar(antes.distance_to(depois) <= Moradores.VEL*0.05+0.001,"teleporte")
			verificar(v._livre_sala(s.loc,depois,[cliente]),"colisão")
			mundo._atualiza_moradores(0.05)
			passos += antes.distance_to(depois)
			if depois == Farm._centro(fim):
				break
		verificar(v.residente(s.loc).pos == Farm._centro(fim),"estação "+str(fim))
		if a.cell == pontos.balcao or a.cell == pontos.get("torno") or a.cell == pontos.get("fogao"):
			if p.has("luzes"):
				s.minute = a.de
			mundo.atualizar(0.1)
			if DisplayServer.get_name() != "headless":
				await create_timer(0.45).timeout
				await RenderingServer.frame_post_draw
				var nome := "%s/%s_%d.png" % [OS.get_environment("MM28_OUT"),s.loc,a.de]
				var foto := root.get_texture().get_image()
				verificar(foto.save_png(nome)==OK,"captura")
				if a.de == 780:
					quadros[s.loc+"_sala"] = foto
	mundo.queue_free()
	await process_frame
	print(p.id," ",id," paradas=",rotina.size()," percurso_px=",passos)
	v.estado[id].presente = true
	v.tick_residencias(0.05,1100,s.loc,[])
	verificar(v.residente(s.loc).is_empty(),"sem duplicar na rua")

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	root.content_scale_size = Vector2i(480,416)
	root.size = Vector2i(960,832)
	var dados = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	await simular(dados[0],"bento",["mesa","madeira","bancada","torno","ferramentas","balcao"])
	await simular(dados[1],"lucia",["caixas","prateleira","preparo","fogao","balcao","mesa_entrada","mesa_sul","mesa_janela","balcao"])
	if quadros.size()==2:
		await exterior()
		comparar()
	print("TURNOS erros=",erros)
	quit(1 if erros else 0)
