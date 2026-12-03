extends RefCounted
## M04 headless smoke on the real scene: doors/interiors, fauna frames, an
## objective anti-flicker metric during a real chase, stock-coupled feeding
## and predation, garden actions, freshwater parity and save round trip.
const Aquatic=preload("res://scripts/aquatic.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const RigDbS=preload("res://scripts/sim/rig_db.gd")

static func _eaten(l: Dictionary) -> float:
	return l.eatenPlantC+l.eatenLitterC+l.eatenSeedC+l.eatenMastC+l.eatenBerryC

static func fail(w,code: int,msg: String) -> void:
	push_error("M04 smoke: "+msg)
	w.get_tree().quit(code)

## M18: as salas do povoado (venda, oficina, consultório, mercado) entram em w.rooms; as 4 construções da propriedade seguem sendo o contrato deste smoke
static func _salas_propriedade(w) -> int:
	var n=0
	for k in w.rooms.keys():
		if not bool(w.interior.get(k,{}).get("povoado",false)):
			n+=1
	return n

static func run(w) -> void:
	var tree=w.get_tree()
	await tree.physics_frame
	await tree.physics_frame
	if w.failed or _salas_propriedade(w)!=4 or w.rooms.size()<4 or w.textures.size()<6 or not w.hero.get("assets_ok"):
		fail(w,3,"importação de sprites/geometria")
		return
	var original: Vector2=w.hero.position
	for b in w.data["buildings"]:
		var a: Vector2=w._v(b.corners[0])
		var f: Vector2=w._v(b.corners[1])
		var door: Vector2=a.lerp(f,(float(b.door[0])+float(b.door[1]))*0.5)
		var normal: Vector2=Vector2(f.y-a.y,a.x-f.x).normalized()
		var outside: Vector2=door-normal*8
		var inside: Vector2=door+normal*8
		w.hero.position=outside
		await tree.physics_frame
		if w.hero.test_move(w.hero.global_transform,inside-outside):
			fail(w,8,"porta bloqueada "+b.id)
			return
		w.hero.position=inside
		w._update_room()
		if w.active_room!=b.id:
			fail(w,9,"gatilho interior "+b.id)
			return
		if w.door_events.is_empty() or str(w.door_events[-1].para)!=str(b.id):
			fail(w,9,"cruzamento da porta nao registrado (PF-04) "+b.id)
			return
		for n in w.rooms[b.id].closed:
			if n.visible:
				fail(w,5,"telhado visível no interior")
				return
		w.hero.position=outside
		w._update_room()
	w.hero.position=original
	w._update_room()
	# Garden entrance through the fence gap must be walkable.
	w.hero.position=Vector2(908,470)
	await tree.physics_frame
	if w.hero.test_move(w.hero.global_transform,Vector2(0,30)):
		fail(w,14,"entrada da horta bloqueada")
		return
	# --- Anti-flicker: night chase, fox present, 600 physics frames (10 s).
	w.sim.state.minute=22.0*60.0
	var fox=null
	var rabbit=null
	for n in w.fauna:
		if n.kind=="fox":
			fox=n
		elif n.kind=="rabbit" and rabbit==null:
			rabbit=n
	if fox==null or rabbit==null:
		fail(w,12,"raposa/coelho ausentes")
		return
	var fe=w.fauna_individual(fox.eco_id)
	fe.away=false
	# Fasting days: reserve carbon leaves as respiration (ledger stays closed).
	w.sim.state.fauna.ledger.respiredC+=maxf(0.0,fe.reserve.C-0.02)
	fe.reserve.C=minf(fe.reserve.C,0.02)
	fe.hunger=0.9
	fox.visible=true
	fox.position=rabbit.position+Vector2(90,10)
	w.hero.position=rabbit.position+Vector2(-200,120)
	var starts: Dictionary={}
	for a in w.fauna:
		starts[a.name]=a.position
		a.clip_changes=0
		a.short_clips=0
		a.flips=0
	var grazed0: float=_eaten(w.sim.state.fauna.ledger)
	var kills0: int=int(w.sim.state.fauna.kills)
	var attempts0: int=int(w.sim.state.fauna.attempts)
	for i in range(600):
		await tree.physics_frame
		w.sim.advance(1.0/60.0)
	var moved: int=0
	var frames: int=0
	var worst_rate: float=0.0
	var short_total: int=0
	for a in w.fauna:
		if not is_instance_valid(a):
			continue
		if a.missing_frames!=0 or a.sprite.texture==null or a.frame_count<2:
			fail(w,11,"animal com falha de quadro "+str(a.name))
			return
		frames+=a.frame_count
		short_total+=a.short_clips
		worst_rate=maxf(worst_rate,a.clip_changes/10.0)
		if starts.has(a.name) and a.position.distance_to(starts[a.name])>1:
			moved+=1
	if moved==0:
		fail(w,12,"fauna imóvel")
		return
	if fox.short_clips>0 or worst_rate>4.0:
		fail(w,15,"piscada: trocas curtas raposa=%d taxa máx=%.1f/s" % [fox.short_clips,worst_rate])
		return
	var chase: String="tentativas=%d abates=%d clip_changes_raposa=%d" % [int(w.sim.state.fauna.attempts)-attempts0,int(w.sim.state.fauna.kills)-kills0,fox.clip_changes]
	if fox.clip_changes+fox.gait_changes<2:
		fail(w,19,"raposa não reagiu à presa (sem perseguição) clip_changes=%d art=%s gait_changes=%d flips=%d estado=%s moved=%.0f" % [fox.clip_changes,RigDbS.set_for(fox.kind),fox.gait_changes,fox.flips,fox.state,fox.position.distance_to(starts.get(fox.name,fox.position))])
		return
	# --- Sated predator must not hunt.
	fox.force_sated=true
	fox.carcass_pos=Vector2.INF
	w.sim.state.minute=12.0*60.0
	fox._decide()
	if fox.state in ["stalk","chase","pounce"]:
		fail(w,13,"predador saciado caçou")
		return
	# --- Stock-coupled feeding during the day.
	w.sim.state.minute=7.0*60.0
	for i in range(240):
		await tree.physics_frame
		w.sim.advance(10.0/60.0)
	var grazed1: float=_eaten(w.sim.state.fauna.ledger)
	if grazed1<=grazed0:
		fail(w,16,"nenhum consumo real de biomassa pelos animais")
		return
	# --- Garden actions on the native farm.
	var plot: int=w.garden_cells()[0]
	var r=w.sim.act("plant",plot)
	if not r.ok:
		fail(w,17,"plantio: "+r.message)
		return
	var s=w.sim.collect_stream(400.0)
	w.sim.advance(1440.0*2)
	var v=w.sim.validate()
	if v!="":
		fail(w,18,"mundo inválido: "+v)
		return
	# --- Freshwater parity (unchanged M03 oracle).
	var check: Dictionary=w.fixture.initial.duplicate(true)
	var count=0
	var max_error=0.0
	for i in range(w.fixture.inputs.size()):
		check=Aquatic.step(check,w.fixture.inputs[i],int(check.day)+1)
		for expected in w.fixture.checkpoints:
			if int(expected.index)==i+1:
				for rr in range(check.reaches.size()):
					for key in Aquatic.KEYS+["temp","shade"]:
						max_error=maxf(max_error,absf(check.reaches[rr][key]-expected.state.reaches[rr][key]))
						count+=1
	if max_error>0.00001:
		fail(w,22,"divergência água JS/GDScript")
		return
	# --- Save round trip of the live scene state.
	var dec=Save.decode(Save.encode(w.sim.state))
	if not dec.has("state"):
		fail(w,24,"save: "+str(dec.get("error")))
		return
	print("M04_SMOKE_OK rooms=",w.rooms.size()," fauna=",w.fauna.size()," moved=",moved," frames=",frames,
		" short_clips=",short_total," max_clip_rate=",worst_rate," fox_flips=",fox.flips," ",chase,
		" grazedC=",snappedf(grazed1-grazed0,0.0001)," stream=",s.ok," aquatic_comparisons=",count," max_error=",max_error)
	w.get_tree().quit()
