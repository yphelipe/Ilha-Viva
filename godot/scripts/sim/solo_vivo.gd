extends RefCounted
## M12 solo vivo: estados do substrato ligados à simulação existente (sem segunda simulação).
## Por célula (dentro de `soil`, nomes que NÃO terminam em C/N para não entrarem nos balanços): sand/clay/gravel (substrato, determinístico pelo relevo),
## compact (compactação 0..1, vinda do pisoteio), infil (fator de infiltração = substrato x compactação, lido por land.gd),
## eroded (kg C/m2 já deslocados). Pisoteio fino: grade `farm.solo.wear` de 96x49 (16 px) que o herói e os animais alimentam e a vegetação recupera.
## Chuva -> umidade/poça/lama -> infiltração e erosão -> serapilheira deslocada (conservando C/N) -> plantas -> animais -> matéria devolvida.
const GW=96
const GH=49
const PX=16.0
const WORLD=Vector2(1536.0,784.0)
const WEIGHT={"cow":36.0,"hen":5.0,"rooster":5.0,"fox":2.0,"rabbit":1.5,"squirrel":0.5,"cardinal":0.1}

static func _h(seed: int,x: int,y: int) -> float:
	return float((((x*73856093) ^ (y*19349663) ^ (seed*83492791)) & 0xFFFF))/65535.0

## Lazy, additive migration: old saves gain the keys on first use.
static func ensure(farm: Dictionary) -> Dictionary:
	if not farm.has("solo") or not farm.solo is Dictionary:
		var wear: PackedByteArray=PackedByteArray()
		wear.resize(GW*GH)
		farm["solo"]={"v":1,"wear":wear,"dias":0,"erodido":0.0}
	var w: int=int(farm.world.w)
	var h: int=int(farm.world.h)
	var seed: int=int(farm.world.seed)
	for i in range(farm.world.cells.size()):
		var s: Dictionary=farm.world.cells[i].soil
		if not s.has("sand"):
			var u: float=float(i%w)/float(w-1)
			var v: float=float(i/w)/float(h-1)
			var valley: float=0.49+0.14*sin(v*6.3)
			var d: float=absf(u-valley)
			var sand: float=clampf(0.50-1.1*d+0.2*(_h(seed,i%w,i/w)-0.5),0.08,0.7)       # channel deposits are sandier
			var gravel: float=clampf(0.04+0.45*d*d+0.08*_h(seed+3,i%w,i/w),0.02,0.35)     # hillslopes shed gravel
			var clay: float=maxf(0.08,1.0-sand-gravel)
			var tot: float=sand+gravel+clay
			s["sand"]=sand/tot             # texture fractions always sum to exactly 1 (normalised)
			s["gravel"]=gravel/tot
			s["clay"]=clay/tot
			s["compact"]=0.0
			s["eroded"]=0.0
			s["infil"]=infil_factor(s)
	return farm.solo

## Recompute one cell's infiltration (called when a player decision such as a drainage ditch changes the soil).
static func refresh_cell(farm: Dictionary,i: int,day: int) -> void:
	ensure(farm)
	farm.world.cells[i].soil["infil"]=infil_factor(farm.world.cells[i].soil,day)

static func infil_factor(s: Dictionary,day: int=-1) -> float:
	var ditch: float=1.0
	if day>=0 and int(s.get("dreno_ate",-1))>=day:
		ditch=1.3              # an open drainage ditch lets water leave the bed faster
	var base: float=0.75+0.9*float(s.get("sand",0.3))+0.4*float(s.get("gravel",0.1))-0.45*float(s.get("clay",0.4))
	return clampf(base*(1.0-0.55*float(s.get("compact",0.0)))*ditch,0.2,1.9)

static func wear_idx(p: Vector2) -> int:
	return clampi(int(p.y/PX),0,GH-1)*GW+clampi(int(p.x/PX),0,GW-1)

static func _wet(s: Dictionary) -> float:
	return clampf((float(s.water)-45.0)/65.0,0.0,1.0)

## Footsteps (hero or animal): adds wear in the 16 px cell and half of it in the 4 neighbours; wetter ground is damaged faster.
static func step_on(farm: Dictionary,p: Vector2,travel_px: float) -> void:
	var so: Dictionary=ensure(farm)
	var cell: Dictionary=farm.world.cells[_coarse(p)]
	var gain: float=travel_px*0.55*(0.6+1.2*_wet(cell.soil))
	var wear: PackedByteArray=so.wear
	var i: int=wear_idx(p)
	_add(wear,i,gain)
	var x: int=i%GW
	var y: int=i/GW
	for d in [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]:
		var nx: int=x+d.x
		var ny: int=y+d.y
		if nx>=0 and ny>=0 and nx<GW and ny<GH:
			_add(wear,ny*GW+nx,gain*0.5)
	so.wear=wear

static func _add(wear: PackedByteArray,i: int,gain: float) -> void:
	wear[i]=clampi(int(wear[i])+int(roundf(gain)),0,255)

static func _coarse(p: Vector2) -> int:
	return clampi(int(floorf(p.y/112.0)),0,6)*8+clampi(int(floorf(p.x/192.0)),0,7)

## Daily, BEFORE the soil step: animals trample (cows most; hens scratch bare yards), vegetation recovers worn ground, compaction and infiltration refresh.
static func daily(farm: Dictionary,fauna: Dictionary) -> void:
	var so: Dictionary=ensure(farm)
	var wear: PackedByteArray=so.wear
	for a in fauna.animals:
		if not a.alive:
			continue
		var wgt: float=float(WEIGHT.get(a.kind,1.0))
		var owned: bool=str(a.get("owner",""))!=""
		var i: int=wear_idx(Vector2(float(a.x),float(a.y)))
		var cell: Dictionary=farm.world.cells[_coarse(Vector2(float(a.x),float(a.y)))]
		_add(wear,i,wgt*(0.6+1.2*_wet(cell.soil))*(1.4 if owned else 0.6))
	var cells: Array=farm.world.cells
	var sums: PackedFloat64Array=PackedFloat64Array()
	sums.resize(cells.size())
	for i in range(wear.size()):
		var p: Vector2=Vector2((float(i%GW)+0.5)*PX,(float(i/GW)+0.5)*PX)
		var ci: int=_coarse(p)
		var s: Dictionary=cells[ci].soil
		var cover: float=clampf(float(s.plantC)/0.5,0.0,1.0)
		var rec: float=0.018+0.05*cover*(0.3+0.7*_wet(s))     # grass grows back on moist ground; bare dry ground heals slowly
		wear[i]=maxi(0,int(roundf(float(wear[i])*(1.0-rec))-(1 if int(wear[i])>0 and cover>0.4 else 0)))
		sums[ci]+=float(wear[i])
	var per: float=float(GW*GH)/float(cells.size())
	for ci in range(cells.size()):
		var s2: Dictionary=cells[ci].soil
		s2.compact=clampf(sums[ci]/per/255.0*2.2,0.0,1.0)
		s2.infil=infil_factor(s2,int(farm.world.day))
	so.wear=wear
	so.dias=int(so.dias)+1

## After the soil step: runoff on slopes carries litter (C and N together) to the lowest neighbour; bare/compacted ground loses more.
## Pure transfer inside the grid, so every carbon/nitrogen balance is unchanged.
static func after_step(farm: Dictionary) -> void:
	var so: Dictionary=ensure(farm)
	var w: int=int(farm.world.w)
	var h: int=int(farm.world.h)
	var cells: Array=farm.world.cells
	var moves: Array=[]
	for i in range(cells.size()):
		var c: Dictionary=cells[i]
		if float(c.surface)<4.0:
			continue
		var x: int=i%w
		var y: int=i/w
		var target: int=-1
		var best: float=float(c.z)
		for d in [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]:
			var nx: int=x+d.x
			var ny: int=y+d.y
			if nx<0 or ny<0 or nx>=w or ny>=h:
				continue
			var j: int=ny*w+nx
			if float(cells[j].z)<best:
				best=float(cells[j].z)
				target=j
		if target<0:
			continue
		var s: Dictionary=c.soil
		var slope: float=clampf((float(c.z)-best)/25.0,0.0,1.0)
		var cover: float=clampf(float(s.plantC)/0.5,0.0,1.0)
		var energy: float=clampf((float(c.surface)-4.0)/30.0,0.0,1.0)
		var frac: float=0.012*energy*slope*(1.15-0.8*cover+0.5*float(s.get("compact",0.0)))
		if frac<=1e-6:
			continue
		moves.append([i,target,frac])
	for m in moves:
		var s1: Dictionary=cells[m[0]].soil
		var s2: Dictionary=cells[m[1]].soil
		var dc: float=float(s1.litterC)*float(m[2])
		var dn: float=float(s1.litterN)*float(m[2])
		s1.litterC-=dc
		s1.litterN-=dn
		s2.litterC+=dc
		s2.litterN+=dn
		s1["eroded"]=float(s1.get("eroded",0.0))+dc
		so.erodido=float(so.erodido)+dc

## Textures for the renderer: coarse (8x7 RGBA float: wet, puddle, organic, sand) and wear (96x49 R8).
static func maps(farm: Dictionary) -> Dictionary:
	var so: Dictionary=ensure(farm)
	var w: int=int(farm.world.w)
	var h: int=int(farm.world.h)
	var coarse: Image=Image.create(w,h,false,Image.FORMAT_RGBAF)
	for i in range(farm.world.cells.size()):
		var c: Dictionary=farm.world.cells[i]
		var s: Dictionary=c.soil
		var organic: float=clampf((float(s.litterC)+float(s.stableC))/1.2,0.0,1.0)
		coarse.set_pixel(i%w,i/w,Color(_wet(s),clampf(float(c.surface)/14.0,0.0,1.0),organic,float(s.get("sand",0.3))))
	var wear: Image=Image.create_from_data(GW,GH,false,Image.FORMAT_R8,so.wear)
	return {"coarse":coarse,"wear":wear}

## M17: chuva e lama chegam às regiões sem células simuladas (povoado, campos baixos, mata alta). O clima é regional, então o estado é a MÉDIA das células
## da propriedade (umidade, poça, orgânico, areia) em um mapa 2x2; sem pisoteio (o povoado não tem malha de desgaste própria). Pura e determinística.
static func regional_coarse(farm: Dictionary) -> Image:
	var n: int=maxi(1,farm.world.cells.size())
	var wet: float=0.0
	var pud: float=0.0
	var org: float=0.0
	var sand: float=0.0
	for c in farm.world.cells:
		var s: Dictionary=c.soil
		wet+=_wet(s)
		pud+=clampf(float(c.surface)/14.0,0.0,1.0)
		org+=clampf((float(s.litterC)+float(s.stableC))/1.2,0.0,1.0)
		sand+=float(s.get("sand",0.3))
	var col: Color=Color(wet/float(n),pud/float(n),org/float(n),sand/float(n))
	var img: Image=Image.create(2,2,false,Image.FORMAT_RGBAF)
	img.fill(col)
	return img

static func summary(farm: Dictionary,p: Vector2) -> Dictionary:
	var c: Dictionary=farm.world.cells[_coarse(p)]
	var s: Dictionary=c.soil
	return {"umidade":snappedf(_wet(s),0.01),"poca_mm":snappedf(float(c.surface),0.1),"compactacao":snappedf(float(s.get("compact",0.0)),0.01),"infiltracao":snappedf(float(s.get("infil",1.0)),0.01),"areia":snappedf(float(s.get("sand",0.0)),0.01),"argila":snappedf(float(s.get("clay",0.0)),0.01),"cascalho":snappedf(float(s.get("gravel",0.0)),0.01),"organico_kgC_m2":snappedf(float(s.litterC)+float(s.stableC),0.01),"erodido_kgC_m2":snappedf(float(s.get("eroded",0.0)),0.001)}
