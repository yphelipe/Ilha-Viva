extends Node2D
## M12 mundo vivo atmosférico (camada leve, com causa): fumaça só quando a casa está habitada e acesa/fria, borboletas e abelhas só em dia quente e seco
## perto de flores reais, vagalumes no entardecer quente perto do córrego, folhas ao vento no outono. Culling pela câmera, orçamento fixo de partículas,
## desligável em "reduzir movimento". Efeito puramente visual: não cria animais nem altera a simulação.
const Layout=preload("res://scripts/sim/layout_m15.gd")
const Moradores=preload("res://scripts/sim/moradores.gd")
const Vento=preload("res://scripts/sim/vento.gd")
const CHIMNEYS_JSON="res://design/chamines_m17.json"
var chimneys: Array=[]       # [{id, p(Vector2 mundo), fonte, lit}] ancoradas nas construções (design/chamines_m17.json)
var wind: Dictionary={"dir":Vector2.RIGHT,"speed":0.45,"gust":0.45,"vec":Vector2(0.45,0)}
var vale
var smoke_on: bool=false
var leaves_on: bool=false
var puffs: Array=[]        # smoke puffs {p, age, life, size, d}
var petals: Array=[]       # leaves {p, v, age, life, c}
var smoke_t: float=0.0
var leaf_t: float=0.0
var bugs: Array=[]          # butterflies: {p, v, t, a(nchor), c}
var flies: Array=[]         # fireflies
var t_clock: float=0.0
var unshade: Color=Color.WHITE
var rebuild_t: float=0.0
var flowers: Array=[]
var reduce: bool=false
var stats: Dictionary={"fumaca":false,"borboletas":0,"vagalumes":0,"folhas":false}

static func reduce_motion() -> bool:
	var cf=ConfigFile.new()
	return cf.load("user://config.cfg")==OK and bool(cf.get_value("motion","reduce",false))

func setup(v) -> void:
	vale=v
	z_index=40
	reduce=reduce_motion()
	puffs.clear()
	petals.clear()
	chimneys=load_chimneys(vale.data.get("buildings",[]) if vale.get("data")!=null else [])
	for c in chimneys:
		if str(c.lote)!="":
			var lot: Dictionary=Layout.povoado().lotes.get(str(c.lote),{})
			if not lot.is_empty():
				c.p=Vector2(Layout.REGION_W+float(lot.pe[0]),float(lot.pe[1])-Layout.LOT_SETBACK)+c.offset

## Small soft pixel blob used as the particle texture (CPUParticles2D without a texture drew nothing in the compatibility renderer).
static func blob(size: int,hard: bool) -> ImageTexture:
	var img: Image=Image.create(size,size,false,Image.FORMAT_RGBA8)
	var c: float=(float(size)-1.0)*0.5
	for y in range(size):
		for x in range(size):
			var d: float=Vector2(float(x)-c,float(y)-c).length()/(c+0.5)
			var a: float=1.0 if (hard and d<=1.0) else clampf(1.0-d,0.0,1.0)
			img.set_pixel(x,y,Color(1,1,1,a if not hard else (1.0 if d<=1.0 else 0.0)))
	return ImageTexture.create_from_image(img)

func _cam() -> Camera2D:
	if vale==null or vale.get_viewport()==null:
		return null
	return vale.get_viewport().get_camera_2d()

## Meia-tela visível em px de mundo, lida do viewport REAL (aspect expand: 640→780 px de largura no S23), não de uma constante 640x360.
func half_view() -> Vector2:
	var cam: Camera2D=_cam()
	var vp: Vector2=vale.get_viewport().get_visible_rect().size if vale!=null and vale.get_viewport()!=null else Vector2(640,360)
	return vp/(cam.zoom if cam!=null else Vector2.ONE)*0.5

func _in_view(p: Vector2,pad: float=40.0) -> bool:
	var cam: Camera2D=_cam()
	if cam==null:
		return true
	var half: Vector2=half_view()+Vector2(pad,pad)
	return absf(p.x-cam.get_screen_center_position().x)<half.x and absf(p.y-cam.get_screen_center_position().y)<half.y

## What the weather/season/occupancy allow right now (pure of rendering, used by tests and by _process).
static func conditions(hour: float,season: int,temp: float,rain_mm: float,fire_lit: bool,reduce_motion_on: bool,veg: float=1.0) -> Dictionary:
	if reduce_motion_on:
		return {"fumaca":false,"borboletas":0,"vagalumes":0,"folhas":false}
	var dry: bool=rain_mm<0.5
	# smoke needs a REAL fire (the stove, lit by cooking or by heating with wood from the pantry), never a presumed schedule;
	# butterflies are ambience only (not simulated animals) but scale with the simulated vegetation cover
	var butter: int=int(roundf(6.0*clampf(veg/0.4,0.0,1.0)))
	return {
		"fumaca":fire_lit,
		"borboletas":(butter if (season in [0,1] and hour>=9.0 and hour<18.0 and temp>15.0 and dry) else 0),
		"vagalumes":(10 if (season in [0,1] and hour>=19.0 and hour<23.0 and temp>12.0 and dry) else 0),
		"folhas":season==2 and dry and hour>=8.0 and hour<19.0}

func _process(delta: float) -> void:
	if vale==null or vale.sim==null:
		return
	rebuild_t-=delta
	if rebuild_t<=0.0:
		rebuild_t=2.0
		reduce=reduce_motion()
		var cal=vale.sim.calendar()
		var fire: bool=vale.camps!=null and vale.Campaign_stove_lit()
		var veg: float=0.0
		for cell in vale.sim.state.farm.world.cells:
			veg+=float(cell.soil.plantC)
		veg/=float(maxi(1,vale.sim.state.farm.world.cells.size()))
		var cond: Dictionary=conditions(float(cal.hour)+float(cal.min)/60.0,int(cal.season),float(vale.sim.air_temp()),float(cal.weather.rainMm),fire,reduce,veg)
		stats=cond.duplicate()
		smoke_on=bool(cond.fumaca)
		_update_lit()
		leaves_on=bool(cond.folhas)
		_fit(bugs,int(cond.borboletas),false)
		_fit(flies,int(cond.vagalumes),true)
	var sc: Color=vale.shade.color if vale.shade!=null else Color.WHITE
	# the world is multiplied by the day/night CanvasModulate; smoke and glow are lit by their own light (fire, fireflies), so they undo it
	unshade=Color(minf(1.0/maxf(sc.r,0.25),2.2),minf(1.0/maxf(sc.g,0.25),2.2),minf(1.0/maxf(sc.b,0.25),2.2),1.0)
	tick(delta)
	queue_redraw()

## Particle step (also called directly by captures/tests to fast-forward). Wind comes from the same gust the vegetation shader uses.
func tick(delta: float) -> void:
	t_clock+=delta                      # ÚNICO incremento do relógio (antes _process e tick somavam, dobrando o tempo)
	wind=sample_wind()
	for c in chimneys:
		if str(c.fonte)=="fogao_campanha":
			c.lit=smoke_on                  # fogão/lareira da propriedade: fogo REAL aceso (calculado em conditions)
	smoke_t-=delta
	if smoke_t<=0.0 and puffs.size()<48:
		smoke_t=0.3
		for c in chimneys:
			if bool(c.lit) and _in_view(c.p,200.0):
				puffs.append({"p":c.p+Vector2(randf_range(-1.0,1.0),0.0),"age":0.0,"life":4.5,"size":1.6,"d":randf_range(-0.2,0.2),"id":c.id})
	var drift: Vector2=Vento.drift(wind,14.0)
	for q in puffs:
		q.age+=delta
		q.p+=(Vector2(drift.x+q.d*6.0,-9.0+drift.y))*delta
		q.size=1.8+q.age*1.0
	puffs=puffs.filter(func(q): return q.age<q.life)
	leaf_t-=delta
	var cam: Camera2D=_cam()
	if leaves_on and leaf_t<=0.0 and petals.size()<14 and cam!=null:
		leaf_t=0.7
		var c: Vector2=cam.get_screen_center_position()
		var hv: Vector2=half_view()
		var lv: Vector2=Vento.drift(wind,24.0)
		petals.append({"p":Vector2(c.x+randf_range(-hv.x,hv.x*0.4),c.y-hv.y-6.0),"v":Vector2(lv.x,11.0+lv.y),"age":0.0,"life":9.0,"c":randi()%3})
	for l in petals:
		l.age+=delta
		l.p+=(l.v+Vector2(sin(l.age*2.3+float(l.c))*8.0,0.0))*delta
	petals=petals.filter(func(l): return l.age<l.life)
	for b in bugs:
		_wander(b,delta,32.0,0.9)
	for f in flies:
		_wander(f,delta,22.0,0.35)

## Vento no instante do relógio único (dia/semente/precipitação vêm da simulação).
func sample_wind() -> Dictionary:
	var day: int=0
	var seed: int=0
	var precip: bool=false
	var mm: float=0.0
	if vale!=null and vale.sim!=null:
		day=int(vale.sim.day())
		seed=int(vale.sim.state.farm.world.seed) if vale.sim.state.farm.has("world") else 0
		var cal=vale.sim.calendar()
		precip=vale._precip_now(cal)
		mm=float(cal.weather.rainMm)
	return Vento.sample(t_clock,day,seed,precip,mm)

## Chaminés ancoradas nas construções pelo ID (design/chamines_m17.json); a posição segue a construção, nunca uma constante de mundo.
static func load_chimneys(buildings: Array) -> Array:
	var out: Array=[]
	var js=JSON.parse_string(FileAccess.get_file_as_string(CHIMNEYS_JSON))
	if not js is Dictionary:
		return out
	for c in js.chamines:
		if c.has("construcao"):
			for b in buildings:
				if str(b.id)==str(c.construcao):
					out.append({"id":str(c.id),"p":Vector2(float(b.x)+float(c.offset[0]),float(b.y)+float(c.offset[1])),"fonte":str(c.fonte),"lit":false,"lote":""})
		elif c.has("lote"):
			out.append({"id":str(c.id),"p":Vector2.ZERO,"fonte":str(c.fonte),"lit":false,"lote":str(c.lote),"offset":Vector2(float(c.offset[0]),float(c.offset[1])),"morador":str(c.get("morador",""))})
	return out

## Chaminés do povoado: acesas só quando o morador está em casa e faz frio/noite (lareira por ocupação, nunca por relógio fixo).
func _update_lit() -> void:
	if vale==null or vale.sim==null:
		return
	var st: Dictionary=Moradores.ensure(vale.sim.state)
	var cal=vale.sim.calendar()
	var h: float=float(cal.hour)+float(cal.min)/60.0
	var cold: bool=float(vale.sim.air_temp())<14.0 or h<7.0 or h>=18.0
	for c in chimneys:
		if str(c.fonte)=="morador_em_casa":
			var r: Dictionary=st.res.get(str(c.morador),{})
			c.lit=(not r.is_empty()) and not bool(r.get("on_map",false)) and cold and not reduce

func _fit(arr: Array,n: int,near_water: bool) -> void:
	while arr.size()>n:
		arr.pop_back()
	var cam: Camera2D=_cam()
	var ctr: Vector2=cam.get_screen_center_position() if cam!=null else Vector2(700,400)
	while arr.size()<n:
		var anchor: Vector2=_anchor(ctr,near_water,arr.size())
		arr.append({"p":anchor,"a":anchor,"v":Vector2.ZERO,"t":float(arr.size())*1.7,"c":arr.size()%3})

## Butterflies anchor on real flower sprites near the camera; fireflies on the creek polygon points near the camera (no flowers/water, none appear).
func _anchor(ctr: Vector2,near_water: bool,k: int) -> Vector2:
	var best: Array=[]
	if near_water:
		for poly in vale.water_polys:
			for q in poly:
				if q.distance_to(ctr)<300.0:
					best.append(q)
	else:
		for it in vale.decor.items:
			if it.kind=="flower" and it.node!=null and is_instance_valid(it.node) and it.node.position.distance_to(ctr)<260.0:
				best.append(it.node.position)
	if best.is_empty():
		return ctr+Vector2(1000,1000)       # nothing suitable nearby: parked far away and never drawn (culled)
	return best[(k*7+3)%best.size()]

func _wander(b: Dictionary,delta: float,radius: float,speed: float) -> void:
	b.t+=delta
	var target: Vector2=b.a+Vector2(sin(b.t*0.7+float(b.c))*radius,cos(b.t*0.53+float(b.c)*1.7)*radius*0.6-8.0)
	b.v=b.v.lerp((target-b.p)*speed,minf(1.0,delta*2.0))
	b.p+=b.v*delta

func _draw() -> void:
	for q in puffs:
		if not _in_view(q.p,60.0):
			continue
		var f: float=q.age/q.life
		var a: float=0.62*(1.0-f)*minf(1.0,q.age*2.0)
		var col: Color=Color(0.9*unshade.r*0.9,0.9*unshade.g*0.9,0.88*unshade.b*0.9,a)
		draw_circle(q.p.round(),q.size,col)
		draw_circle((q.p+Vector2(-0.8,-0.8)).round(),q.size*0.55,Color(col.r,col.g,col.b,a*0.7))
	for l in petals:
		if not _in_view(l.p,30.0):
			continue
		var lc: Color=[Color(0.80,0.46,0.16),Color(0.66,0.30,0.12),Color(0.86,0.64,0.20)][int(l.c)%3]
		draw_rect(Rect2(l.p.round(),Vector2(2,1)),Color(lc.r*unshade.r*0.8,lc.g*unshade.g*0.8,lc.b*unshade.b*0.8,0.9),true)
	for b in bugs:
		if not _in_view(b.p):
			continue
		var flap: float=absf(sin(t_clock*(14.0+float(b.c)*2.0)))
		var col: Color=[Color(0.98,0.82,0.25),Color(0.95,0.55,0.20),Color(0.90,0.92,0.98)][int(b.c)%3]
		var p: Vector2=b.p.round()
		draw_rect(Rect2(p+Vector2(-1,-1),Vector2(1,2)),Color(0.2,0.15,0.1),true)
		draw_rect(Rect2(p+Vector2(-4,-3.0-flap*2.0),Vector2(3,3)),col,true)
		draw_rect(Rect2(p+Vector2(1,-3.0-flap*2.0),Vector2(3,3)),col,true)
	for f in flies:
		if not _in_view(f.p):
			continue
		var glow: float=0.35+0.65*maxf(0.0,sin(t_clock*1.6+float(f.c)*2.1+f.t*0.2))
		var p2: Vector2=f.p.round()
		var halo: Color=Color(0.9*unshade.r,1.0*unshade.g,0.45*unshade.b,0.28*glow)
		draw_circle(p2,6.0,halo)
		draw_circle(p2,3.0,Color(halo.r,halo.g,halo.b,0.45*glow+0.12))
		draw_rect(Rect2(p2,Vector2(1,1)),Color(1.0,1.0,0.7,0.5+0.5*glow),true)
