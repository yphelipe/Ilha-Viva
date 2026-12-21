extends SceneTree

func _initialize():
    var manifest = JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
    var ruler = JSON.parse_string(FileAccess.get_file_as_string("res://data/regua_escala.json")).classes
    var names = "aloes arco_poco espigas orquideas liquens capim raizes conchas chama_mare oficio_teo oficio_bento oficio_lucia broa viveiro_vidro".split(" ")
    for name in names:
        var key = "sprites/r21_" + name
        var path = "res://art/" + key + ".png"
        var art = load(path).get_image()
        var size = manifest[key]
        assert(art.get_size() == Vector2i(size.w,size.h))
        assert(FileAccess.get_sha256(path) == size.sha256)
        var rect = art.get_used_rect()
        var limits = ruler["r21_"+name]
        assert(rect.size == Vector2i(limits.w[0],limits.h[0]))
        if name != "viveiro_vidro":
            assert(art.detect_alpha() == Image.ALPHA_BIT)
        if name == "chama_mare":
            var frames = []
            for i in 4:
                var frame = art.get_region(Rect2i(i*16,0,16,16))
                assert(frame.get_used_rect().has_area())
                assert(not frames.has(frame.get_data()))
                frames.append(frame.get_data())
    print("LOTE_OK ",names.size()," texturas, quatro quadros distintos")
    quit()
