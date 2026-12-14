extends SceneTree
# Teste isolado de toque sintético. Não substitui uma partida Android.
const Sim = preload("res://scripts/sim/farm_sim.gd")
const Touch = preload("res://scripts/ui/touch.gd")
var pad = Touch.new()
var erros := 0
var origem := Vector2(52, 200)

func _init() -> void:
	call_deferred("rodar")

func dedo(pressionado: bool, cancelar := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 1
	e.position = origem
	e.pressed = pressionado
	e.canceled = cancelar
	root.push_input(e, true)

func arrastar(d: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = 1
	e.position = origem + d * Touch.RAIO
	root.push_input(e, true)

func checar(ok: bool, msg: String) -> void:
	if not ok:
		erros += 1
		push_error(msg)

func rodar() -> void:
	root.add_child(pad)
	pad.iniciar(ThemeDB.fallback_font)
	for tamanho in [Vector2i(480,270),Vector2i(585,270)]:
		root.size = tamanho
		await process_frame
		checar(pad.ctl.size == Vector2(tamanho), "Área de toque incorreta")
		testar()
	print("QA_TOUCH_BENTO erros=",erros)
	quit(1 if erros else 0)

func testar() -> void:
	for fps in [30,60,120]:
		for bx in [8,10]:
			var sim = Sim.new()
			sim.loc = "oficina"
			sim.pos = Sim._centro(Vector2i(11,8))
			sim.vizinhos.estado.bento.presente = false
			sim.vizinhos.estado.bento.casa = {"pos":Sim._centro(Vector2i(bx,4))}
			checar(sim.vizinhos.residente("oficina").cell == Vector2i(bx,4), "Bento ausente")
			dedo(true)
			checar(pad._dedo == 1 and sim._pe_livre(sim.pos), "Início inválido")
			for c in [Vector2i(10,8),Vector2i(10,5),Vector2i(11,5),Vector2i(11,4),Vector2i(11,5),Vector2i(10,5),Vector2i(10,8),Vector2i(11,8)]:
				var alvo := Sim._centro(c)
				for i in range(fps):
					var delta: Vector2 = alvo - sim.pos
					if delta.length() < 1.3:
						break
					arrastar(delta.normalized())
					sim.mover(pad.vetor, 1.0 / fps)
				checar(sim.celula()==c, "Destino %s, posição %s" % [c,sim.pos])
			dedo(false, bx==10)
			checar(pad.vetor == Vector2.ZERO, "Direção presa")
			print("fps=",fps," Bento=",bx," final=",sim.celula())
