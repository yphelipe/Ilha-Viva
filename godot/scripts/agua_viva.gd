extends Node2D
## M15 água viva (efeitos por código sobre a arte PixelLab do córrego; nada de ilustração substituída por geometria):
## correnteza animada por trecho (corredeira rápida com espuma, corrente média, remanso lento com ondulações), respingos de chuva, brilho de sol/lua pixelizado
## e GELO parcial que cresce das margens para o centro conforme a cobertura da simulação (gelo.gd). A textura do gelo é PixelLab (art_pixellab/m15/flora/gelo_*).
## M17 (P0 arranque do APK): os pontos de efeito deixam de ser construídos todos no _ready (≈15 s no PC, travava a tela inicial no S23).
## Agora o mundo é fatiado em blocos de CHUNK px, construídos sob demanda perto da câmera (no máximo CHUNKS_POR_QUADRO por quadro) e só os blocos visíveis são desenhados.
const Gelo=preload("res://scripts/sim/gelo.gd")
const BAND=112.0
const STEP=3.0
const CHUNK=128.0
const CHUNKS_POR_QUADRO=1
const BANK_MAX=40.0           ## distâncias de margem acima disto não mudam nenhum efeito (limita os segmentos considerados por bloco)
const MARGEM_VISTA=96.0
var vale
var chunks: Dictionary={}      # Vector2i -> Array de {p, reach, bank, phase}
var chunk_pads: Dictionary={}  # Vector2i -> Array[Vector2]
var fila: Array=[]             # blocos visíveis ainda não construídos
var t: float=0.0
var acc: float=0.0
var ice_tex: Texture2D
var cover: Array=[]
var pad_tex: Texture2D
var wet: float=0.0           # chuva recente 0..1 (aumenta a correnteza)
var _polys_bb: Array=[]
var construidos: int=0
var ms_construcao: float=0.0
const SPEED={"remanso":4.0,"corrente":14.0,"corredeira":34.0}

func setup(v) -> void:
	vale=v
	z_index=-1
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_polys_bb=[]
	for poly in vale.water_polys:
		var mn: Vector2=Vector2(1e9,1e9)
		var mx: Vector2=Vector2(-1e9,-1e9)
		for q in poly:
			mn=Vector2(minf(mn.x,q.x),minf(mn.y,q.y))
			mx=Vector2(maxf(mx.x,q.x),maxf(mx.y,q.y))
		_polys_bb.append(Rect2(mn,mx-mn))
	pad_tex=vale.decor.tex_or_null("x_vitoria_regia") if vale.decor!=null else null
	var p: String="res://art_pixellab/m15/flora/gelo_liso_v1.png"
	if ResourceLoader.exists(p):
		ice_tex=load(p) as Texture2D

## Constrói um bloco (determinístico: a semente depende só do bloco). Devolve o nº de pontos.
func _build_chunk(k: Vector2i) -> int:
	var t0: int=Time.get_ticks_usec()
	var pts: Array=[]
	var pads: Array=[]
	var rect: Rect2=Rect2(Vector2(k)*CHUNK,Vector2(CHUNK,CHUNK))
	var infl: Rect2=rect.grow(BANK_MAX)
	var rng=RandomNumberGenerator.new()
	rng.seed=1515+k.x*7919+k.y*104729
	var rng2=RandomNumberGenerator.new()
	rng2.seed=1516+k.x*6007+k.y*3001
	for i in range(vale.water_polys.size()):
		var bb: Rect2=_polys_bb[i]
		if not bb.intersects(rect):
			continue
		var poly: PackedVector2Array=vale.water_polys[i]
		var segs: Array=[]
		for j in range(poly.size()):
			var a: Vector2=poly[j]
			var b: Vector2=poly[(j+1)%poly.size()]
			if infl.intersects(Rect2(Vector2(minf(a.x,b.x),minf(a.y,b.y)),Vector2(absf(a.x-b.x),absf(a.y-b.y))),true):
				segs.append([a,b])
		var y: float=rect.position.y
		while y<rect.end.y:
			var x: float=rect.position.x
			while x<rect.end.x:
				var p: Vector2=Vector2(x+rng.randf()*STEP,y+rng.randf()*STEP)
				var ph: float=rng.randf()
				if bb.has_point(p) and Geometry2D.is_point_in_polygon(p,poly):
					var best: float=BANK_MAX
					for s in segs:
						best=minf(best,Geometry2D.get_closest_point_to_segment(p,s[0],s[1]).distance_to(p))
					var reach: int=mini(6,int(floor(p.y/BAND)))
					pts.append({"p":p,"reach":reach,"bank":best,"phase":ph})
					if _klass(reach)=="remanso" and best>9.0 and rng2.randf()<0.012:
						pads.append(p.floor())
				x+=STEP
			y+=STEP
	chunks[k]=pts
	chunk_pads[k]=pads
	construidos+=1
	ms_construcao+=float(Time.get_ticks_usec()-t0)/1000.0
	return pts.size()

## Retângulo do mundo visível agora (com margem), pelo canvas da câmera.
func _vista() -> Rect2:
	var vp: Viewport=get_viewport()
	if vp==null:
		return Rect2()
	var inv: Transform2D=vp.get_canvas_transform().affine_inverse()
	var r: Rect2=inv*vp.get_visible_rect()
	return r.grow(MARGEM_VISTA)

func _chunks_da(r: Rect2) -> Array:
	var out: Array=[]
	var x0: int=int(floor(r.position.x/CHUNK))
	var y0: int=int(floor(r.position.y/CHUNK))
	var x1: int=int(floor(r.end.x/CHUNK))
	var y1: int=int(floor(r.end.y/CHUNK))
	for cy in range(y0,y1+1):
		for cx in range(x0,x1+1):
			var k: Vector2i=Vector2i(cx,cy)
			if _tem_agua(k):
				out.append(k)
	return out

func _tem_agua(k: Vector2i) -> bool:
	var rect: Rect2=Rect2(Vector2(k)*CHUNK,Vector2(CHUNK,CHUNK))
	for bb in _polys_bb:
		if (bb as Rect2).intersects(rect):
			return true
	return false

## Constrói de imediato os blocos que cobrem r (testes, capturas e vídeo). Devolve quantos construiu.
func ensure_rect(r: Rect2) -> int:
	var n: int=0
	for k in _chunks_da(r):
		if not chunks.has(k):
			_build_chunk(k)
			n+=1
	return n

func _process(delta: float) -> void:
	if vale==null or vale.sim==null or not vale.visible:
		return
	t+=delta
	acc+=delta
	if not fila.is_empty():
		var n: int=0
		while n<CHUNKS_POR_QUADRO and not fila.is_empty():
			var k: Vector2i=fila.pop_front()
			if not chunks.has(k):
				_build_chunk(k)
				n+=1
	if acc>=0.12:                      # ~8 quadros/s: leitura pixelada, barato
		acc=0.0
		fila=[]
		for k in _chunks_da(_vista()):
			if not chunks.has(k):
				fila.append(k)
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
	var vis: Array=_chunks_da(_vista())
	var cal=vale.sim.calendar()
	var sun: float=float(cal.sun)
	var day: bool=sun>0.0
	var spd_mult: float=1.0+wet*1.2
	var light: Color=Color(1,1,1,0.55) if day else Color(0.75,0.85,1.0,0.35)
	var foam: Color=Color(0.95,0.98,1.0,0.8)
	var dark: Color=Color(0.1,0.25,0.35,0.28)
	if pad_tex!=null and (int(cal.season)<=2):
		for k in vis:
			for pp in chunk_pads.get(k,[]):
				var prc: int=mini(6,int(floor(pp.y/BAND)))
				if (float(cover[prc]) if prc<cover.size() else 0.0)<0.05:
					draw_texture(pad_tex,pp-Vector2(pad_tex.get_width()*0.5,pad_tex.get_height()*0.5))
	for k in vis:
		for q in chunks.get(k,[]):
			_draw_ponto(q,cal,day,spd_mult,light,foam,dark)

func _draw_ponto(q: Dictionary,_cal,day: bool,spd_mult: float,light: Color,foam: Color,dark: Color) -> void:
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
			return
	var show: float=fposmod(float(q.phase)*7.0+t*spd_mult*(0.6 if kl=="remanso" else 1.6 if kl=="corrente" else 3.2),1.0)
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
