extends SceneTree
## M18 P0b: interiores do povoado (dados). Quatro salas jogáveis dentro da pegada da arte de cada lote, sem sobreposição entre si, porta no vão da parede da frente alinhada ao nó do grafo,
## mobília dentro do piso e sem sobreposição, corredor porta->estação livre, estações livres, morador de cada sala existe e trabalha na porta daquela sala. A física (paredes, entrada só pelo vão)
## é verificada na cena real pelo smoke (`povoado_checks`, código 48, e `colisao_checks`, 47).
const Moradores=preload("res://scripts/sim/moradores.gd")
const Layout=preload("res://scripts/sim/layout_m15.gd")
var failures: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _rect(poly: Array) -> Rect2:
	var r: Rect2=Rect2(Vector2(poly[0][0],poly[0][1]),Vector2.ZERO)
	for p in poly:
		r=r.expand(Vector2(p[0],p[1]))
	return r

func _init() -> void:
	var lay: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/interior_layout.json")).rooms
	var pl: Dictionary=Layout.povoado()
	var salas: Array=[]
	for rid in lay:
		if bool(lay[rid].get("povoado",false)):
			salas.append(rid)
	salas.sort()
	check(salas==["consultorio_clara","mercado_comunitario","oficina_tobias","venda_helena"],"salas do povoado: "+str(salas))
	var floors: Dictionary={}
	for rid in salas:
		var r: Dictionary=lay[rid]
		var lot: Dictionary=pl.lotes[rid]
		var fl: Rect2=_rect(r.floor)
		floors[rid]=fl
		# dentro da pegada da arte do lote (largura da arte, acima do pé)
		var foot: Vector2=Layout.lot_foot(lot)
		check(fl.position.x>=foot.x-110.0 and fl.end.x<=foot.x+110.0 and fl.end.y<=foot.y and fl.position.y>=foot.y-150.0,"%s: piso %s fora da arte do lote (pé %s)" % [rid,str(fl),str(foot)])
		check(fl.size.x>=120.0 and fl.size.y>=60.0,"%s: piso pequeno %s" % [rid,str(fl.size)])
		# porta: vão na parede da frente, largura, centro alinhado ao nó de chegada
		var da: Vector2=Vector2(r.door.a[0],r.door.a[1])
		var db: Vector2=Vector2(r.door.b[0],r.door.b[1])
		check(absf(da.y-fl.end.y)<0.5 and absf(db.y-fl.end.y)<0.5,"%s: porta fora da parede da frente" % rid)
		check(da.distance_to(db)>=float(r.folga_porta_px),"%s: vão estreito %.1f" % [rid,da.distance_to(db)])
		var mid: Vector2=(da+db)*0.5
		check(absf(mid.x-Layout.lot_door(lot).x)<=1.5,"%s: porta desalinhada do lote (%.1f)" % [rid,mid.x-Layout.lot_door(lot).x])
		# peças: dentro do piso, sem sobreposição, corredor da porta livre
		var rects: Array=[]
		for it in r.items:
			if it.polygon.is_empty():
				continue
			var ir: Rect2=_rect(it.polygon)
			check(fl.encloses(ir),"%s/%s fora do piso" % [rid,str(it.id)])
			for o in rects:
				check(not ir.intersects(o.r),"%s: %s sobrepõe %s" % [rid,str(it.id),str(o.id)])
			rects.append({"id":it.id,"r":ir})
			var corredor: Rect2=Rect2(Vector2(da.x,fl.end.y-26.0),Vector2(db.x-da.x,26.0))
			check(not ir.intersects(corredor),"%s: %s bloqueia o corredor da porta" % [rid,str(it.id)])
		# estações livres e alcançáveis em linha reta a partir de dentro da porta
		var dentro: Vector2=mid+Vector2(0,-9.0)
		for ek in r.estacoes:
			var ep: Vector2=Vector2(r.estacoes[ek][0],r.estacoes[ek][1])
			check(fl.has_point(ep),"%s: estação %s fora do piso" % [rid,ek])
			for o in rects:
				check(not (o.r as Rect2).grow(3.0).has_point(ep),"%s: estação %s dentro de %s" % [rid,ek,str(o.id)])
				var cruza: bool=false
				for i in range(41):
					var q: Vector2=dentro.lerp(ep,float(i)/40.0)
					if (o.r as Rect2).grow(3.0).has_point(q):
						cruza=true
						break
				check(not cruza,"%s: rota porta->%s cruza %s" % [rid,ek,str(o.id)])
		# arte exportada
		check(FileAccess.file_exists("res://data/"+str(r.piso.file)),"%s: piso ausente" % rid)
		check(FileAccess.file_exists("res://data/"+str(r.paredes.fundo)) and FileAccess.file_exists("res://data/"+str(r.paredes.frente)),"%s: paredes ausentes" % rid)
		# morador: existe, trabalha na porta desta sala (nó do grafo no lado de fora do vão)
		var res: String=str(r.get("residente",""))
		if res!="":
			check(Moradores.defs().moradores.has(res),"%s: morador %s inexistente" % [rid,res])
			var no: Vector2=Moradores.node_pos(str(Moradores.defs().moradores[res].trabalho))
			check(absf(no.x-mid.x)<=12.0 and no.y>fl.end.y and no.y-fl.end.y<=20.0,"%s: nó de trabalho %s não é a porta da sala" % [rid,str(no)])
			check(r.estacoes.has("trabalho") and r.estacoes.has("casa"),"%s: estações trabalho/casa ausentes" % rid)
	# salas não se sobrepõem entre si
	for i in range(salas.size()):
		for j in range(i+1,salas.size()):
			check(not (floors[salas[i]] as Rect2).intersects(floors[salas[j]]),"%s sobrepõe %s" % [salas[i],salas[j]])
	print("M18_INTERIORES_POVOADO ",JSON.stringify({"salas":salas.size(),"falhas":failures.size()}))
	if failures.is_empty():
		print("M18_INTERIORES_POVOADO_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
