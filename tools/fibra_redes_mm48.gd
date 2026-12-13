extends SceneTree
## Extrai uma única vez só a faixa aceita. Em CI confere pixel a pixel.
func _init():
	var origem:=ProjectSettings.globalize_path("res://../art_candidatos/mm48/beiral_fibra_mm48.png")
	var destino:=ProjectSettings.globalize_path("res://art/sprites/fibra_redes_mm48.png")
	assert(FileAccess.get_sha256(origem)=="996e12ac1d20bf666b9c74e93ea5c2804707c562e0cce52c69b303959bd6ce8f")
	var faixa:=Image.load_from_file(origem).get_region(Rect2i(0,0,92,14))
	if OS.get_cmdline_user_args().has("extrair") and not FileAccess.file_exists(destino):
		assert(faixa.save_png(destino)==OK)
	var ativo:=Image.load_from_file(destino)
	assert(ativo.get_size()==Vector2i(92,14) and ativo.get_data()==faixa.get_data())
	print("FIBRA_REDES_MM48_OK")
	quit()
