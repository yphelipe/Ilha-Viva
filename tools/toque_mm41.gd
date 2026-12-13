extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm41_rota_cena.json"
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
	var destino:=Vector2i(26,9)
	for dt in [0.016,0.05,0.12,0.25]:
		s.pos=F._centro(Vector2i(20,9))
		m.world.atualizar(0.0)
		m.world.camera.force_update_scroll()
		await process_frame
		for i in 2:
			var a=s.bando.birds[i]
			a.pos=[Vector2(376,168),Vector2(312,136)][i]
			a.abrigada=false
			a.rota=[Vector2(376,152)] if i==0 else []
			a.espera=0.0 if i==0 else 0.52
		assert(s._pe_livre(s.pos))
		apontar(destino)
		assert(not m.trajeto.pontos.is_empty())
		for i in 300:
			m._process(dt)
			assert(s._pe_livre(s.pos))
			if m.trajeto.pontos.is_empty(): break
		print("TOQUE ",destino," dt=",dt," fim=",s.pos," chegada=",s.celula()==destino," desvios=",m.trajeto.desvios)
		if s.celula()==destino and m.trajeto.desvios>0: acertos+=1
	print("TOQUE_MM41_SIMULADO ",acertos,"/4")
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
	quit(int(acertos!=4))
