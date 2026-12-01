extends SceneTree
## M05 locomotion tests on the real animal script (_animate_rig):
##  - foot slip: world position of every planted foot stays within one frame step
##  - planted feet touch the ground line of the cell (pivot/contact)
##  - cadence stays in a natural band; gait chosen matches the speed band
##  - frame continuity: silhouette IoU / centroid jump between consecutive frames
##  - pivot stability: lowest opaque row does not wander while feet are planted
const AnimalScript=preload("res://scripts/animal.gd")
const RigDb=preload("res://scripts/sim/rig_db.gd")
var failures: Array=[]
var report: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _img(path: String) -> Image:
	return RigDb.texture(path).get_image()

func _centroid_iou(a: Image,b: Image) -> Array:
	var inter=0
	var uni=0
	var ca=Vector2.ZERO
	var cb=Vector2.ZERO
	var na=0
	var nb=0
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			var pa=a.get_pixel(x,y).a>0.5
			var pb=b.get_pixel(x,y).a>0.5
			if pa:
				ca+=Vector2(x,y)
				na+=1
			if pb:
				cb+=Vector2(x,y)
				nb+=1
			if pa and pb:
				inter+=1
			if pa or pb:
				uni+=1
	return [float(inter)/maxf(uni,1),(ca/maxf(na,1)).distance_to(cb/maxf(nb,1))]

func _bottom_row(img: Image) -> int:
	for y in range(img.get_height()-1,-1,-1):
		for x in range(img.get_width()):
			if img.get_pixel(x,y).a>0.5:
				return y
	return -1

func _init() -> void:
	RigDb.ensure()
	var root=Node2D.new()
	get_root().add_child(root)
	await process_frame
	var total_slip_max=0.0
	var per={}
	for kind in RigDb.data.species:
		var sp: Dictionary=RigDb.data.species[kind]
		var anchor: Array=sp.anchor
		for gname in sp.gaits:
			var g: Dictionary=sp.gaits[gname]
			var D: float=g.D
			var N: int=g.N
			# --- static frame checks (directional views must all exist)
			for dk in ["e","s","n"]:
				check(g.has(dk) and g[dk].size()==N,"%s/%s: faltam quadros da vista %s" % [kind,gname,dk])
			# continuity + pivot, per direction
			var worst_iou=1.0
			var worst_jump=0.0
			var rows: Array=[]
			for dk in ["e","s","n"]:
				var imgs: Array=[]
				for fr in g[dk]:
					imgs.append(_img(fr.file))
				for i in range(N):
					var j=(i+1)%N
					var m=_centroid_iou(imgs[i],imgs[j])
					worst_iou=minf(worst_iou,m[0])
					worst_jump=maxf(worst_jump,m[1])
				if dk=="e":
					for i in range(N):
						var planted=false
						for f in g[dk][i].feet:
							if f[3]:
								planted=true
						if planted:
							rows.append(_bottom_row(imgs[i]))
			var row_span: int=(rows.max()-rows.min()) if not rows.is_empty() else 0
			check(worst_iou>=0.45,"%s/%s: silhueta descontínua (IoU %.2f)" % [kind,gname,worst_iou])
			check(worst_jump<=3.2,"%s/%s: centroide salta %.2f px" % [kind,gname,worst_jump])
			check(row_span<=2,"%s/%s: pivô vertical oscila %d px com pé apoiado" % [kind,gname,row_span])
			# --- planted feet touch the ground line (side view, exact by construction)
			for fr in g.e:
				for f in fr.feet:
					if f[3]:
						check(absf(float(f[2])-float(anchor[1]))<0.51,"%s/%s: pé apoiado fora do chão (%.2f vs %.2f)" % [kind,gname,float(f[2]),float(anchor[1])])
			# --- foot slip while moving, three speeds per direction
			var lo: float=maxf(float(g.vmin)+12.0,8.0)
			var hi: float=float(g.vmax)-3.0
			var mid: float=(lo+hi)/2.0
			var worst_slip=0.0
			var cad_min=1e9
			var cad_max=0.0
			for dk in ["e","s","n"]:
				for v in [lo,mid,hi]:
					var a=CharacterBody2D.new()
					a.set_script(AnimalScript)
					a.set("kind",kind)
					a.set("clips",{})
					root.add_child(a)
					a.face=dk
					var vec=Vector2(v,0) if dk=="e" else (Vector2(0,v) if dk=="s" else Vector2(0,-v))
					var dt=1.0/60.0
					var body=Vector2.ZERO
					var segs={}
					var open={}
					var gait_ok=true
					for frame in range(240):
						body+=vec*dt
						a.state="wander"
						a._animate_rig(dt,vec*dt)
						if frame<40:
							continue
						if a.rig_gait!=gname:
							gait_ok=false
						for f in a.rig_feet:
							var coord: float
							if dk=="e":
								coord=body.x+(float(f[1])-float(anchor[0]))
							else:
								coord=body.y+(float(f[2])-float(anchor[1]))
							var key: String=str(f[0])
							if f[3]:
								if not open.get(key,false):
									segs[key+str(segs.size())]=[coord,coord]
									open[key]=segs.keys()[segs.size()-1]
								else:
									var s: Array=segs[open[key]]
									s[0]=minf(s[0],coord)
									s[1]=maxf(s[1],coord)
							else:
								open[key]=false
					check(gait_ok,"%s/%s/%s v=%.0f: marcha escolhida não corresponde à faixa" % [kind,gname,dk,v])
					for k in segs:
						worst_slip=maxf(worst_slip,segs[k][1]-segs[k][0])
					var f_eff: float=v/D
					cad_min=minf(cad_min,f_eff)
					cad_max=maxf(cad_max,f_eff)
					a.queue_free()
			var tol: float=D/float(N)+0.12
			check(worst_slip<=tol,"%s/%s: deslizamento %.2f px > %.2f" % [kind,gname,worst_slip,tol])
			check(cad_max<=8.5,"%s/%s: cadência %.1f Hz alta demais" % [kind,gname,cad_max])
			total_slip_max=maxf(total_slip_max,worst_slip/tol)
			per[kind+"/"+gname]={"D_px":snappedf(D,0.1),"slip_px":snappedf(worst_slip,0.01),"tol_px":snappedf(tol,0.01),"cadence_hz":[snappedf(cad_min,0.1),snappedf(cad_max,0.1)],
				"iou_min":snappedf(worst_iou,0.01),"centroid_jump_px":snappedf(worst_jump,0.01),"pivot_span_px":row_span,"speed_px_s":[snappedf(lo,1),snappedf(hi,1)]}
	print("M05_GAIT ",JSON.stringify({"failures":failures.size(),"worst_slip_over_tol":snappedf(total_slip_max,0.01),"gaits":per}))
	if failures.is_empty():
		print("M05_GAIT_OK")
	quit(0 if failures.is_empty() else 1)
