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
	# Estados de obra e ampliacao: edicoes PixelLab da propria fachada (96x68, mesma origem do abrigo). O alpendre mostra o conjunto abrigo + alpendre.
	obra_ninho = _estado(servico,"sprites/galinheiro_casa_amp_obra1")
	obra_saida = _estado(servico,"sprites/galinheiro_casa_amp_obra2")
	alpendre = _estado(servico,"sprites/galinheiro_casa_amp_completo")
	var piso := Art.tex("sprites/interior_celeiro_f1")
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

func _estado(servico: Object, arte: String) -> Node2D:
	var estado: Node2D = servico._grupo(_frente, Vector2(0,0))
	servico._parte(estado,Art.tex(arte),Rect2i(0,0,96,68),Vector2(0,-68))
	return estado

func atualizar(s: Object, exterior: bool) -> void:
	respiga.visible = exterior and s.estado_composteira() != "vazia"
	var base: int = s.Defs.VAGAS_GALINHEIRO_BASE
	var vagas: int = s.vagas_galinheiro
	var entrega := vagas + 2 * int(s.entregas.get("ampliacao",0))
	obra_ninho.visible = exterior and vagas == base and entrega > base
	# Cada estado e uma fachada inteira (arte PixelLab): com 4 vagas e duas encomendas a obra do ninho vem primeiro; a da saida so com o abrigo pronto (6 vagas).
	obra_saida.visible = exterior and vagas == base+2 and entrega >= base+4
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
