extends RefCounted
## Architectural visibility probe: normal/reference/hero-hidden frames are
## compared within the hero's box. This isolates facades, not tree canopies.
## -- --campaign --oclusao --capture-dir=<dir> writes the evidence and rejects
## defects, empty selections, invalid image evidence and failed writes.
const Capture=preload("res://scripts/field_capture.gd")
const Pred=preload("res://scripts/sim/predio_geom.gd")

static func _image(world: Node2D) -> Image:
	await world.get_tree().process_frame
	await world.get_tree().process_frame
	await RenderingServer.frame_post_draw
	return world.get_viewport().get_texture().get_image()

## The explicit injected provider is used only by the headless QA contract
## fixture. Normal game/CI callers use real viewport frames and no provider.
static func _acquire(world: Node2D,provider: Callable) -> Image:
	if provider.is_valid():
		var value=provider.call(world)
		return value if value is Image else null
	return await _image(world)

static func _snapshot(world: Node2D,cam: Camera2D) -> Dictionary:
	var actors: Array=[]
	var pending: Array=[world.actors]
	while not pending.is_empty():
		var node: Node=pending.pop_back()
		pending.append_array(node.get_children())
		if node is CanvasItem:
			actors.append({"node":node,"visible":node.visible,"modulate":node.modulate,"self_modulate":node.self_modulate,"has_occ":node.has_meta("occ_a"),"occ":node.get_meta("occ_a",1.0),"has_room":node.has_meta("room_fade"),"room":node.get_meta("room_fade",1.0)})
	var animals: Array=[]
	for animal in world.fauna:
		if is_instance_valid(animal):
			animals.append({"node":animal,"paused":animal.paused})
	var room_state: Dictionary={}
	for property in world.get_property_list():
		if str(property.name) in ["active_room","door_events","_door_sfx_t"]:
			var value=world.get(property.name)
			room_state[property.name]=value.duplicate(true) if value is Array else value
	return {"minute":world.sim.state.minute,"position":world.hero.position,"visible":world.hero.visible,"z_index":world.hero.z_index,"physics":world.hero.is_physics_processing(),"zoom":cam.zoom,"actors":actors,"animals":animals,"room_state":room_state}

static func _restore(world: Node2D,cam: Camera2D,before: Dictionary) -> void:
	world.hero.position=before.position
	world.hero.z_index=before.z_index
	world.hero.visible=before.visible
	world.hero.set_physics_process(before.physics)
	cam.zoom=before.zoom
	world.sim.state.minute=before.minute
	world._update_room()
	for property in before.room_state:
		world.set(property,before.room_state[property])
	world._update_light()
	world._update_hud()
	cam.force_update_scroll()
	cam.reset_smoothing()
	for saved in before.animals:
		if is_instance_valid(saved.node):
			saved.node.paused=saved.paused
	for saved in before.actors:
		if not is_instance_valid(saved.node):
			continue
		saved.node.visible=saved.visible
		saved.node.modulate=saved.modulate
		saved.node.self_modulate=saved.self_modulate
		for pair in [["occ_a","has_occ","occ"],["room_fade","has_room","room"]]:
			if saved[pair[1]]:
				saved.node.set_meta(pair[0],saved[pair[2]])
			elif saved.node.has_meta(pair[0]):
				saved.node.remove_meta(pair[0])

static func _measure(normal: Image,reference: Image,hidden: Image,rect: Rect2i) -> Dictionary:
	if normal==null or reference==null or hidden==null or normal.is_empty() or reference.is_empty() or hidden.is_empty():
		return {"valid":false,"error":"empty_image"}
	if normal.get_size()!=reference.get_size() or normal.get_size()!=hidden.get_size():
		return {"valid":false,"error":"image_size_mismatch"}
	var area: Rect2i=rect.intersection(Rect2i(Vector2i.ZERO,normal.get_size()))
	if not area.has_area():
		return {"valid":false,"error":"hero_box_outside_viewport"}
	var sum: float=0.0
	var total: int=0
	for yy in range(area.position.y,area.end.y):
		for xx in range(area.position.x,area.end.x):
			var pc: Color=reference.get_pixel(xx,yy)
			var ph: Color=hidden.get_pixel(xx,yy)
			var dch: float=absf(ph.r-pc.r)+absf(ph.g-pc.g)+absf(ph.b-pc.b)
			if dch<=0.06:
				continue
			total+=1
			var pa: Color=normal.get_pixel(xx,yy)
			sum+=minf(1.0,(absf(pa.r-ph.r)+absf(pa.g-ph.g)+absf(pa.b-ph.b))/dch)
	if total==0:
		return {"valid":false,"error":"empty_hero_mask"}
	return {"valid":true,"visibility":sum/float(total),"pixels":total}

static func _write_report(folder: String,result: Dictionary) -> bool:
	var file=FileAccess.open(folder+"/oclusao.json",FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(JSON.stringify(result,"\t")+"\n")
	file.flush()
	var ok: bool=file.get_error()==OK
	file.close()
	return ok

static func run(world: Node2D,folder: String,only: String="",image_provider: Callable=Callable()) -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--oclusao-id="):
			only=a.substr(13)
	if FileAccess.file_exists(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK:
		print("M18_OCLUSAO_INVALID output_directory")
		return false
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	if cam==null:
		print("M18_OCLUSAO_INVALID missing_camera")
		return false
	var before: Dictionary=_snapshot(world,cam)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.hero.set_physics_process(false)
	world.hero.visible=true
	cam.zoom=Vector2(3.0,3.0)
	var predios: Array=[]
	for id in world.rooms:
		predios.append_array(world.rooms[id].closed)
	for n in world.actors.get_children():
		if n!=world.hero and n is CanvasItem and n.visible and not (n in predios):
			n.visible=false
	var report: Array=[]
	var errors: Array[String]=[]
	var bad_total: int=0
	var selected: int=0
	var skipped_collision: int=0
	var fotos: int=0
	for b in world.data["buildings"]:
		if only!="" and str(b.id)!=only:
			continue
		selected+=1
		if not world.rooms.has(b.id):
			errors.append("missing_room:"+str(b.id))
			break
		var poly: PackedVector2Array=world.rooms[b.id].polygon
		if poly.size()<3:
			errors.append("invalid_polygon:"+str(b.id))
			break
		var bb: Rect2=Rect2(poly[0],Vector2.ZERO)
		for p in poly:
			bb=bb.expand(p)
		var pts: Array=[]
		var y: float=bb.position.y-26.0
		while y<=bb.end.y+30.0:
			var x: float=bb.position.x-26.0
			while x<=bb.end.x+26.0:
				var p: Vector2=Vector2(x,y)
				if not Geometry2D.is_point_in_polygon(p,poly):
					var dmin: float=1e9
					for i in range(poly.size()):
						var c: Vector2=Geometry2D.get_closest_point_to_segment(p,poly[i],poly[(i+1)%poly.size()])
						dmin=minf(dmin,c.distance_to(p))
					if dmin<22.0:
						pts.append(p)
				x+=10.0
			y+=10.0
		var bad: int=0
		fotos=0
		for p in pts:
			if world.hero.test_move(Transform2D(0.0,p),Vector2.ZERO):
				skipped_collision+=1
				continue                                  # ponto dentro de colisor: o herói nunca chega aqui
			Capture._place(world,p)
			world._update_oclusao(1.0)
			world._update_oclusao(1.0)
			world.hero.z_index=0
			var a: Image=await _acquire(world,image_provider)
			world.hero.z_index=1000
			var c: Image=await _acquire(world,image_provider)
			world.hero.z_index=0
			world.hero.visible=false
			var h: Image=await _acquire(world,image_provider)
			world.hero.visible=true
			if a==null or a.is_empty():
				errors.append("empty_image:"+str(b.id))
				break
			var vp: Vector2=world.get_viewport().get_visible_rect().size
			var ctr: Vector2=cam.get_screen_center_position()
			var k: float=3.0*float(a.get_height())/vp.y            # pixels de imagem por px de mundo (zoom 3 x escala da janela)
			var isz: Vector2=Vector2(a.get_width(),a.get_height())
			var s: Vector2=(Vector2(p.x-14.0,p.y-46.0)-ctr)*k+isz*0.5
			var e: Vector2=(Vector2(p.x+14.0,p.y+4.0)-ctr)*k+isz*0.5
			var measured: Dictionary=_measure(a,c,h,Rect2i(Vector2i(s),Vector2i(e)-Vector2i(s)))
			if not measured.valid:
				errors.append(str(measured.error)+":"+str(b.id))
				break
			var vis: float=measured.visibility
			var behind: bool=false                      # atrás = alguma fatia da arte ao alcance do corpo (x ± 14) tem o pé mais ao sul que os pés do herói
			for fs in world.rooms[b.id].closed:
				if fs is Sprite2D and absf(fs.position.x-p.x)<=14.0 and fs.position.y>p.y+0.5:
					behind=true
					break
			var defect: bool=vis<0.5
			if defect:
				bad+=1
				if fotos<6:
					fotos+=1
					var rect: Rect2i=Rect2i(maxi(0,int(s.x)-60),maxi(0,int(s.y)-40),mini(a.get_width()-maxi(0,int(s.x)-60),int(e.x-s.x)+120),mini(a.get_height()-maxi(0,int(s.y)-40),int(e.y-s.y)+80))
					var path: String="%s/oclusao_%s_%d_%d.png" % [folder,b.id,int(p.x),int(p.y)]
					if DirAccess.dir_exists_absolute(path) or a.get_region(rect).save_png(path)!=OK:
						errors.append("png_write:"+path.get_file())
			report.append({"id":b.id,"x":snappedf(p.x,0.1),"y":snappedf(p.y,0.1),"visibilidade":snappedf(vis,0.01),"caixa":measured.pixels,"atras":behind,"defeito":defect})
		bad_total+=bad
		print("M18_OCLUSAO ",b.id," pontos=",pts.size()," defeitos=",bad)
		if not errors.is_empty():
			break
	if selected==0:
		errors.append("empty_building_selection")
	if report.is_empty():
		errors.append("no_valid_points")
	_restore(world,cam,before)
	var result: Dictionary={"defeitos":bad_total,"pontos":report,"errors":errors,"selected_buildings":selected,"skipped_collision_points":skipped_collision,"scope":"architectural_facades_only","other_actors_hidden":true,"rendered":not image_provider.is_valid() and not report.is_empty(),"image_provider":"injected_fixture" if image_provider.is_valid() else "viewport","visibility_threshold":0.5,"valid":errors.is_empty() and not report.is_empty(),"passed":errors.is_empty() and not report.is_empty() and bad_total==0}
	if not _write_report(folder,result):
		print("M18_OCLUSAO_INVALID report_write")
		return false
	if not errors.is_empty():
		print("M18_OCLUSAO_INVALID ",JSON.stringify(errors))
		return false
	print("M18_OCLUSAO_TOTAL defeitos=",bad_total)
	return bad_total==0

## Nós do mundo ordenado cujo desenho cobre a caixa do herói e que são desenhados DEPOIS dele (y maior): candidatos à oclusão.
static func _oclusores(world: Node2D,p: Vector2) -> Array:
	var box: Rect2=Rect2(p+Vector2(-14,-46),Vector2(28,50))
	var out: Array=[]
	for n in world.actors.get_children():
		if n==world.hero or not (n is Node2D) or n.position.y<=p.y or not n.is_visible_in_tree():
			continue
		for ch in n.get_children():
			if ch is Sprite2D and ch.texture!=null:
				var sz: Vector2=ch.texture.get_size()*ch.scale.abs()
				var r: Rect2=Rect2(n.position+ch.position,sz)
				if ch.centered:
					r.position-=sz*0.5
				if r.intersects(box):
					var tp: String=ch.texture.resource_path if not ch.texture is AtlasTexture else str(ch.texture.atlas.resource_path)+str(ch.texture.region)
					out.append({"y":snappedf(n.position.y,0.1),"base":snappedf(r.end.y,0.1),"tex":tp.get_file()})
	return out.slice(0,4)

static var CENTROS_VISAO: Array=[]
## Vista geral da propriedade (zoom 1,0, 3 centros) para planejamento e antes/depois: -- --campaign --visaogeral --capture-dir=<dir>
static func visao_geral(world: Node2D,folder: String,prefixo: String="geral") -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.hero.set_physics_process(false)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	cam.zoom=Vector2(1.0,1.0)
	var k: int=0
	for c in (CENTROS_VISAO if CENTROS_VISAO.size()>0 else [Vector2(780,330),Vector2(1180,330),Vector2(1000,560)]):
		Capture._place(world,c)
		for i in range(6):
			await world.get_tree().process_frame
		if not await Capture.save_view(world,"%s/%s_%d.png" % [folder,prefixo,k]):
			return false
		k+=1
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true
