extends SceneTree
## Teste de composição/câmera, não aprovação artística. Texturas sólidas
## existem somente em memória neste teste, nunca em res://art ou no mapa.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Layout = preload("res://scripts/sim/layout.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const InteriorContinuo = preload("res://scripts/world/interior_continuo.gd")
const Luzes = preload("res://scripts/world/luzes_locais.gd")
var checks: int = 0
var falhas: int = 0
var texturas: Dictionary = {}

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func _textura(id: String) -> Texture2D:
	return texturas.get(id)

func _criar(id: String, tam: Vector2i, cor: Color) -> void:
	var im := Image.create(tam.x, tam.y, false, Image.FORMAT_RGBA8)
	im.fill(cor)
	texturas[id] = ImageTexture.create_from_image(im)

func _peca(id: String, papel: String, base: Array, off: Array, tam: Array, cor: Color) -> Dictionary:
	_criar(id, Vector2i(tam[0],tam[1]), cor)
	return {"id":id,"papel":papel,"arte":id,"base":base,"offset":off,"tamanho":tam}

func rodar() -> void:
	var l = Layout.carregar()
	var plano: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pilotos/teo_continuo.json"))
	l.salas.teo = plano.room.duplicate(true)
	var s = FarmSim.new(l)
	var p: Dictionary = l.portal_continuo("teo")
	check(not p.is_empty(), "portal piloto disponivel")
	if p.is_empty():
		quit(1)
		return
	_criar("piso",Vector2i(112,112),Color(0.7,0.4,0.1))
	var pecas: Array = [
		_peca("fogao","movel",[32,32],[-16,-16],[32,16],Color.BLUE),
		_peca("cesto","movel",[72,32],[-8,-16],[16,16],Color.YELLOW),
		_peca("cama","movel",[88,64],[-8,-48],[16,48],Color.PURPLE),
		_peca("mesa","movel",[32,80],[-16,-32],[32,32],Color.RED),
		_peca("norte","parede",[56,16],[-56,-16],[112,16],Color.GREEN),
		_peca("frente_esq","parede",[16,112],[-16,-16],[32,16],Color.GREEN),
		_peca("frente_dir","parede",[80,112],[-32,-16],[64,16],Color.GREEN)]
	l.salas.teo.arte_continua = {"piso":"piso","pecas":pecas}
	await _prova_pixel(p,l.salas.teo)
	var w = WorldView.new()
	w._carregar_arte_continua = Callable(self,"_textura")
	w.fade_s = 0.0      # testes de estado/contagem de nos sem apresentacao; o crossfade tem teste proprio abaixo
	root.add_child(w)
	w.iniciar(s)
	var n: int = w.get_child_count()
	var nm: int = w.mundo.get_child_count()
	var ruim: Dictionary = l.salas.teo.duplicate(true)
	ruim.arte_continua.pecas.pop_front()
	check(InteriorContinuo.montar(p,ruim,w,w.mundo,Callable(self,"_textura")).is_empty(),"recusa movel faltante")
	ruim = l.salas.teo.duplicate(true)
	ruim.arte_continua.pecas[0].tamanho = [31,16]
	check(InteriorContinuo.montar(p,ruim,w,w.mundo,Callable(self,"_textura")).is_empty(),"recusa tamanho diferente")
	ruim = l.salas.teo.duplicate(true)
	ruim.arte_continua.piso = "ausente"
	check(InteriorContinuo.montar(p,ruim,w,w.mundo,Callable(self,"_textura")).is_empty(),"recusa piso ausente")
	# Parede de fundo pode subir ate 48 px acima da planta; 49 px nao.
	_criar("alto_ok",Vector2i(112,64),Color.GREEN)
	_criar("alto_ruim",Vector2i(112,65),Color.GREEN)
	ruim = l.salas.teo.duplicate(true)
	ruim.arte_continua.pecas[4] = {"id":"norte","papel":"parede","arte":"alto_ok","base":[56,16],"offset":[-56,-64],"tamanho":[112,64]}
	var alto: Dictionary = InteriorContinuo.montar(p,ruim,w,w.mundo,Callable(self,"_textura"))
	check(not alto.is_empty() and alto.topo == 48 and InteriorContinuo.cobertura(alto).size == Vector2(112,160),"aceita parede 48 px acima da planta")
	if not alto.is_empty():
		for no in alto.pecas:
			no.free()
		alto.piso.free()
	ruim = l.salas.teo.duplicate(true)
	ruim.arte_continua.pecas[4] = {"id":"norte","papel":"parede","arte":"alto_ruim","base":[56,16],"offset":[-56,-65],"tamanho":[112,65]}
	check(InteriorContinuo.montar(p,ruim,w,w.mundo,Callable(self,"_textura")).is_empty(),"recusa parede 49 px acima da planta")
	check(w.get_child_count() == n and w.mundo.get_child_count() == nm,"rejeicoes nao vazam nos")
	s.minute = 600.0
	s.pos = FarmSim._centro(Vector2i(60,12))
	w.mostrar_local(s.loc)
	w.atualizar(0.0)
	var maior: float = 0.0
	var anterior: Vector2 = w.camera.position
	var loc0: String = s.loc
	for i in range(100):
		s.mover(Vector2.UP,0.02)
		if s.loc != loc0:
			w.mostrar_local(s.loc)
			loc0 = s.loc
		w.atualizar(0.02)
		maior = maxf(maior, anterior.distance_to(w.camera.position))
		anterior = w.camera.position
		if s.loc == "teo" and s.celula() == Vector2i(2,5):
			break
	check(s.loc == "teo" and not w._continuo_visivel.is_empty(),"movimento real ativa composicao")
	if w._continuo_visivel.is_empty():
		w.queue_free()
		await process_frame
		quit(1)
		return
	var lote: Dictionary = w._continuo_visivel
	check(w.terreno.visible and not w.objetos_nodes.casa_teo.visible and w.objetos_nodes.mercearia.visible,"somente fachada da sala oculta")
	check(lote.piso.visible and lote.piso.position == p.origem and lote.piso.z_index == -9,"piso no mesmo mundo e abaixo dos volumes")
	check(w.jogador.position == s.pos_no_mundo().round() and w.camera.position == w.jogador.position,"jogador e camera partilham coordenadas")
	check(w.camera.limit_left == 0 and w.camera.limit_right == l.w*16,"camera conserva limites exteriores")
	check(w._moradores.teo.no.visible and w._moradores.teo.no.position == (Vector2(s.vizinhos.residente("teo").pos)+Vector2(p.origem)).round(),"residente na mesma geometria")
	for no in lote.pecas:
		check(no.visible and no.get_parent() == w.mundo and not no.y_sort_enabled,"volume atomico na ordenacao comum")
	check(w.mundo.y_sort_enabled,"plano do mundo ordena por base")
	# MM15-A: luz propria e teto (chuva mascarada) so dentro da planta continua.
	s.minute = 1380.0
	w.atualizar(0.0)
	var reforco: Vector3 = lote.material.get_shader_parameter("reforco")
	check(reforco.x > 1.5 and reforco.z > 1.1 and w.jogador.material != null,"noite: interior reforcado e jogador iluminado")
	s.minute = 600.0
	s.clima = "chuva"
	w.atualizar(0.0)
	reforco = lote.material.get_shader_parameter("reforco")
	check(reforco.x > 1.2 and reforco.y > 1.1,"chuva: reforco desfaz o tom frio do exterior")
	check(w.clima_view.modo == "chuva" and w.clima_view.mascara.size.x >= 112.0 and w.clima_view.mascara.size.y >= 112.0,"chuva cai fora e a planta tem teto")
	check(InteriorContinuo.cobertura(lote).position == p.origem and InteriorContinuo.cobertura(lote).size == Vector2(112,112),"cobertura = planta (sem parede alta nesta fixture)")
	s.clima = "sol"
	w.atualizar(0.0)
	var total: int = w.mundo.get_child_count()
	for i in range(100):
		s.mover(Vector2.DOWN,0.02)
		if s.loc != loc0:
			w.mostrar_local(s.loc)
			loc0 = s.loc
		w.atualizar(0.02)
		maior = maxf(maior, anterior.distance_to(w.camera.position))
		anterior = w.camera.position
		if s.loc == "fazenda":
			break
	check(s.loc == "fazenda" and w.objetos_nodes.casa_teo.visible and not lote.piso.visible,"saida restaura fachada")
	for no in lote.pecas:
		check(not no.visible,"movel/parede oculto ao fechar")
	check(maior <= 2.01,"camera sem salto (arredondamento nativo): %.3f" % maior)
	w.atualizar(0.0)
	check(w.jogador.material == null and w.clima_view.mascara.size == Vector2.ZERO,"fora: sem reforco e sem mascara de chuva")
	# Reentradas reutilizam os nos do lote. Nao ha multiplicacao de renderers.
	for i in range(3):
		w.mostrar_local("teo")
		w.mostrar_local("fazenda")
	check(w.mundo.get_child_count() == total,"reentrada reutiliza camada e nos")
	# Crossfade: copias temporarias aparecem, fachada/interior animam alpha e tudo volta ao normal sem vazar nos.
	w.fade_s = 0.1
	w.mostrar_local("teo")
	check(w.mundo.get_child_count() == total + 1 and lote.piso.modulate.a < 0.5 and w.objetos_nodes.casa_teo.visible == false,"entrada: fantasma da fachada e interior em fade-in")
	for i in range(14):
		await create_timer(0.02).timeout
	check(w.mundo.get_child_count() == total and lote.piso.modulate.a > 0.99,"entrada: fantasma removido e interior opaco")
	w.mostrar_local("fazenda")
	check(w.objetos_nodes.casa_teo.visible and w.objetos_nodes.casa_teo.modulate.a < 0.5,"saida: fachada em fade-in")
	for i in range(14):
		await create_timer(0.02).timeout
	check(w.mundo.get_child_count() == total and w.objetos_nodes.casa_teo.modulate.a > 0.99,"saida: sem fantasmas e fachada opaca")
	w.queue_free()
	await process_frame
	await _prova_luz_local()
	await _sala_separada()

## Prova de pixels da própria montagem, sem gradação global ou câmera de jogo.
## A mesa deve ocluir quem está atrás dela, e ser ocluída por quem está à frente.
func _prova_pixel(portal: Dictionary, sala: Dictionary) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(128,128)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var raiz := Node2D.new()
	vp.add_child(raiz)
	var mundo := Node2D.new()
	mundo.y_sort_enabled = true
	raiz.add_child(mundo)
	var p: Dictionary = portal.duplicate(true)
	p.origem = Vector2(8,8)
	p.projecao = Rect2i(8,8,112,112)
	var lote: Dictionary = InteriorContinuo.montar(p,sala,raiz,mundo,Callable(self,"_textura"))
	check(not lote.is_empty(),"montagem da prova de pixels")
	if lote.is_empty():
		vp.queue_free()
		await process_frame
		return
	InteriorContinuo.exibir(lote,true)
	_criar("ator_fixture",Vector2i(16,32),Color.BLUE)
	var no := Node2D.new()
	no.position = Vector2(8+24,8+70)
	no.y_sort_enabled = false
	var sp := Sprite2D.new()
	sp.centered = false
	sp.position = Vector2(0,-32)
	sp.texture = texturas.ator_fixture
	no.add_child(sp)
	mundo.add_child(no)
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	if img == null or img.is_empty():
		check(false,"renderer produziu imagem")
		vp.queue_free()
		await process_frame
		return
	var c: Color = img.get_pixel(38,73)
	check(c.r > 0.8 and c.b < 0.2,"pixel: mesa a frente do ator")
	var piso: Color = img.get_pixel(106,90)
	check(piso.r > 0.6 and piso.g > 0.3 and piso.b < 0.2,"pixel: piso realmente renderizado")
	no.position.y = 8+90
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	img = vp.get_texture().get_image()
	if img == null or img.is_empty():
		check(false,"renderer produziu segunda imagem")
	else:
		c = img.get_pixel(38,73)
		check(c.b > 0.8 and c.r < 0.2,"pixel: ator a frente da mesa")
	vp.queue_free()
	await process_frame

## Prova de rasterização: luz localizada muda pixels da cena, sem iluminar o canto distante.
func _prova_luz_local() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(128,128)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var fundo := ColorRect.new()
	fundo.size = Vector2(128,128)
	fundo.color = Color(0.5,0.5,0.5)
	vp.add_child(fundo)
	var ambiente := CanvasModulate.new()
	ambiente.color = Color(0.4,0.4,0.4)
	vp.add_child(ambiente)
	var l := PointLight2D.new()
	l.position = Vector2(64,64)
	l.texture = Luzes.textura()
	l.texture_scale = 0.5
	l.energy = 0.2
	l.enabled = false
	vp.add_child(l)
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var antes: Image = vp.get_texture().get_image()
	l.enabled = true
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var depois: Image = vp.get_texture().get_image()
	check(antes != null and depois != null and not antes.is_empty() and not depois.is_empty(), "luz local: imagens renderizadas")
	if antes != null and depois != null and not antes.is_empty() and not depois.is_empty():
		check(depois.get_pixel(64,64).r > antes.get_pixel(64,64).r + 0.02, "luz local: centro clareia")
		check(absf(depois.get_pixel(2,2).r - antes.get_pixel(2,2).r) < 0.015, "luz local: canto distante preservado")
	vp.queue_free()
	await process_frame

## MM16-A: mapa PUBLICADO (Teo separado, rev 4): so a sala aparece, fade curto de entrada/saida, sem chuva dentro, sem nos vazados.
func _sala_separada() -> void:
	var s = FarmSim.new()
	check(s.lay.portal_continuo("teo").is_empty() and not s.lay.sala_dados("teo").has("arte_continua"), "publicado: Teo e sala separada")
	var w = WorldView.new()
	w.fade_s = 0.0
	root.add_child(w)
	w.iniciar(s)
	s.clima = "chuva"
	w.mostrar_local("teo")
	check(w._veu == null, "fade_s=0 nao cria veu")
	w.mostrar_local("fazenda")
	var nm: int = w.mundo.get_child_count()
	var nf: int = w.get_child_count()
	w.fade_s = 0.2
	s.loc = "teo"
	s.pos = FarmSim._centro(Vector2i(4,7))
	w.mostrar_local("teo")
	check(w._veu != null and w._veu.modulate.a > 0.9, "entrada: comeca no preto")
	check(not w.terreno.visible and not w.objetos_nodes.casa_teo.visible and w._salas_nodes.teo.visible, "so a sala aparece (terreno e fachada ocultos)")
	var planta: Dictionary = s.lay.sala_dados("teo")
	check(planta.w == 18 and planta.h == 14 and planta.alas.alcova == [11.0,3.0,15.0,7.0], "alcova leste e trabalho em ala baixa")
	check(w.camera.limit_left == -96 and w.camera.limit_right == 384, "camera centraliza a largura de 288 px")
	check(w.camera.limit_top == -7 and w.camera.limit_bottom == 263, "camera deixa espaço para a barra sob a ala de redes")
	for tufo in w.margem_lagoa.tufos: check(not tufo.visible,"junco da lagoa visível na sala")
	w.atualizar(0.0)
	check(w.clima_view.modo != "chuva", "sem chuva dentro da sala separada")
	s.minute = 720.0
	w.atualizar(0.0)
	var luz_dia: Color = w.luz.color
	check(w._luzes_locais.size() == 2 and not w._luzes_locais.teo_fogao.no.enabled, "fontes físicas únicas e desligadas de dia")
	s.minute = 1380.0
	w.atualizar(0.0)
	var luz_noite: Color = w.luz.color
	check(w._luzes_locais.teo_fogao.no.enabled and not w._luzes_locais.casa_fogao.no.enabled, "somente fogão da sala visitada acende")
	check(w._luzes_locais.teo_fogao.no.position == Vector2(72,64), "luz ancorada na pegada do fogão")
	check(not luz_dia.is_equal_approx(luz_noite), "renderer: sala separada reage à hora")
	s.clima = "sol"
	w.atualizar(0.0)
	check(w.luz.color.is_equal_approx(luz_noite), "renderer: clima exterior não altera a luz da sala")
	s.clima = "chuva"
	await create_timer(0.3).timeout
	check(w._veu.modulate.a < 0.01, "entrada: fade termina em <= 0.3 s")
	w.mostrar_local("fazenda")
	for tufo in w.margem_lagoa.tufos: check(tufo.visible,"junco não voltou à margem")
	check(w._veu.modulate.a > 0.9 and w.terreno.visible and w.objetos_nodes.casa_teo.visible, "saida: preto e exterior de volta")
	check(not w._luzes_locais.teo_fogao.no.enabled, "transição desliga a fonte da sala")
	await create_timer(0.3).timeout
	check(w._veu.modulate.a < 0.01 and w.mundo.get_child_count() == nm and w.get_child_count() <= nf + 1, "saida: sem nos vazados")
	for i in range(4):
		w.mostrar_local("teo")
		w.mostrar_local("fazenda")
	check(w.mundo.get_child_count() == nm, "reentradas nao multiplicam nos no mundo")
	w.queue_free()
	await process_frame
	print("INTERIOR_RENDER_SEPARADA checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("INTERIOR_RENDER_OK")
	quit(0 if falhas == 0 else 1)
