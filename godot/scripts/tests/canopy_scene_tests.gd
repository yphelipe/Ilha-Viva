extends SceneTree
## PF41: full loaded campaign, real assets and colliders. Only the hero/camera
## are staged; other actors stay visible. Each point has a swept free approach.
## -- --campaign --capture-dir=<dir> [--canopy-legacy]
## Headless reports texture-alpha transmission, never fabricated screenshots.
const Fade=preload("res://scripts/sim/oclusao_fade.gd")
const Capture=preload("res://scripts/field_capture.gd")
const Visibility=preload("res://scripts/qa_oclusao.gd")
const CASES=[Vector2(2353,1220),Vector2(1968,1173),Vector2(2818,1278)]

class CanopyVale extends "res://scripts/vale.gd":
	func _capture(folder: String) -> void:
		await get_tree().run_canopies(self,folder)

var images_by_texture: Dictionary={}
var stats: Dictionary={"rendered":false,"checks":0,"failures":[],"images":[],"cases":[],"negative":false,"scope":"full_world_canopies_with_staged_hero","other_actors_hidden":false,"visibility_threshold":0.5,"wind_speed_frozen":true,"particle_speed_frozen":true,"initial_penetration_checked":true}

func _initialize() -> void:
	stats.rendered=DisplayServer.get_name()!="headless"
	stats.negative="--canopy-legacy" in OS.get_cmdline_user_args()
	stats.engine=Engine.get_version_info().string
	var world: CanopyVale=CanopyVale.new()
	world.name="Vale"
	world.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST # same setting as scenes/vale.tscn
	root.add_child.call_deferred(world)

func check(ok: bool,label: String) -> bool:
	stats.checks+=1
	if not ok:
		stats.failures.append(label)
		push_error("PF41_CANOPY_SCENE: "+label)
	return ok

func texture_alpha(sp: Sprite2D,p: Vector2) -> float:
	var key: int=sp.texture.get_instance_id()
	if not images_by_texture.has(key): images_by_texture[key]=sp.texture.get_image()
	var im: Image=images_by_texture[key]
	if im==null or im.is_empty(): return -1.0
	var r: Rect2=sp.get_rect()
	var uv: Vector2=(sp.to_local(p)-r.position)/r.size
	if uv.x<0 or uv.y<0 or uv.x>=1 or uv.y>=1: return 0.0
	if sp.flip_h: uv.x=1.0-uv.x
	if sp.flip_v: uv.y=1.0-uv.y
	var xy: Vector2i=Vector2i(uv*Vector2(im.get_size()))
	xy.x=clampi(xy.x,0,im.get_width()-1)
	xy.y=clampi(xy.y,0,im.get_height()-1)
	return im.get_pixelv(xy).a

func tree_candidates(world: Node2D,p: Vector2) -> Array:
	var candidates: Array=[]
	for tree in world.trees:
		var n: Node2D=tree.node
		if n.is_visible_in_tree() and Fade.deve_esmaecer(p,n.global_position.y,Fade.rect_do_sprite(n.get_child(0))): candidates.append(n)
	return candidates

func alpha_measure(world: Node2D,candidates: Array) -> Dictionary:
	var total: float=0.0
	var pixels: int=0
	var max_layers: int=0
	var lowest: float=1.0
	var valid: bool=true
	for y in range(-36,0):
		for x in range(-12,12):
			var p: Vector2=world.hero.position+Vector2(x+0.5,y+0.5)
			var hero_alpha: float=texture_alpha(world.hero.sprite,p)
			if hero_alpha<0.0: valid=false
			if hero_alpha<=0.2: continue
			var transmission: float=1.0
			var opaque_layers: int=0
			for n in candidates:
				var a: float=texture_alpha(n.get_child(0),p)
				if a<0.0: valid=false
				transmission*=1.0-a*n.modulate.a
				if a>0.8: opaque_layers+=1
			lowest=minf(lowest,transmission)
			total+=transmission
			pixels+=1
			max_layers=maxi(max_layers,opaque_layers)
	return {"valid":valid and pixels>0,"hero_pixels":pixels,"mean_transmission":total/float(maxi(pixels,1)),"min_transmission":lowest,"max_opaque_layers":max_layers,"rendered":false}

func legacy_apply(world: Node2D) -> void:
	# Steady-state result of PF40 c8a4e2fa, intentionally isolated to QA.
	for n in world.oclusao_cands:
		if not is_instance_valid(n): continue
		var sp: Sprite2D=n as Sprite2D
		if sp==null and n.get_child_count()>0 and n.get_child(0) is Sprite2D: sp=n.get_child(0)
		var target: float=1.0
		if sp!=null and n.visible and absf(n.global_position.x-world.hero.position.x)<260.0 and absf(n.global_position.y-world.hero.position.y)<260.0:
			if Fade.deve_esmaecer(world.hero.position,n.global_position.y,Fade.rect_do_sprite(sp)): target=0.42
		n.set_meta("occ_a",target)
		Fade.compor(n)

func measure_rendered(world: Node2D,folder: String,name: String) -> Dictionary:
	world.hero.visible=true
	world.hero.z_index=0
	var normal: Image=await Visibility._image(world)
	world.hero.z_index=1000
	var reference: Image=await Visibility._image(world)
	world.hero.z_index=0
	world.hero.visible=false
	var hidden: Image=await Visibility._image(world)
	world.hero.visible=true
	if normal==null or normal.is_empty(): return {"valid":false,"error":"empty_viewport"}
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var vp: Vector2=world.get_viewport().get_visible_rect().size
	var scale: Vector2=Vector2(normal.get_size())/vp*cam.zoom
	var center: Vector2=cam.get_screen_center_position()
	var start: Vector2=(world.hero.position+Vector2(-14,-46)-center)*scale+Vector2(normal.get_size())*0.5
	var end: Vector2=(world.hero.position+Vector2(14,4)-center)*scale+Vector2(normal.get_size())*0.5
	var result: Dictionary=Visibility._measure(normal,reference,hidden,Rect2i(Vector2i(start),Vector2i(end-start)))
	for pair in [["normal",normal],["reference",reference],["hidden",hidden]]:
		var filename: String=name+"_"+pair[0]+".png"
		if check(pair[1]!=null and not pair[1].is_empty() and pair[1].save_png(folder+"/"+filename)==OK,"saved viewport "+filename): stats.images.append(filename)
	return result

func run_canopies(world: Node2D,folder: String) -> void:
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		push_error("PF41_CANOPY_SCENE: cannot create evidence folder")
		quit(23)
		return
	await process_frame
	var pending: Array=[world]
	while not pending.is_empty():
		var node: Node=pending.pop_back()
		pending.append_array(node.get_children())
		node.set_process(false)
		node.set_physics_process(false)
		if node is CPUParticles2D or node is GPUParticles2D: node.speed_scale=0.0
	for material in world.wind_mats: material.set_shader_parameter("speed",0.0)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.get_viewport().get_camera_2d().zoom=Vector2(2,2)
	world.hero.visible=true
	await physics_frame
	stats.tree_count=world.trees.size()
	stats.viewport_size=world.get_viewport().get_visible_rect().size
	stats.camera_zoom=2.0
	for index in range(CASES.size()):
		var point: Vector2=CASES[index]
		var approach: Vector2=point+Vector2(-24,0)
		var label: String="point_"+str(index+1)
		check(not world.hero.test_move(Transform2D(0.0,point),Vector2.ZERO,null,0.08,true),label+": destination is outside colliders")
		check(not world.hero.test_move(Transform2D(0.0,approach),Vector2.ZERO,null,0.08,true) and not world.hero.test_move(Transform2D(0.0,approach),point-approach,null,0.08,true),label+": 24 px approach is traversable")
		Capture._place(world,point)
		world._update_oclusao(1.0)
		var candidates: Array=tree_candidates(world,point)
		check(candidates.size()>=2,label+": multiple existing tree canopies overlap")
		var trees: Array=[]
		for n in candidates:
			var blocked: bool=world.hero.test_move(Transform2D(0.0,n.position+Vector2(0,-2)),Vector2.ZERO,null,0.08,true)
			check(blocked,label+": physical trunk stays solid at "+str(n.position))
			trees.append({"position":[n.position.x,n.position.y],"trunk_blocked":blocked,"texture":n.get_child(0).texture.resource_path,"draw_rect":str(Fade.rect_do_sprite(n.get_child(0)))})
		legacy_apply(world)
		var baseline: Dictionary=alpha_measure(world,candidates)
		check(baseline.valid and baseline.max_opaque_layers>=2 and baseline.mean_transmission<0.5,label+": original opacity reproduces lost visibility on actual asset pixels")
		var baseline_render: Dictionary={"rendered":false}
		if stats.rendered:
			baseline_render=await measure_rendered(world,folder,label+"_before")
			check(bool(baseline_render.get("valid",false)) and float(baseline_render.get("visibility",1.0))<0.5,label+": viewport reproduces legacy occlusion")
		world._update_oclusao(1.0)
		if stats.negative: legacy_apply(world)
		var corrected: Dictionary=alpha_measure(world,candidates)
		check(corrected.valid and corrected.min_transmission>=0.58-1e-5 and corrected.mean_transmission>=0.58-1e-5,label+": composed opacity preserves single-layer contrast")
		var corrected_render: Dictionary={"rendered":false}
		if stats.rendered:
			corrected_render=await measure_rendered(world,folder,label+"_after")
			check(bool(corrected_render.get("valid",false)) and float(corrected_render.get("visibility",0.0))>=0.5,label+": full-scene viewport clears unchanged visibility threshold")
		check(world.hero.z_index==0 and world.hero.visible,label+": normal depth and hero visibility restored after reference acquisition")
		stats.cases.append({"name":label,"position":[point.x,point.y],"approach":[approach.x,approach.y],"trees":trees,"baseline_alpha":baseline,"corrected_alpha":corrected,"baseline_viewport":baseline_render,"corrected_viewport":corrected_render})
	stats.passed=stats.failures.is_empty()
	var file=FileAccess.open(folder+"/pf41_canopy_scene.json",FileAccess.WRITE)
	if file==null:
		push_error("PF41_CANOPY_SCENE: report write failed")
		quit(23)
		return
	file.store_string(JSON.stringify(stats,"\t")+"\n")
	file.flush()
	var written: bool=file.get_error()==OK
	file.close()
	print("PF41_CANOPY_SCENE ",JSON.stringify({"rendered":stats.rendered,"checks":stats.checks,"failures":stats.failures,"images":stats.images,"negative":stats.negative}))
	if written and stats.passed: print("PF41_CANOPY_SCENE_OK")
	quit(0 if written and stats.passed else 23)
