extends RefCounted
## M05 world depth: layered vegetation by season, creek margin, tools/objects,
## night lights and directional tree shadows. Presentation only; placement is a
## deterministic function of the map (same seed -> same meadow), validated against
## buildings, garden, river, trees and the painted ground (grass pixels only).
const Layout=preload("res://scripts/sim/layout_m15.gd")
const Atlas=preload("res://scripts/sim/atlas.gd")
const Climate=preload("res://scripts/sim/climate.gd")
const SEED=4801
var vale
var man: Dictionary={}
var items: Array=[]          ## {node, kind, v, site}
var lights: Array=[]
var shadows: Array=[]
var placed: Dictionary={}
var ground_img: Image
var no_go: Array=[]
var corredores: Array=[]          # M18: faixas porta→trilha reservadas
var solids: Array=[]
var cistern_node: Node2D
var bucket_node: Node2D
var can_node: Node2D
var shadow_tex: Texture2D
var last_hour: int=-1

func tex(name: String) -> Texture2D:
	return vale._texture(man.sprites[name].file)

## Textura opcional (ativos M15 que podem faltar em builds sem a arte): null quando o nome não existe no atlas.
func tex_or_null(name: String) -> Texture2D:
	return tex(name) if man.sprites.has(name) else null

func _sprite(parent: Node,name: String,pos: Vector2) -> Node2D:
	var node=Node2D.new()
	node.position=pos
	parent.add_child(node)
	var sp=Sprite2D.new()
	sp.texture=tex(name)
	sp.centered=false
	var a: Array=man.sprites[name].anchor
	sp.position=Vector2(-float(a[0]),-float(a[1]))
	node.add_child(sp)
	return node

func _is_grass(p: Vector2) -> bool:
	var x=int(p.x)
	var y=int(p.y)
	if x<6 or y<6 or x>=ground_img.get_width()-6 or y>=ground_img.get_height()-6:
		return false
	var c=ground_img.get_pixel(x,y)
	return c.g>=c.r-0.02 and c.g>c.b+0.10

func _free(p: Vector2,margin: float,garden_ok: bool=false) -> bool:
	if not _is_grass(p):
		return false
	if not garden_ok and p.x>790 and p.x<1125 and p.y>455 and p.y<700:
		return false
	for poly in no_go:
		if Geometry2D.is_point_in_polygon(p,poly):
			return false
	for s in solids:
		if absf(p.x-s.x)<s.hw+margin and p.y>s.y-s.depth-margin and p.y<s.y+margin:
			return false
	return true

func setup(v) -> void:
	vale=v
	man=JSON.parse_string(FileAccess.get_file_as_string("res://data/world_art.json"))
	ground_img=vale._texture("ground1_s0.png" if ResourceLoader.exists("res://data/ground1_s0.png") else "ground_s0.png").get_image()
	if float(vale.data.size[0])>1536.0 and ResourceLoader.exists("res://data/ground2_s0.png"):
		# M17: imagem de consulta do chão = as 4 regiões em 2x2 (grama/estrada/água para posicionar decoração)
		var w1: int=ground_img.get_width()
		var h1: int=ground_img.get_height()
		var both: Image=Image.create(w1*2,h1*(2 if float(vale.data.size[1])>float(h1)+1.0 else 1),false,Image.FORMAT_RGBA8)
		both.blit_rect(ground_img,Rect2i(Vector2i.ZERO,ground_img.get_size()),Vector2i.ZERO)
		for rid in [2,3,4]:
			var gp: String="res://data/ground%d_s0.png" % rid
			if ResourceLoader.exists(gp):
				var gi: Image=(load(gp) as Texture2D).get_image()
				gi.convert(Image.FORMAT_RGBA8)
				both.blit_rect(gi,Rect2i(Vector2i.ZERO,gi.get_size()),Vector2i(w1 if (rid==2 or rid==4) else 0,h1 if rid>=3 else 0))
		ground_img=both
	for id in vale.rooms:
		var inflated=Geometry2D.offset_polygon(vale.rooms[id].polygon,16.0)
		if not inflated.is_empty():
			no_go.append(inflated[0])
	for e in vale.data["solid"]:
		solids.append({"x":e.x,"y":e.y,"hw":e.hw,"depth":e.depth})
	for poly in vale.data["river_polys"]:
		var pts=PackedVector2Array()
		for q in poly:
			pts.append(Vector2(q[0],q[1]))
		var grown=Geometry2D.offset_polygon(pts,7.0)
		if not grown.is_empty():
			no_go.append(grown[0])
	_corredores_de_acesso()
	_make_shadow_tex()
	_scatter()
	_creek()
	_objects()
	_extras_m15()
	_povoado_m16()
	_cerca_viva_m16()
	_lights()
	_tree_shadows()

## M18: faixa reservada porta → trilha. Nenhum objeto, pedra, arbusto ou entulho nasce diante de uma porta (largura 44 px, profundidade 76 px, para fora do cômodo).
func _corredores_de_acesso() -> void:
	if not ("interior" in vale) or typeof(vale.interior)!=TYPE_DICTIONARY:
		return
	for id in vale.interior:
		var lay: Dictionary=vale.interior[id]
		if not lay.has("door") or not lay.has("floor"):
			continue
		var da: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
		var db: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
		var mid: Vector2=(da+db)*0.5
		var fl: Array=lay.floor
		var fora: Vector2=-(Vector2(fl[3][0],fl[3][1])-Vector2(fl[0][0],fl[0][1])).normalized()
		var lado: Vector2=(db-da).normalized()
		var meia: float=maxf(22.0,da.distance_to(db)*0.5+6.0)
		var poly: PackedVector2Array=PackedVector2Array([mid-lado*meia,mid+lado*meia,mid+lado*meia+fora*76.0,mid-lado*meia+fora*76.0])
		no_go.append(poly)
		corredores.append(poly)

func _h(i: int,k: int) -> float:
	return Climate.hash01(SEED,i,100+k)

const TUFO_CORTE: float=0.35
func _perto_de_predio(p: Vector2,folga: float) -> bool:
	for b in vale.data.buildings:
		var cs: Array=b.corners
		var pts: PackedVector2Array=PackedVector2Array()
		for c in cs:
			pts.append(Vector2(float(c[0]),float(c[1])))
		if Geometry2D.is_point_in_polygon(p,pts):
			return true
		for i in range(pts.size()):
			var q: Vector2=Geometry2D.get_closest_point_to_segment(p,pts[i],pts[(i+1)%pts.size()])
			if q.distance_to(p)<folga:
				return true
	return false

func _scatter() -> void:
	var wk: float=minf(float(vale.data.size[0])/1536.0*float(vale.data.size[1])/784.0,2.4)         # M17: metas por área, limitadas (o mundo cresceu 4x; a densidade cai por habitat e orçamento de nós)
	var plan=[["tuft",int(560.0*wk),7],["flower",int(260.0*wk),11],["fern",int(55.0*wk),13],["bush",int(26.0*wk),17],["rock",int(18.0*wk),19]]
	var idx=0
	for entry in plan:
		var kind: String=entry[0]
		var want: int=entry[1]
		var got=0
		var tries=0
		while got<want and tries<want*30:
			tries+=1
			idx+=1
			var p=Vector2(30+_h(idx,1)*(float(vale.data.size[0])-60),30+_h(idx,2)*(float(vale.data.size[1])-60))
			var margin=8.0 if kind=="tuft" or kind=="flower" else 16.0
			if not _free(p,margin):
				continue
			if not _zone_allows(kind,p,_h(idx,6)):
				continue
			if kind=="bush" or kind=="rock":
				# M18: arbustos/pedras do espalhamento nunca ocupam o mesmo ponto de outro objeto sólido já posto
				var dup=false
				for it in items:
					if it.kind in ["bush","rock"] and it.node.position.distance_to(p.round())<10.0:
						dup=true
						break
				if dup:
					continue
			if kind=="fern":
				# ferns grow in tree shade: near a canopy
				var near=false
				for t in vale.trees:
					if t.node.position.distance_to(p)<46.0:
						near=true
						break
				if not near:
					continue
			var v=int(_h(idx,3)*24)
			# Issue #4 (composição): o gramado deixa de ser ruído uniforme. 35% dos tufos saem (mesma semente: a sequência dos demais objetos NÃO muda) e nenhum tufo
			# nasce no halo de 22 px das construções (leitura do pé da fachada, calçada e espaço de circulação).
			if kind=="tuft" and (_h(idx,8)<TUFO_CORTE or _perto_de_predio(p,22.0)):
				got+=1
				continue
			var parent: Node2D=vale.ground if kind in ["tuft","flower"] else vale.actors
			var node=_sprite(parent,_name_for(kind,v,0),p.round())
			if kind in ["tuft","flower"]:
				node.z_index=0
			items.append({"node":node,"kind":kind,"v":v,"r":_h(idx,5)})
			if kind=="rock":
				_solid_base(node,0.7,6.0)
			elif kind=="bush":
				_solid_base(node,0.6,6.0)
			got+=1
		placed[kind]=got

## M15 regras de vegetação por zona do layout: flores no pasto e no pomar (poucas nas bordas), nada de flor/arbusto/samambaia na horta e no pátio, arbusto/samambaia/pedra só na mata ou em borda de pasto.
func _zone_allows(kind: String,p: Vector2,r: float) -> bool:
	if Atlas.available() and Atlas.region_of(p)!=1 and Layout.zone_of(p)!="povoado" and Layout.zone_of(p)!="lagoa_regiao":
		return _habitat_allows(kind,p,r)
	var z: String=Layout.zone_of(p)
	match kind:
		"flower":
			if z=="povoado":
				return r<0.22
			if z=="horta" or z=="patio":
				return false
			if z=="pasto" or z=="pomar":
				return true
			return r<(0.18 if z=="quintal" else 0.42)
		"tuft":
			return z!="horta"
		"bush":
			if z=="povoado":
				return false
			return z=="mata" or (z=="pasto" and r<0.2)
		"fern":
			return z=="mata"
		"rock":
			return z=="mata" or (z=="pasto" and r<0.3)
	return true

## M17: regras de vegetação por HABITAT do atlas (regiões 2–4 fora do núcleo do povoado): cada região tem sua própria vegetação, não a mesma receita.
func _habitat_allows(kind: String,p: Vector2,r: float) -> bool:
	var h: String=Atlas.habitat_name(p)
	if Atlas.is_road(p) or Atlas.is_water(p):
		return false
	match kind:
		"tuft":
			return r<float({"pasto":1.0,"campo":1.0,"clareira":0.9,"varzea":0.8,"mata_borda":0.5,"mata_ampla":0.22,"pedregal":0.3,"montanha":0.25,"margem_umida":0.7}.get(h,0.4))
		"flower":
			return r<float({"pasto":0.5,"campo":0.45,"clareira":0.6,"margem_umida":0.35,"varzea":0.15,"mata_borda":0.12}.get(h,0.03))
		"bush":
			return r<float({"mata_borda":0.5,"mata_ampla":0.35,"clareira":0.25,"pedregal":0.1,"montanha":0.2,"pasto":0.04}.get(h,0.02))
		"fern":
			return h=="mata_ampla" or h=="mata_borda" or (h=="montanha" and r<0.5)
		"rock":
			return r<float({"pedregal":0.9,"montanha":0.5,"mata_ampla":0.15,"mata_borda":0.12,"pasto":0.03}.get(h,0.02))
	return true

## M18: margem em agrupamentos ecológicos (célula de 56 px sorteia a família), densidade variável, espelhamento e clareiras; juncos altos do desenho antigo só como acento raro.
const MARGEM_FAMILIAS=[
	["taboa_dupla","junco_baixo","taboa_dupla"],
	["junco_baixo","capim_arqueado","junco_baixo"],
	["iris_amarelo","capim_arqueado","junco_baixo"],
	["pedras_musgo","junco_baixo","galho_caido"],
	["capim_arqueado","capim_arqueado","taboa_dupla"],
]
const MARGEM_FIXAS=["pedras_musgo","galho_caido"]

var margem_fixas_pos: Array=[]
func _creek() -> void:
	var reeds=0
	var rocks=0
	var n=0
	for poly in vale.data["river_polys"]:
		for i in range(0,poly.size(),6):
			n+=1
			var q: Array=poly[i]
			var p=Vector2(q[0],q[1])+Vector2((_h(n,5)-0.5)*5.0,(_h(n,6)-0.5)*3.0)
			if absf(p.y-415.0)<44.0 and absf(p.x-543.0)<90.0:
				continue
			if not _is_grass(p+Vector2(0,0)) and not _near_bank(p):
				continue
			var cx: int=int(floor(p.x/56.0))
			var cy: int=int(floor(p.y/56.0))
			var cel: float=Climate.hash01(SEED,cx*131+cy*7,181)
			var dens: float=0.25+0.75*Climate.hash01(SEED,cx*17+cy*29,182)          # clareiras e trechos densos
			var r=_h(n,7)
			if r>dens*0.8:
				continue
			if r<0.04:
				var node0=_sprite(vale.actors,_name_for("reed",int(_h(n,8)*2),0),p.round())
				items.append({"node":node0,"kind":"reed","v":int(_h(n,8)*2)})
				reeds+=1
				continue
			var fam: Array=MARGEM_FAMILIAS[int(cel*MARGEM_FAMILIAS.size())%MARGEM_FAMILIAS.size()]
			var fid: String=fam[int(_h(n,9)*fam.size())%fam.size()]
			var nm: String=_m_name(fid,0)
			if not man.sprites.has(nm):
				continue
			if fid in MARGEM_FIXAS:
				var dup: bool=false
				for pp in margem_fixas_pos:
					if (pp as Vector2).distance_to(p)<10.0:       # polígonos de rio vizinhos repetem pontos da emenda: uma pedra/galho por lugar
						dup=true
						break
				if dup:
					continue
				margem_fixas_pos.append(p.round())
			var node=_sprite(vale.actors,nm,p.round())
			if _h(n,10)<0.5:
				var sp0: Sprite2D=node.get_child(0)
				sp0.flip_h=true
				sp0.position.x=-(float(sp0.texture.get_width())-float(man.sprites[nm].anchor[0]))
			items.append({"node":node,"kind":"margem","id":fid,"v":0})
			if fid in MARGEM_FIXAS:
				_solid_base(node,0.8,5.0)
				rocks+=1
			else:
				reeds+=1
	placed["reed"]=reeds
	placed["bank_rock"]=rocks

func _m_name(id: String,season: int) -> String:
	return "mg_%s" % id if id in MARGEM_FIXAS else "mg_%s_%d" % [id,season]

func _near_bank(p: Vector2) -> bool:
	for dx in [-6,6]:
		if _is_grass(p+Vector2(dx,0)):
			return true
	return false

func _name_for(kind: String,v: int,season: int) -> String:
	match kind:
		"tuft": return "tuft_%d_%d" % [season,v%4]
		"flower": return "flower_%d_%d_%d" % [season,v%FLOWER_SPECIES[clampi(season,0,3)],(v/8)%2]
		"fern": return "fern_%d" % season
		"bush":
			var bv: int=v%4          # M18 lote 3: família de 4 arbustos (antigo, floral, largo, espinhoso)
			return "bush_%d" % season if bv==0 else "bush_%d_%d" % [season,bv]
		"reed": return "reed_%d_%d" % [season,v%2]
		"rock": return "rock_%d" % (v%3)
	return ""

## M14: espécies por estação (nº de variedades) e densidade: primavera plena e variada; verão menos; outono ásteres esparsos; inverno raras campânulas.
const FLOWER_SPECIES=[10,8,8,3]
const FLOWER_DENSITY=[1.0,0.55,0.22,0.07]

func _flower_on(season: int,it: Dictionary) -> bool:
	return float(it.get("r",0.0))<FLOWER_DENSITY[clampi(season,0,3)]

## M15: árvores, arbustos com frutos, gramíneas e raízes novos (PixelLab) em habitats coerentes: pomar perto da casa, nogueira em clareira, salgueiro na margem do córrego,
## árvore morta na borda, amoreiras e arbustos de baga na cerca viva, capim alto no pasto. Posições por semente (determinístico), livres de colisão; copas com tronco sólido.
const EXTRAS=[
	["macieira",Vector2(1195,545),true],["macieira",Vector2(1262,505),true],["nogueira",Vector2(1190,255),true],["arvore_morta",Vector2(1330,640),true],
	["amoreira",Vector2(640,560),false],["amoreira",Vector2(1010,250),false],["arbusto_baga",Vector2(1255,470),false],["arbusto_baga",Vector2(585,310),false],
	["capim_alto",Vector2(1040,520),false],["capim_alto",Vector2(1130,610),false],["capim_alto",Vector2(1210,330),false],["capim_alto",Vector2(740,610),false],
	["capim_ralo",Vector2(910,520),false],["capim_ralo",Vector2(840,590),false],["raizes",Vector2(1180,262),false],["abrigo_pasto",Vector2(1492,232),true],["poco_pedra",Vector2(950,425),true],
]
func _extras_m15() -> void:
	var made: int=0
	for e in EXTRAS:
		var id: String=str(e[0])
		var nm: String="x_%s_0" % id if man.sprites.has("x_%s_0" % id) else "x_%s" % id
		if not man.sprites.has(nm):
			continue
		var tall: bool=bool(e[2])
		var p: Vector2=_spot(e[1],14.0 if tall else 8.0)
		if p==Vector2.INF:
			placed["skipped_x_"+id]=int(placed.get("skipped_x_"+id,0))+1
			continue
		var node=_sprite(vale.actors,nm,p.round())
		if not tall and (id=="amoreira" or id=="arbusto_baga"):
			_solid_base(node,0.6,6.0)
		if tall:
			var bw: float=10.0
			if id=="pedra_grande":
				bw=18.0
			elif id=="abrigo_pasto" or id=="poco_pedra":
				bw=float(tex(nm).get_width())*0.6          # pegada da construção (abrigo de pastagem e poço), não o retângulo todo do sprite
			_solid_box(p+Vector2(0,-3),Vector2(bw,6 if id!="abrigo_pasto" else 14))
		items.append({"node":node,"kind":"x","id":id,"v":0})
		made+=1
	# salgueiro na margem do córrego (trecho de remanso), de frente para a água
	if man.sprites.has("x_salgueiro_0"):
		var pts: Array=vale.data["river_polys"][0]
		var q=pts[int(pts.size()*0.62)]
		var wp: Vector2=_spot(Vector2(q[0]+26.0,q[1]),14.0)
		if wp!=Vector2.INF:
			var wn=_sprite(vale.actors,"x_salgueiro_0",wp.round())
			_solid_box(wp+Vector2(0,-3),Vector2(10,5))
			items.append({"node":wn,"kind":"x","id":"salgueiro","v":0})
			made+=1
	placed["x_m15"]=made

## M16: a horta é cercada de verdade: cercas de madeira ao norte e ao sul (já existentes) e cerca viva (arbustos) a oeste e a leste, com um portão de 40 px a oeste (lado do córrego).
func _cerca_viva_m16() -> void:
	var made: int=0
	var v: int=0
	for sx in [802.0,1106.0]:
		var y: float=494.0
		while y<=646.0:
			var gate: bool=sx<900.0 and y>=556.0 and y<=598.0
			if not gate:
				var p: Vector2=Vector2(sx,y)
				var node=_sprite(vale.actors,_name_for("bush",v,0),p.round())
				_solid_box(p+Vector2(0,-2),Vector2(18,6))
				items.append({"node":node,"kind":"bush","v":v,"r":0.5})
				v+=7
				made+=1
			y+=31.0
	placed["cerca_viva_m16"]=made

## M16: construções do povoado (arte PixelLab m15/build) nos lotes da planta: pé ao norte da rua, porta voltada para ela, pegada sólida na base (80% da largura, 14 px de fundo).
func _povoado_m16() -> void:
	var pv: Dictionary=Layout.povoado()
	if pv.is_empty():
		return
	var made: int=0
	for k in pv.lotes:
		var lot: Dictionary=pv.lotes[k]
		var nm: String="x_%s" % lot.arte
		if not man.sprites.has(nm):
			placed["skipped_lote_"+str(k)]=1
			continue
		var base: Vector2=Layout.lot_foot(lot).round()
		var node=_sprite(vale.actors,nm,base)
		var rec: Dictionary=Layout.lot_record(lot,float(tex(nm).get_width()),float(tex(nm).get_height()))
		var col: Rect2=rec.collider
		if vale.rooms.has(str(k)):
			vale.rooms[str(k)].closed.append(node)          # M18 P0b: a pegada física são as paredes da sala (vão só na porta); a fachada some com o herói dentro
		else:
			_solid_box(col.position+col.size*0.5,col.size)
		items.append({"node":node,"kind":"x","id":str(lot.arte),"v":0})
		vale.village_doors[str(k)]=rec.door
		made+=1
	for pc in pv.pocos:
		if man.sprites.has("x_poco_pedra"):
			var wp: Vector2=Vector2(Layout.REGION_W+float(pc[0]),float(pc[1]))
			var wn=_sprite(vale.actors,"x_poco_pedra",wp.round())
			_solid_box(wp+Vector2(0,-3),Vector2(16,6))
			items.append({"node":wn,"kind":"x","id":"poco_pedra","v":0})
			made+=1
	placed["povoado_m16"]=made

func _x_name(id: String,season: int) -> String:
	var seasonal: String="x_%s_%d" % [id,season]
	return seasonal if man.sprites.has(seasonal) else "x_%s" % id

func set_season(season: int) -> void:
	for it in items:
		var kind: String=it.kind
		if kind=="rock" or kind=="rockfix":
			continue
		var sp: Sprite2D=it.node.get_child(0)
		if kind=="margem":
			var mn: String=_m_name(str(it.id),season)
			if man.sprites.has(mn):
				var ma: Array=man.sprites[mn].anchor
				var flip: bool=sp.flip_h
				sp.texture=tex(mn)
				sp.position.x=-(float(sp.texture.get_width())-float(ma[0])) if flip else -float(ma[0])
				sp.position.y=-float(ma[1])
			continue
		if kind=="x":
			var xn: String=_x_name(str(it.id),season)
			var xa: Array=man.sprites[xn].anchor
			sp.texture=tex(xn)
			sp.position=Vector2(-float(xa[0]),-float(xa[1]))
			# capim alto só no verão e no outono; ralo sempre; frutos aparecem nas estações quentes pela própria arte
			if str(it.id)=="capim_alto":
				it.node.visible=season==1 or season==2
			continue
		if kind=="flower":
			it.node.visible=_flower_on(season,it)
			if it.node.visible:
				var fname: String=_name_for(kind,it.v,season)
				if man.sprites.has(fname):
					var fa: Array=man.sprites[fname].anchor
					sp.texture=tex(fname)
					sp.position=Vector2(-float(fa[0]),-float(fa[1]))
					# M15: plantas altas (>= 20 px: girassol) entram na camada com profundidade, para o protagonista passar atrás/à frente conforme a posição
					var tall: bool=sp.texture!=null and sp.texture.get_height()>=20
					var want: Node=vale.actors if tall else vale.ground
					if it.node.get_parent()!=want:
						it.node.reparent(want,true)
			continue
		var name=_name_for(kind,it.v,season)
		var a: Array=man.sprites[name].anchor
		sp.texture=tex(name)
		sp.position=Vector2(-float(a[0]),-float(a[1]))

func _spot(want: Vector2,margin: float) -> Vector2:
	if _free(want,margin,true):
		return want
	for r in [8,14,20,28,36]:
		for a in range(12):
			var p=want+Vector2.from_angle(a*TAU/12.0)*r
			if _free(p,margin,true):
				return p
	return Vector2.INF

## M18: colisão física das peças sólidas de decoração (pedra, arbusto, galho, pedras de margem) num único StaticBody2D compartilhado (um corpo, N formas): barato no boot e sem peça atravessável.
var corpo_solidos: StaticBody2D
func _solid_base(node: Node2D,fator: float=0.7,fundo: float=6.0) -> void:
	if corpo_solidos==null:
		corpo_solidos=StaticBody2D.new()
		corpo_solidos.name="SolidosDecor"
		vale.add_child(corpo_solidos)
	var sp: Sprite2D=node.get_child(0)
	var w: float=maxf(6.0,float(sp.texture.get_width())*fator)
	var cs: CollisionShape2D=CollisionShape2D.new()
	var rect: RectangleShape2D=RectangleShape2D.new()
	rect.size=Vector2(w,fundo)
	cs.shape=rect
	cs.position=node.position+Vector2(0,-fundo*0.5)
	corpo_solidos.add_child(cs)

func _solid_box(center: Vector2,size: Vector2) -> void:
	vale._box(center,size)

var objetos: Array=[]      ## M18: objetos de cena (barril, caixote, tora...) para a auditoria de sobreposição
func _objects() -> void:
	# Issue #4: o rack de ferramentas do depósito agora faz parte da arte do prédio (reparado_b); o objeto solto duplicava e cobria a fachada.
	var specs=[["barrel_0",Vector2(878,468),Vector2(12,6)],["bucket_1",Vector2(940,474),Vector2.ZERO],["watering_can",Vector2(888,520),Vector2.ZERO],
		["crate",Vector2(1150,396),Vector2(14,6)],["scarecrow",Vector2(1010,596),Vector2(6,4)],["wheelbarrow",Vector2(722,452),Vector2(18,6)],
		["log",Vector2(420,300),Vector2.ZERO],["log",Vector2(1300,540),Vector2.ZERO],
		["woodpile",Vector2(690,395),Vector2(20,6)],["haybale",Vector2(1120,335),Vector2(18,6)],["bench",Vector2(850,405),Vector2(26,6)]]
	var lay: Dictionary=Layout.layout().get("objetos_por_funcao",{})
	var used_log: bool=false
	for s in specs:
		var want: Vector2=s[1]
		if lay.has(s[0]) and not (s[0]=="log" and used_log):
			want=Vector2(float(lay[s[0]].perto[0]),float(lay[s[0]].perto[1]))      # M15: objeto perto da sua atividade
			if s[0]=="log":
				used_log=true
		var p=_spot(want,10.0)
		if p==Vector2.INF:
			placed["skipped_"+s[0]]=1
			continue
		var node=_sprite(vale.actors,s[0],p.round())
		objetos.append({"id":s[0],"p":p.round()})
		if s[0]=="log":
			_solid_base(node,0.85,6.0)
		if s[2]!=Vector2.ZERO:
			_solid_box(p+Vector2(0,-s[2].y/2.0),s[2])
		match s[0]:
			"barrel_0":
				cistern_node=node
			"bucket_1":
				bucket_node=node
			"watering_can":
				can_node=node
		placed[s[0]]=int(placed.get(s[0],0))+1

func _lights() -> void:
	var glow: Texture2D=tex("glow")
	var spots: Array=[]
	for b in vale.data.buildings:
		if b.id in ["casa","celeiro"]:
			var a=vale._v(b.corners[0])
			var f=vale._v(b.corners[1])
			var door: Vector2=a.lerp(f,(float(b.door[0])+float(b.door[1]))*0.5)
			var normal: Vector2=Vector2(f.y-a.y,a.x-f.x).normalized()
			spots.append(door-normal*11.0)
	spots.append(Vector2(905,472))
	for p in spots:
		var q=_spot(p+Vector2(10,0),4.0)
		if q==Vector2.INF:
			q=p
		var lantern=_sprite(vale.actors,"lantern",q.round())
		var l=PointLight2D.new()
		l.texture=glow
		l.texture_scale=2.4
		l.color=Color(1.0,0.78,0.46)
		l.energy=0.0
		l.position=q+Vector2(4,-20)
		vale.add_child(l)
		lights.append(l)
		placed["lantern"]=int(placed.get("lantern",0))+1

func _make_shadow_tex() -> void:
	var w=64
	var h=22
	var img=Image.create(w,h,false,Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			var dx=(x+0.5-w/2.0)/(w/2.0)
			var dy=(y+0.5-h/2.0)/(h/2.0)
			var d=dx*dx+dy*dy
			if d<=0.5:
				img.set_pixel(x,y,Color(0.06,0.09,0.05,0.30))
			elif d<=1.0:
				img.set_pixel(x,y,Color(0.06,0.09,0.05,0.16))
	shadow_tex=ImageTexture.create_from_image(img)

func _tree_shadows() -> void:
	for t in vale.trees:
		var key="copa0_%d" % int(t.e.tree)
		var r: Array=vale.data.canopies[key]
		var sp=Sprite2D.new()
		sp.texture=shadow_tex
		sp.centered=true
		var s: float=float(r[2])/64.0*0.62
		sp.scale=Vector2(s,s*0.95)
		sp.position=t.node.position+Vector2(0,-2)
		vale.ground.add_child(sp)
		shadows.append({"sp":sp,"base":t.node.position+Vector2(0,-2),"scale":sp.scale})

func update(sun: float,hour: float,tank_mm: float) -> void:
	var night: float=clampf((0.12-sun)/0.35,0.0,1.0)
	for l in lights:
		l.energy=1.15*night
	var hi=int(hour*2)
	if hi!=last_hour:
		last_hour=hi
		var ox: float=clampf((hour-12.0)/5.0,-1.2,1.2)*11.0
		var strength: float=clampf(sun*1.6,0.0,1.0)
		for s in shadows:
			s.sp.position=s.base+Vector2(-ox,0)
			s.sp.modulate.a=strength*0.9
			s.sp.scale=Vector2(s.scale.x*(1.0+0.35*(1.0-clampf(sun,0.15,1.0))),s.scale.y)
	var level: int=0 if tank_mm<0.2 else 1 if tank_mm<1.5 else 2 if tank_mm<3.2 else 3
	if cistern_node!=null:
		cistern_node.get_child(0).texture=tex("barrel_%d" % level)
	if bucket_node!=null:
		bucket_node.get_child(0).texture=tex("bucket_%d" % (1 if tank_mm>0.2 else 0))
