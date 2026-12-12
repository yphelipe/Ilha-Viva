extends SceneTree
## Só para revisão. O jogo distribuído não lê as pastas de candidatos.
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const Cena = preload("res://scripts/ui/encontro_ui.gd")
var s = F.nova_carreira_configurada(preload("res://scripts/sim/perfis_carreira.gd").criar("vida_livre","classico"))
var mundo := World.new()
var base := OS.get_environment("MM31_RAIZ")+"/art_candidatos/"

func _init() -> void:
	call_deferred("rodar")

func foto(nome: String) -> void:
	mundo.atualizar(0.1)
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var destino := OS.get_environment("MM31_OUT")+"/"+nome+".png"
	assert(root.get_texture().get_image().save_png(destino)==OK)

func textura(id: String) -> ImageTexture:
	var img := Image.load_from_file(base+id+".png")
	assert(img and not img.is_empty(),id)
	return ImageTexture.create_from_image(img)

func colocar(id: String, c: Vector2i) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = textura(id)
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var r := sp.texture.get_image().get_used_rect()
	sp.offset = -Vector2(r.get_center().x,r.end.y)
	sp.position = F._centro(c)+Vector2.DOWN*8
	mundo.mundo.add_child(sp)
	return sp

func lote(porta: Vector2i, servico: Vector2i, nome: String) -> void:
	# Reserva teórica de nove por quatro. Não altera o layout nem o save.
	var evitar := []
	for x in range(-4,5):
		for y in range(-3,1):
			var c := porta+Vector2i(x,y)
			assert(not s.lay.bloqueada(c) and s.lay.terreno(c)=="g" and s.lay.gatilho(c).is_empty(),str(c))
			evitar.append(c)
	var rota: Array = s.vizinhos._bfs(servico,porta+Vector2i.DOWN,evitar)
	assert(not rota.is_empty())
	for c in rota:
		assert(s.vizinhos._livre_exterior(F._centro(c),evitar))
	print(nome," passos até a porta ",rota.size())
	s.pos = F._centro(rota.back())
	s.facing = "cima"
	await foto(nome+"_lote")
	colocar("mm31/fachada_casad_"+nome+"_mm31",porta)
	await foto(nome+"_proposta")

func caminhada(soa: Sprite2D) -> void:
	# Circuito nos dois eixos usando a pegada humana e o apoio dos moradores.
	var passos := 0
	var inicio := F._centro(Vector2i(113,22))
	var pos := inicio
	for lado in ["east","south","west","north"]:
		var dir: Vector2 = {"south":Vector2.DOWN,"west":Vector2.LEFT,"north":Vector2.UP,"east":Vector2.RIGHT}[lado]
		for i in 8:
			soa.texture = textura("soa_mm31/anim_walk/%s_%02d" % [lado,i])
			soa.offset = World.Apoio.deslocamento(soa.texture)
			pos += dir*2
			assert(s.vizinhos._livre_exterior(pos,[s.celula(),Vector2i(117,24)]))
			soa.position = pos
			passos += 1
			await RenderingServer.frame_post_draw
			if i==4:
				await foto("soa_"+lado)
	assert(pos==inicio)
	print("Soa quadros em circulação ",passos)

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	s.minute = 540
	s.clima = "sol"
	root.add_child(mundo)
	mundo.iniciar(s)
	s.pos = F._centro(Vector2i(54,19))
	await foto("praca_atual")
	var provisoria := colocar("mm31/fachada_casad_cozinha_mm31",Vector2i(54,18))
	await foto("cozinha_estudo")
	provisoria.queue_free()
	s.pos = F._centro(Vector2i(121,24))
	s.facing = "cima"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	await foto("campo_atual")
	provisoria = colocar("mm31/fachada_casad_viveiro_mm31",Vector2i(116,22))
	colocar("mm31/fody_mm31",Vector2i(123,25))
	colocar("ria_mm29/Idle_rotations_south",Vector2i(117,24))
	var soa := colocar("soa_mm31/Idle_rotations_south",Vector2i(113,22))
	await foto("viveiro_estudo")
	var ui := Cena.new()
	root.add_child(ui)
	ui.abrir(s,ThemeDB.fallback_font)
	for filho in ui.painel.get_children():
		if filho is TextureRect:
			filho.texture = textura("mm31/retrato_soa_mm31")
			filho.position = (Vector2(49,53)-filho.texture.get_size()/2).round()
	await foto("soa_estudo")
	ui.fechar_menu()
	provisoria.queue_free()
	await lote(Vector2i(67,27),Vector2i(54,23),"cozinha")
	await lote(Vector2i(110,19),Vector2i(121,24),"viveiro")
	await caminhada(soa)
	s.pos = F._centro(Vector2i(12,14))
	colocar("mm31/bezerra_mm31",Vector2i(14,14))
	await foto("cria_estudo")
	print("ENSAIO_MM31_OK")
	quit()
