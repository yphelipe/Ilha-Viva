extends SceneTree
const Layout=preload("res://scripts/sim/layout.gd")
const Quintais=preload("res://scripts/world/quintais.gd")
func _initialize():
	var lay=Layout.carregar()
	var q=Quintais.new()
	var count=0
	assert(q.VAOS.size()==5)
	for id in q.VAOS:
		var vao:Rect2i=q.VAOS[id]
		for x in range(vao.position.x,vao.end.x):
			var c=Vector2i(x,vao.position.y)
			assert(not lay.bloqueada(c),str(id,c))
			count+=1
	for x in [60,61,62]:
		assert(lay.bloqueada(Vector2i(x,15)) == (x!=61))
	assert(count==17)
	print("QUINTAIS_OK 17 células livres em 5 acessos")
	quit()
