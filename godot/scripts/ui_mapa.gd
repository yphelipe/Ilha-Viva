extends Control
## M12 mapa interativo da propriedade (código, sem arte nova): terreno em escala, córrego, construções, você, moradores (no mapa) e animais próprios.
## Toque/clique em um marcador mostra o nome e o estado no rodapé. Dados vêm da simulação e do modelo de moradores, nada é guardado aqui.
var vale
var marks: Array=[]          # {p(screen), label}
var picked: String=""
const MAP_SIZE=Vector2(1536.0,784.0)

func setup(v) -> void:
	vale=v
	custom_minimum_size=Vector2(556,282)
	mouse_filter=Control.MOUSE_FILTER_STOP

func _to_screen(w: Vector2) -> Vector2:
	var k: float=minf(size.x/MAP_SIZE.x,(size.y-22.0)/MAP_SIZE.y)
	return Vector2(6,4)+w*k

func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
		var p: Vector2=e.position
		var best: float=22.0
		picked=""
		for m in marks:
			var d: float=p.distance_to(m.p)
			if d<best:
				best=d
				picked=str(m.label)
		queue_redraw()

func _draw() -> void:
	var Kit=preload("res://scripts/ui_kit.gd")
	var f: Font=ThemeDB.fallback_font
	marks.clear()
	var tl: Vector2=_to_screen(Vector2.ZERO)
	var br: Vector2=_to_screen(MAP_SIZE)
	# the map IS the real ground art of the valley (current season), downscaled once with a smooth filter and tinted like old paper
	var tex: Texture2D=_ground()
	draw_rect(Rect2(tl-Vector2(5,5),br-tl+Vector2(10,10)),Color("#d9c9a0"),true)
	if tex!=null:
		draw_texture_rect(tex,Rect2(tl,br-tl),false,Color(1.0,0.96,0.86))
	else:
		draw_rect(Rect2(tl,br-tl),Color("#46603a"),true)
	for b in vale.data.buildings:
		var cs: PackedVector2Array=PackedVector2Array()
		for c in b.corners:
			cs.append(_to_screen(Vector2(float(c[0]),float(c[1]))))
		draw_colored_polygon(cs,Color(0.48,0.35,0.22,0.55))
		draw_polyline(cs+PackedVector2Array([cs[0]]),Kit.GOLD,1.0)
		var ctr: Vector2=(cs[0]+cs[1]+cs[2]+cs[3])/4.0
		var nm: String=str(b.id).capitalize()
		var w: float=f.get_string_size(nm,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x
		draw_rect(Rect2(ctr+Vector2(-w*0.5-3,-16),Vector2(w+6,12)),Color(0.12,0.09,0.06,0.78),true)
		draw_string(f,ctr+Vector2(-w*0.5,-7),nm,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Kit.CREAM)
		marks.append({"p":ctr,"label":"%s — %s" % [nm,_state_of(str(b.id))]})
	for k in vale.data.garden:
		var gp=vale.data.garden[k]
		var sp2: Vector2=_to_screen(Vector2(float(gp[0]),float(gp[1])))
		draw_rect(Rect2(sp2-Vector2(3,2),Vector2(6,4)),Color("#5a3d24"),true)
		draw_rect(Rect2(sp2-Vector2(3,2),Vector2(6,4)),Color(0.95,0.85,0.5),false,1.0)
	# vegetation and stones actually scattered in the world (same positions the player sees), as tiny map marks
	for it in vale.decor.items:
		if it.node==null or not is_instance_valid(it.node):
			continue
		var wp: Vector2=_to_screen(it.node.position)
		match str(it.kind):
			"bush":
				draw_circle(wp,2.2,Color("#3c5a2e"))
			"rock":
				draw_rect(Rect2(wp-Vector2(1,1),Vector2(3,2)),Color("#8c8c86"),true)
			"flower":
				draw_rect(Rect2(wp,Vector2(1,1)),Color("#e8c64a"),true)
	# compass rose
	var cp: Vector2=br-Vector2(26,26)
	draw_circle(cp,13.0,Color(0.12,0.09,0.06,0.7))
	draw_colored_polygon(PackedVector2Array([cp+Vector2(0,-11),cp+Vector2(4,0),cp+Vector2(-4,0)]),Kit.GOLD)
	draw_colored_polygon(PackedVector2Array([cp+Vector2(0,11),cp+Vector2(4,0),cp+Vector2(-4,0)]),Color("#7a6a50"))
	draw_string(f,cp+Vector2(-3,-14),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Kit.CREAM)
	# residents on the map, owned animals, the player
	for id in vale.Moradores.ids():
		var r: Dictionary=vale.Moradores.ensure(vale.sim.state).res[id]
		if bool(r.on_map):
			var p: Vector2=_to_screen(r.pos)
			draw_circle(p,4.0,Color("#f0cf82"))
			draw_arc(p,4.0,0,TAU,12,Color.BLACK,1.0)
			marks.append({"p":p,"label":"%s (%s)" % [str(vale.Moradores.defs().moradores[id].nome),vale.resident_status(id)]})
	for a in vale.sim.state.fauna.animals:
		if a.alive and str(a.get("owner",""))!="":
			var pa: Vector2=_to_screen(Vector2(float(a.x),float(a.y)))
			draw_rect(Rect2(pa-Vector2(2,2),Vector2(4,4)),Color("#e8e0d0"),true)
			marks.append({"p":pa,"label":"%s (sua criação)" % {"hen":"Galinha","rooster":"Galo","cow":"Vaca"}.get(str(a.kind),str(a.kind))})
	var hp: Vector2=_to_screen(vale.hero.position)
	draw_colored_polygon(PackedVector2Array([hp+Vector2(0,-6),hp+Vector2(5,4),hp+Vector2(-5,4)]),Color("#d65b4a"))
	marks.append({"p":hp,"label":"Você"})
	draw_rect(Rect2(tl,br-tl),Kit.GOLD,false,1.5)
	draw_string(f,Vector2(8,size.y-6),(picked if picked!="" else "Toque em um marcador: construções, moradores, criação, você."),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Kit.GOLD)

static var _gtex: Dictionary={}
func _ground() -> Texture2D:
	var season: int=int(vale.season_shown) if int(vale.season_shown)>=0 else 0
	if not _gtex.has(season):
		var t=vale._texture("ground_s%d.png" % season)
		if t==null:
			return null
		var img: Image=t.get_image()
		var k: float=minf(size.x/MAP_SIZE.x,(size.y-22.0)/MAP_SIZE.y)
		img.resize(int(MAP_SIZE.x*k),int(MAP_SIZE.y*k),Image.INTERPOLATE_LANCZOS)
		_gtex[season]=ImageTexture.create_from_image(img)
	return _gtex[season]

func _state_of(id: String) -> String:
	if vale.camps!=null and vale.camps.camp().structures.has(id):
		return str(vale.camps.camp().structures[id].state)
	return "—"
