extends Node2D
## M08 resident visual node. Position/activity come from the pure model (sim/moradores.gd); this node only draws: it reuses the animated protagonist bodies
## with the resident's own appearance profile and hat (TEMPORARY ART, labelled as such). It smooths toward the model position and animates by travelled distance.
const Mor=preload("res://scripts/sim/moradores.gd")
const PlayerScript=preload("res://scripts/player.gd")
const WorldTime=preload("res://scripts/sim/world_time.gd")
var vale
var rid: String=""
var data: Dictionary={}
var body: Dictionary={}
var frames: Dictionary={}
var sprite: Sprite2D
var hat_sprite: Sprite2D
var name_label: Label
var dir: String="down"
var phase: float=0.0
var moving: bool=false
var hat: Dictionary={}
var cur_frame_id: String=""
var visual_pos: Vector2=Vector2.ZERO
var stop_timer: float=0.0
var pending_minutes: float=0.0
var motion_queue: Array[Vector2]=[]
var motion_recorded: bool=false
const HAT_DIR={"down":"south","up":"north","left":"west","right":"east"}

var own_art: bool=false
var work_t: float=0.0
static var _own_cache: Dictionary={}

## Resident bodies generated for the residents themselves (design: data/moradores_corpos.json); empty when the file is absent.
static func _own_bodies() -> Dictionary:
	if _own_cache.is_empty():
		var p="res://data/moradores_corpos.json"
		if FileAccess.file_exists(p):
			var d=JSON.parse_string(FileAccess.get_file_as_string(p))
			if d is Dictionary:
				_own_cache=d.get("bodies",{})
	return _own_cache

func setup(v,id: String) -> void:
	vale=v
	rid=id
	data=Mor.defs().moradores[id]
	name=id
	var prof: Dictionary=vale.Appearance.from_preset(str(data.preset),str(data.conjunto))
	prof.hat_id=str(data.chapeu)
	prof.hair_palette_id=str(data.cabelo_paleta)
	prof.hair_id="cabelo_base"
	var key: String=str(data.corpo)
	var own: Dictionary=_own_bodies().get(id,{})
	if not own.is_empty():
		# M09.2: own PixelLab body (hat/hair/clothes are drawn in), no recolour and no temporary label
		own_art=true
		body=own
		for fid in body.images:
			frames[fid]=vale._texture_res("res://data/"+body.images[fid])
		hat={}
	else:
		body=vale._hero_anim().bodies[key]
		var tint: Dictionary=vale.tint_frames_for_body(prof,key)
		for fid in body.images:
			frames[fid]=tint[fid] if tint.has(fid) else vale._texture_res("res://data/"+body.images[fid])
		hat=vale.hat_pack_for_body(prof,key)
	sprite=Sprite2D.new()
	sprite.centered=false
	add_child(sprite)
	hat_sprite=Sprite2D.new()
	hat_sprite.centered=false
	hat_sprite.visible=false
	add_child(hat_sprite)
	name_label=Label.new()
	name_label.text=str(data.nome) if own_art else "%s\n[arte temporária]" % str(data.nome)
	name_label.add_theme_font_size_override("font_size",8)
	name_label.add_theme_color_override("font_color",Color(1,0.95,0.7))
	name_label.add_theme_color_override("font_outline_color",Color(0,0,0))
	name_label.add_theme_constant_override("outline_size",3)
	name_label.position=Vector2(-30,-62)
	name_label.visible=false
	add_child(name_label)
	var r: Dictionary=Mor.ensure(vale.sim.state).res[id]
	visual_pos=r.pos
	position=r.pos.round()
	_frame("idle",0)

func _frame(act: String,idx: int) -> void:
	if not body.atlas.has(act) or not body.atlas[act].has(dir):
		act="idle"
		if not body.atlas.idle.has(dir):
			dir="down"
	var seq: Array=body.atlas[act][dir]
	var f: Dictionary=seq[posmod(idx,seq.size())]
	if not frames.has(f.id):
		return
	sprite.texture=frames[f.id]
	cur_frame_id=str(f.id)
	var sc: float=float(f.get("s",1.0))
	sprite.scale=Vector2(-sc if f.mirror else sc,sc)
	sprite.offset=Vector2(-(f.w-f.ax if f.mirror else f.ax),-f.ay)
	hat_sprite.visible=false
	if not hat.is_empty():
		var vk: String=str(HAT_DIR.get(dir,"south"))
		if hat.tex.has(vk) and hat.pos.has(cur_frame_id):
			hat_sprite.texture=hat.tex[vk]
			hat_sprite.position=hat.pos[cur_frame_id]
			hat_sprite.visible=true

## M18 P0b: quem trabalha/mora numa sala do povoado, chegando à porta (nó do grafo), entra e fica na estação: balcão, forja, maca (trabalho) ou perto da cama (casa).
## O modelo continua na porta (grafo/serviços inalterados); só o desenho entra na sala, e só aparece com o herói dentro (a fachada cobre a sala por fora).
func _alvo_visual(r: Dictionary) -> Vector2:
	var sala: Dictionary=vale.sala_do_morador(rid)
	if sala.is_empty() or r.has("servico") or not r.path.is_empty():
		return r.pos
	var no: Vector2=Mor.node_pos(str(data.trabalho))
	if r.pos.distance_to(no)>4.0:
		return r.pos
	var est: Dictionary=sala.estacoes
	var act: String=str(r.act)
	var k: String="trabalho" if act in ["ir_trabalhar","trabalhar","almoco"] else ("casa" if act in ["em_casa","abrigar"] else "")
	if k=="" or not est.has(k):
		return r.pos
	return Vector2(float(est[k][0]),float(est[k][1]))

func _process(delta: float) -> void:
	if vale==null or vale.sim==null:
		return
	if vale.has_method("resident_is_talking") and vale.resident_is_talking(rid):
		return
	var minutes: float=vale.world_minutes(delta) if vale.has_method("world_minutes") else WorldTime.minutes(delta,vale.time_scale() if vale.has_method("time_scale") else 1.0)
	if minutes<=0.0:
		return
	pending_minutes+=minutes
	var steps: int=int(floor((pending_minutes+1e-9)/WorldTime.STEP_MINUTES))
	pending_minutes=maxf(0.0,pending_minutes-steps*WorldTime.STEP_MINUTES)
	for i in range(steps):
		_step_world(WorldTime.STEP_MINUTES,i==steps-1)

## PF41: keep the model's travelled corners, including the doorway between an
## indoor station and the street. A fixed walking budget replaces exponential
## chasing of the endpoint, which cut walls and produced fast starts/stops.
func record_motion(points: PackedVector2Array,_minutes: float) -> void:
	motion_recorded=true
	var r: Dictionary=Mor.ensure(vale.sim.state).res[rid]
	var length: float=0.0
	for i in range(1,points.size()):
		length+=points[i-1].distance_to(points[i])
	if length>0.001:
		for p in points:
			_append_motion(p)
	_append_motion(_alvo_visual(r))

func _append_motion(point: Vector2) -> void:
	var end: Vector2=visual_pos if motion_queue.is_empty() else motion_queue[-1]
	if end.distance_to(point)<=0.001:
		return
	var sala: Dictionary=vale.sala_do_morador(rid)
	if not sala.is_empty() and sala.has("wake"):
		var floor_polygon: PackedVector2Array=PackedVector2Array()
		for p in sala.floor:
			floor_polygon.append(Vector2(float(p[0]),float(p[1])))
		if Geometry2D.is_point_in_polygon(end,floor_polygon)!=Geometry2D.is_point_in_polygon(point,floor_polygon):
			# Use the room's canonical inner doorway point before turning toward
			# a station. A diagonal door/bed shortcut clips the front jamb.
			var wake: Vector2=Vector2(float(sala.wake[0]),float(sala.wake[1]))
			if end.distance_to(wake)>0.001:
				motion_queue.append(wake)
				end=wake
	if end.distance_to(point)>0.001:
		motion_queue.append(point)

func _move_presentation(minutes: float,r: Dictionary) -> void:
	var budget: float=float(Mor.defs().velocidade_px_min)*minutes
	if not motion_recorded:
		visual_pos=visual_pos.move_toward(_alvo_visual(r),budget)
		return
	while budget>0.0 and not motion_queue.is_empty():
		var target: Vector2=motion_queue[0]
		var distance: float=visual_pos.distance_to(target)
		if distance<=budget:
			visual_pos=target
			budget-=distance
			motion_queue.pop_front()
		else:
			visual_pos=visual_pos.move_toward(target,budget)
			budget=0.0

func _step_world(delta: float,draw_frame: bool=true) -> void:
	var r: Dictionary=Mor.ensure(vale.sim.state).res[rid]
	visible=bool(r.on_map) or (motion_recorded and not motion_queue.is_empty())
	if not visible:
		visual_pos=_alvo_visual(r)
		position=visual_pos.round()
		return
	var before: Vector2=visual_pos
	_move_presentation(delta,r)
	position=visual_pos.round()
	var travel: float=before.distance_to(visual_pos)
	moving=travel>0.001
	if travel>0.05:
		stop_timer=0.0
		var d: Vector2=visual_pos-before
		if absf(d.x)>absf(d.y)*1.15:
			dir="right" if d.x>0 else "left"
		elif absf(d.y)>absf(d.x)*1.15:
			dir="down" if d.y>0 else "up"
		var seq: Array=body.atlas["walk"][dir]
		var cyc: float=float(seq[0].get("cyc",24.0))
		phase=fposmod(phase+travel/cyc,1.0)
		if draw_frame:
			_frame("walk",PlayerScript.frame_at(seq,phase))
	else:
		stop_timer+=delta
		if stop_timer>0.12:
			phase=0.0
			# trade clip (M13): working (at the workplace, no travel) or serving a real commission/consultation
			var working: bool=str(r.act)=="trabalhar" or r.has("servico")
			if working and body.atlas.has("work") and not body.atlas.work.is_empty():
				# the trade clip exists for some directions only (Tobias/Clara right-left, Helena down): face the one that exists
				if not body.atlas.work.has(dir):
					dir=str(body.atlas.work.keys()[0])
				work_t+=delta
				if draw_frame:
					_frame("work",int(fposmod(work_t/1.1,1.0)*float(body.atlas.work[dir].size())))
			else:
				work_t=0.0
				if draw_frame:
					_frame("idle",0)
	var near: bool=vale.hero!=null and vale.hero.position.distance_to(position)<75.0
	name_label.visible=near

## Cutscene control: animate a resident that the cutscene moves (walk cycle by travelled distance) or face a direction.
func drive(travel: float,ndir: String) -> void:
	motion_queue.clear()
	motion_recorded=false
	dir=ndir
	var r: Dictionary=Mor.ensure(vale.sim.state).res[rid]
	visual_pos=r.pos
	position=r.pos.round()
	visible=true
	if travel>0.01:
		var seq: Array=body.atlas["walk"][dir]
		phase=fposmod(phase+travel/float(seq[0].get("cyc",24.0)),1.0)
		_frame("walk",PlayerScript.frame_at(seq,phase))
	else:
		_frame("idle",0)

func snap(restore_runtime: bool=false) -> void:
	pending_minutes=0.0
	motion_queue.clear()
	motion_recorded=false
	var r: Dictionary=Mor.ensure(vale.sim.state).res[rid]
	visual_pos=_alvo_visual(r) if restore_runtime else r.pos
	position=visual_pos.round()
	visible=r.on_map
	if not restore_runtime:
		return
	# A save has model position/activity, not the previous session's animation.
	phase=0.0
	work_t=0.0
	stop_timer=0.0
	dir="down"
	moving=not r.path.is_empty()
	if moving:
		for waypoint in r.path:
			var toward: Vector2=waypoint-r.pos
			if toward.length_squared()<0.01:
				continue
			if absf(toward.x)>absf(toward.y)*1.15:
				dir="right" if toward.x>0.0 else "left"
			elif absf(toward.y)>absf(toward.x)*1.15:
				dir="down" if toward.y>0.0 else "up"
			break
		_frame("walk",0)
	elif (str(r.act)=="trabalhar" or r.has("servico")) and body.atlas.has("work") and not body.atlas.work.is_empty():
		if not body.atlas.work.has(dir):
			dir=str(body.atlas.work.keys()[0])
		_frame("work",0)
	else:
		_frame("idle",0)
	name_label.visible=visible and vale.hero!=null and vale.hero.position.distance_to(position)<75.0
