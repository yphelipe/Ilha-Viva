extends SceneTree
## Captura real do Teo (arte PixelLab propria) parado e andando, ao lado da protagonista. Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_teo.gd -- --saida=/tmp/teo
var saida: String = "/tmp/teo"
var main: Node

func foto(nome: String) -> void:
	for i in range(3):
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_teo.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_teo.json"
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
	# segunda-feira 07:30: Teo sai da entrada rumo ao ponto de pesca
	s.day = 1
	s.minute = 430.0
	s.vizinhos.novo_dia(1)
	var n: int = 0
	var vistos: int = 0
	while n < 4000 and vistos < 1:
		s.vizinhos.tick(0.1, s.minute, s.clima, 0, [])
		n += 1
		if s.vizinhos.presente("teo") and s.vizinhos.andando("teo"):
			vistos += 1
	var st: Dictionary = s.vizinhos.estado["teo"]
	print("TEO pos=", st.pos, " presente=", st.presente, " andando=", s.vizinhos.andando("teo"), " facing=", st.facing)
	s.pos = Vector2(st.pos) + Vector2(-26, 6)
	for i in range(10):
		await process_frame
	await foto("teo_01_andando")
	# deixa andar mais e captura outras direcoes
	for k in range(3):
		for i in range(90):
			s.vizinhos.tick(0.1, s.minute, s.clima, 0, [])
		s.pos = Vector2(st.pos) + Vector2(-26, 6)
		for i in range(6):
			await process_frame
		print("TEO pos=", st.pos, " facing=", st.facing, " andando=", s.vizinhos.andando("teo"))
		await foto("teo_%02d_passo" % (k + 2))
	# dialogo com retrato
	s.vizinhos.amizades.teo.pontos = 150
	var d: CanvasLayer = (load("res://scripts/ui/dialogo.gd") as GDScript).new()
	root.add_child(d)
	d.abrir(s, main.fonte, "teo")
	await foto("teo_05_dialogo_retrato")
	d.queue_free()
	# cena de historia com retrato
	var h: CanvasLayer = (load("res://scripts/ui/historia.gd") as GDScript).new()
	root.add_child(h)
	h.abrir(main.fonte, s.prog.HISTORIAS["teo_amigo"])
	await foto("teo_06_historia_retrato")
	h.queue_free()
	# resultado da pesca com o icone 32x32 (amostra)
	var pv: CanvasLayer = (load("res://scripts/ui/pesca_view.gd") as GDScript).new()
	root.add_child(pv)
	pv.abrir(s, main.fonte, Vector2(s.pos.x + 20, s.pos.y))
	pv.fase = pv.Fase.FIM
	pv.resultado = {"ok": true, "peixe": "carpa"}
	pv.msg = "Pescou uma carpa!"
	pv._fim_t = 30.0
	await foto("teo_07_pesca_icone")
	quit()
