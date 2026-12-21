extends SceneTree
const Art = preload("res://scripts/art.gd")
func _initialize():
	var man = JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	var seen := {}
	for item in Art.FEIRA:
		var old: String = "sprites/icone32_"+item
		var key: String = "sprites/r21_feira_"+item
		var tex := Art.tex(old)
		assert(Art.existe(old) and tex != null and tex == Art.tex(key))
		assert(tex.get_size() == Vector2(man[old].w, man[old].h))
		assert(tex.get_image().detect_alpha() == Image.ALPHA_BIT)
		assert(not seen.has(man[key].sha256))
		assert(FileAccess.get_sha256("res://art/"+key+".png") == man[key].sha256)
		seen[man[key].sha256] = true
	assert(Art._resolver("sprites/icone32_madeira_b") == "sprites/icone32_madeira_b")
	assert(seen.size()==37 and Art.faltando.is_empty())
	print("FEIRA_OK ",seen.size())
	quit()
