extends RefCounted
## O pedido da oficina é a obra. As baias usam as vagas já entregues.
## Nenhuma bandeira de desenho precisa viajar no save.
const Art := preload("res://scripts/art.gd")
const Sombra := preload("res://scripts/world/sombra.gd")
const CESTO := Rect2(270,109,19,19)
var cesto: Sprite2D
var ovos: Sprite2D
var lote: Sprite2D
var obra_ninho: Node2D
var obra_saida: Node2D
var alpendre: Node2D
var porcao: Sprite2D
var respiga: Sprite2D
var _frente: Node2D

func montar(servico: Object, mundo: Node2D) -> void:
	# O feixe acompanha o lote, atrás da caixa da composteira. Apoio
	# dentro da pegada sólida, longe da faixa de atendimento ao sul.
	respiga = Sprite2D.new()
	respiga.texture = Art.tex("sprites/respiga_seca_mm49")
	respiga.centered = false
	respiga.position = Vector2(237,112)
	respiga.offset = Vector2(-12,-29)
	respiga.visible = false
	mundo.add_child(respiga)
	# Mesmo plano do cocho. Tudo que projeta acima da passagem pertence
	# a este pé, nunca ao chão em que o bando e a pessoa andam.
	_frente = servico._grupo(mundo, Vector2(272,129))
	servico.fixas.append(_frente)
	var g := Art.tex("sprites/galinheiro_g8")
	obra_ninho = _andaime(servico, 0)
	obra_saida = _andaime(servico, 52)
	# A segunda ampliação protege a saída com um beiral mais curto
	# que o da coleta. A janela no centro permanece exposta.
	alpendre = servico._grupo(_frente, Vector2(52,0))
	servico._parte(alpendre,g,Rect2i(6,36,5,18),Vector2(0,-32))
	servico._parte(alpendre,g,Rect2i(6,36,5,32),Vector2(31,-32))
	servico._parte(alpendre,g,Rect2i(7,38,36,4),Vector2(0,-31)).self_modulate = Color(0.68,0.55,0.44)
	for lado in 2:
		var telha: Sprite2D = servico._parte(alpendre,g,Rect2i(70*lado,20,20,15),Vector2(-2+20*lado,-45))
		telha.self_modulate = Color(1.33,1.21,1.07)
	# O rufo contínuo separa cada água das telhas mais altas do G8.
	servico._parte(servico.abrigo,g,Rect2i(6,36,40,3),Vector2(-1,-50))
	servico._parte(alpendre,g,Rect2i(6,36,38,3),Vector2(-1,-46))
	# A portinhola desce por uma rampa canelada. Os pés das aves
	# e do jogador ordenam depois dela do lado de fora.
	var piso := Art.tex("sprites/interior_celeiro_f1")
	for y in [-1,3,7]:
		servico._parte(_frente,piso,Rect2i(81,118,14,2),Vector2(61,y))
	# Uma parte da ração pode ter sido servida antes de faltar estoque.
	# A travessa integral continua reservada ao bando todo alimentado.
	porcao = servico._parte(servico.cocho,piso,Rect2i(142,65,28,4),Vector2(-14,-12))
	porcao.self_modulate = servico.racao_servida.self_modulate
	var sombra := Sombra.new(9,3,0.31)
	sombra.position = Vector2(7,-2)
	_frente.add_child(sombra)
	var palha := Art.tex("sprites/teo_int_cesto")
	cesto = servico._parte(_frente,palha,Rect2i(0,0,19,19),CESTO.position - _frente.position)
	# A borda de palha esconde a base. Somente o topo do ovo do
	# inventário fica à vista. A contagem exata está na ação da porta.
	cesto.self_modulate = Color(0.61,0.50,0.46)
	var ovo := Art.tex("sprites/icone32_ovo")
	ovos = servico._parte(cesto,ovo,Rect2i(4,0,8,5),Vector2(3,5))
	lote = servico._parte(cesto,ovo,Rect2i(4,0,8,5),Vector2(8,7))
	servico._parte(cesto,palha,Rect2i(0,11,19,8),Vector2(0,11)).self_modulate = Color(0.85,0.78,0.71)

func _andaime(servico: Object, inicio: int) -> Node2D:
	var vao: Node2D = servico._grupo(_frente,Vector2(inicio,0))
	# Montantes de obra e tábuas de trabalho. O vão livre da obra
	# coincide com a futura cobertura e não fecha nenhuma das portas.
	var cerca := Art.tex("sprites/cerca_h")
	var banco := Art.tex("sprites/banco_f1")
	for x in [0,33]:
		for y in [-47,-33,-19]:
			servico._parte(vao,cerca,Rect2i(0,0,4,16),Vector2(x,y))
	servico._parte(vao,banco,Rect2i(0,13,37,6),Vector2(0,-36))
	# Ripas empilhadas sobre o andaime, seguras pela travessa superior.
	for i in 2:
		servico._parte(vao,banco,Rect2i(5,3,24,4),Vector2(6+3*i,-40-4*i))
	servico._parte(vao,cerca,Rect2i(4,4,16,3),Vector2(3,-43))
	servico._parte(vao,cerca,Rect2i(9,4,16,3),Vector2(19,-43))
	return vao

func atualizar(s: Object, exterior: bool) -> void:
	respiga.visible = exterior and s.estado_composteira() != "vazia"
	var base: int = s.Defs.VAGAS_GALINHEIRO_BASE
	var vagas: int = s.vagas_galinheiro
	var entrega := vagas + 2 * int(s.entregas.get("ampliacao",0))
	obra_ninho.visible = exterior and vagas == base and entrega > base
	obra_saida.visible = exterior and vagas < base+4 and entrega >= base+4
	alpendre.visible = exterior and vagas >= base+4
	ovos.visible = exterior and s.ovos_prontos > 0
	lote.visible = exterior and s.ovos_prontos > 1
	var total: int = s.galinhas + (0 if s.carreira.is_empty() else s.pintos.size())
	var servidas: int = total - int(s.racao_pendente_aves() / s.Defs.RACAO_POR_GALINHA)
	porcao.visible = exterior and servidas > 0 and servidas < total
	if porcao.visible:
		porcao.region_rect = Rect2(142,65,roundi(28.0*servidas/total),4)

func tocou_cesto(ponto: Vector2) -> bool:
	return CESTO.has_point(ponto) and cesto.is_pixel_opaque(ponto - CESTO.position)
