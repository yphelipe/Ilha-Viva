extends RefCounted
## M18: auditoria física de colisões com a física real do herói (círculo r=2,5, camada 1). Transparência/fade não substitui colisão.
## Categorias auditadas: árvores, decoração sólida (pedra, arbusto, objetos, plantas altas, construções do povoado), margem (pedras/galho), faixa de base das fachadas.
const TOLERANCIA_PROF=6          # px que o pé pode entrar na base da fachada (a sombra/contorno da arte); mais que isso é parede atravessável
const FRAC_MIN_INTERIOR=0.6      # fração mínima das células livres do piso alcançáveis a partir de fora pela porta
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
	var com_sala: Array=[]            # lotes do povoado com interior: o pé da arte é a porta; a pegada física são as paredes (testadas por `entradas`)
	for rid in w.interior:
		if bool(w.interior[rid].get("povoado",false)):
			com_sala.append(str(w.interior[rid].arte))
	if w.decor!=null:
		for it in w.decor.items:
			var k: String=str(it.kind)
			var id: String=str(it.get("id",""))
			var solido: bool=k=="rock" or k=="bush" or (k=="x" and not (id in SOLIDOS_X_NAO) and not (id in com_sala)) or (k=="margem" and id in ["pedras_musgo","galho_caido"])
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
	var fila: Array=[]
	for i in range(nx):                # partida: qualquer célula livre da borda superior (a faixa externa é livre; um tronco no canto não invalida o teste)
		if bloq[i]==0:
			fila.append(Vector2i(i,0))
			vis[i]=1
	if fila.is_empty():
		return {"ok":false,"msg":"borda superior toda bloqueada"}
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
	# porta bloqueada (móvel/arbusto/parede no vão) deixava dentro=0 e ilegais=[] -> passava como "ok" (PF-01): o interior precisa ser alcançável e a porta livre
	var total: int=0
	for j in range(ny):
		for i in range(nx):
			if Geometry2D.is_point_in_polygon(r.position+Vector2(i*st,j*st),poly) and bloq[j*nx+i]==0:
				total+=1
	var frac: float=float(dentro)/float(maxi(total,1))
	var porta_ok: bool=dentro>0 and frac>=FRAC_MIN_INTERIOR
	return {"ok":ilegais.is_empty() and porta_ok,"dentro":dentro,"livres":total,"frac":snappedf(frac,0.01),"porta_ok":porta_ok,"ilegais":ilegais.slice(0,6),"n_ilegais":ilegais.size()}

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


## M18 P0c: sobreposições. (1) pegadas dos prédios (piso das salas) não se tocam entre si; (2) nenhuma peça sólida de decoração (pedra, arbusto, tora, margem, props) nasce dentro da pegada
## de um prédio (+4 px) nem sobre a linha de uma cerca (6 px); (3) cercas não entram em prédio; (4) duas peças sólidas não ocupam o mesmo ponto (centros a menos de 6 px).
static func sobreposicoes(w) -> Dictionary:
	var falhas: Array=[]
	var n: int=0
	var pegadas: Dictionary={}
	for rid in w.rooms:
		pegadas[rid]=w.rooms[rid].polygon
	var ids: Array=pegadas.keys()
	for i in range(ids.size()):
		for j in range(i+1,ids.size()):
			n+=1
			var inter: Array=Geometry2D.intersect_polygons(pegadas[ids[i]],pegadas[ids[j]])
			if not inter.is_empty():
				falhas.append("predio:%s x %s" % [ids[i],ids[j]])
	var solidos: Array=[]
	if w.decor!=null:
		for it in w.decor.items:
			var k: String=str(it.kind)
			var id: String=str(it.get("id",""))
			if k=="rock" or k=="bush" or (k=="margem" and id in ["pedras_musgo","galho_caido"]) or (k=="x" and id=="log"):
				solidos.append({"p":it.node.position,"nome":"%s:%s" % [k,id]})
	for pk in w.props:
		solidos.append({"p":w.props[pk].node.position,"nome":"prop:%s" % pk})
	if w.decor!=null:
		for ob in w.decor.objetos:
			solidos.append({"p":ob.p,"nome":"obj:%s" % ob.id})
	for s in solidos:
		n+=1
		for rid in pegadas:
			var poly: PackedVector2Array=pegadas[rid]
			if Geometry2D.is_point_in_polygon(s.p,poly):
				falhas.append("%s@%s dentro de %s" % [s.nome,str((s.p as Vector2).round()),rid])
				continue
			for q in range(poly.size()):
				if Geometry2D.get_closest_point_to_segment(s.p,poly[q],poly[(q+1)%poly.size()]).distance_to(s.p)<4.0:
					falhas.append("%s@%s encosta em %s" % [s.nome,str((s.p as Vector2).round()),rid])
					break
	for f in w.fences:
		var fp: Vector2=f.pos
		n+=1
		for rid in pegadas:
			if Geometry2D.is_point_in_polygon(fp,pegadas[rid]):
				falhas.append("cerca@%s dentro de %s" % [str(fp.round()),rid])
		for s in solidos:
			var a: Vector2=Vector2(fp.x-25.0,fp.y)
			var b: Vector2=Vector2(fp.x+25.0,fp.y)
			if Geometry2D.get_closest_point_to_segment(s.p,a,b).distance_to(s.p)<6.0:
				falhas.append("%s@%s sobre cerca@%s" % [s.nome,str((s.p as Vector2).round()),str(fp.round())])
	# caminhos: nenhuma amostra (a cada 4 px) da trilha passa por dentro de um prédio
	for pth in w.data.paths:
		for i in range(pth.size()-1):
			var pa: Vector2=Vector2(float(pth[i][0]),float(pth[i][1]))
			var pb: Vector2=Vector2(float(pth[i+1][0]),float(pth[i+1][1]))
			var passos: int=maxi(1,int(pa.distance_to(pb)/4.0))
			for sidx in range(passos+1):
				var q: Vector2=pa.lerp(pb,float(sidx)/float(passos))
				n+=1
				for rid in pegadas:
					if Geometry2D.is_point_in_polygon(q,pegadas[rid]):
						if w.interior.has(rid):          # a trilha termina no vão da porta (ponto sobre a aresta, até 6 px)
							var da: Vector2=Vector2(w.interior[rid].door.a[0],w.interior[rid].door.a[1])
							var db: Vector2=Vector2(w.interior[rid].door.b[0],w.interior[rid].door.b[1])
							if Geometry2D.get_closest_point_to_segment(q,da,db).distance_to(q)<=6.0:
								continue
						falhas.append("trilha@%s dentro de %s" % [str(q.round()),rid])
						break
	for i in range(solidos.size()):
		for j in range(i+1,solidos.size()):
			if (solidos[i].p as Vector2).distance_to(solidos[j].p)<6.0:
				falhas.append("%s x %s @%s" % [solidos[i].nome,solidos[j].nome,str((solidos[i].p as Vector2).round())])
	return {"n":n,"falhas":falhas}


## PF-01: varredura de perímetro independente da ordem de visita. Para cada amostra (a cada 3 px) de TODAS as arestas e cantos da pegada, lança raios de fora para dentro (normal e diagonais ±45°, passos de 2 px,
## círculo do herói, camada 1). Todo raio fora da folga da porta tem que ser interceptado por algum colisor (ou nascer/terminar dentro de um sólido). Raio livre = parede atravessável, mesmo na corrida/diagonal.
static func perimetro(w, id: String, porta_a: Vector2, porta_b: Vector2, folga: float=14.0) -> Dictionary:
	if not w.rooms.has(id):
		return {"n":0,"falhas":[]}
	var poly: PackedVector2Array=w.rooms[id].polygon
	var falhas: Array=[]
	var n: int=0
	var cx: Vector2=Vector2.ZERO
	for p in poly:
		cx+=p
	cx/=float(poly.size())
	for i in range(poly.size()):
		var a: Vector2=poly[i]
		var b: Vector2=poly[(i+1)%poly.size()]
		var comp: float=a.distance_to(b)
		var dir: Vector2=(b-a)/maxf(comp,0.001)
		var nrm: Vector2=Vector2(-dir.y,dir.x)
		if (cx-a).dot(nrm)<0.0:
			nrm=-nrm                           # normal para dentro
		var passos: int=maxi(1,int(comp/3.0))
		for k in range(passos+1):
			var q: Vector2=a+dir*(comp*float(k)/float(passos))
			if Geometry2D.get_closest_point_to_segment(q,porta_a,porta_b).distance_to(q)<=folga:
				continue
			for ang in [0.0,PI/4.0,-PI/4.0]:
				var d: Vector2=nrm.rotated(ang)
				var ini: Vector2=q-d*12.0
				var livre: bool=true
				for s in range(0,13):          # 12 px antes da aresta até 12 depois, 2 px por passo
					if _bloqueado(w,ini+d*(float(s)*2.0)):
						livre=false
						break
				n+=1
				if livre:
					falhas.append("%s ang%d" % [str(q.round()),int(rad_to_deg(ang))])
					break
	return {"n":n,"falhas":falhas}

## PF-07 (adendo do usuário: animal atravessando a casa). Sonda adversarial na física real: cada espécie nasce 10 px fora de cada aresta de cada pegada com o alvo no centro do prédio e anda por `frames`
## quadros de física. Animais NÃO têm razão para estar dentro de prédio: qualquer posição dentro da pegada (porta incluída) é falha. `salas` vazio = todas. Devolve {"n","falhas"}.
static func fauna_atravessa(w, especies: Array, frames: int=240, salas: Array=[]) -> Dictionary:
	var tree=w.get_tree()
	var falhas: Array=[]
	var n: int=0
	var seq: int=9000
	for rid in w.rooms:
		if not salas.is_empty() and not (rid in salas):
			continue
		var poly: PackedVector2Array=w.rooms[rid].polygon
		var cx: Vector2=Vector2.ZERO
		for p in poly:
			cx+=p
		cx/=float(poly.size())
		for e in range(poly.size()):
			var a: Vector2=poly[e]
			var b: Vector2=poly[(e+1)%poly.size()]
			var mid: Vector2=(a+b)*0.5
			var nrm: Vector2=(b-a).normalized().orthogonal()
			if (cx-mid).dot(nrm)>0.0:
				nrm=-nrm                    # normal para fora
			var ini: Vector2=mid+nrm*10.0
			if _bloqueado(w,ini):
				continue
			for k in especies:
				seq+=1
				n+=1
				var an=w._spawn_animal({"kind":k,"id":seq,"x":ini.x,"y":ini.y,"home":[ini.x,ini.y],"chick":false,"age":120,"motherId":-1,"alive":true,"away":false})
				an.set("scripted",true)
				var entrou: bool=false
				for f in range(frames):
					if not is_instance_valid(an):
						break
					an.set("state","wander")
					an.set("target",cx)
					await tree.physics_frame
					if is_instance_valid(an) and Geometry2D.is_point_in_polygon(an.position,poly):
						entrou=true
						break
				if not is_instance_valid(an):
					falhas.append("%s:%s aresta%d animal removido" % [k,rid,e])
					continue
				if entrou:
					falhas.append("%s:%s aresta%d@%s" % [k,rid,e,str(an.position.round())])
				w.fauna.erase(an)
				w.nodes_by_eco.erase(seq)
				an.queue_free()
	return {"n":n,"falhas":falhas}
