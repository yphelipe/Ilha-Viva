extends RefCounted
## Composição presa à base de ordenação da fachada. Os anexos não recebem
## toques nem projetam sólidos novos sobre os dois quadrados de atendimento.
const Art = preload("res://scripts/art.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")
var reforma: Node2D
var mercadoria: Sprite2D
var luzeiro: Sprite2D
var viveiros := {}
var canteiros := {}

func _peca(pai: Node2D, id: String, x: int, y: int, raio := 0) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = Art.tex("sprites/" + id)
	sp.centered = false
	sp.position = Vector2(x, y)
	pai.add_child(sp)
	if raio > 0:
		var sombra := Sombra.new(raio, 2, 0.20)
		sombra.position = Vector2(sp.texture.get_width() * 0.5, sp.texture.get_height()-2)
		sp.add_child(sombra)
	return sp

func _soleira(sp: Sprite2D, x: int, y: int) -> void:
	# Uma fiada contínua de alvenaria. O eixo é o mesmo dos dois gatilhos.
	var p := _peca(sp, "arco_praca_1712", x, y)
	p.name = "Apoio"
	p.region_enabled = true
	p.region_rect = Rect2(18, 13, 32, 7)
	p.self_modulate = Color(0.83,0.86,0.89)

func montar(w: Object) -> void:
	viveiros.clear()
	canteiros.clear()
	var ruina: Sprite2D = w.objetos_nodes.ruina.get_child(-1)
	_peca(ruina,"oficio_rota_samambaia",-2,34,15)
	reforma = Node2D.new()
	ruina.add_child(reforma)
	_peca(reforma,"oficio_rota_pilar",39,29,6)
	_peca(reforma,"oficio_rota_pilar",77,29,6)
	_peca(reforma,"oficio_rua_veio",39,26)
	var casa: Sprite2D = w.objetos_nodes.cabana.get_child(-1)
	casa.self_modulate = Color(0.91,0.92,0.94)
	_soleira(casa,22,82)
	luzeiro = _peca(casa,"oficio_rua_luzeiro",52,62,6)
	_peca(casa,"oficio_rua_safra",89,64,12)
	mercadoria = _peca(casa,"oficio_rua_saca",65,64,10)
	for lote in Obras.projeto("estufa").lotes:
		var vidro: Sprite2D = w.objetos_nodes["estufa_"+lote].get_child(-1)
		vidro.self_modulate = Color(0.88,0.94,0.94)
		_soleira(vidro,29,61)
		_peca(vidro,"oficio_rota_regador",70,36,10)
		viveiros[lote] = _peca(vidro,"oficio_rota_brotos",0,44,10)
		var placa: Sprite2D = w.objetos_nodes["placa_obra_"+lote.right(1)].get_child(-1)
		var arma := Node2D.new()
		arma.position = vidro.global_position - placa.global_position
		arma.show_behind_parent = true
		placa.add_child(arma)
		canteiros[lote] = arma
		_peca(arma,"oficio_encosta_trave",3,16,14)
		_peca(arma,"oficio_encosta_trave",53,16,14)
		var verga := _peca(arma,"oficio_encosta_trave",34,16)
		verga.region_enabled = true
		verga.region_rect = Rect2(7,0,22,7)
	atualizar(w.sim)

func atualizar(s: Object) -> void:
	if s.loc != "fazenda": return
	reforma.visible = Obras.em_andamento(s.obras,"reforma_cabana")
	mercadoria.visible = not s.beneficio.is_empty()
	var t := smoothstep(1040.0,1180.0,s.minute)
	luzeiro.self_modulate = Color.WHITE.lerp(Color(1.55,1.48,1.17),t)
	for lote in viveiros:
		viveiros[lote].visible = not s.estufa.is_empty()
		canteiros[lote].visible = Obras.em_andamento(s.obras,"estufa",lote)
