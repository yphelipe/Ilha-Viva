extends SceneTree
const Piloto = preload("res://piloto_transicao_regional.gd")
var eventos := []
func _initialize():
	call_deferred("rodar")

func rodar():
	var p = Piloto.new()
	var mundo = Node2D.new()
	root.add_child(mundo)
	root.add_child(p)
	p.cruzou.connect(func(a, b): eventos.append([a,b]))
	mundo.modulate = Color(0.7,0.6,0.5)
	var base = mundo.modulate
	p.reiniciar(Vector2(39,21), mundo)
	for x in [39.9,40.1,39.9,40.6,40.1,39.9]:
		p.observar(Vector2(x,21))
	await create_timer(0.09).timeout
	var escureceu = mundo.modulate.r < base.r
	p.observar(Vector2(39.4,21))
	await create_timer(0.4).timeout
	var voltou = mundo.modulate.is_equal_approx(base)
	p.observar(Vector2(55,10))
	p.reiniciar(Vector2(41,10), mundo)
	p.observar(Vector2(40,10))
	p.observar(Vector2(39,10))
	p.reiniciar(Vector2(39,21), mundo)
	p.observar(Vector2(40,21))
	p.observar(Vector2(41,21))
	p.reiniciar(Vector2(41,21), mundo)
	var ok = escureceu and voltou and mundo.modulate.is_equal_approx(base) and eventos == [[&"fazenda",&"vila"],[&"vila",&"fazenda"],[&"fazenda",&"vila"]]
	print("TRANSICAO ", ok, " ", eventos, " luz=", escureceu, " retorno=", voltou)
	quit(0 if ok else 1)
