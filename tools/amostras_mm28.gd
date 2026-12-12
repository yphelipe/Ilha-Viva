extends SceneTree
## Somente no projeto temporário do ensaio. Mesmo mapa, data, hora e zoom.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const W = preload("res://scripts/world/world_view.gd")
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
var mundo = W.new()

func _init() -> void:
	call_deferred("rodar")

func foto(nome: String) -> void:
	mundo.mostrar_local(s.loc)
	mundo.atualizar(0.1)
	await create_timer(1.6).timeout
	await RenderingServer.frame_post_draw
	var arquivo := OS.get_environment("MM28_OUT")+"/"+nome+".png"
	if root.get_texture().get_image().save_png(arquivo) != OK:
		quit(1)
	print("FOTO ",arquivo)

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	s.minute = 600
	s.clima = "sol"
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(106,27))
	s.facing = "cima"
	root.add_child(mundo)
	mundo.iniciar(s)
	await foto("baoba")
	s.pos = F._centro(Vector2i(106,25))
	mundo.atualizar(0.25)
	await foto("copa")
	s.inv.queijo_fresco = 12
	var menu := preload("res://scripts/ui/menu_jogo.gd").new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	await foto("mochila")
	if OS.get_environment("AMOSTRAS") == "mm29" and OS.get_environment("MM28_OUT").ends_with("/base"):
		for aba in ["amigos","pesqueiros"]:
			menu._ir(aba)
			await foto(aba)
		s.prog.stats.pescou = 2
		s.prog.stats.colher = 5
		s.vizinhos.amizades.lucia.pontos = 100
		s.galinhas = 2
		s._reconstruir_bando()
		s.Correio.amanhecer(s)
		for id in ["ria_margens","ria_horta","ria_ninho"]:
			menu._ler_carta(id)
			await foto(id)
	menu.fechar_menu()
	await process_frame
	s.loc = "oficina"
	s.pos = F._centro(Vector2i(8,7))
	var dlg := preload("res://scripts/ui/dialogo.gd").new()
	root.add_child(dlg)
	dlg.abrir(s,ThemeDB.fallback_font,"bento")
	await foto("bento")
	dlg.fechar_menu()
	mundo.queue_free()
	await process_frame
	quit()
