extends SceneTree
## M15 gate de level design: zonas coerentes, clareiras, ausência de sobreposição física, conectividade da entrada a todos os destinos essenciais (grade 6 px com o colisor do herói),
## objetos junto da atividade e regras de vegetação por zona. Dados: design/layout_propriedade_m15.json + data/field.json.
const Layout=preload("res://scripts/sim/layout_m15.gd")
var fails: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		fails.append(m)
		push_error("FALHA: "+m)
const CELL=6.0
func _init() -> void:
	var lay: Dictionary=Layout.layout()
	check(not lay.is_empty() and int(lay.schema)==1,"layout carregado e versionado")
	var raw=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	var data: Dictionary=raw.duplicate(true)
	var n_tree0: int=0
	for e in data.sprites:
		if e.has("tree"):
			n_tree0+=1
	var rep: Dictionary=Layout.apply(data)
	var n_tree1: int=0
	var n_village: int=0
	for e in data.sprites:
		if e.has("tree"):
			if float(e.x)>=1536.0 or float(e.y)>=784.0:
				n_village+=1                  # M16/M17: árvores das regiões 2, 3 e 4 não contam como clareira da região 1
			else:
				n_tree1+=1
	check(n_village==int(rep.povoado_arvores) and n_village>=250,"M17: mata plantada por habitat nas regiões 2-4 (%d)" % n_village)
	check(int(data.size[0])==3072 and int(data.size[1])==1568,"M17: mundo 2x2 de 3072x1568 px")
	check(n_tree0-n_tree1==int(rep.arvores) and int(rep.arvores)>=5,"clareiras removem as árvores do pomar e do pasto (%d de %d)" % [int(rep.arvores),n_tree0])
	check(n_tree1>=80,"a mata continua densa (%d árvores)" % n_tree1)
	for e in data.sprites:
		if e.has("tree"):
			check(not Layout.is_clearing(Vector2(float(e.x),float(e.y))),"nenhuma árvore sobrou dentro de clareira")
	# zonas: retângulos válidos, sem sobreposição entre zonas, construções fora do pomar e do pasto
	var zs: Dictionary=lay.zonas
	var ids: Array=zs.keys()
	for i in range(ids.size()):
		var a: Array=zs[ids[i]].rect
		check(float(a[2])>float(a[0]) and float(a[3])>float(a[1]),"zona %s válida" % ids[i])
		for j in range(i+1,ids.size()):
			var b: Array=zs[ids[j]].rect
			var ov: bool=float(a[0])<float(b[2]) and float(b[0])<float(a[2]) and float(a[1])<float(b[3]) and float(b[1])<float(a[3])
			var allowed: bool=(ids[i]=="quintal" and ids[j]=="patio") or (ids[i]=="patio" and ids[j]=="quintal") or (ids[i]=="patio" and ids[j]=="pasto") or (ids[i]=="pasto" and ids[j]=="patio")
			check(not ov or allowed,"zonas %s e %s não se sobrepõem de modo indevido" % [ids[i],ids[j]])
	# canteiros dentro da horta; construções: casa/celeiro/galinheiro/depósito em quintal ou pátio
	for k in data.garden:
		check(Layout.zone_of(Vector2(float(data.garden[k][0]),float(data.garden[k][1])))=="horta","canteiro %s dentro da horta" % k)
	for b in data.buildings:
		var z: String=Layout.zone_of(Vector2(float(b.x),float(b.y)))
		check(z=="quintal" or z=="patio" or z=="galinheiro_quintal","construção %s em zona de serviço (%s)" % [b.id,z])
	# sobreposição física entre construções
	var polys: Array=[]
	for b in data.buildings:
		var pts=PackedVector2Array()
		for c in b.corners:
			pts.append(Vector2(float(c[0]),float(c[1])))
		polys.append([str(b.id),pts])
	for i in range(polys.size()):
		for j in range(i+1,polys.size()):
			var inter: Array=Geometry2D.intersect_polygons(polys[i][1],polys[j][1])
			var area: float=0.0
			for ip in inter:
				var a2: float=0.0
				for k in range(ip.size()):
					a2+=ip[k].x*ip[(k+1)%ip.size()].y-ip[(k+1)%ip.size()].x*ip[k].y
				area+=absf(a2)/2.0
			var tol: float=0.0
			for t in lay.get("sobreposicoes_toleradas",[]):
				if (t.a==polys[i][0] and t.b==polys[j][0]) or (t.b==polys[i][0] and t.a==polys[j][0]):
					tol=float(t.area_max_px2)
			check(area<=tol,"construções %s e %s: sobreposição %.0f px2 (tolerado %.0f, registrado no layout)" % [polys[i][0],polys[j][0],area,tol])
	# grade de obstáculos
	var W: int=int(data.size[0]/CELL)+1
	var H: int=int(data.size[1]/CELL)+1
	var blocked: PackedByteArray=PackedByteArray()
	blocked.resize(W*H)
	for s in data.solid:
		var x0: int=int(floor((float(s.x)-float(s.hw)-4.0)/CELL))
		var x1: int=int(floor((float(s.x)+float(s.hw)+4.0)/CELL))
		var y0: int=int(floor((float(s.y)-float(s.depth)-4.0)/CELL))
		var y1: int=int(floor((float(s.y)+4.0)/CELL))
		for gy in range(maxi(y0,0),mini(y1,H-1)+1):
			for gx in range(maxi(x0,0),mini(x1,W-1)+1):
				blocked[gy*W+gx]=1
	# M16: pegadas dos prédios do povoado (80% da largura da arte, 14 px de fundo) e das cercas vivas da horta entram na grade de obstáculos
	var extra_boxes: Array=[]
	for k in Layout.povoado().lotes:
		var lot: Dictionary=Layout.povoado().lotes[k]
		extra_boxes.append([Layout.REGION_W+float(lot.pe[0]),float(lot.pe[1])-Layout.LOT_SETBACK-6.0,66.0,14.0])
	for sx in [802.0,1106.0]:
		var yy: float=494.0
		while yy<=646.0:
			if not (sx<900.0 and yy>=556.0 and yy<=598.0):
				extra_boxes.append([sx,yy-2.0,9.0,6.0])
			yy+=31.0
	for bx in extra_boxes:
		for gy in range(maxi(int((float(bx[1])-float(bx[3])*0.5-4.0)/CELL),0),mini(int((float(bx[1])+float(bx[3])*0.5+4.0)/CELL),H-1)+1):
			for gx in range(maxi(int((float(bx[0])-float(bx[2])-4.0)/CELL),0),mini(int((float(bx[0])+float(bx[2])+4.0)/CELL),W-1)+1):
				blocked[gy*W+gx]=1
	for pp in polys:
		for gy in range(H):
			for gx in range(W):
				if Geometry2D.is_point_in_polygon(Vector2((float(gx)+0.5)*CELL,(float(gy)+0.5)*CELL),pp[1]):
					blocked[gy*W+gx]=1
	var start: Vector2=Vector2(float(data.player.x),float(data.player.y))
	var sk: int=int(start.y/CELL)*W+int(start.x/CELL)
	check(blocked[sk]==0,"o herói começa em célula livre")
	var seen: PackedByteArray=PackedByteArray()
	seen.resize(W*H)
	var q: Array=[sk]
	seen[sk]=1
	var qi: int=0
	while qi<q.size():
		var cur: int=q[qi]
		qi+=1
		var cx: int=cur%W
		var cy: int=cur/W
		for d in [[1,0],[-1,0],[0,1],[0,-1]]:
			var nx: int=cx+d[0]
			var ny: int=cy+d[1]
			if nx<0 or ny<0 or nx>=W or ny>=H:
				continue
			var k: int=ny*W+nx
			if seen[k]==1 or blocked[k]==1:
				continue
			seen[k]=1
			q.append(k)
	for id in lay.destinos:
		var dpt=lay.destinos[id]
		var gk: int=int(float(dpt.y)/CELL)*W+int(float(dpt.x)/CELL)
		# destino pode cair numa célula bloqueada de borda (porta): aceita vizinhança de 2 células alcançável
		var ok: bool=false
		for oy in range(-2,3):
			for ox in range(-2,3):
				var kk: int=(int(float(dpt.y)/CELL)+oy)*W+(int(float(dpt.x)/CELL)+ox)
				if kk>=0 and kk<W*H and seen[kk]==1:
					ok=true
		check(ok,"destino essencial '%s' alcançável a partir da entrada" % id)
	# objetos por função dentro da zona declarada
	for nm in lay.objetos_por_funcao:
		var o: Dictionary=lay.objetos_por_funcao[nm]
		if str(o.zona)!="mata":
			check(Layout.zone_of(Vector2(float(o.perto[0]),float(o.perto[1])))==str(o.zona),"%s fica na zona %s" % [nm,o.zona])
		else:
			check(Layout.zone_of(Vector2(float(o.perto[0]),float(o.perto[1])))=="mata","%s fica na borda da mata, fora das zonas de serviço" % nm)
	# espaço livre: respiro entre a casa e o celeiro (não preencher tudo)
	check(float(data.buildings[1].x)-float(data.buildings[0].x)>=200.0,"respiro entre casa e celeiro (>= 200 px)")
	print("M15_LAYOUT zonas=%d destinos=%d falhas=%d" % [zs.size(),lay.destinos.size(),fails.size()])
	if fails.is_empty():
		print("M15_LAYOUT_OK")
	else:
		for f in fails:
			print("  - ",f)
	quit(0 if fails.is_empty() else 1)
