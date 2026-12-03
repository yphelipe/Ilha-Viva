extends RefCounted
## M06 smoke on the real scene (campaign profile): fences, coop door collider, menu, repair work,
## hen delivery and node, saves. Run with: godot --headless --path godot -- --smoke --campaign
const Campaign=preload("res://scripts/sim/campaign.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Save=preload("res://scripts/sim/save_store.gd")

static func fail(w,code: int,msg: String) -> void:
	push_error("M06 smoke: "+msg)
	w.get_tree().quit(code)

## M17 P0 portas: com a física real da cena, o herói parte 56 px ao sul de cada porta do povoado e anda em linha reta até ela (test_move passo a passo) —
## tem de chegar sem ser barrado; o ponto da porta tem de estar livre e o centro do colisor do prédio tem de bloquear (teste negativo). Devolve "" se tudo vale.
static func door_checks(w) -> String:
	var Layout=preload("res://scripts/sim/layout_m15.gd")
	if w.village_doors.is_empty():
		return "sem portas do povoado registradas"
	var space: PhysicsDirectSpaceState2D=w.get_world_2d().direct_space_state
	var probe: CircleShape2D=CircleShape2D.new()
	probe.radius=2.5
	var q: PhysicsShapeQueryParameters2D=PhysicsShapeQueryParameters2D.new()
	q.shape=probe
	q.collision_mask=1
	var saved: Vector2=w.hero.position
	for k in w.village_doors:
		var door: Vector2=w.village_doors[k]
		var lot: Dictionary=Layout.povoado().lotes[k]
		if door.distance_to(Layout.lot_door(lot))>0.5:
			return "porta %s difere do registro canônico" % k
		q.transform=Transform2D(0.0,door)
		if not space.intersect_shape(q,1).is_empty():
			return "porta %s está dentro de um colisor" % k
		var nm: String="x_%s" % lot.arte
		var rec: Dictionary=Layout.lot_record(lot,float(w.decor.tex(nm).get_width()),float(w.decor.tex(nm).get_height()))
		q.transform=Transform2D(0.0,(rec.collider as Rect2).get_center())
		if not w.interior.has(k) and space.intersect_shape(q,1).is_empty():
			return "colisor do prédio %s ausente (teste negativo)" % k
		# chegada física
		w.hero.position=door+Vector2(0,56)
		var steps: int=0
		while w.hero.position.distance_to(door)>2.0 and steps<200:
			var mv: Vector2=(door-w.hero.position).limit_length(1.0)
			if w.hero.test_move(w.hero.global_transform,mv):
				w.hero.position=saved
				return "porta %s inalcançável em linha reta (barrado em %s)" % [k,str(w.hero.position)]
			w.hero.position+=mv
			steps+=1
		if w.hero.position.distance_to(door)>2.0:
			w.hero.position=saved
			return "porta %s não alcançada" % k
	w.hero.position=saved
	return ""

## M18 sprint final: distribuicao espacial da fauna no mundo real. Grade 4x4 sobre a regiao 1 (1536 px): celulas ocupadas, maior grupo dentro de 160 px e a fracao dele.
static func fauna_dist(w) -> Dictionary:
	var pts: Array=[]
	var por_esp: Dictionary={}
	for a in w.fauna:
		if a.kind in ["hen","cow"]:
			continue          # a galinha/vaca da propriedade ficam por perto do dono por regra de jogo; a avaliacao e da fauna livre
		pts.append(a.position)
		por_esp[a.kind]=int(por_esp.get(a.kind,0))+1
	var r: Dictionary=fauna_dist_pts(pts)
	r["especies"]=por_esp
	return r

static func fauna_dist_pts(pts: Array) -> Dictionary:
	var cel: Dictionary={}
	for p in pts:
		cel[Vector2i(int(p.x/384.0),int(p.y/392.0))]=true
	var maior: int=0
	for p in pts:
		var n: int=0
		for q in pts:
			if p.distance_to(q)<160.0:
				n+=1
		maior=maxi(maior,n)
	return {"n":pts.size(),"celulas_ocupadas":cel.size(),"maior_grupo_160px":maior,"fracao_maior_grupo":float(maior)/maxf(float(pts.size()),1.0)}

## M18 sprint final: navegabilidade do mapa. Busca em grade (passo 10 px, colisor REAL do herói via test_move) a partir do ponto inicial de jogo, sobre TODO o mapa
## (propriedade + povoado). Exige: as portas do povoado e os pontos-chave sao alcancaveis (apos o spawn andando), e nenhuma area livre grande (>= 40 celulas) fica
## isolada. Devolve "" se ok; o resumo (celulas livres/alcancadas, ilhas) vai ao log como M18_ALCANCE.
static func alcance_checks(w,passo: float=10.0,registrar_rota: bool=false) -> Dictionary:
	var sz: Vector2=Vector2(float(w.data.size[0]),float(w.data.size[1]))
	var start: Vector2=Vector2(float(w.data.player.x),float(w.data.player.y))
	var xf: Transform2D=w.hero.global_transform
	var saved: Vector2=w.hero.position
	var nx: int=int(sz.x/passo)
	var ny: int=int(sz.y/passo)
	var livre: Dictionary={}
	for j in range(2,ny-1):
		for i in range(2,nx-1):
			var p: Vector2=Vector2(i*passo,j*passo)
			if not w.hero.test_move(Transform2D(0.0,p),Vector2(0.01,0.0)):
				livre[Vector2i(i,j)]=true
	var visto: Dictionary={}
	var comp_de: Dictionary={}
	var pais: Dictionary={}
	var ilhas: Array=[]
	var comps: Array=[]
	var todas: Array=livre.keys()
	var ordem: Array=[Vector2i(roundi(start.x/passo),roundi(start.y/passo))]+todas
	for c0 in ordem:
		if not livre.has(c0) or comp_de.has(c0):
			continue
		var id: int=comps.size()
		var fila: Array=[c0]
		comp_de[c0]=id
		var n: int=0
		var sx: float=0.0
		var sy: float=0.0
		var h: int=0
		while h<fila.size():
			var cur: Vector2i=fila[h]
			h+=1
			n+=1
			sx+=cur.x
			sy+=cur.y
			for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				var nb: Vector2i=cur+d
				if livre.has(nb) and not comp_de.has(nb):
					# passo real: o herói precisa conseguir mover da celula para a vizinha (nao so estar livre nas duas)
					if not w.hero.test_move(Transform2D(0.0,Vector2(cur.x*passo,cur.y*passo)),Vector2(d.x*passo,d.y*passo)):
						comp_de[nb]=id
						if registrar_rota and id==0:
							pais[nb]=cur
						fila.append(nb)
		comps.append({"n":n,"cx":sx/n*passo,"cy":sy/n*passo})
		var x0: int=999999
		var x1: int=-1
		var y0: int=999999
		var y1: int=-1
		for cc in fila:
			x0=mini(x0,cc.x)
			x1=maxi(x1,cc.x)
			y0=mini(y0,cc.y)
			y1=maxi(y1,cc.y)
		comps[id]["bbox"]=[int(x0*passo),int(y0*passo),int(x1*passo),int(y1*passo)]
	w.hero.global_transform=xf
	w.hero.position=saved
	var main_id: int=comp_de.get(Vector2i(roundi(start.x/passo),roundi(start.y/passo)),-1)
	var reach: int=int(comps[main_id].n) if main_id>=0 else 0
	for i in range(comps.size()):
		if i!=main_id and int(comps[i].n)>=40:
			ilhas.append({"celulas":comps[i].n,"centro":[roundi(comps[i].cx),roundi(comps[i].cy)],"bbox":comps[i].bbox})
	var falta: Array=[]
	var rota: Array[Vector2]=[]
	var chaves: Dictionary={}
	var atlas=preload("res://scripts/sim/atlas.gd")
	var regional: Dictionary={}
	if sz.x>1536.0 and sz.y>784.0 and atlas.available():
		var ns: Dictionary=atlas.nodes()
		for nid in ["v_praca","r3_sede_pasto","r3_pedregal","r4_cabana","r4_mirante"]:
			if ns.has(nid):
				chaves[nid]=ns[nid]
		for rid in [1,2,3,4]:
			regional[str(rid)]={"livres":0,"alcancadas":0}
		for c in livre:
			var rid: String=str(atlas.region_of(Vector2(c.x*passo,c.y*passo)))
			regional[rid].livres+=1
			if main_id>=0 and comp_de.get(c,-2)==main_id:
				regional[rid].alcancadas+=1
	for k in w.village_doors:
		chaves["porta_"+str(k)]=w.village_doors[k]+Vector2(0,10)
	for nome in chaves:
		var pc: Vector2i=Vector2i(roundi(chaves[nome].x/passo),roundi(chaves[nome].y/passo))
		var ok: bool=false
		for dx in range(-3,4):
			for dy in range(-3,4):
				if main_id>=0 and comp_de.get(pc+Vector2i(dx,dy),-2)==main_id:
					ok=true
		if not ok:
			falta.append(nome)
		if registrar_rota and nome=="r3_pedregal" and main_id==0:
			# O destino deve estar no raio de descoberta do jogo (26 px).
			var alvo: Vector2i=pc
			var melhor: float=26.0
			var achou: bool=false
			for dx in range(-3,4):
				for dy in range(-3,4):
					var cand: Vector2i=pc+Vector2i(dx,dy)
					var dist: float=Vector2(cand.x*passo,cand.y*passo).distance_to(chaves[nome])
					if comp_de.get(cand,-2)==main_id and dist<melhor:
						alvo=cand
						melhor=dist
						achou=true
			if achou:
				var origem: Vector2i=Vector2i(roundi(start.x/passo),roundi(start.y/passo))
				var cursor: Vector2i=alvo
				while cursor!=origem and pais.has(cursor):
					rota.append(Vector2(cursor.x*passo,cursor.y*passo))
					cursor=pais[cursor]
				if cursor==origem:
					rota.append(Vector2(origem.x*passo,origem.y*passo))
					rota.reverse()
				else:
					rota.clear()
	return {"rota_pedregal":rota,"livres":livre.size(),"alcancadas":reach,"fracao":float(reach)/maxf(float(livre.size()),1.0),"ilhas":ilhas,"chaves_inalcancaveis":falta,"regioes":regional,"mapa":[int(sz.x),int(sz.y)]}

## PF-33: reproduz a rota com o colisor real em passos de 1 px, ida e volta.
## Não simula toque nem o relógio de gameplay.
static func rota_pedregal_checks(w,rota: Array) -> Dictionary:
	var res: Dictionary={"ok":false,"passos":0,"distancia_px":0.0,"erro":""}
	if rota.size()<2:
		res.erro="rota até o raio de descoberta não encontrada"
		return res
	var saved: Vector2=w.hero.position
	var mask0: int=w.hero.collision_mask
	w.hero.collision_mask=3
	w.hero.position=rota[0]
	var trajeto: Array=rota.duplicate()
	for i in range(rota.size()-2,-1,-1):
		trajeto.append(rota[i])
	for i in range(1,trajeto.size()):
		var alvo: Vector2=trajeto[i]
		while w.hero.position.distance_to(alvo)>0.05:
			var mv: Vector2=(alvo-w.hero.position).limit_length(1.0)
			if w.hero.test_move(w.hero.global_transform,mv):
				res.erro="colisão em %s rumo a %s" % [str(w.hero.position),str(alvo)]
				break
			w.hero.position+=mv
			res.passos+=1
			res.distancia_px+=mv.length()
		if res.erro!="":
			break
	res.ok=res.erro=="" and w.hero.position.distance_to(rota[0])<=0.05
	w.hero.position=saved
	w.hero.collision_mask=mask0
	return res

## M18: faixa de acesso das construções da propriedade. Para cada porta (interior_layout): (1) a linha de 56 px para fora da porta está livre de colisores;
## (2) busca em grade (passo 5 px, colisores reais) liga o ponto de saída a algum vértice de trilha (data.paths) — nada de porta emparedada por troncos, tocos ou pedras.
static func acesso_checks(w) -> String:
	var space: PhysicsDirectSpaceState2D=w.get_world_2d().direct_space_state
	var probe: CircleShape2D=CircleShape2D.new()
	probe.radius=3.0
	var q: PhysicsShapeQueryParameters2D=PhysicsShapeQueryParameters2D.new()
	q.shape=probe
	q.collision_mask=1
	var alvos: Array=[]
	for pth in w.data.paths:
		for v in pth:
			alvos.append(Vector2(float(v[0]),float(v[1])))
	for id in ["casa","celeiro","galinheiro","deposito"]:
		if not w.interior.has(id):
			continue
		var lay: Dictionary=w.interior[id]
		var da: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
		var db: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
		var mid: Vector2=(da+db)*0.5
		var fl: Array=lay.floor
		var inward: Vector2=(Vector2(fl[3][0],fl[3][1])-Vector2(fl[0][0],fl[0][1])).normalized()
		var fora: Vector2=-inward
		var k: float=4.0
		while k<=56.0:
			q.transform=Transform2D(0.0,mid+fora*k)
			if not space.intersect_shape(q,1).is_empty():
				return "%s: faixa de saída bloqueada a %.0f px da porta (%s)" % [id,k,str((mid+fora*k).round())]
			k+=2.0
		# conectividade até a trilha
		var ini: Vector2=mid+fora*30.0
		var alvo_ok: bool=false
		var visto: Dictionary={}
		var fila: Array=[ini]
		visto[Vector2i(int(ini.x/5.0),int(ini.y/5.0))]=true
		var guard: int=0
		while not fila.is_empty() and guard<9000 and not alvo_ok:
			guard+=1
			var cur: Vector2=fila.pop_front()
			for a in alvos:
				if cur.distance_to(a)<8.0:
					alvo_ok=true
					break
			if alvo_ok:
				break
			for d in [Vector2(5,0),Vector2(-5,0),Vector2(0,5),Vector2(0,-5)]:
				var nx: Vector2=cur+d
				if nx.distance_to(ini)>230.0:
					continue
				var key: Vector2i=Vector2i(int(nx.x/5.0),int(nx.y/5.0))
				if visto.has(key):
					continue
				visto[key]=true
				q.transform=Transform2D(0.0,nx)
				if space.intersect_shape(q,1).is_empty():
					fila.append(nx)
		if not alvo_ok:
			return "%s: porta sem rota livre até uma trilha (%d células exploradas)" % [id,visto.size()]
	# corredores reservados porta→trilha: sem pedra, arbusto, samambaia ou objeto dentro
	if w.decor!=null:
		for it in w.decor.items:
			if it.kind in ["rock","bush","fern"]:
				for poly in w.decor.corredores:
					if Geometry2D.is_point_in_polygon(it.node.position,poly):
						return "decoração %s dentro de corredor de acesso em %s" % [it.kind,str(it.node.position.round())]
	return ""

## M18: colisões físicas reais (sem depender de fade/transparência): árvores, decoração sólida, props, fachada seguindo a arte e entrada só pelo portal.
static func colisao_checks(w) -> String:
	var Q=preload("res://scripts/qa_colisoes.gd")
	var r: Dictionary=Q.auditar(w)
	if not r.falhas.is_empty():
		return "peça sólida atravessável (%d de %d): %s" % [r.falhas.size(),r.n,str(r.falhas.slice(0,5))]
	var so: Dictionary=Q.sobreposicoes(w)
	if not so.falhas.is_empty():
		return "sobreposição (%d de %d): %s" % [so.falhas.size(),so.n,str(so.falhas.slice(0,5))]
	for id in w.interior:
		var lay: Dictionary=w.interior[id]
		var da: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
		var db: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
		var e: Dictionary=Q.entradas(w,id,da,db)
		if not e.ok:
			return "%s: entrada fora do portal (%d células, ex.: %s) %s" % [id,int(e.get("n_ilegais",0)),str(e.get("ilegais",[])),str(e.get("msg",""))]
		var pm: Dictionary=Q.perimetro(w,id,da,db)
		if not pm.falhas.is_empty():
			return "%s: parede atravessável no perímetro (%d de %d raios, ex.: %s)" % [id,pm.falhas.size(),pm.n,str(pm.falhas.slice(0,3))]
		var f: Dictionary=Q.fachada_base(w,id,da,db)
		if not f.falhas.is_empty():
			return "%s: fachada atravessável (%d colunas, ex.: %s)" % [id,f.falhas.size(),str(f.falhas.slice(0,3))]
	return ""

## PF-01: o verificador de colisão precisa FALHAR com defeitos controlados no mundo real (e voltar a passar ao reverter). Cada defeito é injetado, aferido e revertido.
static func _corpos_com_ponto(w, pt: Vector2, raio: float=5.0) -> Array:
	var f: CircleShape2D=CircleShape2D.new()
	f.radius=raio
	var q: PhysicsShapeQueryParameters2D=PhysicsShapeQueryParameters2D.new()
	q.shape=f
	q.collision_mask=1
	q.transform=Transform2D(0.0,pt)
	var r: Array=[]
	for h in w.get_world_2d().direct_space_state.intersect_shape(q,64):
		var c=h.collider
		if c is StaticBody2D and not r.has(c):
			r.append(c)
	return r

static func colisao_negativos(w) -> String:
	var Q=preload("res://scripts/qa_colisoes.gd")
	var tree=w.get_tree()
	# N1: tronco sem colisor -> auditar() acusa a árvore
	var alvo=null
	var corpos: Array=[]
	for t in w.trees:
		corpos=_corpos_com_ponto(w,t.node.position+Vector2(0,-2),3.0)
		if not corpos.is_empty():
			alvo=t
			break
	if alvo==null:
		return "N1 sem árvore com colisor retangular para a fixture"
	for c in corpos:
		c.set_meta("camada_orig",c.collision_layer)
		c.collision_layer=0
	await tree.physics_frame
	await tree.physics_frame
	var r1: Dictionary=Q.auditar(w)
	for c in corpos:
		c.collision_layer=int(c.get_meta("camada_orig"))
	await tree.physics_frame
	await tree.physics_frame
	if r1.falhas.is_empty():
		return "N1 árvore sem colisor NÃO foi detectada"
	if not Q.auditar(w).falhas.is_empty():
		return "N1 reverter a fixture não restaurou a colisão"
	for id in ["casa","celeiro","venda_helena"]:
		if not w.interior.has(id):
			continue
		var lay: Dictionary=w.interior[id]
		var da: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
		var db: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
		var poly: PackedVector2Array=w.rooms[id].polygon
		# N2: furo REAL na parede: desliga todo colisor que cubra o meio da aresta mais afastada da porta (a casa tem barreira dupla; um furo só existe se todas caírem)
		var mid_porta: Vector2=(da+db)*0.5
		var melhor: float=-1.0
		var ponto: Vector2=Vector2.ZERO
		for q in range(poly.size()):
			var m: Vector2=(poly[q]+poly[(q+1)%poly.size()])*0.5
			if m.distance_to(mid_porta)>melhor and Geometry2D.get_closest_point_to_segment(m,da,db).distance_to(m)>30.0:
				melhor=m.distance_to(mid_porta)
				ponto=m
		var furados: Array=_corpos_com_ponto(w,ponto,16.0)
		if furados.is_empty():
			return "N2 %s: nenhum colisor na aresta escolhida (%s) para a fixture" % [id,str(ponto)]
		for c in furados:
			c.set_meta("camada_orig",c.collision_layer)
			c.collision_layer=0
		await tree.physics_frame
		await tree.physics_frame
		var e2: Dictionary=Q.entradas(w,id,da,db)
		var p2: Dictionary=Q.perimetro(w,id,da,db)
		for c in furados:
			c.collision_layer=int(c.get_meta("camada_orig"))
		await tree.physics_frame
		await tree.physics_frame
		if e2.ok or p2.falhas.is_empty():
			return "N2 %s: furo na parede não detectado (entradas.ok=%s perimetro livres=%d, %d colisores removidos em %s)" % [id,str(e2.ok),p2.falhas.size(),furados.size(),str(ponto)]
		# N3: porta bloqueada por um sólido no vão -> interior inalcançável
		var mid_d: Vector2=(da+db)*0.5
		var inward: Vector2=Vector2(0,-1)
		var bloco=w._box(mid_d+inward*6.0,Vector2(absf(db.x-da.x)+12.0,22.0))
		await tree.physics_frame
		await tree.physics_frame
		var e3: Dictionary=Q.entradas(w,id,da,db)
		bloco.free()
		await tree.physics_frame
		await tree.physics_frame
		if e3.ok:
			return "N3 %s: porta bloqueada NÃO foi detectada (%s)" % [id,str(e3)]
		var e4: Dictionary=Q.entradas(w,id,da,db)
		if not e4.ok or not Q.perimetro(w,id,da,db).falhas.is_empty():
			return "N3 %s: reverter a fixture não restaurou a passagem pela porta (%s)" % [id,str(e4)]
	# N4 (adendo do usuário, animal atravessando a casa): sem o lacre de porta a sonda de fauna TEM que acusar; com ele, nenhuma espécie entra em prédio algum
	if w.lacres_animais.is_empty():
		return "N4 nenhum lacre de porta para animais foi criado"
	for l in w.lacres_animais:
		l.collision_layer=0
	await tree.physics_frame
	await tree.physics_frame
	var sem: Dictionary=await Q.fauna_atravessa(w,["fox","hen"],150,["casa"])
	for l in w.lacres_animais:
		l.collision_layer=w.CAMADA_LACRE_ANIMAL
	await tree.physics_frame
	await tree.physics_frame
	if sem.falhas.is_empty():
		return "N4 animal entrando pela porta sem lacre NÃO foi detectado"
	var com: Dictionary=await Q.fauna_atravessa(w,["fox","hen","cow","rabbit"],150,["casa","venda_helena"])
	if not com.falhas.is_empty():
		return "N4 animal entrou em prédio com o lacre ativo: %s" % str(com.falhas.slice(0,4))
	return ""

## M06 interior validation with the real colliders: door, circulation (grid BFS), access to every piece, wake spot,
## pieces inside the floor, sleeping never leaves the hero stuck. Returns "" when everything holds.
static func interior_checks(w,id: String="casa") -> String:
	if not w.interior.has(id):
		return ""
	var tree=w.get_tree()
	var lay: Dictionary=w.interior[id]
	var floor_poly=PackedVector2Array()
	for p in lay.floor:
		floor_poly.append(Vector2(p[0],p[1]))
	for it in lay.items:
		for pp in it.polygon:
			if not Geometry2D.is_point_in_polygon(Vector2(pp[0],pp[1]),floor_poly):
				return "%s: móvel %s fora do piso" % [id,it.id]
	var da=Vector2(lay.door.a[0],lay.door.a[1])
	var db=Vector2(lay.door.b[0],lay.door.b[1])
	var mid=(da+db)/2.0
	if da.distance_to(db)<float(lay.folga_porta_px):
		return "%s: porta estreita: %.1f px" % [id,da.distance_to(db)]
	var inward=(Vector2(lay.floor[3][0],lay.floor[3][1])-Vector2(lay.floor[0][0],lay.floor[0][1])).normalized()
	var start: Vector2=mid+inward*10.0
	# grid BFS over the floor (hero collider)
	var step=4.0
	var seen={}
	var q: Array=[start]
	seen[Vector2i(roundi(start.x/step),roundi(start.y/step))]=true
	var xf=w.hero.global_transform
	while not q.is_empty():
		var cur: Vector2=q.pop_front()
		for d in [Vector2(step,0),Vector2(-step,0),Vector2(0,step),Vector2(0,-step)]:
			var nx: Vector2=cur+d
			var key=Vector2i(roundi(nx.x/step),roundi(nx.y/step))
			if seen.has(key) or not Geometry2D.is_point_in_polygon(nx,floor_poly):
				continue
			var t=Transform2D(0.0,cur)
			if w.hero.test_move(t,d):
				continue
			seen[key]=true
			q.append(nx)
	w.hero.global_transform=xf
	var reach=func(p: Vector2) -> bool:
		return seen.has(Vector2i(roundi(p.x/step),roundi(p.y/step)))
	if seen.size()<150:
		return "%s: circulação mínima: só %d células alcançáveis" % [id,seen.size()]
	# every piece must be reachable from the door side (some cell within 10 px of its footprint)
	for it in lay.items:
		if it.polygon.is_empty():
			continue                     # decoração de chão (tapete): sem colisão, não precisa de acesso
		var poly=PackedVector2Array()
		for pp in it.polygon:
			poly.append(Vector2(pp[0],pp[1]))
		var ok=false
		for key in seen:
			var c=Vector2(key.x*step,key.y*step)
			for i in range(poly.size()):
				var cp=Geometry2D.get_closest_point_to_segment(c,poly[i],poly[(i+1)%poly.size()])
				if cp.distance_to(c)<=10.0:
					ok=true
					break
			if ok:
				break
		if not ok:
			return "%s: móvel %s inacessível" % [id,it.id]
	var wake=Vector2(lay.wake[0],lay.wake[1])
	if not reach.call(wake):
		return "%s: ponto de acordar não alcançável pela porta" % id
	if w.hero.test_move(Transform2D(0.0,wake),Vector2(0.01,0)):
		return "%s: ponto de acordar colide" % id
	for ek in lay.get("estacoes",{}):
		var ep: Vector2=Vector2(lay.estacoes[ek][0],lay.estacoes[ek][1])
		if not reach.call(ep) or w.hero.test_move(Transform2D(0.0,ep),Vector2(0.01,0)):
			return "%s: estação '%s' inalcançável ou ocupada" % [id,ek]
	print("M06_INTERIOR ",id," ",JSON.stringify({"celulas_alcancaveis":seen.size(),"itens":lay.items.size(),"porta_px":snappedf(da.distance_to(db),0.1),"acordar_livre":true}))
	return ""

## M18 P0b: interiores do povoado. Com a física real do herói: entra pela porta e anda em linha reta até cada estação (sem atravessar móvel), sai pelo mesmo vão,
## e as paredes laterais/fundo barram (teste negativo dos dois lados). Devolve "" se tudo vale.
static func povoado_checks(w) -> String:
	var n: int=0
	var saved: Vector2=w.hero.position
	for id in w.interior:
		var lay: Dictionary=w.interior[id]
		if not bool(lay.get("povoado",false)):
			continue
		n+=1
		var e: String=interior_checks(w,id)
		if e!="":
			return e
		var da: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
		var db: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
		var mid: Vector2=(da+db)*0.5
		var fl: Array=lay.floor
		var a: Vector2=Vector2(fl[0][0],fl[0][1])
		var c: Vector2=Vector2(fl[2][0],fl[2][1])
		var alvos: Array=[]
		for ek in lay.estacoes:
			alvos.append(Vector2(lay.estacoes[ek][0],lay.estacoes[ek][1]))
		if alvos.is_empty():
			alvos.append(Vector2(lay.wake[0],lay.wake[1]))
		for alvo in alvos:
			# fora -> porta -> estação em linha reta, depois de volta pelo vão
			var rota: Array=[mid+Vector2(0,40),mid,mid+Vector2(0,-8),alvo,mid+Vector2(0,-8),mid,mid+Vector2(0,40)]
			w.hero.position=rota[0]
			for i in range(1,rota.size()):
				var steps: int=0
				while w.hero.position.distance_to(rota[i])>1.5 and steps<400:
					var mv: Vector2=(rota[i]-w.hero.position).limit_length(1.0)
					if w.hero.test_move(w.hero.global_transform,mv):
						var onde: Vector2=w.hero.position
						w.hero.position=saved
						return "%s: barrado em %s indo para %s" % [id,str(onde.round()),str(rota[i].round())]
					w.hero.position+=mv
					steps+=1
		# parede: de dentro para fora pelas laterais e pelo fundo (e de fora para dentro pelo lado leste) deve barrar
		var meio_y: float=(a.y+float(fl[3][1]))*0.5
		var testes: Array=[[Vector2(a.x+6.0,meio_y),Vector2(-1,0)],[Vector2(c.x-6.0,meio_y),Vector2(1,0)],[Vector2((a.x+c.x)*0.5,float(fl[3][1])+6.0),Vector2(0,-1)],
			[Vector2(c.x+12.0,meio_y),Vector2(-1,0)],[Vector2(a.x-12.0,meio_y),Vector2(1,0)],[Vector2(a.x+6.0,a.y-6.0),Vector2(0,1)]]
		for tt in testes:
			var pos: Vector2=tt[0]
			var dirv: Vector2=tt[1]
			var barrado: bool=false
			for i in range(24):
				if w.hero.test_move(Transform2D(0.0,pos),dirv):
					barrado=true
					break
				pos+=dirv
			if not barrado:
				w.hero.position=saved
				return "%s: parede atravessável a partir de %s na direção %s" % [id,str(tt[0]),str(dirv)]
	w.hero.position=saved
	if n<4:
		return "salas do povoado: só %d de 4" % n
	return ""

## Runs the pilot cutscene twice on the live scene (full + skipped) and verifies the contract. Returns "" when everything holds.
static func cutscene_checks(w) -> String:
	const Cut=preload("res://scripts/sim/cutscenes.gd")
	var tree=w.get_tree()
	w.cutscene_speed=40.0
	var cam0=w.get_viewport().get_camera_2d()
	var money0: int=int(w.sim.state.farm.campaign.money)
	var id: String="chegada_propriedade"
	if Cut.status(w.sim.state,id)!="nao_vista":
		return "estado inicial já tem a cena"
	var r=w.start_cutscene(id)
	if r==null:
		return "não iniciou"
	if not (w.hero.cinematic and w.hero.frozen):
		return "herói não ficou sob controle da cena"
	if w.start_cutscene(id)!=null:
		return "duas cutscenes ao mesmo tempo"
	await r.finished
	if w.hero.cinematic or w.hero.frozen or w.hero.acting:
		return "controle não devolvido ao fim"
	if w.get_viewport().get_camera_2d()!=cam0 or not w.ui_layer.visible:
		return "câmera/UI não restauradas ao fim"
	if r.ended_skipped:
		return "terminou como pulada sem pedir"
	if Cut.status(w.sim.state,id)!="vista" or not Cut.has_flag(w.sim.state,"chegada_assistida") or not Cut.has_flag(w.sim.state,"propriedade_conhecida"):
		return "estado/flags não persistidos"
	var door: Vector2=r.points()["casa_porta"]
	if w.hero.position.distance_to(door)>2.0:
		return "herói não chegou ao ponto final (%.1f px)" % w.hero.position.distance_to(door)
	if not r.events_emitted.has("chegada_concluida") or not r.log.has("camera") or not r.log.has("dialogo") or not r.log.has("expressao") or not r.log.has("luz"):
		return "passos esperados não executados: "+str(r.log)
	if not r.sounds_pending.is_empty():
		return "som ambiente ausente: "+str(r.sounds_pending)
	# replay + skip: nothing changes in state, control still returns, hero ends at the final spot
	w.hero.position=r.points()["inicio"]
	var r2=w.start_cutscene(id,true)
	if r2==null:
		return "replay não iniciou"
	await tree.create_timer(0.05).timeout
	r2.skip=true
	await r2.finished
	if not r2.ended_skipped or w.hero.cinematic or w.hero.frozen:
		return "pular não devolveu o controle"
	if w.hero.position.distance_to(door)>2.0:
		return "pular não levou o herói ao desfecho"
	if int(w.sim.state.farm.campaign.money)!=money0 or Cut.status(w.sim.state,id)!="vista":
		return "replay alterou o estado"
	# skip right at the start of a brand-new run (state erased): outcome applied once, flags set, no reward duplicated
	w.sim.state.erase("cutscenes")
	var r3=w.start_cutscene(id)
	r3.skip=true
	await r3.finished
	if Cut.status(w.sim.state,id)!="pulada" or not Cut.has_flag(w.sim.state,"chegada_assistida"):
		return "pular no início não aplicou o desfecho"
	if w.get_viewport().get_camera_2d()!=cam0 or w.hero.cinematic:
		return "pular no início deixou a câmera/controle presos"
	w.cutscene_speed=1.0
	return ""

static func run(w) -> void:
	var tree=w.get_tree()
	await tree.physics_frame
	await tree.physics_frame
	if w.camps==null or not w.sim.is_campaign():
		fail(w,30,"perfil campanha não iniciou")
		return
	var c: Dictionary=w.camps.camp()
	if c.money!=500 or not Fauna.alive_of(w.sim.state.fauna,"hen").is_empty():
		fail(w,31,"estado inicial")
		return
	# 1. fences: four garden gaps while broken
	var hidden=0
	for f in w.fences:
		if not f.node.visible:
			hidden+=1
			if f.body==null or not f.body.get_child(0).disabled:
				fail(w,32,"vão da cerca ainda tem colisão")
				return
	if hidden!=4:
		fail(w,33,"vãos da cerca esperados 4, obtidos %d" % hidden)
		return
	# 2. coop door collider: only exists when repaired and closed
	var n: Vector2=(w.camps.door_a-w.camps.door_b).orthogonal().normalized()
	var inside_dir: Vector2=(w.camps.coop_center-w.camps.door_mid).normalized()
	if n.dot(inside_dir)<0:
		n=-n
	var outside: Vector2=w.camps.door_mid-n*10.0
	var inside: Vector2=w.camps.door_mid+n*10.0
	w.hero.position=outside
	await tree.physics_frame
	if w.hero.test_move(w.hero.global_transform,inside-outside):
		fail(w,34,"porta em ruína deveria estar aberta")
		return
	c.structures.galinheiro.state="reparado"
	c.doors.galinheiro=false
	w.camps.refresh()
	await tree.physics_frame
	await tree.physics_frame
	if not w.hero.test_move(w.hero.global_transform,inside-outside):
		fail(w,35,"porta fechada não bloqueia")
		return
	c.doors.galinheiro=true
	w.camps.refresh()
	await tree.physics_frame
	await tree.physics_frame
	if w.hero.test_move(w.hero.global_transform,inside-outside):
		fail(w,36,"porta aberta bloqueia")
		return
	c.structures.galinheiro.state="ruina"
	w.camps.refresh()
	# 3. menu builds every tab
	w.menu.toggle(true)
	for t in ["status","shop","sell","works","acts"]:
		w.menu._tab(t)
		await tree.process_frame
	w.menu.toggle(false)
	# 3b. action timing: the effect happens at the clip's contact instant, exactly once (wood: loose wood on the ground)
	var wcell=-1
	var wbest=0.0
	for i in range(w.sim.state.farm.world.cells.size()):
		var wv=w.sim.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
		if wv>wbest:
			wbest=wv
			wcell=i
	if wcell>=0:
		w.hero.position=Vector2(780,430)
		var q0: float=Campaign.qty(c,"madeira")
		w.camps.perform({"kind":"wood","index":wcell,"label":"Madeira"})
		var animated: bool=w.hero.acting
		if animated:
			if absf(Campaign.qty(c,"madeira")-q0)>1e-9:
				fail(w,45,"efeito aplicado antes do contato da ação")
				return
			var guardf=0
			while w.hero.acting and guardf<120:
				guardf+=1
				w.camps.process_work(1.0/60.0)
				w.hero.call("_action_step",1.0/60.0)
			if Campaign.qty(c,"madeira")<=q0+1e-9:
				fail(w,46,"efeito não foi aplicado no contato")
				return
	# 4. real repair through the scene work mode
	var guard=0
	while Campaign.qty(c,"madeira")<6.0 and guard<60:
		guard+=1
		var best=-1
		var bv=0.0
		for i in range(w.sim.state.farm.world.cells.size()):
			var v=w.sim.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not w.sim.collect_wood(best).ok:
			break
	w.hero.position=w.camps.coop_center+Vector2(0,40)
	await tree.physics_frame
	var acts: Array=w.camps.actions_here()
	var found=false
	for a in acts:
		if a.kind=="repair" and a.id=="galinheiro":
			w.camps.perform(a)
			found=true
	if not found:
		fail(w,37,"ação de reforma não oferecida perto do galinheiro")
		return
	var frames=0
	while c.work!=null and frames<900:
		frames+=1
		w.camps.process_work(1.0/30.0)
		await tree.physics_frame
	if c.work!=null or c.structures.galinheiro.state!="reparado":
		fail(w,38,"obra não concluiu")
		return
	# 5. buy hen, advance days, node appears
	c.money=500
	var b=w.sim.buy("galinha",1.0,"smoke-h")
	if not b.ok:
		fail(w,39,"compra da galinha: "+b.message)
		return
	w.sim.observed=true
	w.sim.advance(2.0*1440.0)
	w._sync_fauna()
	var hen_nodes=0
	for a in w.fauna:
		if a.kind=="hen":
			hen_nodes+=1
	if hen_nodes!=1 or w.sim.owned_hens()!=1:
		fail(w,40,"galinha não apareceu na cena (%d)" % hen_nodes)
		return
	var derr: String=door_checks(w)
	if derr!="":
		fail(w,45,"portas: "+derr)
		return
	var colerr: String=colisao_checks(w)
	if colerr!="":
		fail(w,47,"colisão: "+colerr)
		return
	var nerr: String=await colisao_negativos(w)
	if nerr!="":
		fail(w,49,"colisão (fixtures negativas): "+nerr)
		return
	var fd: Dictionary=fauna_dist(w)
	print("M18_FAUNA t0 ",JSON.stringify(fd))
	if float(fd.fracao_maior_grupo)>0.55 or int(fd.celulas_ocupadas)<5:
		fail(w,52,"fauna agrupada: %s" % JSON.stringify(fd))
		return
	# controle negativo: o mesmo medidor reprova um grupo todo no mesmo canto
	var amontoado: Dictionary=fauna_dist_pts([Vector2(600,500),Vector2(620,510),Vector2(640,520),Vector2(610,540),Vector2(650,500),Vector2(1100,200)])
	if float(amontoado.fracao_maior_grupo)<=0.55:
		fail(w,53,"controle negativo da fauna: grupo amontoado deveria reprovar")
		return
	var mask0: int=w.hero.collision_mask
	w.hero.collision_mask=1          # heroi saudavel: vara/nada a agua funda (vale.gd::_update_water)
	var rch: Dictionary=alcance_checks(w)
	rch.erase("rota_pedregal")
	print("M18_ALCANCE saudavel ",JSON.stringify(rch))
	w.hero.collision_mask=3          # heroi exausto (energia < 0,15): a agua funda bloqueia
	var rch2: Dictionary=alcance_checks(w,10.0,true)
	var rota_pedregal: Array=rch2.get("rota_pedregal",[])
	rch2.erase("rota_pedregal")
	print("M18_ALCANCE exausto ",JSON.stringify(rch2))
	# Não confundir acesso com natação: relatar explicitamente as regiões
	# e marcos que a máscara de bloqueio de água permite alcançar.
	print("PF29_ROTAS_SEM_NADO ",JSON.stringify({"regioes":rch2.regioes,"destinos_bloqueados":rch2.chaves_inalcancaveis,"ilhas":rch2.ilhas}))
	w.hero.collision_mask=mask0
	if float(w.data.size[1])>784.0:
		if w.shallow_fords.is_empty():
			fail(w,52,"PF30: vaus do atlas não carregados")
			return
		if not rch2.chaves_inalcancaveis.is_empty() or not rch2.ilhas.is_empty():
			fail(w,53,"PF33: destinos ou áreas isoladas sem natação: %s" % JSON.stringify(rch2))
			return
		var percurso: Dictionary=rota_pedregal_checks(w,rota_pedregal)
		print("PF33_PEDREGAL_IDA_VOLTA ",JSON.stringify(percurso))
		if not percurso.ok:
			fail(w,54,"PF33: rota do pedregal não reproduzível: %s" % percurso.erro)
			return
	if float(rch.fracao)<0.98 or not rch.ilhas.is_empty() or not rch.chaves_inalcancaveis.is_empty():
		fail(w,50,"mapa não navegável para o herói saudável: %s" % JSON.stringify(rch))
		return
	if not (float(rch2.fracao)<float(rch.fracao)):
		fail(w,51,"controle negativo: a água funda deveria bloquear o herói exausto (a sonda não enxerga bloqueio)")
		return
	var aerr: String=acesso_checks(w)
	if aerr!="":
		fail(w,46,"acesso: "+aerr)
		return
	var perr: String=povoado_checks(w)
	if perr!="":
		fail(w,48,"interiores do povoado: "+perr)
		return
	# 5b. interior: real-scale furniture, circulation, access, wake spot, sleeping
	var ierr: String=interior_checks(w)
	if ierr!="":
		fail(w,43,"interior: "+ierr)
		return
	if w.interior.has("casa"):
		w.hero.position=w.camps.bed_pos+Vector2(0,24)
		await tree.physics_frame
		w._update_room()
		var before_day: int=w.sim.day()
		w.camps.perform({"kind":"sleep","label":"Dormir"})
		await tree.physics_frame
		var wk: Array=w.interior.casa.wake
		if not w.hero.visible or w.hero.position.distance_to(Vector2(wk[0],wk[1]))>1.0 or w.sim.day()<=before_day-1:
			fail(w,44,"dormir: herói não voltou ao ponto livre ao lado da cama")
			return
	# 5c. M07 cutscenes on the real scene: full playback, skip, no duplicate effects, control and camera always returned
	var cerr: String=await cutscene_checks(w)
	if cerr!="":
		fail(w,45,"cutscene: "+cerr)
		return
	# 6. save/load through the real store
	var dec=Save.decode(Save.encode(w.sim.state))
	if not dec.has("state"):
		fail(w,41,"save: "+str(dec.get("error")))
		return
	var v=w.sim.validate()
	if v!="":
		fail(w,42,"mundo inválido: "+v)
		return
	# M17 P0: orçamento de arranque (a água viva construía tudo no _ready: ~15 s no PC, travava no S23). Folga grande p/ CI; alvo real < 5 s.
	if w.boot_ready_ms<0 or w.boot_ready_ms>12000:
		fail(w,43,"arranque lento: pronto em %d ms (orçamento 12000)" % w.boot_ready_ms)
		return
	if w.agua_viva.construidos>40:
		fail(w,44,"água viva construiu %d blocos (esperado só os visíveis)" % w.agua_viva.construidos)
		return
	print("M17_BOOT_BUDGET pronto_ms=",w.boot_ready_ms," blocos_agua=",w.agua_viva.construidos," ms_agua=",snappedf(w.agua_viva.ms_construcao,0.1))
	var cnt: Dictionary=_count_nodes(w.get_tree().root)
	print("M17_PERF nos=",cnt.nos," sprites=",cnt.sprites," particulas=",cnt.parts," colisores=",cnt.colisores," objetos=",int(Performance.get_monitor(Performance.OBJECT_COUNT))," mem_estatica_mb=",snappedf(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0,0.1))
	print("M06_SMOKE_OK fences_gap=",hidden," work_frames=",frames," hens=",hen_nodes," money=",c.money," structures=",JSON.stringify(c.structures))
	w.get_tree().quit()

## M17 métrica de desempenho (auditoria): conta nós por tipo na cena viva.
static func _count_nodes(n: Node) -> Dictionary:
	var c: Dictionary={"nos":1,"sprites":1 if n is Sprite2D else 0,"parts":1 if (n is CPUParticles2D or n is GPUParticles2D) else 0,"colisores":1 if (n is CollisionShape2D or n is CollisionPolygon2D) else 0}
	for ch in n.get_children():
		var d: Dictionary=_count_nodes(ch)
		for k in c:
			c[k]+=d[k]
	return c
