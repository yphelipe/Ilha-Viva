extends RefCounted
## Peças do celeiro ativo, na escala original, sobre a pegada da fachada.
const Art = preload("res://scripts/art.gd")
const Materiais = preload("res://scripts/world/materiais_terreno.gd")
# Retângulos em pixels do mundo. A borda do cocho cruza a linha do chão.
var porta_ovos := Rect2(285,102,19,29)
var rampa := Rect2(333,115,15,23)
var cocho: Sprite2D
var racao_servida: Sprite2D
var fardo: Sprite2D
var apoio: Sprite2D
var exterior := true
var fixas: Array[Node2D] = []
var _aberta := false
var _batente: Sprite2D

func _peca(mundo: Node2D, fonte: Image, r: Rect2i, pe: Vector2) -> Sprite2D:
	var fundo := {}
	for cor in ["b08458","8a5e3f","66402e","4a434c"]:
		fundo[Color(cor).to_rgba32()] = true
	var sp := Sprite2D.new()
	var recorte := Materiais.recortar(fonte.get_region(r), fundo)
	if r.size.x == 39:
		# Uma baia do cocho. Preservar as duas bordas e retirar as
		# ripas centrais para não cobrir a janela e as duas portas.
		var baia := Image.create(23,15,false,Image.FORMAT_RGBA8)
		for x in [0,1]:
			for y in [0,1]:
				var parte := Rect2i(x*35,y*22,4 if x else 19,2 if y else 13)
				baia.blit_rect(recorte,parte,Vector2i(x*19,y*13))
		recorte = baia
	sp.texture = ImageTexture.create_from_image(recorte)
	sp.centered = false
	sp.offset = Vector2(-int(recorte.get_width()/2),-recorte.get_height())
	sp.position = pe
	mundo.add_child(sp)
	return sp

func montar(mundo: Node2D, terreno: Node2D, mats: Dictionary, lay: Object) -> void:
	if lay.gatilho(Vector2i(18,7)).get("tipo") != "galinheiro":
		return
	_terreiro(mundo,lay)
	var celeiro := Art.tex("sprites/interior_celeiro_f1").get_image()
	cocho = _peca(mundo,celeiro,Rect2i(18,94,39,24),Vector2(318,132))
	fixas.append(cocho)
	cocho.self_modulate = Color(0.91,0.81,0.69)
	# A superfície rebaixada fica escura até o bando terminar de comer.
	# Mesmo recorte de palha do celeiro, por dentro da borda de madeira.
	var miolo := Rect2i(145,65,16,3)
	var tx := Art.tex("sprites/interior_celeiro_f1")
	_parte(cocho,tx,miolo,Vector2(-8,-12)).self_modulate = Color(0.28,0.24,0.22)
	racao_servida = _parte(cocho,tx,miolo,Vector2(-8,-12))
	racao_servida.self_modulate = Color(1.17,1.07,0.78)
	# Feixe sob a cobertura, entre o poste e o batente. A ombreira
	# continua visível e a palha não avança sobre a trilha da esquerda.
	fardo = _parte(abrigo,tx,Rect2i(142,60,10,19),Vector2(4,-21))
	fardo.self_modulate = Color(0.82,0.72,0.56)
	var vila := [Vector2i(39,20),Vector2i(40,20),Vector2i(41,20),Vector2i(42,20),Vector2i(43,20),Vector2i(44,20),Vector2i(45,20),Vector2i(48,20),Vector2i(49,20),Vector2i(49,19),Vector2i(49,18)]
	_piso(terreno,mats.praca,vila,lay)
	apoio = _piso(terreno,mats.praca,[Vector2i(16,14),Vector2i(17,14),Vector2i(18,14),Vector2i(18,13)],lay)

## Todas as casas recebem terra batida. As marcadas com true recebem pedra.
## Antes de ampliar a roça, o acesso fica entre a porteira e a cerca sul.
const LAGOA := {
	Vector2i(23,14):true, Vector2i(24,14):true, Vector2i(25,14):false,
	Vector2i(20,15):false, Vector2i(21,15):true, Vector2i(22,15):false,
	Vector2i(23,15):true, Vector2i(24,15):false, Vector2i(25,15):true, Vector2i(26,15):true,
}

## Na ampliação o caminho acompanha a cerca sul. O último passo ao norte
## cai num canteiro transitável ao lado da água, livre de pedras e taboas.
const CONTORNO_SUL := {
	Vector2i(20,15):false, Vector2i(21,15):true, Vector2i(21,16):false,
	Vector2i(21,17):true, Vector2i(22,17):true, Vector2i(23,17):false,
	Vector2i(24,17):true, Vector2i(25,17):false, Vector2i(26,17):true,
}

static func trilha_lago(lay: Object) -> Dictionary:
	if lay.gatilho(Vector2i(18,7)).get("tipo") != "galinheiro" or lay.terreno(Vector2i(27,15)) != "w":
		return {}
	var trilha := CONTORNO_SUL if lay.terreno(Vector2i(26,16)) == "f" else LAGOA
	for c in trilha:
		if lay.terreno(c) not in ["p","g"] or lay.bloqueada(c) or lay.objeto_em(c) != "":
			return {}
	return trilha

func _piso(terreno: Node2D, tiles: Dictionary, caminho: Array, lay: Object) -> Sprite2D:
	var vertices := {}
	var pontos := {}
	var area := Rect2i(caminho[0],Vector2i.ONE)
	for c in caminho:
		if lay.bloqueada(c) or lay.terreno(c) not in ["p","g"]:
			continue
		pontos[c] = true
		for d in [Vector2i.ZERO, Vector2i.ONE, Vector2i.RIGHT, Vector2i.DOWN]:
			vertices[c+d] = true
			area = area.expand(c+d)
	var im := Image.create((area.size.x+1)*16,(area.size.y+1)*16,false,Image.FORMAT_RGBA8)
	for v in vertices:
		var chave := ""
		for d in [Vector2i.ONE, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.ZERO]:
			chave += "u" if pontos.has(v-d) else "l"
		im.blit_rect(tiles[chave],Rect2i(0,0,16,16),(v-area.position)*16)
	var sp := Sprite2D.new()
	sp.texture = ImageTexture.create_from_image(im)
	sp.centered = false
	sp.use_parent_material = true
	sp.position = area.position*16-Vector2i(8,8)
	terreno.add_child(sp)
	return sp

# A troca de área não deve criar um segundo plano de ordenação Y.
func mostrar_exterior(visivel: bool, s: Object) -> void:
	exterior = visivel
	for no in fixas:
		no.visible = visivel
	atualizar(s)

func alvo_manejo(p: Vector2, pe: Vector2i) -> Vector2i:
	if not exterior or not is_instance_valid(cocho) or not cocho.is_visible_in_tree():
		return pe
	if pe==Vector2i(18,8) and porta_ovos.has_point(p):
		return Vector2i(18,7)
	if pe==Vector2i(21,8) and rampa.has_point(p):
		return Vector2i(21,7)
	if pe in [Vector2i(19,8),Vector2i(20,8)] and cocho.get_rect().has_point(p-cocho.position):
		return pe+Vector2i.UP
	return pe

func atualizar(s: Object) -> void:
	if fardo != null:
		fardo.visible = exterior and s.vagas_galinheiro > s.Defs.VAGAS_GALINHEIRO_BASE
		abrigo.visible = fardo.visible
		racao_servida.visible = exterior and s.galinhas + s.pintos.size() > 0 and s.racao_pendente_aves() == 0
		nabos.visible = exterior and s.prog.stats.has("nabos_lucia")
		if _aberta != s.lay.porteira_aberta:
			_aberta = s.lay.porteira_aberta
			_batente.visible = not _aberta
			folha.visible = not _aberta
			recolhida.visible = _aberta
		abertura.visible = s.bando.portinhola_aberta()
		apoio.visible = s.prog.nivel_mel("irrigacao") > 0

var folha: Sprite2D
var recolhida: Sprite2D
var abertura: Sprite2D
var abrigo: Node2D
var nabos: Sprite2D

# Regiões das texturas ativas. Montagem única, ordenada pelo pé de cada grupo.
func _parte(pai: Node2D, tx: Texture2D, regiao: Rect2i, canto: Vector2) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.centered = false
	sp.texture = tx
	sp.region_enabled = true
	sp.region_rect = regiao
	sp.position = canto
	pai.add_child(sp)
	return sp

func _grupo(mundo: Node2D, pe: Vector2) -> Node2D:
	var no := Node2D.new()
	no.position = pe
	mundo.add_child(no)
	return no

# Os postes permanecem em pé. Só as travessas entre os postes giram
# um quarto de volta. Usar os pixels nativos do mesmo cercado da roça.
func _lateral(fonte: Image) -> Texture2D:
	var trecho := Image.create(16,32,false,fonte.get_format())
	var t := fonte.get_region(Rect2i(4,4,22,3))
	t.rotate_90(CLOCKWISE)
	trecho.blit_rect(fonte,Rect2i(0,0,4,16),Vector2i(7,0))
	trecho.blit_rect(t,Rect2i(0,0,3,16),Vector2i(6,10))
	trecho.blit_rect(t,Rect2i(0,0,3,16),Vector2i(4,4))
	trecho.blend_rect(fonte,Rect2i(26,0,4,16),Vector2i(7,16))
	return ImageTexture.create_from_image(trecho)

func _cercar(mundo: Node2D, lay: Object) -> void:
	var cerca := Art.tex("sprites/cerca_h")
	var lateral := _lateral(cerca.get_image())
	var portao: Vector2i = lay.PORTEIRA
	for c: Vector2i in lay.CERCAS + [portao]:
		var grupo := _grupo(mundo,Vector2(c*16)+Vector2(0,16))
		fixas.append(grupo)
		var base := Vector2(0,-16)
		var superior: bool = c + Vector2i.DOWN in lay.CERCAS or c + Vector2i.DOWN == portao
		if superior or c + Vector2i.UP in lay.CERCAS:
			var peca := _parte(grupo,lateral,Rect2i(0,0 if superior else 16,16,16),base)
			if c == portao:
				folha = peca
				folha.self_modulate = Color(1.35,1.13,0.87)
			elif c + Vector2i.DOWN == portao:
				_batente = peca
				# Aberta, a folha fica encostada na cerca fixa ao norte.
				# Nenhum poste no vão de passagem nem no desvio ao sul.
				recolhida = _parte(grupo,cerca,Rect2i(0,0,12,16),base)
				_parte(recolhida,cerca,Rect2i(26,0,4,16),Vector2(12,0))
				recolhida.modulate = Color(1.35,1.13,0.87)
				recolhida.visible = false
		elif c + Vector2i.RIGHT in lay.CERCAS:
			_parte(grupo,cerca,Rect2i(0,0,16,16),base)
		else:
			_parte(grupo,cerca,Rect2i(14,0,16,16),base)

func _terreiro(mundo: Node2D, lay: Object) -> void:
	_cercar(mundo,lay)
	var g := Art.tex("sprites/galinheiro_g8")
	var tabuas := Art.tex("sprites/interior_celeiro_f1")
	var frente := _grupo(mundo,Vector2(272,128))
	fixas.append(frente)
	# A própria telha do G8 recebe luz no plano superior. Sem mudar
	# o tamanho, a janela ou a área de circulação. Cumeeira com veneziana.
	_parte(frente,g,Rect2i(5,8,79,22),Vector2(5,-61)).self_modulate = Color(1.54,1.40,1.26)
	_parte(frente,g,Rect2i(5,30,79,2),Vector2(5,-39)).self_modulate = Color(1.22,1.11,1.03)
	_parte(frente,g,Rect2i(6,38,78,2),Vector2(6,-37)).self_modulate = Color(0.89,0.81,0.70)
	# Respiro com moldura de madeira, ripas e pingadeira em tamanho nativo.
	_parte(frente,g,Rect2i(36,41,18,17),Vector2(36,-74))
	_parte(frente,g,Rect2i(16,46,12,11),Vector2(39,-71)).self_modulate = Color(0.47,0.42,0.44)
	for y in [-70,-67,-64]:
		_parte(frente,g,Rect2i(14,38,10,2),Vector2(40,y)).self_modulate = Color(0.85,0.75,0.62)
	_parte(frente,g,Rect2i(0,0,12,5),Vector2(33,-77))
	_parte(frente,g,Rect2i(78,0,12,5),Vector2(45,-77))
	# Sombra de beiral e travessa de madeira sobre a abertura baixa.
	_parte(frente,g,Rect2i(7,38,76,4),Vector2(7,-31)).self_modulate = Color(0.59,0.54,0.53)
	_parte(frente,g,Rect2i(12,36,21,8),Vector2(57,-25))
	_parte(frente,g,Rect2i(12,36,21,4),Vector2(57,-17))
	_parte(frente,g,Rect2i(36,29,21,4),Vector2(57,-16))
	abertura = _parte(frente,g,Rect2i(61,56,13,12),Vector2(61,-12))
	abertura.self_modulate = Color(0.24,0.22,0.28)
	_parte(frente,tabuas,Rect2i(81,120,20,6),Vector2(14,0))
	_parte(frente,tabuas,Rect2i(86,115,14,10),Vector2(61,0)).self_modulate = Color(0.82,0.77,0.70)
	# A ampliação cobre a baia da esquerda, dentro da pegada já reservada.
	abrigo = _grupo(mundo,Vector2(272,129))
	# Dois pilares nos lados do vão. A frente acima da porta é uma
	# água mais baixa, com beiral contínuo e sombra sobre as tábuas.
	for x in [0,33]:
		_parte(abrigo,g,Rect2i(6,36,5,32),Vector2(x,-32))
	_parte(abrigo,g,Rect2i(0,17,21,18),Vector2(-2,-49)).self_modulate = Color(1.33,1.21,1.07)
	_parte(abrigo,g,Rect2i(69,17,21,18),Vector2(19,-49)).self_modulate = Color(1.33,1.21,1.07)
	_parte(abrigo,g,Rect2i(7,38,38,3),Vector2(0,-32)).self_modulate = Color(0.73,0.61,0.48)
	nabos = _parte(_grupo(mundo,Vector2(712,289)),Art.tex("sprites/cultura_nabo_3"),Rect2i(0,0,16,16),Vector2(-8,-27))
