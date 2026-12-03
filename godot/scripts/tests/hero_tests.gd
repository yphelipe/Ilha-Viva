extends SceneTree
## M06 hero locomotion tests on the real player state machine and the approved PixelLab bodies:
## godot --headless --fixed-fps 60 --path godot -s res://scripts/tests/hero_tests.gd
const PlayerScript=preload("res://scripts/player.gd")
const Appearance=preload("res://scripts/sim/appearance.gd")
var failures: Array=[]
var report: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

const _ALCANCE=["pickup","enxada","machado","foice","regador","pescar","nadar","ordenhar","carregar","beber","comer"]

## NEGATIVO da regra de alcance: 8 px abaixo da linha de chao reprova; 4 px de alcance passa.
static func _alcance_ok(dev: int) -> bool:
	return dev<=5

func _bbox(tex: Texture2D) -> Rect2i:
	var img: Image=tex.get_image()
	var minx=9999
	var miny=9999
	var maxx=-1
	var maxy=-1
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if img.get_pixel(x,y).a>0.5:
				minx=mini(minx,x)
				miny=mini(miny,y)
				maxx=maxi(maxx,x)
				maxy=maxi(maxy,y)
	return Rect2i(minx,miny,maxx-minx+1,maxy-miny+1)

func _slip(feet: Array,N: int,D: float,v: float,cum: Array=[]) -> float:
	var tracks: Array=[]
	var body=0.0
	var phase=0.0
	var dt=1.0/60.0
	for frame in range(300):
		body+=v*dt
		phase+=v*dt/D
		var fr: float=fposmod(phase,1.0)
		var i: int=int(fr*float(N))%N
		if not cum.is_empty():
			i=N-1
			for ci in range(cum.size()):
				if fr<float(cum[ci]):
					i=ci
					break
		if frame<40:
			continue
		var seen=[]
		for f in feet[i]:
			if not bool(f[2]):
				continue
			var coord: float=body+float(f[0])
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
	var worst=0.0
	for t in tracks:
		worst=maxf(worst,t.max-t.min)
	return worst

func _init() -> void:
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	if not ha is Dictionary:
		check(false,"hero_anim.json ausente")
		_finish()
		return
	check(_alcance_ok(4) and not _alcance_ok(8),"regra de alcance: 4 px passa e 8 px reprova (negativo)")
	var target: float=float(ha.alvo_altura_px)
	for sex in ha.bodies.keys():                       # M18: inclui corpos novos (masc_robusto); toda a bateria vale para cada corpo
		check(ha.bodies.has(sex),"corpo ausente "+sex)
		if not ha.bodies.has(sex):
			continue
		var body: Dictionary=ha.bodies[sex]
		var atlas: Dictionary=body.atlas
		# 1. structure: 4 directions, 8 frames, idle, pickup
		for act in ["walk","run"]:
			for d in ["down","up","left","right"]:
				check(atlas[act].has(d) and atlas[act][d].size()==8,"%s/%s/%s: 8 quadros" % [sex,act,d])
		for d in ["down","up","left","right"]:
			check(atlas.idle.has(d) and atlas.idle[d].size()==1,"%s idle %s" % [sex,d])
			check(atlas.pickup.has(d) and atlas.pickup[d].size()>=4,"%s pickup %s" % [sex,d])
		# 2. scale + ground contact + pivots on every frame
		var heights=[]
		var floor_dev=0       # walk/idle/pickup: feet on the ground line
		var reach_dev=0       # pickup/tools: quadros de alcance (o primeiro quadro, em pe, segue a regra do chao)
		var air_dev=0         # run: flight phase may lift the figure a few px
		var frames_checked=0
		for act in atlas:
			for d in atlas[act]:
				for f in atlas[act][d]:
					var tex=load("res://data/"+body.images[f.id])
					if not tex is Texture2D:
						check(false,"textura ausente "+f.id)
						continue
					var bb: Rect2i=_bbox(tex)
					frames_checked+=1
					var bottom: int=bb.position.y+bb.size.y
					var dev: int=absi(bottom-int(f.ay))
					if act=="run":
						air_dev=maxi(air_dev,dev)
					elif _ALCANCE.has(act) and f!=atlas[act][d][0]:
						reach_dev=maxi(reach_dev,dev)     # mao/ponta da ferramenta alcancando o chao a frente dos pes (M18)
					else:
						floor_dev=maxi(floor_dev,dev)
					if act=="walk" and d=="down":
						heights.append(bb.size.y)
		check(floor_dev<=2,"%s: pés fora da linha de chão (desvio %d px)" % [sex,floor_dev])
		check(_alcance_ok(reach_dev),"%s: quadros de alcance afundam/flutuam %d px (limite 5, ponta da ferramenta/mao a frente dos pes)" % [sex,reach_dev])
		check(air_dev<=6,"%s: corrida com a figura longe do chão (%d px)" % [sex,air_dev])
		heights.sort()
		var med: float=float(heights[heights.size()/2])
		check(absf(med-target)<=3.0,"%s: altura %.0f px longe do alvo %.0f" % [sex,med,target])
		# 3. foot slip (profile) at real speeds, and cadence
		for act in ["walk","run"]:
			var feet: Array=body.feet[act].feet
			var cyc: float=float(atlas[act].right[0].cyc)
			var speeds=[PlayerScript.WALK_PX,PlayerScript.STROLL_PX] if act=="walk" else [PlayerScript.RUN_PX,PlayerScript.RUN_PX*0.8]
			var worst=0.0
			for v in speeds:
				worst=maxf(worst,_slip(feet,8,cyc,v,atlas[act].right[0].get("cum",[])))
			var tol: float=clampf(0.1*cyc,3.0,5.0)      # M16: ciclos naturais são mais longos; o pé de apoio pode derrapar até 10% do ciclo (mín. 3 px, máx. 5 px)
			var cad: float=speeds[0]/cyc
			report["%s/%s" % [sex,act]]={"ciclo_px":cyc,"deslizamento_px":snappedf(worst,0.01),"tolerancia_px":snappedf(tol,0.01),"razao":snappedf(worst/tol,0.01),"cadencia_hz":snappedf(cad,0.01),"altura_px":med}
			check(worst<=tol,"%s/%s: deslizamento %.2f px > %.2f" % [sex,act,worst,tol])
			check(cad<=(4.0 if act=="walk" else 4.2),"%s/%s: cadência %.2f Hz alta demais" % [sex,act,cad])
		# 4. transitions on the real state machine
		var pl=CharacterBody2D.new()
		pl.set_script(PlayerScript)
		pl.set("atlas",atlas)
		pl.set("images",body.images)
		get_root().add_child(pl)
		await process_frame
		pl.dir="right"
		var dt=1.0/60.0
		var prev_phase=0.0
		var max_jump=0.0
		var cyc_w: float=float(atlas.walk.right[0].cyc)
		for i in range(60):
			pl.visual_step(PlayerScript.WALK_PX*dt,false,dt)
		check(pl.anim=="walk","%s: caminhada não iniciou" % sex)
		var ph_before: float=pl.phase
		# hold run requested for less than RUN_HOLD: must NOT switch (anti-flicker)
		for i in range(4):
			pl.visual_step(PlayerScript.WALK_PX*dt,true,dt)
		check(pl.anim=="walk","%s: marcha oscilou antes do tempo de histerese" % sex)
		for i in range(30):
			pl.visual_step(PlayerScript.RUN_PX*dt,true,dt)
		check(pl.anim=="run" and pl.run_state,"%s: corrida não iniciou" % sex)
		# phase continuity across the switch: per-step phase change never exceeds travel/cycle (+eps)
		var p0=0.0
		var switch_jump=0.0
		pl.phase=0.40
		pl.run_state=false
		pl.anim="walk"
		pl.visual_step(PlayerScript.WALK_PX*dt,false,dt)
		p0=pl.phase
		for i in range(10):
			pl.visual_step(PlayerScript.RUN_PX*dt,true,dt)
			var cyc_now: float=float(atlas[pl.anim].right[0].cyc)
			var expect: float=PlayerScript.RUN_PX*dt/cyc_now
			var dp: float=fposmod(pl.phase-p0,1.0)
			switch_jump=maxf(switch_jump,absf(dp-expect))
			p0=pl.phase
		check(switch_jump<0.02,"%s: salto de fase na troca andar→correr (%.3f)" % [sex,switch_jump])
		# direction change keeps the phase (no restart)
		var pa: float=pl.phase
		pl.dir="down"
		pl.visual_step(PlayerScript.RUN_PX*dt,true,dt)
		check(absf(fposmod(pl.phase-pa,1.0)-PlayerScript.RUN_PX*dt/float(atlas.run.down[0].cyc))<0.02,"%s: fase reiniciou na troca de direção" % sex)
		# stop: after STOP_HOLD the idle pose; restart begins at phase 0 (no pop)
		for i in range(12):
			pl.visual_step(0.0,false,dt)
		check(pl.anim=="idle","%s: não voltou à parada" % sex)
		pl.visual_step(PlayerScript.WALK_PX*dt,false,dt)
		check(pl.phase<0.2,"%s: caminhada não recomeçou da fase inicial" % sex)
		# 5. actions: available clip plays and returns to idle; missing clip never mixes another art in
		pl.dir="right"
		check(pl.has_action("pickup") and pl.play_action("pickup",0.5),"%s: pickup indisponível" % sex)
		for i in range(40):
			pl.call("_action_step",dt)
		check(not pl.acting and pl.anim=="idle","%s: ação não terminou" % sex)
		check(not pl.has_action("hoe") and not pl.play_action("hoe",0.5) and not pl.acting,"%s: ação sem arte deve retornar falso" % sex)
		pl.queue_free()
	# 6. appearance profile selects the body
	check(Appearance.from_preset("F2").presentation_id=="fem" and Appearance.from_preset("M2").presentation_id=="masc","presets escolhem o corpo")
	_finish()

func _finish() -> void:
	print("M06_HERO ",JSON.stringify({"failures":failures.size(),"corpos":report}))
	if failures.is_empty():
		print("M06_HERO_OK")
	quit(0 if failures.is_empty() else 1)
