extends SceneTree
## M05/M06 locomotion tests on the real animal script (_animate_rig), for every art set:
##  - foot slip: planted feet (tracked by proximity) stay within one frame step while the body moves
##  - planted feet touch the ground line; cadence band; chosen gait matches the speed band
##  - frame continuity (silhouette IoU / centroid jump) and pivot stability
## Sets: pixellab (candidate art, criterion), rig (M05 procedural, non-definitive, reported), approved (Campo 20 art
## with measured contact: slip is REPORTED, not a pass/fail criterion, because the approved frames carry
## a short stride; this documents the residual slide honestly).
const AnimalScript=preload("res://scripts/animal.gd")
const RigDb=preload("res://scripts/sim/rig_db.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _img(path: String) -> Image:
	return RigDb.texture(path).get_image()

func _fx(f: Array) -> float:
	return float(f[1]) if f.size()>=4 else float(f[0])

func _fy(f: Array) -> float:
	return float(f[2]) if f.size()>=4 else float(f[1])

func _fp(f: Array) -> bool:
	return bool(f[3]) if f.size()>=4 else bool(f[2])

func _stats(a: Image,b: Image) -> Array:
	var inter=0
	var uni=0
	var ca=Vector2.ZERO
	var cb=Vector2.ZERO
	var na=0
	var nb=0
	var w=mini(a.get_width(),b.get_width())
	var h=mini(a.get_height(),b.get_height())
	for y in range(h):
		for x in range(w):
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
	var per={}
	var worst_ratio=0.0
	var waive: Dictionary={}
	var wf=FileAccess.open("res://art_pixellab/pixellab_sets.json",FileAccess.READ)
	if wf!=null:
		var cfg=JSON.parse_string(wf.get_as_text())
		if cfg is Dictionary:
			for k in cfg:
				if cfg[k] is Dictionary and cfg[k].has("waive_slip"):
					for gk in cfg[k].waive_slip:
						waive["pixellab/%s/%s" % [k,gk]]=cfg[k].waive_slip[gk]
	var only_sets: String=OS.get_environment("GAIT_SETS")
	var only_kinds: String=OS.get_environment("GAIT_KINDS")
	for sname in ["rig","pixellab","approved"]:
		if only_sets!="" and not only_sets.split(",").has(sname):
			continue
		var criterion: bool=sname=="pixellab"
		for kind in RigDb.kinds(sname):
			if only_kinds!="" and not only_kinds.split(",").has(kind):
				continue
			RigDb.override_set=sname
			var sp: Dictionary=RigDb.species_in(sname,kind)
			var anchor_default: Array=sp.anchor
			var dirs_have: Array=sp.get("dirs",["e"])
			for gname in sp.gaits:
				var g: Dictionary=sp.gaits[gname]
				var D: float=g.D
				var N: int=g.N
				var worst_iou=1.0
				var worst_jump=0.0
				var rows: Array=[]
				for dk in ["e","w","s","n"]:
					if not g.has(dk):
						continue
					check(g[dk].size()==N,"%s/%s/%s: quadros da vista %s" % [sname,kind,gname,dk])
					var imgs: Array=[]
					for fr in g[dk]:
						imgs.append(_img(fr.file))
					for i in range(N):
						var m=_stats(imgs[i],imgs[(i+1)%N])
						worst_iou=minf(worst_iou,m[0])
						worst_jump=maxf(worst_jump,m[1])
					if dk=="e":
						for i in range(N):
							var planted=false
							for f in g[dk][i].feet:
								if _fp(f):
									planted=true
							if planted:
								rows.append(_bottom_row(imgs[i]))
				var row_span: int=(rows.max()-rows.min()) if not rows.is_empty() else 0
				check(worst_iou>=0.30,"%s/%s/%s: silhueta descontínua (IoU %.2f)" % [sname,kind,gname,worst_iou])
				check(worst_jump<=4.5,"%s/%s/%s: centroide salta %.2f px" % [sname,kind,gname,worst_jump])
				check(row_span<=3,"%s/%s/%s: pivô vertical oscila %d px" % [sname,kind,gname,row_span])
				for fr in g.e:
					for f in fr.feet:
						if _fp(f):
							check(absf(_fy(f)-float(anchor_default[1]))<=1.6,"%s/%s/%s: pé apoiado fora do chão" % [sname,kind,gname])
				var lo: float=maxf(float(g.vmin)+12.0,8.0)
				var hi: float=float(g.vmax)-3.0
				if hi<lo:
					hi=lo+1.0
				var mid: float=(lo+hi)/2.0
				var worst_slip=0.0
				var worst_slip_vert=0.0   # vistas frontal/dorsal: reportado, nao e criterio (o rastreador de pes so valida o perfil)
				var cad_max=0.0
				for dk in ["e","s","n"]:
					if not g.has(dk):
						continue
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
						var tracks: Array=[]
						var gait_ok=true
						var anc: Array=sp.get("anchors",{}).get(dk,anchor_default)
						for frame in range(240):
							body+=vec*dt
							a.state="wander"
							a._animate_rig(dt,vec*dt)
							if frame<40:
								continue
							if a.rig_gait!=gname:
								gait_ok=false
							var seen=[]
							for f in a.rig_feet:
								if not _fp(f):
									continue
								var coord: float=body.x+(_fx(f)-float(anc[0])) if dk=="e" else body.y+(_fy(f)-float(anc[1]))
								var best=-1
								var bd=2.6
								for ti in range(tracks.size()):
									if tracks[ti].open and absf(tracks[ti].last-coord)<bd:
										bd=absf(tracks[ti].last-coord)
										best=ti
								if best<0:
									tracks.append({"last":coord,"min":coord,"max":coord,"open":true})
									seen.append(tracks.size()-1)
								else:
									tracks[best].last=coord
									tracks[best].min=minf(tracks[best].min,coord)
									tracks[best].max=maxf(tracks[best].max,coord)
									seen.append(best)
							for ti in range(tracks.size()):
								if not seen.has(ti):
									tracks[ti].open=false
						check(gait_ok,"%s/%s/%s/%s v=%.0f: marcha escolhida fora da faixa" % [sname,kind,gname,dk,v])
						for t in tracks:
							if dk=="e":
								worst_slip=maxf(worst_slip,t.max-t.min)
							else:
								worst_slip_vert=maxf(worst_slip_vert,t.max-t.min)
						cad_max=maxf(cad_max,v/D)
						a.queue_free()
				var tol: float=D/float(N)+0.12
				var wkey: String="%s/%s/%s" % [sname,kind,gname]
				if criterion and not waive.has(wkey):
					check(worst_slip<=tol,"%s/%s/%s: deslizamento %.2f px > %.2f" % [sname,kind,gname,worst_slip,tol])
					worst_ratio=maxf(worst_ratio,worst_slip/tol)
				elif waive.has(wkey):
					print("M06_GAIT_WAIVER ",wkey," slip=%.2f tol=%.2f: %s" % [worst_slip,tol,waive[wkey]])
				if criterion:
					check(cad_max<=9.0,"%s/%s/%s: cadência %.1f Hz alta demais" % [sname,kind,gname,cad_max])
				per[sname+"/"+kind+"/"+gname]={"D_px":snappedf(D,0.1),"D_measured":snappedf(float(g.get("D_measured",D)),0.1),"slip_px":snappedf(worst_slip,0.01),"slip_frontal_dorsal_px":snappedf(worst_slip_vert,0.01),"tol_px":snappedf(tol,0.01),
					"waived":waive.has(sname+"/"+kind+"/"+gname),"cadence_max_hz":snappedf(cad_max,0.1),"iou_min":snappedf(worst_iou,0.01),"centroid_jump_px":snappedf(worst_jump,0.01),"pivot_span_px":row_span,"criterion":criterion}
	RigDb.override_set=""
	print("M05_GAIT ",JSON.stringify({"failures":failures.size(),"worst_slip_over_tol":snappedf(worst_ratio,0.01),"gaits":per}))
	if failures.is_empty():
		print("M05_GAIT_OK")
	quit(0 if failures.is_empty() else 1)
