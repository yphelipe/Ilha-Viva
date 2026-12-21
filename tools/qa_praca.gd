extends SceneTree

func _initialize():
	var names=["poco_barro","banco_ipe","toras","varal_brisa","caixa_feira","tonel","divisa_caida","balde_praca"]
	var sizes=[Vector2i(32,40),Vector2i(37,27),Vector2i(28,23),Vector2i(48,37),Vector2i(26,23),Vector2i(25,28),Vector2i(42,27),Vector2i(12,14)]
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	for i in names.size():
		var key="sprites/r21_"+names[i]
		var path="res://art/"+key+".png"
		var im=load(path).get_image()
		assert(im.get_size()==sizes[i])
		assert(im.detect_alpha()==Image.ALPHA_BIT)
		assert(FileAccess.get_sha256(path)==manifest[key].sha256)
	for box in [Rect2i(0,25,12,14),Rect2i(6,23,12,14),Rect2i(13,14,12,14)]:
		var size= sizes[0 if box.position.x==0 else (3 if box.position.x==6 else 5)]
		assert(Rect2i(Vector2i.ZERO,size).encloses(box))
	print("PRACA_OK 8 texturas, 3 encaixes")
	quit()
