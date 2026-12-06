extends SceneTree
## PF-36: encerramento do proprietário de áudio com playbacks reais e fila do AudioServer.
## godot --headless --audio-driver Dummy --path godot -s res://scripts/tests/audio_cleanup_tests.gd
## -- --negative omite o shutdown para comprovar que o teste reprova áudio ainda ativo.
const Audio=preload("res://scripts/audio_manager.gd")
var failures: Array=[]
var checks: int=0

func check(value: bool,message: String) -> void:
	checks+=1
	if not value:
		failures.append(message)
		push_error("FALHA: "+message)

func observe_players(manager: Node,refs: Dictionary) -> void:
	for player in manager.get_children():
		if player is AudioStreamPlayer and player.has_stream_playback():
			var playback: AudioStreamPlayback=player.get_stream_playback()
			refs[playback.get_instance_id()]=weakref(playback)

func observe_streams(manager: Node) -> Array:
	var refs: Array=[]
	for key in manager.cache:
		if manager.cache[key]!=null:
			refs.append(weakref(manager.cache[key]))
	return refs

func alive_refs(refs: Array) -> int:
	var count: int=0
	for ref in refs:
		if ref.get_ref()!=null:
			count+=1
	return count

func make_audio():
	var manager=Audio.new()
	root.add_child(manager)
	manager.set_process(false)
	return manager

func finish() -> void:
	print("PF36_AUDIO_CLEANUP "+JSON.stringify({"checks":checks,"failures":failures.size()}))
	if failures.is_empty():
		print("PF36_AUDIO_CLEANUP_OK")
	quit(0 if failures.is_empty() else 1)

func _init() -> void:
	await process_frame
	var manager=make_audio()
	var playbacks: Dictionary={}
	observe_players(manager,playbacks)
	manager.set_context({"place":"title","hour":12.0})
	manager._process(0.01)
	observe_players(manager,playbacks)
	manager.set_context({"place":"world","hour":12.0})
	manager._process(0.01)
	observe_players(manager,playbacks)
	# A nona voz substitui uma das oito: sua reprodução anterior também deve ser liberada.
	for i in range(Audio.MAX_VOICES+1):
		manager.play_sfx("moeda" if i%2==0 else "regador_agua",0.0,0.0)
		observe_players(manager,playbacks)
	check(playbacks.size()>=Audio.MAX_VOICES+7,"fixture inclui ambientes, duas músicas, pool completo e reprodução substituída")
	var streams: Array=observe_streams(manager)
	var shared_stream: AudioStream=load("res://audio/tema_vale.ogg")
	var shared_ref: WeakRef=weakref(shared_stream)
	if "--negative" in OS.get_cmdline_user_args():
		check(alive_refs(playbacks.values())==0,"NEGATIVO: encerrar sem shutdown mantém playbacks ativos")
		finish()
		return
	var started: int=Time.get_ticks_msec()
	check(await manager.shutdown(),"shutdown conclui dentro do limite")
	check(alive_refs(playbacks.values())==0,"todos os playbacks observados, inclusive substituídos, foram liberados")
	check(shared_ref.get_ref()!=null and alive_refs(streams)==1,"stream compartilhado continua válido sem impedir o shutdown")
	print("PF36_AUDIO_RELEASE "+JSON.stringify({"tracked":playbacks.size(),"elapsed_ms":Time.get_ticks_msec()-started,"playbacks_alive":alive_refs(playbacks.values()),"shared_streams_alive":alive_refs(streams)}))
	shared_stream=null
	check(alive_refs(streams)==0,"streams exclusivos são liberados depois do último proprietário")
	check(await manager.shutdown(0),"shutdown repetido conclui imediatamente")
	var played_before: Array=manager.played_sfx.duplicate()
	manager.play_sfx("ui_click",0.0,0.0)
	manager.set_context({"place":"title","hour":12.0})
	manager._process(1.0)
	check(manager.played_sfx==played_before and manager.cache.is_empty() and manager.want_track=="" and not manager.is_processing(),"encerramento bloqueia novos sons, contexto e processamento")
	manager.free()
	# Um detentor externo torna o timeout determinístico; false é esperado, sem ERROR.
	var blocked=make_audio()
	blocked.play_sfx("moeda",0.0,0.0)
	var held: AudioStreamPlayback=blocked.sfx_pool[0].get_stream_playback()
	check(not await blocked.shutdown(0),"timeout retorna false quando playback ainda tem outro detentor")
	held=null
	check(await blocked.shutdown(),"nova chamada conclui após liberar o detentor externo")
	blocked.free()
	await process_frame
	finish()
