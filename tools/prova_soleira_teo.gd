extends SceneTree
func _initialize():
	var fonte:Texture2D=load("res://art/sprites/fachada_casa_teo_p21.png")
	var antes:=fonte.get_image()
	var depois:=preload("res://scripts/world/quadra_vila.gd").fachada_terrea(antes)
	assert(depois.get_size()==antes.get_size())
	assert(depois.get_region(Rect2i(29,63,15,26)).get_data()==antes.get_region(Rect2i(29,45,15,26)).get_data())
	for x in range(6,102):
		assert(depois.get_pixel(x,92).a>0.5)
	if OS.has_environment("TEO_PNG"):
		depois.save_png(OS.get_environment("TEO_PNG"))
	print("SOLEIRA_TEO_OK")
	quit()
