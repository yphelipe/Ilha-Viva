extends SceneTree
## Cenas de inspeção. Não grava slots. Tamanho físico 1152x648.
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const Art = preload("res://scripts/art.gd")
var s := F.new()
var w := World.new()
var pasta := OS.get_environment("QUINTAL_OUT")

func _init() -> void:
	call_deferred("rodar")

func foto(nome:String) -> void:
	w.atualizar(0.25)
	w.redesenhar()
	await process_frame
	await process_frame
	w.camera.force_update_scroll()
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK)

func rodar() -> void:
	root.content_scale_size = Vector2i(576,324)
	root.size = Vector2i(1152,648)
	var folha := Image.create(480,120,false,Image.FORMAT_RGBA8)
	var x := 6
	for id in ["sprites/casa_d","characters/fazendeira_b/Idle_rotations_south","sprites/galinheiro_g8","sprites/galinha_b","sprites/cerca_h","sprites/arvore_fruta_f1","sprites/arvore_fruta_f2"]:
		var im := Art.tex(id).get_image()
		folha.blit_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),Vector2i(x,114-im.get_height()))
		x += im.get_width()+8
	assert(x<=488)
	assert(folha.save_png(pasta.path_join("escala.png"))==OK)
	s.minute = 675
	s.clima = "sol"
	s.pos = F._centro(Vector2i(18,10))
	root.add_child(w)
	w.iniciar(s)
	w.foco_camera = Vector2(288,162)
	await foto("base")
	s.gold = 5000
	assert(s.comprar("ampliacao").ok)
	s.dormir(false)
	s.minute = 675
	s.clima = "sol"
	s.pos = F._centro(Vector2i(18,10))
	s.tool_idx = 3
	s.facing = "dir"
	assert(s.usar().ok)
	await foto("ampliado")
	assert(w._servico.abrigo.visible)
	s.clima = "chuva"
	for i in 700:
		s.tick_mundo(0.05)
	await foto("chuva")
	assert(not w._servico.abertura.visible)
	s.day = 68
	s.clima = "sol"
	for ponto in [Vector2i(27,2),Vector2i(26,3),Vector2i(27,4)]:
		s.pos = F._centro(ponto)
		assert(s._pe_livre(s.pos))
		w.foco_camera = s.pos
		await foto("pomar_"+str(ponto.y))
	s.minute = 675
	s.loc = "mercearia"
	s.pos = F._centro(Vector2i(4,8))
	s.facing = "cima"
	s.pedido = {"dia":68,"prazo":74,"feito":false,"morador":"lucia","item":"nabo","qtd":4}
	s.inv.nabo = 4
	assert(s.entregar_pedido("lucia").ok)
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(44,18))
	w.foco_camera = s.pos
	await foto("lucia")
	assert(w._servico.nabos.is_visible_in_tree())
	print("PATIO_OK")
	w.queue_free()
	await process_frame
	quit()
