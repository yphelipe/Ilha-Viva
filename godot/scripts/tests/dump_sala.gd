extends SceneTree
## Ferramenta de desenvolvimento: compoe a casca modular de uma sala e salva em PNG (com os moveis, se houver sprites).
## SALA=mercearia OUT=/tmp/sala.png [PILOTO=res://data/pilotos/mercearia_modular.json] godot --headless --path godot -s res://scripts/tests/dump_sala.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Art = preload("res://scripts/art.gd")
const SalaModular = preload("res://scripts/world/sala_modular.gd")

func _init() -> void:
	var id: String = OS.get_environment("SALA")
	var out: String = OS.get_environment("OUT")
	var sd: Dictionary = {}
	var piloto: String = OS.get_environment("PILOTO")
	if piloto != "":
		sd = JSON.parse_string(FileAccess.get_file_as_string(piloto)).sala
	else:
		sd = FarmSim.new().lay.sala_dados(id)
	var casca: Image = SalaModular.compor(sd, Art.tex)
	if casca == null:
		print("DUMP_FALHA sem casca para ", id)
		quit(1)
		return
	var ms: Array = sd.get("moveis", []).duplicate()
	ms.sort_custom(func(a, b): return (0 if a.get("chao", false) else 1000 + int(a.y) + int(a.h)) < (0 if b.get("chao", false) else 1000 + int(b.y) + int(b.h)))
	for m in ms:
		var tx: Texture2D = Art.tex(String(m.sprite))
		if tx == null:
			continue
		var im: Image = tx.get_image()
		im.convert(Image.FORMAT_RGBA8)
		var px: int = int(m.x) * 16 + int(m.w) * 8 - im.get_width() / 2 + int(m.get("dx", 0))
		var py: int = (int(m.y) + int(m.h)) * 16 + int(m.get("dy", 0)) - im.get_height()
		casca.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i(px, py))
	casca.save_png(out)
	print("DUMP_OK ", id, " ", casca.get_size())
	quit(0)
