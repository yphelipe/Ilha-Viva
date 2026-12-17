extends RefCounted
## Vale do Sul, Foz e Litoral. A maré cobre parte dos apoios sem deslocar
## os tabuleiros, a mão de pesca ou a área caminhável do mapa.
const Art = preload("res://scripts/art.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const Luzes = preload("res://scripts/world/luzes_locais.gd")
const T := 16
const PIER := Vector2i(122,64)
const CURVA := Vector2i(7,59)
var pier: Sprite2D
var passadico: Sprite2D
var raizes: Array[Sprite2D] = []
var amarras: Array[Sprite2D] = []
var lampada: PointLight2D
var _cheia := -1
var _tempo := 0.0

# Abaixo de cada sprite há somente sombra de contato. Os apetrechos
# acompanham a torre. As peças de chão ficam atrás dos pés.
static func _por(pai: Node2D, arte: String, pos: Vector2i, raio: float) -> Sprite2D:
	var p := Sprite2D.new()
	p.texture = Art.tex("sprites/"+arte)
	p.centered = false
	p.position = pos
	p.name = arte
	var sombra := Sombra.new(raio, 3.0, 0.23)
	sombra.position = Vector2(p.texture.get_width()*0.5, p.texture.get_height()-2)
	p.add_child(sombra)
	pai.add_child(p)
	return p

static func _submergir(peca: Sprite2D, px: int) -> void:
	peca.region_enabled = true
	peca.region_rect = Rect2(0, 0, peca.texture.get_width(), peca.texture.get_height()-px)
	peca.get_child(0).position.y = peca.region_rect.size.y-2

func _ponta(chao: Node2D) -> void:
	# Moitas nos ombros da alameda. O chão, desenhado antes dos atores,
	# preserva os pés de quem vem do mirante ou contorna a torre.
	_por(chao,"moita_salina_mm48",Vector2i(113*T-7,57*T-4),11).flip_h = true
	_por(chao,"graminea_duna_mm60",Vector2i(117*T-9,64*T-16),9)
	_por(chao,"oficio_pesqueiro_seixos",Vector2i(116*T-5,64*T+3),10)
	# Costão leste e base da torre. A coluna 124 fica livre até a soleira.
	_por(chao,"graminea_duna_mm60",Vector2i(125*T-4,60*T-12),10).flip_h = true
	_por(chao,"moita_salina_mm48",Vector2i(125*T+6,61*T-19),11)
	_por(chao,"oficio_serra_quartzito",Vector2i(126*T+1,62*T-15),10)
	_por(chao,"oficio_pesqueiro_seixos",Vector2i(126*T-8,62*T-1),11).flip_h = true
	# As duas amarras ficam na água, fora das três colunas de tábuas.
	for lado in [-1,1]:
		var pos := PIER*T+Vector2i(-21 if lado<0 else 48, -5 if lado<0 else -2)
		var poste := _por(chao,"moirao_amarra_mm48",pos,6)
		poste.flip_h = lado>0
		amarras.append(poste)

func montar(w: Object) -> void:
	var chao: Node2D = w.terreno
	# Peitos de cerca separados por seis células. O corredor do pomar e a
	# volta à porteira da fazenda permanecem livres, inclusive na expansão.
	_por(chao,"oficio_rota_manjelica",Vector2i(18*T-9,38*T-10),10)
	_por(chao,"oficio_pesqueiro_seixos",Vector2i(29*T-6,38*T-6),10).flip_h = true
	# Três pés de rizófora já implantados, sem acrescentar troncos na água.
	# As raízes aparecem sob a copa e fora da faixa de coleta.
	for arvore in w.mangue_view.rizoforas:
		var pe := Vector2i(arvore.position)
		var raiz := _por(chao,"raiz_mangue_1712",pe-Vector2i(16,18),13)
		raiz.flip_h = pe.x==192
		raizes.append(raiz)
	passadico = _por(chao,"passadico_1712",CURVA*T-Vector2i(0,2),15)
	_ponta(chao)
	# O original contém 32 px de tábuas e os esteios. Mais três tábuas
	# na junção com a praia apoiam os pés até o fim da terceira célula.
	pier = _por(chao,"frente_pier_1712",PIER*T+Vector2i(0,17),22)
	var encontro := Sprite2D.new()
	encontro.texture = pier.texture
	encontro.centered = false
	encontro.position = Vector2(0,-17)
	encontro.region_enabled = true
	encontro.region_rect = Rect2(0,10,48,17)
	pier.add_child(encontro)
	if not w.objetos_nodes.has("farol_1712"): return
	var base: Node2D = w.objetos_nodes.farol_1712
	var torre: Sprite2D = base.get_child(-1)
	w.paisagem.registrar(torre,base.position.y)
	# O cesto repousa sobre a base sólida esquerda. A boia e a ponta da
	# vara avançam sobre a areia sem deslocar a entrada da lanterna.
	_por(torre,"oficio_pesqueiro_canico",Vector2i(-14,42),13)
	# A luz quente pulsa na lanterna só ao entardecer e à noite, ligada à
	# própria torre. O motor oculta o conjunto quando a sala abre.
	lampada = PointLight2D.new()
	lampada.name = "LuzDoFarol"
	lampada.texture = Luzes.textura()
	lampada.texture_scale = 0.7
	lampada.color = Color(1,0.77,0.34)
	lampada.position = Vector2(24,13)
	lampada.enabled = false
	torre.add_child(lampada)
	atualizar(w,0.0)

func atualizar(w: Object, dt: float) -> void:
	var s: Object = w.sim
	var cheia: int = int(s.Mares.alta(s))
	if _cheia != cheia:
		_cheia = cheia
		if pier: _submergir(pier,8+6*cheia)
		for poste in amarras:
			_submergir(poste,3+6*cheia)
		if passadico: _submergir(passadico,4*cheia)
		for raiz in raizes:
			_submergir(raiz,4*cheia)
	if not lampada: return
	var noite := Luzes.intensidade(s.minute)
	lampada.enabled = noite>0.002 and s.pos.distance_squared_to(Vector2(1992,976))<430.0*430.0
	if lampada.enabled:
		_tempo = fmod(_tempo+dt,4.0)
		var pulso := pow(maxf(0.0,cos(_tempo*TAU/4.0)),6.0)
		lampada.energy = noite*(0.38+0.48*pulso)
