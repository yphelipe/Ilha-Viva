extends Node2D
## M15 água viva (efeitos por código sobre a arte PixelLab do córrego; nada de ilustração substituída por geometria):
## correnteza animada por trecho (corredeira rápida com espuma, corrente média, remanso lento com ondulações), respingos de chuva, brilho de sol/lua pixelizado
## e GELO parcial que cresce das margens para o centro conforme a cobertura da simulação (gelo.gd). A textura do gelo é PixelLab (art_pixellab/m15/flora/gelo_*).
const Gelo=preload("res://scripts/sim/gelo.gd")
const BAND=112.0
const STEP=3.0
var vale
var pts: Array=[]            # {p, reach, bank(0..1), phase}
var t: float=0.0
var acc: float=0.0
var ice_tex: Texture2D
var cover: Array=[]
var pads: Array=[]            # vitórias-régias (arte PixelLab x_vitoria_regia) nos remansos, longe das margens
var pad_tex: Texture2D
var wet: float=0.0           # chuva recente 0..1 (aumenta a correnteza)
const SPEED={"remanso":4.0,"corrente":14.0,"corredeira":34.0}

func setup(v) -> void:
	vale=v
	z_index=-1
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_build()
	pad_tex=vale.decor.tex_or_null("x_vitoria_regia") if vale.decor!=null else null
	pads=[]
	var rng2=RandomNumberGenerator.new()
	rng2.seed=1516
	for q in pts:
		if _klass(int(q.reach))=="remanso" and float(q.bank)>9.0 and rng2.randf()<0.012:
			pads.append((q.p as Vector2).floor())
	var p: String="res://art_pixellab/m15/flora/gelo_liso_v1.png"
	if FileAccess.file_exists(p):
		ice_tex=load_ice(p)

func load_ice(p: String) -> Texture2D:
	var im: Image=Image.load_from_file(ProjectSettings.globalize_path(p))
	return ImageTexture.create_from_image(im) if im!=null else null

func _build() -> void:
	pts.clear()
	var rng=RandomNumberGenerator.new()
	rng.seed=1515
	for poly in vale.water_polys:
		var mn: Vector2=Vector2(1e9,1e9)
		var mx: Vector2=Vector2(-1e9,-1e9)
		for q in poly:
			mn=Vector2(minf(mn.x,q.x),minf(mn.y,q.y))
			mx=Vector2(maxf(mx.x,q.x),maxf(mx.y,q.y))
		var y: float=mn.y
		while y<mx.y:
			var x: float=mn.x
			while x<mx.x:
				var p: Vector2=Vector2(x+rng.randf()*STEP,y+rng.randf()*STEP)
				if Geometry2D.is_point_in_polygon(p,poly):
					var best: float=1e9
					for i in range(poly.size()):
						best=minf(best,Geometry2D.get_closest_point_to_segment(p,poly[i],poly[(i+1)%poly.size()]).distance_to(p))
					pts.append({"p":p,"reach":mini(6,int(floor(p.y/BAND))),"bank":best,"phase":rng.randf()})
				x+=STEP
			y+=STEP

func _process(delta: float) -> void:
	if vale==null or vale.sim==null or not vale.visible:
		return
	t+=delta
	acc+=delta
	if acc>=0.12:                      # ~8 quadros/s: leitura pixelada, barato
		acc=0.0
		var gs: Dictionary=Gelo.ensure(vale.sim.state)
		cover=[]
		for r in gs.reaches:
			cover.append(float(r.cover))
		var cal=vale.sim.calendar()
		wet=lerpf(wet,clampf(float(cal.weather.rainMm)/15.0,0.0,1.0) if vale._precip_now(cal) else 0.0,0.05)
		queue_redraw()

func _klass(reach: int) -> String:
	return Gelo.klass(reach)

func _draw() -> void:
	if vale==null or vale.sim==null:
		return
	var cal=vale.sim.calendar()
	var sun: float=float(cal.sun)
	var day: bool=sun>0.0
	var spd_mult: float=1.0+wet*1.2
	var light: Color=Color(1,1,1,0.55) if day else Color(0.75,0.85,1.0,0.35)
	var foam: Color=Color(0.95,0.98,1.0,0.8)
	var dark: Color=Color(0.1,0.25,0.35,0.28)
	var ice_on: bool=false
	for c in cover:
		if float(c)>0.02:
			ice_on=true
	if pad_tex!=null and (int(cal.season)<=2):
		for pp in pads:
			var prc: int=mini(6,int(floor(pp.y/BAND)))
			if (float(cover[prc]) if prc<cover.size() else 0.0)<0.05:
				draw_texture(pad_tex,pp-Vector2(pad_tex.get_width()*0.5,pad_tex.get_height()*0.5))
	for q in pts:
		var rc: int=int(q.reach)
		var kl: String=_klass(rc)
		var cv: float=float(cover[rc]) if rc<cover.size() else 0.0
		# gelo: avança das margens para o centro; só onde a distância à margem cabe na cobertura
		if cv>0.02:
			var reach_px: float=cv*26.0
			if float(q.bank)<=reach_px:
				var px: Vector2=(q.p as Vector2).floor()
				if ice_tex!=null:
					var ox: int=int(px.x)%int(ice_tex.get_width())
					var oy: int=int(px.y)%int(ice_tex.get_height())
					draw_texture_rect_region(ice_tex,Rect2(px,Vector2(STEP,STEP)),Rect2(Vector2(ox,oy),Vector2(STEP,STEP)),Color(1,1,1,0.95))
				else:
					draw_rect(Rect2(px,Vector2(STEP,STEP)),Color(0.82,0.93,0.97,0.9))
				continue
		var sp: float=float(SPEED[kl])*spd_mult
		# a faixa de correnteza desliza para o sul (a água corre pelo eixo y); fase própria por ponto
		var yy: float=fposmod((q.p as Vector2).y+t*sp*(0.6+0.4*float(q.phase)),784.0)
		var show: float=fposmod(float(q.phase)*7.0+t*(0.6 if kl=="remanso" else 1.6 if kl=="corrente" else 3.2),1.0)
		var px2: Vector2=Vector2(floorf((q.p as Vector2).x),floorf((q.p as Vector2).y))
		match kl:
			"corredeira":
				if show<0.22:
					draw_rect(Rect2(px2,Vector2(2,1)),foam if float(q.bank)>6.0 else light)
				elif show>0.9:
					draw_rect(Rect2(px2+Vector2(1,1),Vector2(1,1)),dark)
			"corrente":
				if show<0.12:
					draw_rect(Rect2(px2,Vector2(2,1)),light)
			_:
				# remanso: ondulações lentas em anéis pequenos + brilho esparso
				if show<0.05:
					var rr: float=show/0.05*3.0
					draw_rect(Rect2(px2+Vector2(-rr,0),Vector2(1,1)),light)
					draw_rect(Rect2(px2+Vector2(rr,0),Vector2(1,1)),light)
				elif show>0.985 and day:
					draw_rect(Rect2(px2,Vector2(1,1)),Color(1,0.98,0.85,0.9))      # brilho do sol
		if wet>0.2 and float(q.phase)>0.8 and fposmod(t*3.0+float(q.phase)*11.0,1.0)<0.08:
			draw_rect(Rect2(px2,Vector2(2,1)),Color(1,1,1,0.7*wet))               # gotas da chuva na água
