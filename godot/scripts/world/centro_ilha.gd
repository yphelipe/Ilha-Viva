extends RefCounted
## Entrada da vila. O tabuleiro tem duas faixas transitáveis. Os pés do
## portal coincidem com o catálogo e o hibisco, deixando o vão livre.
const Art = preload("res://scripts/art.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const PORTAL := Vector2(640,304)
var lintel: Sprite2D

func _peca(pai: Node2D, id: String, canto: Vector2) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = Art.tex("sprites/"+id)
	sp.centered = false
	sp.position = canto
	pai.add_child(sp)
	return sp

func _sombra(pai: Node2D, pos: Vector2, rx: int, ry: int) -> void:
	var sombra := Sombra.new(rx,ry,0.21)
	sombra.position = pos
	pai.add_child(sombra)

func _largo(w: Object) -> void:
	# O largo prolonga o calçamento antigo entre o banco de Teo,
	# o quadro e a feira. O chão sob o pé do poço continua sólido.
	var pedras: Dictionary = w._acabamentos().praca
	var terra: Dictionary = w._servico._barro
	if terra.is_empty():
		return
	var largo := []
	var centro := []
	var faixas := [[54,59],[52,60],[51,61],[50,62],[51,61],[53,60],[55,58]]
	for i in faixas.size():
		var faixa: Array = faixas[i]
		for x in range(faixa[0],faixa[1]+1):
			var c := Vector2i(x,i+17)
			largo.append(c)
			if i > 0 and i < 6 and x > faixa[0] and x < faixa[1]:
				centro.append(c)
	# O piso de uso liga a feira às duas cabeceiras do arco.
	for x in range(45,51):
		largo.append(Vector2i(x,20))
		centro.append(Vector2i(x,20))
		if x < 48:
			largo.append(Vector2i(x,21))
			centro.append(Vector2i(x,21))
	w._servico._piso(w.terreno,terra,largo,w.sim.lay).self_modulate.a = 0.65
	w._servico._piso(w.terreno,pedras,centro,w.sim.lay).self_modulate.a = 0.84

func _travessias(w: Object) -> void:
	# A ponte da lagoa segue a trilha norte-sul. As duas longarinas
	# de madeira assentam nos ombros da margem, fora de x=39 e 40.
	var atalho := _peca(w.terreno,"ponte_enseada_fibras",Vector2(642,216))
	atalho.centered = true
	atalho.region_enabled = true
	atalho.region_rect = Rect2(44,0,40,56)
	atalho.rotation = PI/2
	if Art.existe("sprites/portal_lagoa_1712"):
		var no: Node2D = w.objetos_nodes.placa
		lintel = _peca(no,"portal_lagoa_1712",PORTAL-no.position-Vector2(28,48))
		no.move_child(lintel,0)
		for x in [5,51]:
			_sombra(lintel,Vector2(x,46),6,2)
	if not Art.existe("sprites/arco_praca_1712"):
		return
	# Repetir somente o piso de 14 px entre os meios-fios. O tabuleiro
	# recebe luz de cima, o arco abaixo da segunda faixa fica à sombra.
	for i in 2:
		var piso := _peca(w.terreno,"arco_praca_1712",Vector2(648,309 if i == 0 else 339))
		piso.region_enabled = true
		piso.region_rect = Rect2(0,0,80,30) if i == 0 else Rect2(0,16,80,14)
		piso.self_modulate = Color(1.14,1.14,1.09)
	var arco := _peca(w.terreno,"arco_praca_1712",Vector2(648,353))
	arco.region_enabled = true
	arco.region_rect = Rect2(0,30,80,26)
	arco.self_modulate = Color(0.78,0.79,0.89)
	_sombra(arco,Vector2(40,19),24,4)
	# Juncos nos apoios, sem cobrir a segunda faixa da estrada.
	for pe in [Vector2(662,379),Vector2(700,400)]:
		var junco := _peca(w.terreno,"junco_b",pe-Vector2(13,26))
		junco.flip_h = pe.y > 380
		junco.material = w.materiais_regionais[1]

func _nascente(w: Object) -> void:
	if Art.existe("sprites/ponte_alta_1712"):
		# O apoio está em x=66 e x=70. Abaixo do vigamento, o rio é
		# o do mapa. O recorte dispensa a água pintada na peça.
		var ponte := _peca(w.terreno,"ponte_alta_1712",Vector2(66*16,27))
		ponte.region_enabled = true
		ponte.region_rect = Rect2(0,0,80,24)
		_sombra(ponte,Vector2(40,23),27,3)
	if Art.existe("sprites/calha_nascente_1712") and is_instance_valid(w.fornada.roda):
		var roda: Sprite2D = w.fornada.roda
		var calha := _peca(roda.get_parent(),"calha_nascente_1712",roda.position-Vector2(48,39))
		var base := _peca(calha,"pedra_c",Vector2(-5,11))
		base.show_behind_parent = true
		_sombra(base,Vector2(14,15),11,3)

func montar(w: Object) -> void:
	if not w.objetos_nodes.has("vpoco"):
		return
	_largo(w)
	_travessias(w)
	_nascente(w)

func atualizar(w: Object, dt: float) -> void:
	if not is_instance_valid(lintel):
		return
	# Apenas sob a travessa, sem apagar a placa legível ao sul.
	var pe: Vector2 = w.sim.pos - PORTAL
	var alvo := 0.31 if absf(pe.x) < 22 and pe.y <= 0 and pe.y >= -49 else 1.0
	lintel.self_modulate.a = move_toward(lintel.self_modulate.a,alvo,dt*6.0)
