extends RefCounted
## Peças do celeiro ativo, na escala original, sobre a pegada da fachada.
const Art = preload("res://scripts/art.gd")
const Materiais = preload("res://scripts/world/materiais_terreno.gd")
var cocho: Sprite2D
var fardo: Sprite2D
var apoio: Sprite2D
var exterior := true
var fixas: Array[Node2D] = []
var _aberta := false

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
	cocho.self_modulate = Color(0.86,0.80,0.74)
	fardo = _peca(mundo,celeiro,Rect2i(139,59,24,33),Vector2(278,129))
	var vila := [Vector2i(39,20),Vector2i(40,20),Vector2i(41,20),Vector2i(42,20),Vector2i(43,20),Vector2i(44,20),Vector2i(45,20),Vector2i(48,20),Vector2i(49,20),Vector2i(49,19),Vector2i(49,18)]
	_piso(terreno,mats.praca,vila,lay)
	apoio = _piso(terreno,mats.praca,[Vector2i(16,14),Vector2i(17,14),Vector2i(18,14),Vector2i(18,13)],lay)

## Todas as casas recebem terra batida. As marcadas com true recebem pedra.
## Ao ampliar a roça, a lavoura ocupa o lugar dessa trilha.
const LAGOA := {
	Vector2i(23,14):true, Vector2i(24,14):true, Vector2i(25,14):false,
	Vector2i(20,15):false, Vector2i(21,15):true, Vector2i(22,15):false,
	Vector2i(23,15):true, Vector2i(24,15):false, Vector2i(25,15):true, Vector2i(26,15):true,
}

static func trilha_lago(lay: Object) -> Dictionary:
	if lay.gatilho(Vector2i(18,7)).get("tipo") != "galinheiro" or lay.terreno(Vector2i(27,15)) != "w":
		return {}
	for c in LAGOA:
		if lay.terreno(c) not in ["p","g"] or lay.bloqueada(c) or lay.objeto_em(c) != "":
			return {}
	return LAGOA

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

func atualizar(s: Object) -> void:
	if fardo != null:
		fardo.visible = exterior and s.vagas_galinheiro > s.Defs.VAGAS_GALINHEIRO_BASE
		abrigo.visible = fardo.visible
		nabos.visible = exterior and s.prog.stats.has("nabos_lucia")
		if _aberta != s.lay.porteira_aberta:
			_aberta = s.lay.porteira_aberta
			folha.region_rect.size.x = 4 if _aberta else 13
		abertura.visible = s.bando.portinhola_aberta()
		apoio.visible = s.prog.nivel_mel("irrigacao") > 0

var folha: Sprite2D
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

func _terreiro(mundo: Node2D, lay: Object) -> void:
	var cerca := Art.tex("sprites/cerca_h")
	for c in lay.CERCAS + [lay.PORTEIRA]:
		var grupo := _grupo(mundo,Vector2(c*16)+Vector2(0,16))
		fixas.append(grupo)
		var peca := _parte(grupo,cerca,Rect2i(0,0,13,16),Vector2(0,-16))
		_parte(grupo,cerca,Rect2i(27,0,3,16),Vector2(13,-16))
		if c == lay.PORTEIRA:
			folha = peca
			folha.self_modulate = Color(1.5,1.25,0.82)
	var g := Art.tex("sprites/galinheiro_g8")
	var tabuas := Art.tex("sprites/interior_celeiro_f1")
	var frente := _grupo(mundo,Vector2(272,128))
	fixas.append(frente)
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
	_parte(abrigo,g,Rect2i(0,17,30,18),Vector2(-2,-49))
	_parte(abrigo,g,Rect2i(66,17,24,18),Vector2(28,-49))
	_parte(abrigo,g,Rect2i(6,36,5,32),Vector2(0,-32))
	nabos = _parte(_grupo(mundo,Vector2(712,289)),Art.tex("sprites/cultura_nabo_3"),Rect2i(0,0,16,16),Vector2(-8,-27))
