extends Node
## M08 audio infrastructure: independent buses (Master/Música/Ambiente/Efeitos/Interface) with persistent volumes, contextual music with crossfade and
## natural silence between plays, ambient layers that follow time/weather/place, and a voice-limited SFX pool. All assets are original/procedural
## (tools/audio_producao.py, manifest in audio/MANIFESTO_AUDIO.json). No reference-game music is used.
const CFG="user://config.cfg"
const BUSES=["Musica","Ambiente","Efeitos","Interface"]
const LABELS={"master":"Geral","musica":"Música","ambiente":"Ambiente","efeitos":"Efeitos","interface":"Interface"}
const BUS_OF={"master":"Master","musica":"Musica","ambiente":"Ambiente","efeitos":"Efeitos","interface":"Interface"}
const MAX_VOICES=8
var vol: Dictionary={"master":0.8,"musica":0.65,"ambiente":0.7,"efeitos":0.8,"interface":0.8}
var cache: Dictionary={}
var sfx_pool: Array=[]
var music_a: AudioStreamPlayer
var music_b: AudioStreamPlayer
var music_front: AudioStreamPlayer
var current_track: String=""
var want_track: String=""
var gap_left: float=0.0
var amb: Dictionary={}              # id -> {player, target_db}
var ctx: Dictionary={}
var played_sfx: Array=[]            # recent sfx ids (tests/inspector)
var muted_for_test: bool=false
var _shutting_down: bool=false
var _playback_refs: Array[WeakRef]=[]

func _ready() -> void:
	if _shutting_down:
		return
	_setup_buses()
	_load_cfg()
	for k in BUS_OF:
		_apply(k)
	for i in range(MAX_VOICES):
		var p: AudioStreamPlayer=AudioStreamPlayer.new()
		p.bus="Efeitos"
		add_child(p)
		sfx_pool.append(p)
	music_a=_mk("Musica")
	music_b=_mk("Musica")
	music_front=music_a
	for id in ["vento_vale","ambiente_grilos","ambiente_chuva","ambiente_rio"]:
		var p: AudioStreamPlayer=_mk("Ambiente")
		p.volume_db=-60.0
		var s: AudioStream=_stream(id,true)
		if s!=null:
			p.stream=s
			p.play()
			_track_playback(p)
		amb[id]={"player":p,"target":-60.0}

func _mk(bus: String) -> AudioStreamPlayer:
	var p: AudioStreamPlayer=AudioStreamPlayer.new()
	p.bus=bus
	p.volume_db=-60.0
	add_child(p)
	return p

## AudioServer libera os playbacks de forma assíncrona, depois do mix e do update.
## Guardamos referências fracas também dos sons substituídos pelo pool/crossfade.
func _prune_playbacks() -> void:
	for i in range(_playback_refs.size()-1,-1,-1):
		if _playback_refs[i].get_ref()==null:
			_playback_refs.remove_at(i)

func _track_playback(player: AudioStreamPlayer) -> void:
	_prune_playbacks()
	if not player.has_stream_playback():
		return
	var playback: AudioStreamPlayback=player.get_stream_playback()
	if playback==null:
		return
	for ref in _playback_refs:
		if ref.get_ref()==playback:
			return
	_playback_refs.append(weakref(playback))

func _begin_shutdown() -> void:
	if _shutting_down:
		return
	_shutting_down=true
	set_process(false)
	for child in get_children():
		if child is AudioStreamPlayer:
			_track_playback(child)
			child.stop()
			child.stream=null
	cache.clear()
	current_track=""
	want_track=""

## O chamador deve tratar false como falha antes de encerrar a árvore.
## Streams podem ser compartilhados por outro dono; só aguardamos nossos playbacks.
func shutdown(timeout_ms: int=2000) -> bool:
	_begin_shutdown()
	var started: int=Time.get_ticks_msec()
	while true:
		_prune_playbacks()
		if _playback_refs.is_empty():
			return true
		if Time.get_ticks_msec()-started>=maxi(0,timeout_ms) or not is_inside_tree():
			return false
		await get_tree().process_frame
	return false

func _exit_tree() -> void:
	# Fallback síncrono: a saída graciosa deve aguardar shutdown antes de quit.
	_begin_shutdown()

func _setup_buses() -> void:
	for b in BUSES:
		if AudioServer.get_bus_index(b)<0:
			AudioServer.add_bus()
			var i: int=AudioServer.bus_count-1
			AudioServer.set_bus_name(i,b)
			AudioServer.set_bus_send(i,"Master")

func _load_cfg() -> void:
	var c: ConfigFile=ConfigFile.new()
	if c.load(CFG)==OK:
		for k in vol:
			vol[k]=clampf(float(c.get_value("audio",k,vol[k])),0.0,1.0)

func save_cfg() -> void:
	var c: ConfigFile=ConfigFile.new()
	c.load(CFG)
	for k in vol:
		c.set_value("audio",k,vol[k])
	c.save(CFG)

func _apply(k: String) -> void:
	var i: int=AudioServer.get_bus_index(BUS_OF[k])
	if i>=0:
		AudioServer.set_bus_volume_db(i,linear_to_db(maxf(vol[k],0.0001)))
		AudioServer.set_bus_mute(i,vol[k]<=0.001)

func set_volume(k: String,v: float,persist: bool=true) -> void:
	vol[k]=clampf(v,0.0,1.0)
	_apply(k)
	if persist:
		save_cfg()

func _stream(id: String,loop: bool=false) -> AudioStream:
	var key: String=id+("#l" if loop else "")
	if cache.has(key):
		return cache[key]
	var path: String=""
	for ext in ["ogg","wav"]:
		if ResourceLoader.exists("res://audio/%s.%s" % [id,ext]):
			path="res://audio/%s.%s" % [id,ext]
			break
	var s: AudioStream=null
	if path!="":
		s=load(path)
		if loop and s is AudioStreamWAV:
			s=s.duplicate()
			s.loop_mode=AudioStreamWAV.LOOP_FORWARD
			s.loop_begin=0
			s.loop_end=int(s.data.size()/2)
	cache[key]=s
	return s

## One-shot effect with a voice limit (the oldest voice is stolen) and small pitch variation so repeated sounds do not feel mechanical.
func play_sfx(id: String,db: float=0.0,pitch_var: float=0.06,bus: String="Efeitos") -> void:
	if _shutting_down:
		return
	var s: AudioStream=_stream(id)
	if s==null:
		return
	played_sfx.push_front(id)
	while played_sfx.size()>12:
		played_sfx.pop_back()
	var voice: AudioStreamPlayer=null
	for p in sfx_pool:
		if not p.playing:
			voice=p
			break
	if voice==null:
		voice=sfx_pool[0]
		sfx_pool.push_back(sfx_pool.pop_front())
	voice.bus=bus
	voice.stream=s
	voice.volume_db=db
	voice.pitch_scale=1.0+randf_range(-pitch_var,pitch_var)
	voice.play()
	_track_playback(voice)

func click() -> void:
	play_sfx("ui_click",-4.0,0.03,"Interface")

# ---------------------------------------------------------------- music
## Which track fits the context: title / night / day; rain and interiors make it quieter. Cutscene moods can force a track.
static func pick_track(c: Dictionary) -> String:
	if str(c.get("place",""))=="title":
		return "tema_titulo"
	if str(c.get("mood",""))=="noite":
		return "tema_noite"
	var h: float=float(c.get("hour",12.0))
	var day: bool=h>=6.0 and h<19.5
	if not day:
		return "tema_noite"
	if bool(c.get("festa",false)):
		return "tema_festa"                      # village events (fair, birthdays) get their own bright theme
	match int(c.get("season",0)):
		2:
			return "tema_outono"
		3:
			return "tema_inverno"
	return "tema_vale"

## Which footstep sound fits the ground under the hero (from the soil state: water, wet mud, dry sand, packed earth, grass).
## M18 PF-04: som de porta ao cruzar o vao. Histerese temporal: o heroi parado no limiar (entra/sai/entra) nao reativa o rangido
## antes de DOOR_SFX_COOLDOWN segundos; cruzamentos genuinos (tempo >= cooldown) tocam sempre.
const DOOR_SFX_COOLDOWN: float=0.8
static func door_sfx_allowed(last_t: float,now: float) -> bool:
	return now-last_t>=DOOR_SFX_COOLDOWN

static func footstep_for(in_water: bool,wet: float,sand: float,wear: float,inside: bool,season: int=-1) -> String:
	if in_water:
		return "respingo"
	if inside:
		return "passo_terra"
	if wet>0.7 and wear>0.25:
		return "passo_lama"
	# M14: a estação muda o som do chão (neve no inverno; folhas secas sobre grama no outono)
	if season==3 and wear<0.55:
		return "passo_neve"
	if season==2 and wear<0.25 and sand<0.42:
		return "passo_folhas"
	if sand>0.42 and wet<0.55 and wear>0.15:
		return "passo_areia"
	if wear>0.55:
		return "passo_terra"
	return "passo_grama"

static func music_db(c: Dictionary) -> float:
	var db: float=-6.0
	if float(c.get("rain",0.0))>0.3:
		db-=4.0
	if str(c.get("place",""))=="interior":
		db-=3.0
	return db

func set_context(c: Dictionary) -> void:
	if _shutting_down:
		return
	if str(c.get("place",""))!=str(ctx.get("place","")) and (str(c.get("place",""))=="title" or str(ctx.get("place",""))=="title"):
		gap_left=0.0                       # entering/leaving the title screen: switch music right away
	ctx=c
	want_track=pick_track(c)

func _process(delta: float) -> void:
	if _shutting_down or muted_for_test:
		return
	# music: crossfade on context change; after a play ends, a natural silence of 20-45 s before the next one
	var db_target: float=music_db(ctx)
	var front: AudioStreamPlayer=music_front
	var back: AudioStreamPlayer=music_b if front==music_a else music_a
	if gap_left>0.0:
		gap_left-=delta
	if want_track!="" and gap_left<=0.0 and want_track!=current_track:
		var s: AudioStream=_stream(want_track)
		if s!=null:
			back.stream=s
			back.volume_db=-60.0
			back.play()
			_track_playback(back)
			music_front=back
			current_track=want_track
			var tmp: AudioStreamPlayer=front
			front=back
			back=tmp
	elif current_track!="" and not front.playing and want_track==current_track:
		gap_left=randf_range(20.0,45.0)       # natural silence before the next play
		current_track=""
	front.volume_db=move_toward(front.volume_db,db_target if front.playing else -60.0,delta*18.0)
	back.volume_db=move_toward(back.volume_db,-60.0,delta*14.0)
	if back.volume_db<=-59.0 and back.playing:
		back.stop()
	# ambient layers
	var h: float=float(ctx.get("hour",12.0))
	var rain: float=float(ctx.get("rain",0.0))
	var inside: bool=str(ctx.get("place",""))=="interior"
	var dim: float=-9.0 if inside else 0.0
	var tgt: Dictionary={"vento_vale":(-16.0+dim) if rain<0.3 else (-12.0+dim),"ambiente_grilos":(-16.0+dim) if (h>=19.0 or h<5.5) and rain<0.3 else -60.0,
		"ambiente_chuva":(-10.0+dim+minf(rain,4.0)) if rain>0.3 else -60.0,"ambiente_rio":-14.0 if bool(ctx.get("near_stream",false)) and not inside else -60.0}
	if str(ctx.get("place",""))=="title":
		tgt["vento_vale"]=-18.0
	for id in amb:
		var p: AudioStreamPlayer=amb[id].player
		p.volume_db=move_toward(p.volume_db,float(tgt.get(id,-60.0)),delta*10.0)
		if p.stream!=null and not p.playing:
			p.play()
			_track_playback(p)
