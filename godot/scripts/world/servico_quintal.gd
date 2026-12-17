extends RefCounted
## Peças do celeiro ativo, na escala original, sobre a pegada da fachada.
const Art = preload("res://scripts/art.gd")
# Retângulos em pixels do mundo. A borda do cocho cruza a linha do chão.
var porta_ovos := Rect2(285,102,19,29)
var rampa := Rect2(336,115,16,23)
var cocho: Sprite2D
var racao_servida: Sprite2D
var fardo: Sprite2D
var apoio: Sprite2D
var exterior := true
var terreiro := preload("res://scripts/world/terreiro_view.gd").new()
var fixas: Array[Node2D] = []
var _aberta := false
var _batente: Sprite2D
var _acesso_celeiro: Array[Sprite2D] = []
var _barro := {}

# Composição aprovada para teste na revisão 5b47f45. Só madeira e
# palha do acervo ativo. Nenhum pixel da fachada rejeitada.
static func _madeira_cocho() -> Texture2D:
	var madeira:=Art.tex("sprites/mov_rural_cocho").get_image()
	var corpo:=Image.create(32,11,false,Image.FORMAT_RGBA8)
	for x in [0,1]:
		corpo.blit_rect(madeira,Rect2i(29*x,0,16,7),Vector2i(16*x,0))
		corpo.blit_rect(madeira,Rect2i(29*x,16,16,4),Vector2i(16*x,7))
	var borda:={"ffcd77":"8a5e3f","f0da95":"b08458","d6b46b":"66402e","b08458":"452821"}
	for y in range(7,11):
		for x in 32:
			var cor:=corpo.get_pixel(x,y)
			if cor.a>0 and borda.has(cor.to_html(false)):
				corpo.set_pixel(x,y,Color(borda[cor.to_html(false)]))
	return ImageTexture.create_from_image(corpo)

func montar(mundo: Node2D, terreno: Node2D, mats: Dictionary, lay: Object) -> void:
	if lay.gatilho(Vector2i(18,7)).get("tipo") != "galinheiro":
		return
	_terreiro(mundo,lay)
	cocho=Sprite2D.new()
	cocho.texture=_madeira_cocho()
	cocho.centered=false
	cocho.position=Vector2(316,130)   # 3 px a esquerda: nao cobre mais o primeiro degrau da rampa da portinhola
	cocho.offset=Vector2(-16,-15) # ordenar à frente da fachada ampliada sem deslocar arte nem toque
	cocho.modulate=Color(0.86,0.76,0.66)   # madeira/feno no tom das tabuas da casa_d
	mundo.add_child(cocho)
	fixas.append(cocho)
	var miolo:=Rect2i(142,65,28,4)
	var tx:=Art.tex("sprites/interior_celeiro_f1")
	_parte(cocho,tx,miolo,Vector2(-14,-13)).self_modulate=Color(0.19,0.15,0.14)
	racao_servida=_parte(cocho,tx,miolo,Vector2(-14,-13))
	racao_servida.self_modulate=Color(1.0,0.86,0.58)   # feno/racao na paleta da casa_d (antes 1.26,1.07,0.62: amarelo saturado destoava)
	# Feixe sob a cobertura, entre o poste e o batente. A ombreira
	# continua visível e a palha não avança sobre a trilha da esquerda.
	fardo = abrigo.get_child(0)   # os fardos de palha fazem parte da arte do abrigo (PixelLab)
	terreiro.montar(self,mundo)
	# Terra batida entre a pedra da coleta e a saída das aves. Passar
	# apenas pelo chão existente e deixar livres pastagem e canteiros.
	var piso := preload("res://scripts/world/piso_rural.gd").new()
	for chave in mats.praca:
		_barro[chave] = piso.leito(chave)
	_piso(terreno,_barro,[Vector2i(19,9),Vector2i(19,8),Vector2i(20,8),Vector2i(21,8),Vector2i(21,9),Vector2i(22,9)],lay).self_modulate.a = 0.58
	# A entrada da horta em (8,11) era uma barra inteira de grama.
	# A curva desgastada termina no limite da primeira fileira livre.
	_piso(terreno,_barro,[Vector2i(8,10),Vector2i(8,11),Vector2i(9,11)],lay).self_modulate.a = 0.72
	# Pedra só dos dois lados do portão. O intervalo sob a folha fica
	# livre e o desvio ao sul não recebe obstáculo decorativo.
	_piso(terreno,mats.praca,[Vector2i(18,10),Vector2i(20,10)],lay).self_modulate.a = 0.78
	# Passos da estrada até o gado. Terra nas duas curvas de serviço,
	# pedra na bifurcação mais movimentada. Nenhuma cerca no corredor.
	var campina := [Vector2i(66,20),Vector2i(66,21),Vector2i(66,22),Vector2i(67,22),
		Vector2i(68,22),Vector2i(73,21),Vector2i(73,22),Vector2i(74,22),Vector2i(75,22)]
	_piso(terreno,_barro,campina,lay).self_modulate.a = 0.72
	_piso(terreno,mats.praca,[Vector2i(65,20),Vector2i(66,20),Vector2i(66,21)],lay).self_modulate.a = 0.70
	var vila := [Vector2i(39,20),Vector2i(40,20),Vector2i(41,20),Vector2i(42,20),Vector2i(43,20),Vector2i(44,20),Vector2i(45,20),Vector2i(48,20),Vector2i(49,20),Vector2i(49,19),Vector2i(49,18)]
	_piso(terreno,mats.praca,vila,lay)
	apoio = _piso(terreno,mats.praca,[Vector2i(16,14),Vector2i(17,14),Vector2i(18,14),Vector2i(18,13)],lay)

## Soleira de saída no lote efetivamente construído. Recalcula apenas
## quando uma obra ou o mapa muda, inclusive ao trocar de partida.
func entrada_celeiro(terreno: Node2D, mats: Dictionary, lay: Object) -> void:
	for sp in _acesso_celeiro:
		sp.hide()
		sp.queue_free()
	_acesso_celeiro.clear()
	var p: Dictionary = lay.portal_sala("celeiro")
	if p.is_empty() or _barro.is_empty():return
	var entrada: Vector2i = p.retorno
	var leste := entrada + Vector2i.RIGHT
	var acesso := [entrada+Vector2i.DOWN,entrada,leste,leste+Vector2i.RIGHT]
	# A lateral de terra sob as duas baias continua transitável.
	for baia: Vector2i in [p.portas[0]+2*Vector2i.LEFT,p.portas[1]+2*Vector2i.RIGHT]:
		acesso.append_array([baia,baia+Vector2i.DOWN])
	var desgaste := _piso(terreno,_barro,acesso,lay)
	desgaste.self_modulate.a = 0.78
	var soleira := _piso(terreno,mats.praca,p.portas+[entrada],lay)
	soleira.self_modulate.a = 0.94
	_acesso_celeiro.assign([desgaste,soleira])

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
	if pe==Vector2i(18,8) and (porta_ovos.has_point(p) or terreiro.tocou_cesto(p)):
		return Vector2i(18,7)
	if pe==Vector2i(21,8) and rampa.has_point(p):
		return Vector2i(21,7)
	if pe in [Vector2i(19,8),Vector2i(20,8)] and cocho.get_rect().has_point(p-cocho.position):
		return pe+Vector2i.UP
	return pe

func atualizar(s: Object) -> void:
	if fardo != null:
		terreiro.atualizar(s,exterior)
		fardo.visible = exterior and s.vagas_galinheiro > s.Defs.VAGAS_GALINHEIRO_BASE
		# Um estado de fachada por vez: obra > conjunto abrigo+alpendre > abrigo.
		abrigo.visible = fardo.visible and not (terreiro.obra_ninho.visible or terreiro.obra_saida.visible or terreiro.alpendre.visible)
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
	# A cobertura e a janela são as do original. Só a folha baixa se move.
	# 15/12/2026: Casa das Poedeiras PixelLab pro-flash (arte 92x67, origem no canto de (17,7)+2px, topo em y=-67 da base). O vao da portinhola das aves fica em x 62..67, y 49..55 da arte.
	# Aberto, o proprio vao escurece com tom quente; fechado, vale o desenho. A rampa e a soleira ja sao do desenho (as tiras de tabua antigas foram removidas).
	var casa := Art.tex("sprites/galinheiro_casa_poedeiras")
	abertura = _parte(frente,casa,Rect2i(62,49,6,7),Vector2(64,-19))
	abertura.self_modulate = Color(0.34,0.24,0.21)
	# Ampliacao (15/12/2026): estados completos da Casa das Poedeiras gerados por edicao PixelLab da propria fachada (96x68, mesmo canvas de H3_galinheiro_pf_c5; origem no canto (17,7)-2px, topo em y=-68 da base).
	# O abrigo (1a ampliacao) e o conjunto abrigo+alpendre (2a) substituem a fachada inteira; nada das pecas antigas do G8 e usado.
	abrigo = _grupo(mundo,Vector2(272,129))
	_parte(abrigo,Art.tex("sprites/galinheiro_casa_amp_abrigo"),Rect2i(0,0,96,68),Vector2(0,-68))
	nabos = _parte(_grupo(mundo,Vector2(712,289)),Art.tex("sprites/cultura_nabo_3"),Rect2i(0,0,16,16),Vector2(-8,-27))
