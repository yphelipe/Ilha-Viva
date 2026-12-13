extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const Main=preload("res://scripts/main.gd")
const ZONAS={"terreiro":Vector2i(18,10),"pomar":Vector2i(25,5),"feira":Vector2i(53,19)}
const DT=1.0/60
var m:=Main.new()
var s=F.new()

func _init():
	call_deferred("rodar")

func recursos():
	return {"nos":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"recursos":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"memoria_estatica":OS.get_static_memory_usage()}

func rodar():
	seed(49)
	s.day=31
	s.minute=600
	s.clima="sol"
	s.ovos_prontos=2
	s.alimentadas=s.galinhas
	s.entregas.ampliacao=1
	s.tool_idx=F.Defs.TOOLS.find("mao")
	m.save_path="user://bench49.json"
	assert(s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	var gl:=DisplayServer.get_name()!="headless"
	var aquecer:=10 if gl else 180
	var n:=12 if gl else 720
	for zona in ZONAS:
		s.pos=F._centro(ZONAS[zona])
		var a:Array[int]=[]
		var chamadas:Array[int]=[]
		var antes:Dictionary
		var movidos:=0
		for i in range(-aquecer,n):
			m.touch.vetor=Vector2.ZERO if gl else Vector2.RIGHT if posmod(i,24)<12 else Vector2.LEFT
			if i==0:
				antes=recursos()
			var ini:=Time.get_ticks_usec()
			m._process(DT)
			var dt:=Time.get_ticks_usec()-ini
			assert(not m.pausado and s.loc=="fazenda" and s.day==31 and m.hud.visible)
			if gl or i%60==0:
				await process_frame
			if i>=0:
				a.append(dt)
				if m._se_moveu:
					movidos+=1
				if gl:
					chamadas.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		var r={"zona":zona,"aquecimento":aquecer,"antes":antes,"depois":recursos(),"passos":movidos,"us":a,"draw":chamadas}
		print("PERF ",JSON.stringify(r))
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	print("MEDICAO_OK")
	quit()
