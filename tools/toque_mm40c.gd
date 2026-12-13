extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm40c_toque_local.json"
var m:= Main.new()
var s = F.new()
var acertos:=0

func _init() -> void:
	call_deferred("rodar")

func apontar(c:Vector2i) -> void:
	for pressionado in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position = m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
		e.index = 1
		e.pressed = pressionado
		m.touch._input(e)

func rodar() -> void:
	s.day=68
	s.minute=675
	s.tool_idx=3
	assert(s.salvar(SLOT))
	m.save_path=SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	s.clima="sol"
	s.clima_forcado="sol"
	for destino in [Vector2i(23,9),Vector2i(26,9)]:
		for dt in [0.016,0.05,0.12,0.25]:
			s.pos=Vector2(392.0,154.9228)
			m.world.atualizar(0.0)
			m.world.camera.force_update_scroll()
			await process_frame
			for i in 2:
				var a=s.bando.birds[i]
				a.pos=[Vector2(392.0,157.9229),Vector2(389.8433,136.0)][i]
				a.abrigada=false
			assert(s._pe_livre(s.pos))
			assert(not s._pe_livre(F._centro(s.celula())))
			apontar(destino)
			assert(not m.trajeto.pontos.is_empty())
			for i in 90:
				m._process(dt)
				assert(s._pe_livre(s.pos))
				if m.trajeto.pontos.is_empty(): break
			print("TOQUE ",destino," dt=",dt," fim=",s.pos," chegada=",s.celula()==destino)
			if s.celula()==destino: acertos+=1
	print("TOQUE_SIMULADO ",acertos,"/8")
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	m=null
	s=null
	await process_frame
	await process_frame
	await create_timer(0.20).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	quit(int(acertos!=8))
