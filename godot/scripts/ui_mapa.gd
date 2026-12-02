extends Control
## M12 mapa interativo da propriedade (código, sem arte nova): terreno em escala, córrego, construções, você, moradores (no mapa) e animais próprios.
## Toque/clique em um marcador mostra o nome e o estado no rodapé. Dados vêm da simulação e do modelo de moradores, nada é guardado aqui.
var vale
var marks: Array=[]          # {p(screen), label}
var picked: String=""
const MAP_SIZE=Vector2(1536.0,784.0)

func setup(v) -> void:
	vale=v
	custom_minimum_size=Vector2(556,226)
	mouse_filter=Control.MOUSE_FILTER_STOP
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

const MAP_K=0.25      # pixel perfeito: o chão é reduzido por caixa a 1/4 (384x196)
func _origin() -> Vector2:
	return Vector2(roundf((size.x-MAP_SIZE.x*MAP_K)*0.5),4.0)

func _to_screen(w: Vector2) -> Vector2:
	return (_origin()+w*MAP_K).round()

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
	# M15: floresta e árvores = miniaturas pixel art das árvores PixelLab reais (nada de formas geométricas), ordenadas por profundidade
	var season_i: int=clampi(int(vale.season_shown),0,3) if int(vale.season_shown)>=0 else 0
	var tl_list: Array=[]
	for t in vale.trees:
		if t.node!=null and is_instance_valid(t.node):
			tl_list.append(t)
	tl_list.sort_custom(func(a,b): return a.node.position.y<b.node.position.y)
	for it in vale.decor.items:
		if it.node!=null and is_instance_valid(it.node) and str(it.kind)=="bush":
			var bt: Texture2D=_icon("bush_%d" % season_i)
			if bt!=null:
				var bp: Vector2=_to_screen(it.node.position)
				draw_texture(bt,bp-Vector2(bt.get_width()*0.5,bt.get_height()))
		elif it.node!=null and is_instance_valid(it.node) and str(it.kind)=="rock":
			var rt: Texture2D=_icon("rock_%d" % (int(it.v)%3))
			if rt!=null:
				var rp: Vector2=_to_screen(it.node.position)
				draw_texture(rt,rp-Vector2(rt.get_width()*0.5,rt.get_height()))
	for t in tl_list:
		var ty: int=clampi(int(t.e.tree) if t.e.has("tree") else 0,0,2)
		var tt: Texture2D=_icon("tree_%d_%d" % [ty,season_i])
		if tt!=null:
			var tp: Vector2=_to_screen(t.node.position)
			draw_texture(tt,tp-Vector2(tt.get_width()*0.5,tt.get_height()-1))
	var bi: int=0
	for b in vale.data.buildings:
		bi+=1
		var cs: PackedVector2Array=PackedVector2Array()
		for c in b.corners:
			cs.append(_to_screen(Vector2(float(c[0]),float(c[1]))))
		var ctr: Vector2=(cs[0]+cs[1]+cs[2]+cs[3])/4.0
		var bw: float=16.0
		var bic: Texture2D=_building_icon(str(b.id))
		var base: Vector2=Vector2(ctr.x,maxf(maxf(cs[0].y,cs[1].y),maxf(cs[2].y,cs[3].y))+2.0)
		if bic!=null:
			draw_texture(bic,base-Vector2(bic.get_width()*0.5,bic.get_height()))
			bw=float(bic.get_height())*1.2
		var nm: String=str(b.id).capitalize()
		if picked.begins_with(nm):
			var w: float=f.get_string_size(nm,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x
			var ty0: float=base.y+3.0
			draw_rect(Rect2(Vector2(ctr.x-w*0.5-3,ty0),Vector2(w+6,12)),Color(0.12,0.09,0.06,0.9),true)
			draw_rect(Rect2(Vector2(ctr.x-w*0.5-3,ty0),Vector2(w+6,12)),Color(0.85,0.72,0.42,0.7),false,1.0)
			draw_string(f,Vector2(ctr.x-w*0.5,ty0+9),nm,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Kit.CREAM)
		marks.append({"p":base-Vector2(0,10),"label":"%s — %s" % [nm,_state_of(str(b.id))]})
	for k in vale.data.garden:
		var gp=vale.data.garden[k]
		var sp2: Vector2=_to_screen(Vector2(float(gp[0]),float(gp[1])))
		var bedt: Texture2D=vale.decor.tex("bed_0")
		if bedt!=null:
			var bs: Vector2=Vector2(8,5)
			draw_texture_rect(bedt,Rect2(sp2-bs*0.5,bs),false)
	# compass rose
	var cp: Vector2=br-Vector2(26,26)
	draw_circle(cp,13.0,Color(0.12,0.09,0.06,0.7))
	draw_colored_polygon(PackedVector2Array([cp+Vector2(0,-11),cp+Vector2(4,0),cp+Vector2(-4,0)]),Kit.GOLD)
	draw_colored_polygon(PackedVector2Array([cp+Vector2(0,11),cp+Vector2(4,0),cp+Vector2(-4,0)]),Color("#7a6a50"))
	draw_string(f,cp+Vector2(-3,-14),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Kit.CREAM)
	# moradores, criação própria e você: o sprite PixelLab real de cada um, em miniatura (sem círculos/triângulos)
	for id in vale.Moradores.ids():
		var r: Dictionary=vale.Moradores.ensure(vale.sim.state).res[id]
		if bool(r.on_map):
			var p: Vector2=_to_screen(r.pos)
			_sprite_mark(vale.npcs[id] if vale.npcs.has(id) else null,p,0.42,false)
			marks.append({"p":p,"label":"%s (%s)" % [str(vale.Moradores.defs().moradores[id].nome),vale.resident_status(id)]})
	for a in vale.sim.state.fauna.animals:
		if a.alive and str(a.get("owner",""))!="":
			var pa: Vector2=_to_screen(Vector2(float(a.x),float(a.y)))
			var an=vale.nodes_by_eco.get(int(a.id))
			_sprite_mark(an,pa,0.5,false)
			marks.append({"p":pa,"label":"%s (sua criação)" % {"hen":"Galinha","rooster":"Galo","cow":"Vaca"}.get(str(a.kind),str(a.kind))})
	var hp: Vector2=_to_screen(vale.hero.position)
	_sprite_mark(vale.hero,hp,0.5,true)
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

static var _itex: Dictionary={}
func _icon(name: String) -> Texture2D:
	if not _itex.has(name):
		_itex[name]=load("res://data/map_icons/%s.png" % name) if ResourceLoader.exists("res://data/map_icons/%s.png" % name) else null
	return _itex[name]

## Building miniature by real state (casa/celeiro/galinheiro/depósito) from the PixelLab exteriors; falls back to the original art.
func _building_icon(id: String) -> Texture2D:
	var st: String=_state_of(id)
	var t: Texture2D=_icon("b_%s_%s" % [id,st])
	if t==null:
		t=_icon("b_%s_original" % id)
	if t==null:
		t=_icon("b_%s_novo" % id)
	return t

## Draws the node's current PixelLab frame as a miniature standing at p (feet); the hero gets a pixel outline so it is easy to find.
func _sprite_mark(node,p: Vector2,k: float,outline: bool) -> void:
	if node==null or not is_instance_valid(node) or node.get("sprite")==null:
		return
	var sp: Sprite2D=node.sprite
	if sp.texture==null:
		return
	var sc: Vector2=Vector2(absf(sp.scale.x),absf(sp.scale.y))*k
	var sz: Vector2=sp.texture.get_size()*sc
	var top: Vector2=p+sp.offset*sc*Vector2(-1.0 if sp.scale.x<0.0 else 1.0,1.0)-(Vector2(sz.x,0.0) if sp.scale.x<0.0 else Vector2.ZERO)
	if outline:
		for d in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
			draw_texture_rect(sp.texture,Rect2(top+d,sz),false,Color(1,0.92,0.5,0.9))
	draw_texture_rect(sp.texture,Rect2(top,sz),false)

static var _gtex: Dictionary={}
## M14: o mapa é uma ILUSTRAÇÃO do vale (pergaminho): o chão real da estação lavado em sépia, rio com contorno de tinta e vinheta; não um diagrama técnico.
func _ground() -> Texture2D:
	var season: int=int(vale.season_shown) if int(vale.season_shown)>=0 else 0
	if not _gtex.has(season):
		var t=vale._texture("ground_s%d.png" % season)
		if t==null:
			return null
		var gp: String="res://data/map_icons/ground_s%d.png" % season
		var has_g: bool=ResourceLoader.exists(gp)
		var img: Image=(load(gp) as Texture2D).get_image() if has_g else t.get_image()
		if not has_g:
			img.resize(int(MAP_SIZE.x*MAP_K),int(MAP_SIZE.y*MAP_K),Image.INTERPOLATE_NEAREST)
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
