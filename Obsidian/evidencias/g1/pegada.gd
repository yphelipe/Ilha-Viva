extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
func _init():
	call_deferred("rodar")
func rodar():
	var s=F.new()
	s.day=7
	s.minute=600
	s.clima="sol"
	var w=W.new()
	root.add_child(w)
	w.iniciar(s)
	var chao:Image=w._compoe_grama(s.lay).get_image()
	var ctx=HashingContext.new()
	assert(ctx.start(HashingContext.HASH_SHA256)==OK)
	for area in [Rect2i(0,0,chao.get_width(),51*16),Rect2i(0,51*16,97*16,chao.get_height()-51*16),Rect2i(97*16,69*16,31*16,3*16),Rect2i(124*16,51*16,4*16,18*16)]:
		assert(ctx.update(chao.get_region(area).get_data())==OK)
	print("EXTERIOR ",ctx.finish().hex_encode())
	for avatar in ["feminino","masculino"]:
		s.avatar=avatar
		var dados=PackedByteArray()
		var livres=0
		for y in range(51*16,69*16):
			for x in range(97*16,124*16):
				var ok=int(s._pe_livre(Vector2(x,y),[]))
				livres+=ok
				dados.append(ok)
		assert(ctx.start(HashingContext.HASH_SHA256)==OK and ctx.update(dados)==OK)
		print("PE ",avatar," ",livres,"/",dados.size()," ",ctx.finish().hex_encode())
	w.queue_free()
	await process_frame
	quit()
