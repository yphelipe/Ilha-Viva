extends Node2D
## M15 visitante da fauna regional (cervo, guaxinim, peru...): chega andando pela borda do mapa, forrageia/descansa em habitat adequado, foge se o jogador se aproxima
## e SAI andando pela borda (nunca some à vista). Arte PixelLab (data/fauna_m15/<sp>/atlas.json); andar por distância percorrida (sem deslize), oeste espelha leste.
const FR=preload("res://scripts/sim/fauna_regional.gd")
const WorldTime=preload("res://scripts/sim/world_time.gd")
var vale
var sp: String=""
var atlas: Dictionary={}
var frames: Dictionary={}       # "act_dir" -> Array[Texture2D]
var sprite: Sprite2D
var state: String="enter"
var target: Vector2=Vector2.ZERO
var exit_pt: Vector2=Vector2.ZERO
var dir: String="east"
var flip: bool=false
var phase: float=0.0
var t_state: float=0.0
var stay: float=0.0
var pending_minutes: float=0.0
var draw_step: bool=true
var speed: float=22.0
var idx: int=0
var skittish: bool=true        # foge quando o jogador chega perto (as capturas de evidência desligam)
const Mov=preload("res://scripts/sim/movimento.gd")
const FORAGE={"deer":"graze","raccoon":"forage","turkey":"peck","wood_duck":"dabble","opossum":"forage"}

static func has_art(s: String) -> bool:
	return FileAccess.file_exists("res://data/fauna_m15/%s/atlas.json" % s)

func setup(v,species: String,entry: Vector2,spot: Vector2,leave: Vector2,stay_minutes: float,i: int) -> bool:
	vale=v
	sp=species
	idx=i
	if not has_art(sp):
		return false
	atlas=JSON.parse_string(FileAccess.get_file_as_string("res://data/fauna_m15/%s/atlas.json" % sp))
	for act in atlas.acts:
		for d in atlas.acts[act]:
			var arr: Array=[]
			for fn in atlas.acts[act][d]:
				arr.append(vale._texture_res("res://data/fauna_m15/%s/%s" % [sp,fn]))
			frames["%s_%s" % [act,d]]=arr
	sprite=Sprite2D.new()
	sprite.centered=false
	add_child(sprite)
	name="visitante_%s_%d" % [sp,idx]
	position=entry
	target=spot
	exit_pt=leave
	stay=stay_minutes
	speed=Mov.speed_px(sp,"leave")      # M16: velocidade física da espécie (m/s)
	_show("walk","east")
	return true

func _mv_act() -> String:
	for a in ["walk","hop","fly","swim"]:
		if atlas.acts.has(a):
			return a
	return "walk"

func _show(act: String,d: String) -> void:
	if not draw_step:
		return
	var key: String="%s_%s" % [act,d]
	if not frames.has(key):
		key="%s_east" % act
	if not frames.has(key):
		return
	var arr: Array=frames[key]
	if arr.is_empty():
		return
	var tex: Texture2D=arr[posmod(int(phase*float(arr.size())),arr.size())]
	sprite.texture=tex
	var an: Array=atlas.anchor
	sprite.flip_h=flip
	sprite.position=Vector2(-(float(tex.get_width())-float(an[0]) if flip else float(an[0])),-float(an[1]))

func _face(v: Vector2) -> String:
	if absf(v.x)>absf(v.y)*1.2:
		flip=v.x<0.0
		return "east"
	flip=false
	return "south" if v.y>0.0 else "north"

func _walk_to(p: Vector2,delta: float,mult: float=1.0) -> bool:
	var d: Vector2=p-position
	if d.length()<2.0:
		return true
	var step: float=minf(d.length(),speed*mult*delta)
	position+=d.normalized()*step
	dir=_face(d)
	var cyc: float=maxf(4.0,Mov.stride_px(sp))          # px por ciclo = passada física da espécie: perna não desliza
	phase=fposmod(phase+step/cyc,1.0)
	_show(_mv_act(),dir)
	return false

func _process(delta: float) -> void:
	if vale==null or sprite==null:
		return
	var minutes: float=vale.world_minutes(delta) if vale.has_method("world_minutes") else WorldTime.minutes(delta,vale.time_scale() if vale.has_method("time_scale") else 1.0)
	if minutes<=0.0:
		return
	pending_minutes+=minutes
	var steps: int=int(floor((pending_minutes+1e-9)/WorldTime.STEP_MINUTES))
	pending_minutes=maxf(0.0,pending_minutes-steps*WorldTime.STEP_MINUTES)
	for i in range(steps):
		draw_step=i==steps-1
		_step_world(WorldTime.STEP_MINUTES)
		if is_queued_for_deletion():
			return
	draw_step=true

func _step_world(delta: float) -> void:
	z_index=0
	t_state+=delta
	var hero_d: float=vale.hero.position.distance_to(position) if vale.hero!=null else 999.0
	if skittish and state!="flee" and state!="leave" and hero_d<70.0:
		state="flee"
		t_state=0.0
	match state:
		"enter":
			if _walk_to(target,delta):
				state="forage"
				t_state=0.0
		"forage":
			var act: String=str(FORAGE.get(sp,"rest")) if atlas.acts.has(str(FORAGE.get(sp,"rest"))) else _mv_act()
			phase=fposmod(phase+delta*0.9,1.0)
			_show(act,"east")
			if t_state>stay*0.55 and atlas.acts.has("rest"):
				state="rest"
				t_state=0.0
			elif t_state>stay:
				state="leave"
		"rest":
			phase=fposmod(phase+delta*0.5,1.0)
			_show("rest","east")
			if t_state>stay*0.45:
				state="leave"
		"flee":
			if _walk_to(exit_pt,delta,Mov.speed_px(sp,"flee")/maxf(speed,1.0)):
				queue_free()
		"leave":
			if _walk_to(exit_pt,delta):
				queue_free()
