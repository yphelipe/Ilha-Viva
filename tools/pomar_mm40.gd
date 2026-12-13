extends SceneTree
## Verifica o caminho do corpo e a transparência das copas com a câmera livre.
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
var s := F.new()
var w := World.new()

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	root.add_child(w)
	s.day = 68
	s.minute = 675
	w.iniciar(s)
	var variantes := {}
	var sem := World.Art.tex("sprites/arvore_fruta_f2").get_image()
	for pm in w._pomares:
		var imagem: Image = pm.f1.get_image()
		assert(pm.sp.texture == pm.f1 and imagem.get_size() == sem.get_size())
		assert(pm.f2 == World.Art.tex("sprites/arvore_fruta_f2"))
		for y in imagem.get_height():
			for x in imagem.get_width():
				var pixel := imagem.get_pixel(x,y)
				var base := sem.get_pixel(x,y)
				assert(pixel.a == base.a and (y < 34 or pixel.a == 0.0 or pixel == base))
		variantes[imagem.get_data().hex_encode()] = true
	assert(variantes.size() == 6)
	var total := 0
	var livres := 0
	var ocultas := 0
	for o in s.lay.objects:
		if o.tipo!="pomar":
			continue
		var c := Vector2i(o.x,o.y)
		var sp: Sprite2D = w.objetos_nodes[o.id].get_child(-1)
		assert(not sp.flip_h)
		total += 1
		for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
			var pe := F._centro(c+d)
			if not s._pe_livre(pe):
				assert(o.id=="pomar0" and d==Vector2i.LEFT and s.lay.objeto_em(c+d)=="galinheiro")
				print(o.id," lado ocupado ",c+d," ",s.lay.objeto_em(c+d))
				continue
			s.pos = pe
			for i in 4:
				s.mover(Vector2(-d),1.0/64,64.0)
				w.atualizar(0.05)
				assert(s._pe_livre(s.pos) and s.celula()!=c and w.jogador.visible)
			livres += 1
			if d==Vector2i.UP:
				assert(sp.self_modulate.a<0.5)
				ocultas += 1
			if d==Vector2i.DOWN:
				assert(sp.self_modulate.a==1.0)
	print("POMAR árvores=",total," lados livres=",livres," atenuadas por trás=",ocultas)
	assert(total==12 and livres==47 and ocultas==12)
	for pm in w._pomares:
		s.flores_colhidas[pm.id] = s.day
	w.atualizar(0.0)
	for pm in w._pomares:
		assert(pm.sp.texture == pm.f2)
	s.day += s.prazo_pomar()
	w.atualizar(0.0)
	for pm in w._pomares:
		assert(pm.sp.texture == pm.f1)
	print("POMAR_SAFRA_OK ",variantes.size())
	w.queue_free()
	await process_frame
	quit()
