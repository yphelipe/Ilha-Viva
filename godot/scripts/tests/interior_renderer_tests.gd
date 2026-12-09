extends SceneTree
## Teste de composição/câmera, não aprovação artística. Texturas sólidas
## existem somente em memória neste teste, nunca em res://art ou no mapa.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Layout = preload("res://scripts/sim/layout.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const InteriorContinuo = preload("res://scripts/world/interior_continuo.gd")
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
	# Reentradas reutilizam os nos do lote. Nao ha multiplicacao de renderers.
	for i in range(3):
		w.mostrar_local("teo")
		w.mostrar_local("fazenda")
	check(w.mundo.get_child_count() == total,"reentrada reutiliza camada e nos")
	w.queue_free()
	await process_frame
	print("INTERIOR_RENDER checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("INTERIOR_RENDER_OK")
	quit(0 if falhas == 0 else 1)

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
