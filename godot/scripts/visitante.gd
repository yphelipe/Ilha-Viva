extends Node2D
## M15 visitante da fauna regional (cervo, guaxinim, peru...): chega andando pela borda do mapa, forrageia/descansa em habitat adequado, foge se o jogador se aproxima
## e SAI andando pela borda (nunca some à vista). Arte PixelLab (data/fauna_m15/<sp>/atlas.json); andar por distância percorrida (sem deslize), oeste espelha leste.
const FR=preload("res://scripts/sim/fauna_regional.gd")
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
var speed: float=22.0
var idx: int=0
var skittish: bool=true        # foge quando o jogador chega perto (as capturas de evidência desligam)
const SPEEDS={"deer":30.0,"raccoon":24.0,"turkey":26.0,"wood_duck":18.0,"frog":16.0,"turtle":8.0,"opossum":20.0,"hummingbird":60.0,"trout":0.0}
const FORAGE={"deer":"graze","raccoon":"forage","turkey":"peck","wood_duck":"dabble","opossum":"forage"}

static func has_art(s: String) -> bool:
	return FileAccess.file_exists("res://data/fauna_m15/%s/atlas.json" % s)

func setup(v,species: String,entry: Vector2,spot: Vector2,leave: Vector2,stay_s: float,i: int) -> bool:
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
	stay=stay_s
	speed=float(SPEEDS.get(sp,22.0))
	_show("walk","east")
	return true

func _mv_act() -> String:
	for a in ["walk","hop","fly","swim"]:
		if atlas.acts.has(a):
			return a
	return "walk"

func _show(act: String,d: String) -> void:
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
	var cyc: float=maxf(6.0,float(atlas.size_px[0])*0.7)          # px por ciclo: perna não desliza
	phase=fposmod(phase+step/cyc,1.0)
	_show(_mv_act(),dir)
	return false

func _process(delta: float) -> void:
	if vale==null or sprite==null:
		return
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
			if _walk_to(exit_pt,delta,2.2):
				queue_free()
		"leave":
			if _walk_to(exit_pt,delta):
				queue_free()
