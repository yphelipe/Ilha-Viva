extends RefCounted
## M18: auditoria física de colisões com a física real do herói (círculo r=2,5, camada 1). Transparência/fade não substitui colisão.
## Categorias auditadas: árvores, decoração sólida (pedra, arbusto, objetos, plantas altas, construções do povoado), margem (pedras/galho), faixa de base das fachadas.
const TOLERANCIA_PROF=6          # px que o pé pode entrar na base da fachada (a sombra/contorno da arte); mais que isso é parede atravessável
const SOLIDOS_X_NAO=["capim_alto","capim_ralo","raizes"]
static var _forma: CircleShape2D
static func _bloqueado(w, p: Vector2) -> bool:
	if _forma==null:
		_forma=CircleShape2D.new()
		_forma.radius=2.5
	var q: PhysicsShapeQueryParameters2D=PhysicsShapeQueryParameters2D.new()
	q.shape=_forma
	q.collision_mask=1
	q.transform=Transform2D(0.0,p)
	return not w.get_world_2d().direct_space_state.intersect_shape(q,1).is_empty()
static func auditar(w) -> Dictionary:
	var falhas: Array=[]
	var n: int=0
	for t in w.trees:
		n+=1
		var p: Vector2=t.node.position+Vector2(0,-2)
		if not _bloqueado(w,p):
			falhas.append("arvore@%s" % str(t.node.position.round()))
	if w.decor!=null:
		for it in w.decor.items:
			var k: String=str(it.kind)
			var id: String=str(it.get("id",""))
			var solido: bool=k=="rock" or k=="bush" or (k=="x" and not (id in SOLIDOS_X_NAO)) or (k=="margem" and id in ["pedras_musgo","galho_caido"])
			if not solido:
				continue
			n+=1
			var p2: Vector2=it.node.position+Vector2(0,-2)
			if not _bloqueado(w,p2):
				falhas.append("%s:%s@%s" % [k,id,str(it.node.position.round())])
	for pk in w.props:
		n+=1
		var pr: Dictionary=w.props[pk]
		if not _bloqueado(w,pr.node.position+Vector2(0,-3)):
			falhas.append("prop:%s@%s" % [pk,str(pr.node.position.round())])
	return {"n":n,"falhas":falhas}

## Entrada exclusivamente pelo portal: flood-fill (grade de 3 px, círculo do herói) a partir de fora; toda célula interna alcançável deve vir de uma célula de borda dentro da folga da porta.
static func entradas(w, id: String, porta_a: Vector2, porta_b: Vector2, folga: float=14.0) -> Dictionary:
	if not w.rooms.has(id):
		return {"ok":true,"msg":"sem sala"}
	var poly: PackedVector2Array=w.rooms[id].polygon
	var r: Rect2=Rect2(poly[0],Vector2.ZERO)
	for p in poly:
		r=r.expand(p)
	r=r.grow(30.0)
	var st: float=3.0
	var nx: int=int(r.size.x/st)+1
	var ny: int=int(r.size.y/st)+1
	var bloq: PackedByteArray=PackedByteArray()
	bloq.resize(nx*ny)
	for j in range(ny):
		for i in range(nx):
			bloq[j*nx+i]=1 if _bloqueado(w,r.position+Vector2(i*st,j*st)) else 0
	var vis: PackedByteArray=PackedByteArray()
	vis.resize(nx*ny)
	var fila: Array=[Vector2i(0,0)]
	if bloq[0]==1:
		return {"ok":false,"msg":"canto de partida bloqueado"}
	vis[0]=1
	var dentro: int=0
	var ilegais: Array=[]
	var h: int=0
	while h<fila.size():
		var c: Vector2i=fila[h]
		h+=1
		var wp: Vector2=r.position+Vector2(c.x*st,c.y*st)
		var c_in: bool=Geometry2D.is_point_in_polygon(wp,poly)
		if c_in:
			dentro+=1
		for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
			var n2: Vector2i=c+d
			if n2.x<0 or n2.y<0 or n2.x>=nx or n2.y>=ny or vis[n2.y*nx+n2.x]==1 or bloq[n2.y*nx+n2.x]==1:
				continue
			var wp2: Vector2=r.position+Vector2(n2.x*st,n2.y*st)
			if Geometry2D.is_point_in_polygon(wp2,poly) and not c_in:
				# travessia fora→dentro: precisa estar na folga da porta
				var dseg: float=Geometry2D.get_closest_point_to_segment(wp2,porta_a,porta_b).distance_to(wp2)
				if dseg>folga:
					ilegais.append(wp2.round())
			vis[n2.y*nx+n2.x]=1
			fila.append(n2)
	return {"ok":ilegais.is_empty(),"dentro":dentro,"ilegais":ilegais.slice(0,6),"n_ilegais":ilegais.size()}

## Faixa de base das fachadas: ponto de pé (círculo do herói) dentro dos 8 px inferiores de uma coluna opaca da arte e fora da folga da porta deve estar bloqueado.
## (A arte acima da base é alta de propósito: o herói passa ATRÁS dela, não através dela.)
static func fachada_base(w, id: String, porta_a: Vector2, porta_b: Vector2, folga: float=18.0) -> Dictionary:
	var falhas: Array=[]
	var n: int=0
	if not w.rooms.has(id):
		return {"n":0,"falhas":falhas}
	for nd in w.rooms[id].closed:
		if not (nd is Sprite2D) or not (nd.texture is AtlasTexture):
			continue
		var s: Sprite2D=nd
		var base: float=s.position.y-1.0
		var cx: float=s.position.x
		var p0: Vector2=Vector2(cx,base)
		if Geometry2D.get_closest_point_to_segment(p0,porta_a,porta_b).distance_to(p0)<=folga:
			continue
		n+=1
		var prof: int=0
		while prof<20 and not _bloqueado(w,Vector2(cx,base-float(prof))):
			prof+=1
		if prof>TOLERANCIA_PROF:
			falhas.append("%s:%d" % [str(p0.round()),prof])
	return {"n":n,"falhas":falhas}
