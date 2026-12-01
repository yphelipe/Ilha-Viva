extends SceneTree
## M04 flicker evidence: same chase scenario for the frozen M03 animal script and
## the M04 one. Counts pose (clip) switches shorter than 0.22 s, horizontal flips
## and texture swaps, frame by frame, from the textures actually displayed.
class StubWorld extends Node:
	var inds={}
	func fauna_individual(id): return inds.get(id)
	func time_scale(): return 1.0
	func game_hour(): return 22.0
	func animal_moved(_i,_p): pass
	func food_here(_i): return 0.0
	func animal_feed(_i,_m): return 0.0
	func fox_attempt(_i,_p): return false
	func fox_eat(_i,_m): return 0.0
	func carcass_near(_p,_r): return Vector2.INF

func run_case(script_path: String,seed_offset: int,scenario: String) -> Dictionary:
	var field=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	var root=Node2D.new()
	get_root().add_child(root)
	var stub=StubWorld.new()
	root.add_child(stub)
	# Obstacles like the farm: a few boxes the chase must route around.
	var boxes=[Vector2(260,200),Vector2(330,260),Vector2(200,300)]
	if scenario=="wander":
		for i in range(40):
			boxes.append(Vector2(120+(i%8)*45,140+(i/8)*45))
	for c in boxes:
		var body=StaticBody2D.new()
		body.position=c
		var sh=CollisionShape2D.new()
		var rect=RectangleShape2D.new()
		rect.size=Vector2(24,10)
		sh.shape=rect
		body.add_child(sh)
		root.add_child(body)
	var script=load(script_path)
	var animals=[]
	var specs=[["fox",Vector2(400,240)],["rabbit",Vector2(300,250)],["rabbit",Vector2(250,230)]]
	if scenario=="wander":
		specs=[["fox",Vector2(290,250)]]
	elif scenario=="threshold":
		specs=[["fox",Vector2(360,250)],["rabbit",Vector2(300,250)]]
	for i in range(specs.size()):
		var a=CharacterBody2D.new()
		a.set_script(script)
		a.set("kind",specs[i][0])
		a.set("animal_id",i+seed_offset)
		var clips: Dictionary=field.animal_clips[specs[i][0]].duplicate(true)
		if script_path.contains("legacy") and clips.has("sleep"):
			# M03 importer data: the fox "idle" was the lying rest[0] pose.
			clips["idle"]=clips["sleep"]
		a.set("clips",clips)
		a.position=specs[i][1]
		if "eco_id" in a:
			a.set("eco_id",i)
			a.set("world",stub)
			stub.inds[i]={"hunger":0.9 if i==0 else 0.3,"away":false,"fedToday":0.0}
		root.add_child(a)
		animals.append(a)
	for a in animals:
		a.set("peers",animals)
	var fox=animals[0]
	if scenario=="threshold":
		animals[1].set("paused",true)
	# Reverse map displayed texture -> clip.
	var tex_clip={}
	var tex_h={}
	for clip in fox.cache:
		for t in fox.cache[clip]:
			tex_clip[t]=clip
			tex_h[t]=t.get_image().get_used_rect().size.y
	var silhouette=0
	var last_clip=""
	var dwell=0.0
	var short=0
	var switches=0
	var flips=0
	var swaps=0
	var last_flip=fox.sprite.flip_h
	var last_tex=fox.sprite.texture
	var dt=1.0/60.0
	var history: Array=[]
	var pingpong=0
	var seq: Array=[]
	for f in range(1230):
		await physics_frame
		if f<30:
			last_clip=tex_clip.get(fox.sprite.texture,"?")
			last_flip=fox.sprite.flip_h
			last_tex=fox.sprite.texture
			continue
		var clip=tex_clip.get(fox.sprite.texture,"?")
		if clip!=last_clip:
			history.append([clip,f*dt])
			seq.append(clip)
			if history.size()>=3 and history[-1][0]==history[-3][0] and history[-1][1]-history[-3][1]<0.3:
				pingpong+=1
		dwell+=dt
		if clip!=last_clip:
			if last_clip!="" and dwell<0.22:
				short+=1
			if last_clip!="":
				switches+=1
			last_clip=clip
			dwell=0.0
		if fox.sprite.flip_h!=last_flip:
			flips+=1
			last_flip=fox.sprite.flip_h
		if fox.sprite.texture!=last_tex:
			if absi(int(tex_h.get(fox.sprite.texture,0))-int(tex_h.get(last_tex,0)))>=3:
				silhouette+=1
			swaps+=1
			last_tex=fox.sprite.texture
	print(scenario," ",script_path.get_file()," fox pos ",fox.position," state ",fox.state)
	root.queue_free()
	if script_path.ends_with("animal.gd") and not script_path.contains("legacy"):
		print("  seq m04 ",scenario," ",seq.slice(0,12))
	return {"silhouette_jumps_ge_3px":silhouette,"pingpong_lt_0_3s":pingpong,"clip_switches":switches,"short_switches_lt_0_22s":short,"flips":flips,"texture_swaps":swaps,"seconds":20}

func _init() -> void:
	await process_frame
	var out={}
	var bad=0
	for sc in ["chase","wander","threshold"]:
		var old=await run_case("res://scripts/tests/legacy_animal_m03.gd",0,sc)
		var new=await run_case("res://scripts/animal.gd",0,sc)
		out[sc]={"m03":old,"m04":new}
		bad+=new.short_switches_lt_0_22s
	print("M04_FLICKER ",JSON.stringify(out))
	quit(0 if bad==0 else 1)
