extends RefCounted
## Vale do Sul. A cerca marca o pasto, o letreiro aponta o rancho a leste
## e os livros de campo acompanham o projeto das margens de ValeSul.
const Art = preload("res://scripts/art.gd")
const Sul = preload("res://scripts/world/sul_ilha.gd")
const T := 16

func montar(w: Object) -> void:
	# Conservar o grupo original, inclusive a condição de venda/obra, o
	# alvo de toque, a linha de apoio e a ordem em relação ao personagem.
	_letreiro(w, "vs_placa", "oficio_mercearia_feirinha")
	# A curva conserva sua placa de cheia. Só a fonte e a foz recebem
	# livros de campo. O lote central expõe o catálogo até a compra.
	for id in ["placa_lote_b", "vs_nascente", "vs_foz"]:
		_letreiro(w, id, "oficio_mercearia_catalogo")
	var chao: Node2D = w.terreno
	var folhas: Material = w.materiais_regionais[1]
	# O fardo apoia-se nas duas primeiras células sólidas da travessa
	# leste, sem avançar no vão. A travessa continua sendo o corpo físico.
	var cerca: Sprite2D = w.objetos_nodes.cerca_vale_leste.get_child(-1)
	Sul._por(cerca, "feno_baia_m10", Vector2i(3,3), 9)
	Sul._por(chao, "oficio_rota_samambaia", Vector2i(16*T-3,38*T-27), 11).material = folhas
	# Água ligada à enseada. Seixos na dobra e bambu na borda de terra.
	# Deixar o veio d'água livre e reservar os juncos para a restauração.
	Sul._por(chao, "oficio_mangue_bambuzal", Vector2i(5*T-4,40*T-18), 7).material = folhas
	Sul._por(chao, "oficio_pesqueiro_seixos", Vector2i(8*T-10,43*T-12), 10)
	Sul._por(chao, "oficio_mangue_bambuzal", Vector2i(13*T-2,46*T-21), 7).material = folhas
	Sul._por(chao, "oficio_pesqueiro_seixos", Vector2i(9*T-8,45*T-10), 10).flip_h = true
	# Cada maciço só aparece depois do plantio e da primeira noite,
	# inclusive ao carregar um save com apenas parte do rio restaurada.
	_restaurar(w.objetos_nodes.vs_nascente0, "oficio_pesqueiro_papiro", 5*T+4, folhas)
	_restaurar(w.objetos_nodes.vs_curva0, "oficio_rota_junco", 12*T-4, folhas)
	_restaurar(w.objetos_nodes.vs_foz1, "oficio_mangue_bambuzal", 21*T, folhas)
	# A taboa anterior invadia a placa justamente ao completar a curva.
	w.objetos_nodes.vs_curva1.position.x -= 7

func _restaurar(grupo: Node2D, arte: String, x: int, folhas: Material) -> void:
	var p := Sul._por(grupo, arte, Vector2i(x,0), 9)
	p.position.y = -p.texture.get_height()
	p.material = folhas
	grupo.move_child(p, 0)

func _letreiro(w: Object, id: String, nome: String) -> void:
	var sprite: Sprite2D = w.objetos_nodes[id].get_child(-1)
	var centro := sprite.position.x + sprite.texture.get_width()*0.5
	sprite.texture = Art.tex("sprites/"+nome)
	sprite.position = Vector2(roundf(centro-sprite.texture.get_width()*0.5), -sprite.texture.get_height())
	w._alinhar_sombra_cenario(sprite)

func margens(lay: Object, terra: Dictionary) -> void:
	# Recortar só o acostamento na textura. A estrada mantém a faixa
	# contínua em y=34 e chega às três placas e à entrada de cada obra.
	for c in [Vector2i(7,35), Vector2i(8,35), Vector2i(10,35), Vector2i(11,35),
			Vector2i(8,33), Vector2i(12,33), Vector2i(13,33), Vector2i(18,33),
			Vector2i(19,33), Vector2i(20,33), Vector2i(22,35), Vector2i(27,35),
			Vector2i(34,33), Vector2i(35,33), Vector2i(38,33), Vector2i(39,33),
			Vector2i(16,44), Vector2i(19,44), Vector2i(20,44)]:
		if lay.terreno(c) == "p" and lay.gatilho(c).is_empty():
			terra.erase(c)
	for c in [Vector2i(24,36), Vector2i(23,38), Vector2i(26,40), Vector2i(14,42), Vector2i(11,44)]:
		if lay.terreno(c) == "g" and not lay.bloqueada(c):
			terra[c] = true
