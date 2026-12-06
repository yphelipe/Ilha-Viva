extends SceneTree
## PF41: compositing regression. These fixtures isolate opacity and geometry;
## canopy_scene_tests.gd supplies the real world, texture and physics evidence.
const Fade=preload("res://scripts/sim/oclusao_fade.gd")
var checks: int=0
var failures: Array=[]

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		push_error("PF41_CANOPY_OVERLAP: "+label)

func _initialize() -> void:
	run.call_deferred()

func transmission(rects: Array[Rect2],alphas: PackedFloat64Array,p: Vector2) -> float:
	var value: float=1.0
	for i in range(rects.size()):
		if rects[i].has_point(p): value*=1.0-alphas[i]
	return value

func run() -> void:
	var single: Array[Rect2]=[Rect2(0,0,12,40)]
	check(is_equal_approx(Fade.alfas_sobrepostos(single)[0],0.42),"single occluder keeps original opacity")
	var slices: Array[Rect2]=[Rect2(0,0,4,40),Rect2(4,0,4,40),Rect2(8,0,4,40)]
	var side: PackedFloat64Array=Fade.alfas_sobrepostos(slices)
	check(side.size()==3 and is_equal_approx(side[0],0.42) and is_equal_approx(side[1],0.42) and is_equal_approx(side[2],0.42),"adjacent facade slices do not consume each other's opacity")
	var shapes: Array=[]
	for count in [2,3,4,8]:
		var stacked: Array[Rect2]=[]
		for i in range(count): stacked.append(Rect2(0,0,24,40))
		shapes.append(stacked)
	shapes.append([Rect2(0,0,10,40),Rect2(5,0,10,40),Rect2(10,0,10,40)])
	shapes.append([Rect2(0,0,24,40),Rect2(0,0,12,20),Rect2(12,20,12,20)])
	for index in range(shapes.size()):
		var rects: Array[Rect2]=[]
		rects.assign(shapes[index])
		var alphas: PackedFloat64Array=Fade.alfas_sobrepostos(rects)
		var lowest: float=1.0
		for y in range(40):
			for x in range(24): lowest=minf(lowest,transmission(rects,alphas,Vector2(x+0.5,y+0.5)))
		check(lowest>=0.58-1e-6,"every pixel retains the single-layer transmission in shape "+str(index))
	check(pow(1.0-0.42,2)<0.5 and pow(1.0-0.42,4)<0.12,"legacy independent opacity fails the visibility threshold")
	check(Fade.alfas_sobrepostos([]).is_empty(),"empty occluder list is empty")
	var nodes: Array=[]
	var image: Image=Image.create(40,80,false,Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture: ImageTexture=ImageTexture.create_from_image(image)
	for i in range(3):
		var n: Sprite2D=Sprite2D.new()
		n.texture=texture
		n.centered=false
		n.position=Vector2(90+i*3,230+i*2)
		n.offset=Vector2(-10,-80)
		root.add_child(n)
		nodes.append(n)
	var p: Vector2=Vector2(100,200)
	var active: int=Fade.atualizar(p,nodes,1.0)
	var trans: float=1.0
	for n in nodes: trans*=1.0-n.modulate.a
	check(active==3 and trans>=0.58-1e-6,"real Sprite2D nodes compose three overlapping layers")
	var before: float=nodes[0].modulate.a
	Fade.atualizar(p,nodes+[nodes[0]],1.0)
	check(is_equal_approx(nodes[0].modulate.a,before),"duplicate candidate is not counted twice")
	Fade.definir_fade_sala(nodes[0],0.5)
	Fade.atualizar(p,nodes,1.0)
	check(is_equal_approx(nodes[0].modulate.a,before*0.5),"room fade still multiplies occlusion independently")
	nodes[2].hide()
	Fade.atualizar(p,nodes,1.0)
	check(is_equal_approx(float(nodes[0].get_meta("occ_a")),1.0-sqrt(0.58)),"hidden occluder does not spend opacity")
	Fade.atualizar(Vector2(700,700),nodes,1.0)
	check(is_equal_approx(nodes[0].modulate.a,0.5) and is_equal_approx(nodes[1].modulate.a,1.0),"leaving restores opacity without overriding room fade")
	for n in nodes: n.free()
	# Real frame deltas: coverage may be lower while a new canopy fades in.
	# Check the intended smooth, bounded transition and time to convergence,
	# rather than incorrectly asserting the settled opacity in the first frame.
	for dt in [1.0/60.0,1.0/120.0]:
		var moving: Array=[]
		for i in range(4):
			var n: Sprite2D=Sprite2D.new()
			n.texture=texture
			n.centered=false
			n.position=Vector2(80,230)
			n.offset=Vector2(0,-80)
			root.add_child(n)
			moving.append(n)
		for count in [1,2,3,4,3,2,1,0]:
			for i in range(moving.size()): moving[i].visible=i<count
			var target: float=1.0-pow(0.58,1.0/float(count)) if count>0 else 1.0
			var smooth: bool=true
			var bound: int=int(ceil(1.0/Fade.VELOCIDADE/dt))+1
			for frame in range(bound):
				var before_values: Array=[]
				for n in moving: before_values.append(float(n.get_meta("occ_a",1.0)))
				Fade.atualizar(p,moving,dt)
				for i in range(moving.size()):
					var wanted: float=target if i<count else 1.0
					var after: float=float(moving[i].get_meta("occ_a",1.0))
					smooth=smooth and absf(after-wanted)<=absf(float(before_values[i])-wanted)+1e-6 and absf(after-float(before_values[i]))<=Fade.VELOCIDADE*dt+1e-6
			var settled: bool=true
			var through: float=1.0
			for i in range(moving.size()):
				settled=settled and absf(moving[i].modulate.a-(target if i<count else 1.0))<1e-5
				if i<count: through*=1.0-moving[i].modulate.a
			check(smooth and settled and through>=0.58-1e-5,"bounded fade converges at dt="+str(dt)+" with "+str(count)+" layers")
		for n in moving: n.free()
	# Fixed absolute deadbands used to miss small target changes in dense stacks.
	for pair in [[11,12],[30,31]]:
		var dense: Array=[]
		for i in range(int(pair[1])):
			var n: Sprite2D=Sprite2D.new()
			n.texture=texture
			n.centered=false
			n.position=Vector2(80,230)
			n.offset=Vector2(0,-80)
			n.visible=i<int(pair[0])
			root.add_child(n)
			dense.append(n)
		Fade.atualizar(p,dense,1.0)
		dense[dense.size()-1].show()
		Fade.atualizar(p,dense,1.0)
		var through: float=1.0
		for n in dense: through*=1.0-n.modulate.a
		check(through>=0.58-1e-5,"small alpha target changes converge from "+str(pair[0])+" to "+str(pair[1])+" layers")
		for n in dense: n.free()
	print("PF41_CANOPY_OVERLAP ",JSON.stringify({"checks":checks,"failures":failures}))
	if failures.is_empty(): print("PF41_CANOPY_OVERLAP_OK")
	quit(0 if failures.is_empty() else 1)
