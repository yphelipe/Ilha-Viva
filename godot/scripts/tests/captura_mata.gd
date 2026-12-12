extends SceneTree
## MM21: capturas reais em cena da Mata dos Baobas (jogador posicionado em pontos da regiao). Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_mata.gd -- --saida=/tmp/mata
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/mata"
var main: Node
const PONTOS := [
	["mm24_fazenda", Vector2i(7,9), "baixo"],
	["mm24_pasto", Vector2i(24,29), "baixo"],
	["mm24_vila", Vector2i(60,19), "cima"],
	["mm24_nascente", Vector2i(66,9), "cima"],
	["01_borda_leste_antiga", Vector2i(77, 19), "dir"],
	["02_trilha_entrada", Vector2i(84, 19), "dir"],
	["03_clareira", Vector2i(99, 13), "cima"],
	["04_savana_baobas", Vector2i(100, 23), "dir"],
	["05_acampamento", Vector2i(115, 24), "dir"],
	["06_margem_lago", Vector2i(108, 11), "dir"],
	["07_enseada", Vector2i(93, 26), "baixo"],
	["08_floresta_norte", Vector2i(92, 8), "cima"],
	["09_pedral", Vector2i(121, 16), "cima"],
	["10_costa_leste", Vector2i(112, 30), "baixo"],
]
const VALE := [
	["vale_fonte",Vector2i(11,43),"cima"],
	["vale_rancho",Vector2i(44,45),"cima"],
	["vale_foz",Vector2i(20,52),"cima"],
	["vale_pomar",Vector2i(19,41),"cima"],
	["vale_curva",Vector2i(13,49),"cima"],
]
const PONTOS_BORDA := [   # comparativo antes/depois da quebra de fileiras (cinturoes de borda do mapa original)
	["b1_borda_oeste", Vector2i(5, 8), "esq"],
	["b2_borda_norte", Vector2i(16, 4), "cima"],
	["b3_borda_sul", Vector2i(6, 34), "baixo"],
	["b4_costa_vila", Vector2i(68, 22), "baixo"],
]
var cam: String = ""

func foto(nome: String) -> void:
	for i in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_mata.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_mata.json"
	root.add_child(main)
	await process_frame
	await process_frame
	for c in main.get_children():
		if c.has_method("confirmar"):
			c.confirmar()
	await process_frame
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	await process_frame
	var s = main.sim
	s.clima_forcado = "sol"
	for c in main.get_children():
		if c.has_method("pular"):
			c.pular()
	for i in range(20):
		await process_frame
	s.loc = "fazenda"
	s.tool_idx = Defs.TOOLS.find("mao")
	s.minute = 600.0
	var lista: Array = PONTOS_BORDA if saida.contains("borda") else PONTOS
	for p in lista:
		s.loc = "fazenda"
		s.pos = s._centro(p[1])
		s.facing = p[2]
		s.minute = 600.0
		for i in range(6):
			s.tick_mundo(0.1)
			await process_frame
		await foto(String(p[0]))
	if lista == PONTOS:
		s.day = 31
		s.clima = "sol"
		s.inv.madeira = 6
		s.water = 9
		for p in VALE:
			s.pos = s._centro(p[1])
			s.facing = p[2]
			s.minute = 600.0
			await foto(p[0])
		if main.world.objetos_nodes.vs_nascente0.visible:
			quit(1)
			return
		for i in [1,0,4,2]:
			s.pos = s._centro(VALE[i][1])
			s.tool_idx = Defs.TOOLS.find("mao" if i == 1 else "regador")
			if not s.usar().ok:
				push_error("Ação no vale falhou em " + VALE[i][0])
				quit(1)
				return
		s.dormir(false)
		s.loc = "fazenda"
		s.pos = s._centro(VALE[0][1])
		s.facing = "cima"
		s.tool_idx = Defs.TOOLS.find("mao")
		s.minute = 600.0
		await create_timer(1.7).timeout
		await foto("vale_restaurado")
		if not main.world.objetos_nodes.vs_nascente0.visible:
			quit(1)
			return
		for par in [[59,"outono","chuva"],[88,"inverno","neve"]]:
			s.day = par[0]
			s.clima = par[2]
			s.pos = s._centro(Vector2i(19,41))
			s.minute = 645
			await create_timer(0.5).timeout
			await foto("pomar_"+par[1])
		s.day = 113
		s.clima = "sol"
		s.pos = s._centro(Vector2i(54,19))
		s.minute = 615
		s.inv.ovo = 2
		await foto("cozinha_exterior")
		main._agir()
		await create_timer(0.5).timeout
		var botao = main.find_child("prato_lucia",true,false)
		if not botao or botao.disabled:
			push_error("cozinha da praça não abriu")
			quit(1)
			return
		await foto("cozinha_cardapio")
		var toque := InputEventScreenTouch.new()
		toque.pressed = true
		for i in 2:
			main.find_child("prato_lucia",true,false).gui_input.emit(toque)
			await process_frame
		if s.inv.ovo != 0:
			push_error("prato não servido")
			quit(1)
			return
		await foto("cozinha_servido")
	main.set_process(false)
	for canal in main.audio.get_children():
		if canal is AudioStreamPlayer:
			canal.stop()
	await create_timer(0.35).timeout
	main.queue_free()
	await process_frame
	await process_frame
	print("MATA_CAPTURA_OK")
	quit()
