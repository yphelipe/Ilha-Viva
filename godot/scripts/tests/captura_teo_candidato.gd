extends SceneTree
## Validacao in-game de CANDIDATO de personagem (nao promovido): injeta os quadros de art_candidatos/<id> no cache de Art e fotografa na cena real, ao lado da protagonista.
## Uso (xvfb): godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_teo_candidato.gd -- --cand=/abs/art_candidatos/teo_d --saida=/tmp/teo_cand
var saida: String = "/tmp/teo_cand"
var cand: String = ""
var main: Node
const ArtS = preload("res://scripts/art.gd")

func foto(nome: String) -> void:
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome)

func _tex(p: String) -> Texture2D:
	var im: Image = Image.load_from_file(p)
	return ImageTexture.create_from_image(im) if im != null else null

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
		if a.begins_with("--cand="):
			cand = a.substr(7)
	DirAccess.make_dir_recursive_absolute(saida)
	var n_inj: int = 0
	var dd: DirAccess = DirAccess.open(cand)
	for f in dd.get_files():
		if f.begins_with("Idle_rotations_") and f.ends_with(".png"):
			ArtS._cache["characters/teo/" + f.get_basename()] = _tex(cand + "/" + f)
			for d2 in ["north", "east"]:
				if f.contains("south.png"):
					ArtS._cache["characters/teo/Idle_rotations_" + d2] = _tex(cand + "/" + f)
			n_inj += 1
	var dw: DirAccess = DirAccess.open(cand + "/anim_walk")
	if dw != null:
		for f in dw.get_files():
			if f.ends_with(".png"):
				var tx: Texture2D = _tex(cand + "/anim_walk/" + f)
				var im: Image = tx.get_image()
				print("QUADRO ", f, " ", im.get_size())
				ArtS._cache["characters/teo/anim_walk/" + f.get_basename()] = tx
				# validacao de escala/movimento: o candidato (so sul) vale para todas as direcoes ate haver as demais
				for d2 in ["north", "east"]:
					ArtS._cache["characters/teo/anim_walk/" + f.get_basename().replace("south", d2)] = tx
				n_inj += 1
	print("INJETADOS ", n_inj)
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_teo_c.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_teo_c.json"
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
	st.facing = "baixo"
	s.pos = Vector2(st.pos) + Vector2(-22, 0)
	for k in range(4):
		for i in range(5):
			await process_frame
			s.pos = Vector2(s.vizinhos.estado["teo"].pos) + Vector2(-22, 0)
		await foto("cand_walk_sul_%d" % k)
	quit()
