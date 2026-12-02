extends Control
## M12 mapa interativo da propriedade (código, sem arte nova): terreno em escala, córrego, construções, você, moradores (no mapa) e animais próprios.
## Toque/clique em um marcador mostra o nome e o estado no rodapé. Dados vêm da simulação e do modelo de moradores, nada é guardado aqui.
var vale
var marks: Array=[]          # {p(screen), label}
var picked: String=""
const MAP_SIZE=Vector2(1536.0,784.0)

func setup(v) -> void:
	vale=v
	custom_minimum_size=Vector2(556,238)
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
	draw_rect(Rect2(tl-Vector2(6,6),br-tl+Vector2(12,12)),Color("#c9b283"),true)
	draw_rect(Rect2(tl-Vector2(3,3),br-tl+Vector2(6,6)),Color("#e3d3a8"),true)
	if tex!=null:
		draw_texture_rect(tex,Rect2(tl,br-tl),false)
	else:
		draw_rect(Rect2(tl,br-tl),Color("#46603a"),true)
	# floresta e árvores como símbolos de tinta (cada árvore do vale): geografia legível, não pontos soltos
	for t in vale.trees:
		if t.node==null or not is_instance_valid(t.node):
			continue
		var tp: Vector2=_to_screen(t.node.position)
		var ty: int=int(t.e.tree) if t.e.has("tree") else 0
		if ty==2:
			draw_colored_polygon(PackedVector2Array([tp+Vector2(0,-6),tp+Vector2(3.2,1),tp+Vector2(-3.2,1)]),Color("#2f4a30"))
			draw_line(tp+Vector2(0,1),tp+Vector2(0,3),Color("#3a2a1a"),1.0)
		else:
			draw_circle(tp+Vector2(0,-2),3.2,Color("#476a38") if ty==0 else Color("#7e9a52"))
			draw_arc(tp+Vector2(0,-2),3.2,0,TAU,10,Color(0.12,0.16,0.10,0.8),1.0)
			draw_line(tp+Vector2(0,1),tp+Vector2(0,3),Color("#3a2a1a"),1.0)
	var bi: int=0
	for b in vale.data.buildings:
		bi+=1
		var cs: PackedVector2Array=PackedVector2Array()
		for c in b.corners:
			cs.append(_to_screen(Vector2(float(c[0]),float(c[1]))))
		var ctr: Vector2=(cs[0]+cs[1]+cs[2]+cs[3])/4.0
		var bw: float=clampf((maxf(maxf(cs[0].x,cs[1].x),maxf(cs[2].x,cs[3].x))-minf(minf(cs[0].x,cs[1].x),minf(cs[2].x,cs[3].x)))*0.42,7.0,16.0)
		draw_rect(Rect2(ctr+Vector2(-bw*0.5,-bw*0.15),Vector2(bw,bw*0.62)),Color("#8a6a42"),true)
		draw_colored_polygon(PackedVector2Array([ctr+Vector2(-bw*0.62,-bw*0.15),ctr+Vector2(0,-bw*0.72),ctr+Vector2(bw*0.62,-bw*0.15)]),Color("#a4472f"))
		draw_polyline(PackedVector2Array([ctr+Vector2(-bw*0.62,-bw*0.15),ctr+Vector2(0,-bw*0.72),ctr+Vector2(bw*0.62,-bw*0.15),ctr+Vector2(bw*0.5,-bw*0.15),ctr+Vector2(bw*0.5,bw*0.47),ctr+Vector2(-bw*0.5,bw*0.47),ctr+Vector2(-bw*0.5,-bw*0.15)]),Color(0.15,0.10,0.06,0.9),1.0)
		draw_polyline(cs+PackedVector2Array([cs[0]]),Color(0.85,0.72,0.42,0.45),1.0)
		var nm: String=str(b.id).capitalize()
		var w: float=f.get_string_size(nm,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x
		draw_rect(Rect2(ctr+Vector2(-w*0.5-3,-bw*0.72-14+(bw*0.72+bw*0.5+15 if bi%2==0 else 0.0)),Vector2(w+6,12)),Color(0.12,0.09,0.06,0.82),true)
		draw_rect(Rect2(ctr+Vector2(-w*0.5-3,-bw*0.72-14+(bw*0.72+bw*0.5+15 if bi%2==0 else 0.0)),Vector2(w+6,12)),Color(0.85,0.72,0.42,0.7),false,1.0)
		draw_string(f,ctr+Vector2(-w*0.5,-bw*0.72-5+(bw*0.72+bw*0.5+15 if bi%2==0 else 0.0)),nm,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Kit.CREAM)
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
	# cartucho do título (faixa de madeira com dobras) e barra de escala real (20,6 px = 1 m)
	var tt: String="Vale do Amieiro"
	var tw: float=f.get_string_size(tt,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
	var rb: Rect2=Rect2(tl+Vector2(10,8),Vector2(tw+22,20))
	draw_colored_polygon(PackedVector2Array([rb.position+Vector2(-8,4),rb.position+Vector2(0,4),rb.position+Vector2(0,20),rb.position+Vector2(-8,20),rb.position+Vector2(-3,12)]),Color("#4a3622"))
	draw_colored_polygon(PackedVector2Array([rb.end+Vector2(8,-16),rb.end+Vector2(0,-16),rb.end,rb.end+Vector2(8,0),rb.end+Vector2(3,-8)]),Color("#4a3622"))
	draw_rect(rb,Color("#2a1f14"),true)
	draw_rect(rb,Kit.GOLD,false,1.5)
	draw_string(f,rb.position+Vector2(11,15),tt,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Kit.GOLD)
	var kk: float=minf(size.x/MAP_SIZE.x,(size.y-22.0)/MAP_SIZE.y)
	var m50: float=50.0*20.6*kk
	var sb: Vector2=Vector2(tl.x+14,br.y-14)
	draw_rect(Rect2(sb-Vector2(2,6),Vector2(m50+4,12)),Color(0.12,0.09,0.06,0.65),true)
	draw_line(sb,sb+Vector2(m50,0),Kit.CREAM,2.0)
	draw_line(sb+Vector2(0,-3),sb+Vector2(0,3),Kit.CREAM,2.0)
	draw_line(sb+Vector2(m50,-3),sb+Vector2(m50,3),Kit.CREAM,2.0)
	draw_string(f,sb+Vector2(m50+6,3),"50 m",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Kit.CREAM)
	draw_rect(Rect2(tl,br-tl),Color("#2a1f14"),false,3.0)
	draw_rect(Rect2(tl+Vector2(2,2),br-tl-Vector2(4,4)),Kit.GOLD,false,1.0)
	for cr in [tl,Vector2(br.x,tl.y),br,Vector2(tl.x,br.y)]:
		draw_circle(cr,3.0,Kit.GOLD)
	draw_string(f,Vector2(8,size.y-6),(picked if picked!="" else "Toque em um marcador: construções, moradores, criação, você."),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Kit.GOLD)

static var _gtex: Dictionary={}
## M14: o mapa é uma ILUSTRAÇÃO do vale (pergaminho): o chão real da estação lavado em sépia, rio com contorno de tinta e vinheta; não um diagrama técnico.
func _ground() -> Texture2D:
	var season: int=int(vale.season_shown) if int(vale.season_shown)>=0 else 0
	if not _gtex.has(season):
		var t=vale._texture("ground_s%d.png" % season)
		if t==null:
			return null
		var img: Image=t.get_image()
		var k: float=minf(size.x/MAP_SIZE.x,(size.y-22.0)/MAP_SIZE.y)
		img.resize(int(MAP_SIZE.x*k),int(MAP_SIZE.y*k),Image.INTERPOLATE_LANCZOS)
		img.convert(Image.FORMAT_RGBA8)
		var w: int=img.get_width()
		var h: int=img.get_height()
		var water: PackedByteArray=PackedByteArray()
		water.resize(w*h)
		for y in range(h):
			for x in range(w):
				var c: Color=img.get_pixel(x,y)
				water[y*w+x]=1 if c.b>c.r+0.06 else 0
		var ink: Color=Color(0.16,0.20,0.27)
		for y in range(h):
			for x in range(w):
				var c2: Color=img.get_pixel(x,y)
				var lum: float=c2.r*0.3+c2.g*0.59+c2.b*0.11
				var sep: Color=Color(lum*1.12+0.10,lum*0.98+0.08,lum*0.74+0.04)
				var o: Color=c2.lerp(sep,0.42)
				var isw: bool=water[y*w+x]==1
				if isw:
					o=o.lerp(Color(0.46,0.64,0.74),0.35)
					# contorno de tinta onde a água encontra a terra
					if x>0 and x<w-1 and y>0 and y<h-1 and (water[y*w+x-1]==0 or water[y*w+x+1]==0 or water[(y-1)*w+x]==0 or water[(y+1)*w+x]==0):
						o=ink
				var ex: float=minf(minf(float(x),float(w-1-x))/float(w)*5.0,minf(float(y),float(h-1-y))/float(h)*5.0)
				var vig: float=clampf(0.55+0.45*clampf(ex,0.0,1.0),0.0,1.0)
				o=Color(o.r*vig+0.08*(1.0-vig),o.g*vig+0.06*(1.0-vig),o.b*vig+0.03*(1.0-vig),1.0)
				img.set_pixel(x,y,o)
		_gtex[season]=ImageTexture.create_from_image(img)
	return _gtex[season]

func _state_of(id: String) -> String:
	if vale.camps!=null and vale.camps.camp().structures.has(id):
		return str(vale.camps.camp().structures[id].state)
	return "—"
