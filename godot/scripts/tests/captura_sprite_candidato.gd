extends SceneTree
## Validacao in-game de CANDIDATO de construcao/objeto (nao promovido): injeta o PNG no cache de Art no lugar do sprite vigente e fotografa a cena real perto do objeto,
## com a protagonista ao lado (regua de escala). Uso (xvfb): godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy
##   -s res://scripts/tests/captura_sprite_candidato.gd -- --tipo=galinheiro --art=sprites/galinheiro_f6 --png=/abs/x.png --saida=/tmp/x [--dx=-40 --dy=30]
const ArtS = preload("res://scripts/art.gd")
var saida: String = "/tmp/cand_spr"
var tipo: String = "galinheiro"
var art: String = ""
var png: String = ""
var dx: float = -44.0
var dy: float = 26.0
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
		if a.begins_with("--saida="): saida = a.substr(8)
		if a.begins_with("--tipo="): tipo = a.substr(7)
		if a.begins_with("--art="): art = a.substr(6)
		if a.begins_with("--png="): png = a.substr(6)
		if a.begins_with("--dx="): dx = float(a.substr(5))
		if a.begins_with("--dy="): dy = float(a.substr(5))
	DirAccess.make_dir_recursive_absolute(saida)
	if png != "":
		var im: Image = Image.load_from_file(png)
		ArtS._cache[art] = ImageTexture.create_from_image(im)
		print("INJETADO ", art, " ", im.get_size())
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_spr.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_spr.json"
	root.add_child(main)
	await process_frame
	await process_frame
	for c in main.get_children():
		if c.has_method("confirmar"): c.confirmar()
	await process_frame
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	await process_frame
	var s = main.sim
	s.clima_forcado = "sol"
	var alvo = null
	for o in s.lay.objects:
		if String(o.tipo) == tipo:
			alvo = o
			break
	if alvo == null:
		print("SEM OBJETO ", tipo); quit(); return
	print("OBJ ", tipo, " x=", alvo.x, " y=", alvo.y)
	s.pos = Vector2(float(alvo.x) * 16.0 + dx, float(alvo.y) * 16.0 + dy)
	for i in range(8):
		await process_frame
	await foto("cena")
	quit()
