extends RefCounted
const Climate=preload("res://scripts/sim/climate.gd")
## M15 layout da propriedade (gate de level design): zonas funcionais em dados versionados (design/layout_propriedade_m15.json), clareiras e destinos para teste.
## Construções, canteiros e interiores NÃO se movem (saves/rotas/simulação); `apply` só remove árvores e pedras decorativas dentro das clareiras (pomar e pasto), no próprio `data`
## carregado pelo jogo (a simulação lê as mesmas posições de árvore, então a causalidade de sombra/umidade acompanha). Pura e testável.
const PATH="res://design/layout_propriedade_m15.json"
static var _l: Dictionary={}
static func layout() -> Dictionary:
	if _l.is_empty() and FileAccess.file_exists(PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_l=d
	return _l

const Atlas=preload("res://scripts/sim/atlas.gd")
const REGION_W=1536.0
const POVOADO_PATH_M17="res://design/povoado_planta_m17.json"
const POVOADO_PATH="res://design/povoado_planta_m16.json"
static var _pv: Dictionary={}
static func povoado() -> Dictionary:
	if _pv.is_empty():
		var path: String=POVOADO_PATH_M17 if FileAccess.file_exists(POVOADO_PATH_M17) else POVOADO_PATH
		var d=JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		if d is Dictionary:
			_pv=d
	return _pv

static func _dist_seg(p: Vector2,a: Vector2,b: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)

## Distância mínima do ponto (coordenadas LOCAIS da região 2) a estradas, praça, ruas e lotes; usada para manter o povoado livre de árvores.
## M17 (registro canônico, IV-17/P0 portas): o pé do prédio é `pe` e a porta é `porta` — as mesmas coordenadas que o atlas usa para pegadas, rotas e grafo.
## Antes, o desenho recuava o prédio 34 px (LOT_SETBACK) e recalculava a porta: sprite, colisor, porta e rota discordavam (transformação dupla). Agora há uma só fonte.
static func lot_foot(lot: Dictionary) -> Vector2:
	return Vector2(REGION_W+float(lot.pe[0]),float(lot.pe[1]))

static func lot_door(lot: Dictionary) -> Vector2:
	if lot.has("porta"):
		return Vector2(REGION_W+float(lot.porta[0]),float(lot.porta[1]))
	return lot_foot(lot)+Vector2(0,6)

## Registro de um lote: pé, porta, retângulo do colisor (80% da largura da arte × 14 px de fundo, encostado ao pé) e retângulo da arte.
static func lot_record(lot: Dictionary,art_w: float,art_h: float) -> Dictionary:
	var f: Vector2=lot_foot(lot)
	var w: float=art_w*0.8
	return {"foot":f,"door":lot_door(lot),"collider":Rect2(f+Vector2(-w*0.5,-13.0),Vector2(w,14.0)),"art":Rect2(f+Vector2(-art_w*0.5,-art_h),Vector2(art_w,art_h))}

static func village_clearance(lp: Vector2) -> float:
	var pv: Dictionary=povoado()
	var best: float=1e9
	var est: Array=pv.estrada
	for i in range(est.size()-1):
		best=minf(best,_dist_seg(lp,Vector2(float(est[i][0]),float(est[i][1])),Vector2(float(est[i+1][0]),float(est[i+1][1])))-20.0)
	for rua in pv.ruas:
		for i in range(rua.size()-1):
			best=minf(best,_dist_seg(lp,Vector2(float(rua[i][0]),float(rua[i][1])),Vector2(float(rua[i+1][0]),float(rua[i+1][1])))-12.0)
	var c: Vector2=Vector2(float(pv.praca.centro[0]),float(pv.praca.centro[1]))
	best=minf(best,lp.distance_to(c)-float(pv.praca.raio))
	for k in pv.lotes:
		var pe: Vector2=Vector2(float(pv.lotes[k].pe[0]),float(pv.lotes[k].pe[1]))
		var dx: float=maxf(absf(lp.x-pe.x)-95.0,0.0)
		var dy: float=maxf(maxf(pe.y-lp.y-170.0,0.0),maxf(lp.y-pe.y-30.0,0.0))   # prédio ao norte da rua, porta voltada para ela
		best=minf(best,sqrt(dx*dx+dy*dy))
	var l: Dictionary=pv.lagoa
	var ex: float=(lp.x-float(l.centro[0]))/(float(l.rx)+34.0)
	var ey: float=(lp.y-float(l.centro[1]))/(float(l.ry)+34.0)
	best=minf(best,(sqrt(ex*ex+ey*ey)-1.0)*60.0)
	return best

static func zone_of(p: Vector2,margin: float=0.0) -> String:
	var z: Dictionary=layout().get("zonas",{})
	for id in z:
		var r: Array=z[id].rect
		if p.x>=float(r[0])-margin and p.x<=float(r[2])+margin and p.y>=float(r[1])-margin and p.y<=float(r[3])+margin:
			return str(id)
	return "mata"

static func is_clearing(p: Vector2) -> bool:
	var z: Dictionary=layout().get("zonas",{})
	var id: String=zone_of(p)
	return id!="mata" and bool(z[id].get("clareira",false))

## M16: segmentos de cerca soltos (sem função) na frente do quintal da casa.
const STRAY_FENCES=[Vector2i(630,479),Vector2i(683,476),Vector2i(736,473)]

## Remove árvores e pedras decorativas dentro das clareiras. Retorna o relatório {arvores,pedras}.
static func apply(data: Dictionary) -> Dictionary:
	var rep: Dictionary={"arvores":0,"pedras":0}
	if layout().is_empty():
		return rep
	var keep_sprites: Array=[]
	var gone: Dictionary={}
	for e in data.sprites:
		if e.has("tree") and is_clearing(Vector2(float(e.x),float(e.y))):
			gone["%d,%d" % [int(e.x),int(e.y)]]=true
			rep.arvores+=1
		else:
			keep_sprites.append(e)
	# M16: cercas sem função (segmentos soltos à beira da estrada, sem cercar nada) são removidas; as da horta e do pátio ficam
	var cut: Array=[]
	for e in keep_sprites:
		if e.has("fence") and STRAY_FENCES.has(Vector2i(int(e.fence[0]),int(e.fence[1]))):
			cut.append(e)
	for e in cut:
		keep_sprites.erase(e)
	rep["cercas_removidas"]=cut.size()
	data.sprites=keep_sprites
	var keep_solid: Array=[]
	for s in data.solid:
		var key: String="%d,%d" % [int(s.x),int(s.y)]
		var nm: String=str(s.get("name",""))
		if (nm=="tree" and gone.has(key)):
			continue
		if nm=="cerca" and STRAY_FENCES.has(Vector2i(int(s.x),int(s.y))):
			continue
		if nm=="pedra" and is_clearing(Vector2(float(s.x),float(s.y))):
			rep.pedras+=1
			continue
		keep_solid.append(s)
	data.solid=keep_solid
	rep["povoado_arvores"]=_apply_povoado(data)
	return rep

## Região 2 (povoado): amplia o mundo para 3072 px, acrescenta a lagoa como corpo d'água e planta a mata ao redor do povoado (centro livre), com sólidos de tronco.
static func _apply_povoado(data: Dictionary) -> int:
	var pv: Dictionary=povoado()
	if pv.is_empty():
		return 0
	if Atlas.available() and int(pv.get("schema",1))>=2:
		return _apply_atlas(data)
	data.size=[int(pv.tamanho_mundo[0]),int(pv.tamanho_mundo[1])]
	var l: Dictionary=pv.lagoa
	var pond: Array=[]
	for i in range(48):
		var a: float=TAU*float(i)/48.0
		pond.append([REGION_W+float(l.centro[0])+cos(a)*float(l.rx),float(l.centro[1])+sin(a)*float(l.ry)])
	data.river_polys.append(pond)
	# modelos de árvore por tipo (cópia da entrada existente, deslocada)
	var model: Dictionary={}
	for e in data.sprites:
		if e.has("tree") and not model.has(int(e.tree)):
			model[int(e.tree)]=e
	var made: int=0
	var cell: float=44.0
	var gy: int=0
	var cy: float=26.0
	while cy<float(pv.tamanho[1])-18.0:
		var cx: float=26.0
		while cx<float(pv.tamanho[0])-18.0:
			var h1: float=Climate.hash01(2616,int(cx),int(cy)*3+1)
			var h2: float=Climate.hash01(2616,int(cx)*5+2,int(cy))
			var h3: float=Climate.hash01(2616,int(cx)+int(cy)*7,9)
			var lp: Vector2=Vector2(cx+h1*cell*0.8,cy+h2*cell*0.8)
			var clear: float=village_clearance(lp)
			var keep: float=0.0 if clear<18.0 else clampf((clear-18.0)/140.0,0.0,1.0)*0.9+0.08
			if h3<keep*0.62:
				var ty: int=int(h1*3.0)%3
				var m: Dictionary=model[ty]
				var wp: Vector2=Vector2(REGION_W+lp.x,lp.y)
				var e2: Dictionary=m.duplicate(true)
				e2.x=wp.x
				e2.y=wp.y
				e2.left=wp.x-(float(m.x)-float(m.left))
				e2.top=wp.y-(float(m.y)-float(m.top))
				data.sprites.append(e2)
				data.solid.append({"x":wp.x,"y":wp.y,"hw":7,"depth":5,"name":"tree"})
				made+=1
			cx+=cell
		cy+=cell
	return made

## M17: mundo 2x2 pelo atlas. Água das regiões 2–4 vem do contorno do atlas (rios, ribeirão, riacho da serra, lagoa por bacia) e a mata é plantada por HABITAT
## (mata ampla/borda/montanha densas; campo, pasto, várzea e pedregal quase limpos), longe de ruas, praça, lotes e água. A região 1 não muda.
const DENS_HAB={"mata_ampla":0.88,"mata_borda":0.5,"montanha":0.28,"clareira":0.10,"pasto":0.03,"campo":0.05,"varzea":0.025,"pedregal":0.05,"quintal":0.0,"margem_umida":0.08,"riacho":0.02,"riacho_largo":0.0,"lagoa":0.0}
static func _apply_atlas(data: Dictionary) -> int:
	var sz: Vector2=Atlas.world_size()
	data.size=[int(sz.x),int(sz.y)]
	data["regional_water_start"]=data.river_polys.size()
	for a in Atlas.meta().agua:
		data.river_polys.append(a.poligono)
	var model: Dictionary={}
	for e in data.sprites:
		if e.has("tree") and not model.has(int(e.tree)):
			model[int(e.tree)]=e
	var made: int=0
	var cell: float=54.0
	var cy: float=26.0
	while cy<sz.y-18.0:
		var cx: float=26.0
		while cx<sz.x-18.0:
			var h1: float=Climate.hash01(2617,int(cx),int(cy)*3+1)
			var h2: float=Climate.hash01(2617,int(cx)*5+2,int(cy))
			var h3: float=Climate.hash01(2617,int(cx)+int(cy)*7,9)
			var wp: Vector2=Vector2(cx+h1*cell*0.8,cy+h2*cell*0.8)
			if Atlas.region_of(wp)!=1:
				var dens: float=float(DENS_HAB.get(Atlas.habitat_name(wp),0.05))
				if dens>0.0 and not Atlas.is_water(wp):
					var clear: float=Atlas.clearance(wp)
					var keep: float=0.0 if clear<20.0 else clampf((clear-20.0)/120.0,0.0,1.0)*dens
					if h3<keep:
						var ty: int=int(h1*3.0)%3
						var m: Dictionary=model[ty]
						var e2: Dictionary=m.duplicate(true)
						e2.x=wp.x
						e2.y=wp.y
						e2.left=wp.x-(float(m.x)-float(m.left))
						e2.top=wp.y-(float(m.y)-float(m.top))
						data.sprites.append(e2)
						data.solid.append({"x":wp.x,"y":wp.y,"hw":7,"depth":5,"name":"tree"})
						made+=1
			cx+=cell
		cy+=cell
	return made
