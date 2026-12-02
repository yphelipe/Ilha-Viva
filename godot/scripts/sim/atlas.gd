extends RefCounted
## M17 atlas territorial em tempo de execução (IV-01/02/03/08): leitura de design/atlas_m17.json (rede viária, lotes, canais, polígonos d'água, identidade regional)
## e design/atlas_m17_camadas.json (solo, uso, habitat, água, estrada, cheia, declividade, HAND, DEM em células de 8 px, base64). Puro, sem nós, testável sem cena.
## O atlas é gerado por tools/atlas_m17.py (determinístico); o jogo só consulta. Regiões 2x2 de 1536x784 px: 1 propriedade, 2 povoado, 3 campos baixos, 4 mata alta.
const META_PATH="res://design/atlas_m17.json"
const CAM_PATH="res://design/atlas_m17_camadas.json"
const REGION_W=1536.0
const REGION_H=784.0
static var _meta: Dictionary={}
static var _cam: Dictionary={}
static var _grid: Vector2i=Vector2i.ZERO
static var _cell: float=8.0

static func meta() -> Dictionary:
	if _meta.is_empty() and FileAccess.file_exists(META_PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(META_PATH))
		if d is Dictionary:
			_meta=d
	return _meta

static func available() -> bool:
	return not meta().is_empty() and FileAccess.file_exists(CAM_PATH)

static func _layers() -> Dictionary:
	if _cam.is_empty() and FileAccess.file_exists(CAM_PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(CAM_PATH))
		if d is Dictionary:
			_grid=Vector2i(int(d.grade[0]),int(d.grade[1]))
			_cell=float(d.celula_px)
			for k in d:
				if k in ["schema","grade","celula_px","hash"]:
					continue
				_cam[k]=Marshalls.base64_to_raw(str(d[k]))
			_cam["hash"]=str(d.hash)
	return _cam

static func reset_cache() -> void:
	_meta={}
	_cam={}
	_segs=[]

static func world_size() -> Vector2:
	var m: Dictionary=meta()
	return Vector2(float(m.mundo_px[0]),float(m.mundo_px[1])) if not m.is_empty() else Vector2(REGION_W,REGION_H)

## 1 propriedade (NW), 2 povoado (NE), 3 campos baixos (SW), 4 mata alta (SE).
static func region_of(p: Vector2) -> int:
	var col: int=1 if p.x>=REGION_W else 0
	var row: int=1 if p.y>=REGION_H else 0
	return 1+col+2*row

static func region_origin(r: int) -> Vector2:
	return Vector2(REGION_W if (r==2 or r==4) else 0.0,REGION_H if r>=3 else 0.0)

static func region_key(r: int) -> String:
	return ["","propriedade","povoado","campos_baixos","mata_alta"][clampi(r,0,4)]

static func _idx(p: Vector2) -> int:
	_layers()
	var i: int=clampi(int(p.x/_cell),0,_grid.x-1)
	var j: int=clampi(int(p.y/_cell),0,_grid.y-1)
	return j*_grid.x+i

static func _byte(layer: String,p: Vector2) -> int:
	var l: Dictionary=_layers()
	if not l.has(layer):
		return 0
	return int((l[layer] as PackedByteArray)[_idx(p)])

static func soil_at(p: Vector2) -> int:
	return _byte("solo",p)
static func soil_name(p: Vector2) -> String:
	return str(meta().legendas.solo.get(str(soil_at(p)),""))
static func uso_at(p: Vector2) -> int:
	return _byte("uso",p)
static func uso_name(p: Vector2) -> String:
	return str(meta().legendas.uso.get(str(uso_at(p)),""))
static func habitat_at(p: Vector2) -> int:
	return _byte("habitat",p)
static func habitat_name(p: Vector2) -> String:
	return str(meta().legendas.habitat.get(str(habitat_at(p)),""))
static func is_water(p: Vector2) -> bool:
	return _byte("agua",p)>0
static func is_road(p: Vector2) -> bool:
	return _byte("estrada",p)>0
static func flood_risk(p: Vector2) -> bool:
	return _byte("cheia",p)>0
## Declividade em % (célula de 8 px).
static func slope_pct(p: Vector2) -> float:
	return float(_byte("declividade_pct4",p))/4.0
## Altura acima do dreno mais próximo (m).
static func hand_m(p: Vector2) -> float:
	return float(_byte("hand_cm2",p))/50.0
## Elevação em metros (DEM de 16 bits, cm acima de -5 m).
static func elev_m(p: Vector2) -> float:
	var l: Dictionary=_layers()
	if not l.has("dem_cm"):
		return 0.0
	var b: PackedByteArray=l.dem_cm
	var k: int=_idx(p)*2
	return float(int(b[k])|(int(b[k+1])<<8))/100.0-5.0

static func nodes() -> Dictionary:
	var out: Dictionary={}
	for n in meta().get("nos",[]):
		out[str(n.id)]=Vector2(float(n.x),float(n.y))
	return out

static func edges() -> Array:
	return meta().get("arestas",[])

static func lots() -> Dictionary:
	return meta().get("lotes",{})

## Menor distância do ponto a qualquer aresta da rede viária (px) e a aresta mais próxima.
static func nearest_edge(p: Vector2) -> Dictionary:
	var best: float=1e9
	var id: String=""
	for e in edges():
		var pts: Array=e.pontos
		for i in range(pts.size()-1):
			var d: float=Geometry2D.get_closest_point_to_segment(p,Vector2(float(pts[i][0]),float(pts[i][1])),Vector2(float(pts[i+1][0]),float(pts[i+1][1]))).distance_to(p)
			if d<best:
				best=d
				id=str(e.id)
	return {"dist":best,"id":id}

static var _segs: Array=[]       # [ax,ay,bx,by,meia-largura] de todas as arestas da rede (cache para consultas de folga)
static func _segments() -> Array:
	if _segs.is_empty():
		for e in edges():
			var half: float=float(e.largura_px)*0.5+6.0
			var pts: Array=e.pontos
			for i in range(pts.size()-1):
				_segs.append([float(pts[i][0]),float(pts[i][1]),float(pts[i+1][0]),float(pts[i+1][1]),half])
	return _segs

## Distância livre (px) a estradas (descontada a meia-largura), praça, lotes e água: usada para manter ruas, portas e lotes sem árvores nem decoração pesada.
static func clearance(p: Vector2) -> float:
	var best: float=1e9
	for sg in _segments():
		if p.x<minf(sg[0],sg[2])-best-sg[4] or p.x>maxf(sg[0],sg[2])+best+sg[4] or p.y<minf(sg[1],sg[3])-best-sg[4] or p.y>maxf(sg[1],sg[3])+best+sg[4]:
			continue
		best=minf(best,Geometry2D.get_closest_point_to_segment(p,Vector2(sg[0],sg[1]),Vector2(sg[2],sg[3])).distance_to(p)-sg[4])
	var n: Dictionary=nodes()
	if n.has("v_praca"):
		best=minf(best,p.distance_to(n.v_praca)-70.0)
	var lt: Dictionary=lots()
	for k in lt:
		var pe: Vector2=Vector2(float(lt[k].pe[0]),float(lt[k].pe[1]))
		var dx: float=maxf(absf(p.x-pe.x)-95.0,0.0)
		var dy: float=maxf(maxf(pe.y-34.0-p.y-150.0,0.0),maxf(p.y-pe.y-30.0,0.0))
		best=minf(best,sqrt(dx*dx+dy*dy))
	if is_water(p):
		best=minf(best,-10.0)
	return best

## Tangente de fluxo (unitária, rio abaixo) do canal mais próximo dentro de `reach` px; ZERO se não houver canal por perto (IV-08: sem "sul universal").
static func flow_dir(p: Vector2,reach: float=90.0) -> Vector2:
	var best: float=reach
	var dir: Vector2=Vector2.ZERO
	for c in meta().get("canais",[]):
		var pts: Array=c.pontos
		for i in range(pts.size()-1):
			var a: Vector2=Vector2(float(pts[i][0]),float(pts[i][1]))
			var b: Vector2=Vector2(float(pts[i+1][0]),float(pts[i+1][1]))
			var d: float=Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)
			if d<best and a!=b:
				best=d
				dir=(b-a).normalized()
	return dir

## Grafo de nós/arestas por id (ligação por extremos) e caminho mais curto por comprimento (Dijkstra simples): usado por testes de rota real.
static func route_length(a: String,b: String) -> float:
	var adj: Dictionary={}
	for e in edges():
		if str(e.de)!="" and str(e.para)!="":
			var l: float=float(e.comprimento_px)
			if not adj.has(e.de):
				adj[e.de]=[]
			if not adj.has(e.para):
				adj[e.para]=[]
			adj[e.de].append([str(e.para),l])
			adj[e.para].append([str(e.de),l])
	var dist: Dictionary={a:0.0}
	var open: Array=[a]
	while not open.is_empty():
		open.sort_custom(func(x,y): return float(dist[x])<float(dist[y]))
		var cur: String=open.pop_front()
		if cur==b:
			return float(dist[cur])
		for nb in adj.get(cur,[]):
			var nd: float=float(dist[cur])+float(nb[1])
			if not dist.has(nb[0]) or nd<float(dist[nb[0]]):
				dist[nb[0]]=nd
				if not open.has(nb[0]):
					open.append(nb[0])
	return -1.0

## Habitats da posição para a fauna regional (mesmos nomes das fichas): mapeia o habitat do atlas às chaves de qualidade usadas por fauna_ctx.
static func habitat_quality_key(p: Vector2) -> String:
	match habitat_name(p):
		"lagoa": return "lagoa"
		"margem_umida", "varzea": return "margem_umida"
		"riacho", "riacho_largo": return "riacho"
		"mata_borda": return "mata_borda"
		"mata_ampla": return "mata_ampla"
		"clareira": return "clareira"
		"pasto", "campo": return "pasto"
		"quintal": return "quintal"
		"montanha", "pedregal": return "montanha"
	return "pasto"

## Qualidade (0..1) de cada habitat das fichas na região r, pelas frações do atlas (IV-04/IV-10): campos baixos têm mais margem úmida e pedregal, mata alta é quase toda mata ampla.
## Fração f>0,02 vira qualidade 0,3+2,5f (máx. 1); chaves iguais mantêm a maior. Região 1 devolve vazio (usa os valores calibrados da propriedade).
static func region_habitats(r: int) -> Dictionary:
	var out: Dictionary={}
	if r<=1 or not available():
		return out
	var st: Dictionary=meta().get("regioes_estatisticas",{}).get(region_key(r),{})
	var map: Dictionary={"campo":"pasto","pasto":"pasto","mata_borda":"mata_borda","mata_ampla":"mata_borda","clareira":"clareira","quintal":"quintal","riacho":"riacho","riacho_largo":"riacho","margem_umida":"margem_umida","varzea":"margem_umida","lagoa":"lagoa","montanha":"montanha","pedregal":"montanha"}
	for k in st.get("habitats",{}):
		var f: float=float(st.habitats[k])
		if f>0.02 and map.has(k):
			var q: float=minf(1.0,0.3+2.5*f)
			out[map[k]]=maxf(float(out.get(map[k],0.0)),q)
	return out
