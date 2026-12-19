extends RefCounted
## Acabamento da entrada sobre as trilhas existentes. A horta, a passagem na
## cerca e os acessos continuam definidos exclusivamente pelo layout.
const Art = preload("res://scripts/art.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const Materiais = preload("res://scripts/world/materiais_terreno.gd")
const T := 16
const AREA := Rect2i(4, 3, 33, 13)
const PisoRural = preload("res://scripts/world/piso_rural.gd")
const PORTA := Vector2i(7, 7)
const ORIGEM := AREA.position * T - Vector2i(8, 8)
const CAPACHO := Rect2i(108, 176, 41, 16)

static func montar(terreno: Node2D, lay: Object, materiais: Dictionary = {}) -> void:
	if terreno.has_node("Quintal") or lay.gatilho(PORTA).get("tipo") != "entrar_casa":
		return
	var tamanho := (AREA.size + Vector2i.ONE) * T
	var piso := Image.create(tamanho.x, tamanho.y, false, Image.FORMAT_RGBA8)
	_assentar(piso, lay, (materiais if not materiais.is_empty() else Materiais.carregar()).get("praca", {}))
	_soleira(piso)
	var quintal := Piso.new(piso)
	quintal.name = "Quintal"
	quintal.position = ORIGEM
	terreno.add_child(quintal)

## O material da estação lê duas tabelas de luz por pixel, inclusive
## nos vãos do quintal. Conservar os texels e omitir só blocos vazios.
class Piso extends Sprite2D:
	const BLOCO := 16
	var faixas: Array[Rect2] = []

	func _init(im: Image) -> void:
		texture = ImageTexture.create_from_image(im)
		centered = false
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		use_parent_material = true
		for y in range(0, im.get_height(), BLOCO):
			var faixa := Rect2i()
			for x in range(0, im.get_width(), BLOCO):
				var bloco := im.get_region(Rect2i(x, y, BLOCO, BLOCO)).get_used_rect()
				if bloco.has_area():
					bloco.position += Vector2i(x, y)
					faixa = faixa.merge(bloco) if faixa.has_area() else bloco
				elif faixa.has_area():
					faixas.append(Rect2(faixa))
					faixa = Rect2i()
			if faixa.has_area():
				faixas.append(Rect2(faixa))
		if not faixas.is_empty():
			# O próprio Sprite2D desenha a primeira faixa.
			region_rect = faixas[0]
			offset = region_rect.position
			region_enabled = true

	func _draw() -> void:
		for i in range(1, faixas.size()):
			draw_texture_rect_region(texture, faixas[i], faixas[i])

## Exigir o trecho inteiro livre evita sugerir passagem por um obstáculo.
static func _faixa(lay: Object, pedras: Dictionary, trecho: Rect2i) -> bool:
	var faixa := {}
	for y in range(trecho.position.y, trecho.end.y):
		for x in range(trecho.position.x, trecho.end.x):
			var c := Vector2i(x, y)
			if lay.material_terreno(c) != "caminho" or lay.bloqueada(c):
				return false
			faixa[c] = true
	pedras.merge(faixa)
	return true

static func _assentar(piso: Image, lay: Object, pedras: Dictionary) -> void:
	if pedras.is_empty():
		return
	# Um cotovelo da porta à remessa e uma faixa de serviço na lateral.
	var piso_de_pedra := {}
	if _faixa(lay, piso_de_pedra, Rect2i(PORTA, Vector2i(2, 3))):
		if lay.gatilho(Vector2i(4, 10)).get("tipo") == "remessa":
			_faixa(lay, piso_de_pedra, Rect2i(4, 10, 5, 1))
	var composteira := Vector2i(14, 8)
	if lay.gatilho(composteira).get("tipo") == "composteira" and lay.gatilho(Vector2i(18, 7)).get("tipo") == "galinheiro":
		_faixa(lay, piso_de_pedra, Rect2i(composteira, Vector2i(5, 1)))
	# A pedra termina no limiar do terreiro. A partir da porteira e na
	# direção da água as juntas abrem e deixam transparecer a terra.
	for c in [Vector2i(9,9),Vector2i(10,9),Vector2i(12,9),Vector2i(13,9),
			Vector2i(13,8),Vector2i(17,9),Vector2i(18,9),Vector2i(18,10),
			Vector2i(18,11),Vector2i(18,13),Vector2i(18,14),Vector2i(19,14),Vector2i(19,15)]:
		_faixa(lay, piso_de_pedra, Rect2i(c, Vector2i.ONE))
	var leito := caminhos(lay)
	var mato := relva(lay,leito)
	var trilha := PisoRural.new()
	var grama := {}
	for y in range(AREA.position.y, AREA.end.y + 1):
		for x in range(AREA.position.x, AREA.end.x + 1):
			var v := Vector2i(x, y)
			var destino := (v - AREA.position) * T
			var fonte := Rect2i(0,0,T,T)
			var folhas := chave(mato,v)
			if folhas != "llll":
				if not grama.has(folhas):
					grama[folhas]=Art.tex("terrain/grama_c/"+folhas).get_image()
				piso.blit_rect(grama[folhas],fonte,destino)
			var terra := chave(leito,v)
			if terra != "llll":
				_desgaste(piso,trilha.leito(terra),destino,leito,v)
			var pedra := chave(piso_de_pedra,v)
			if pedra != "llll":
				piso.blend_rect(pedras[pedra],fonte,destino)

# A trilha de coleta vai se perdendo entre as raízes. Interpolar o
# desgaste nos quatro cantos para evitar degraus de opacidade entre tiles.
static func _desgaste(piso:Image,im:Image,destino:Vector2i,leito:Dictionary,v:Vector2i):
	var a:float=leito.get(v-Vector2i.ONE,0.0)
	var b:float=leito.get(v+Vector2i.UP,0.0)
	var c:float=leito.get(v+Vector2i.LEFT,0.0)
	var d:float=leito.get(v,0.0)
	for y in T:
		var e:=lerpf(a,c,(y+0.5)/T)
		var f:=lerpf(b,d,(y+0.5)/T)
		for x in T:
			var pixel:=im.get_pixel(x,y)
			if pixel.a>0:
				pixel.a*=lerpf(e,f,(x+0.5)/T)
				piso.set_pixelv(destino+Vector2i(x,y),pixel)

static func chave(casas:Dictionary,v:Vector2i) -> String:
	var k:=""
	for c in [v-Vector2i.ONE,v+Vector2i.UP,v+Vector2i.LEFT,v]:
		k+="u" if casas.has(c) else "l"
	return k

# Desgaste contínuo desde o serviço até a curva do pomar. A cerca curta
# separa o pasto do acesso a pomar4. A passagem em 19,11 fica sempre livre.
static func caminhos(lay:Object) -> Dictionary:
	var leito:={}
	for trecho in [Rect2i(17,8,8,1),Rect2i(24,7,3,1),Rect2i(21,8,1,3),
			Rect2i(18,10,4,1),Rect2i(18,11,3,1),Rect2i(26,8,1,3),
			Rect2i(27,5,1,3),Rect2i(23,5,2,2),Rect2i(26,4,2,1),Rect2i(30,5,1,2),
			Rect2i(32,5,3,1),Rect2i(31,6,1,4),Rect2i(18,12,1,3),
			Rect2i(18,14,2,1),Rect2i(19,15,2,1)]:
		for y in range(trecho.position.y,trecho.end.y):
			for x in range(trecho.position.x,trecho.end.x):
				var c:=Vector2i(x,y)
				if lay.terreno(c) in ["p","g"] and (c==lay.PORTEIRA or not lay.bloqueada(c)):
					leito[c]=0.72 if lay.terreno(c)=="p" else 0.54
	for ponta in [Vector2i(26,4),Vector2i(26,10),Vector2i(30,5),Vector2i(31,9)]:
		if leito.has(ponta):
			leito[ponta]=0.26
	return leito

# O capim baixo do próprio solo ocupa os cantos poupados pelos passos.
# Só assentá-lo onde a franja de meio tile não apaga a estrada nem a água.
static func relva(lay:Object,leito:Dictionary) -> Dictionary:
	var mato:={}
	for c in [Vector2i(22,3),Vector2i(23,3),Vector2i(29,3),Vector2i(30,3),
			Vector2i(30,4),Vector2i(35,3),Vector2i(35,4),Vector2i(28,9),
			Vector2i(28,10),Vector2i(33,9),Vector2i(34,9),Vector2i(34,10),
			Vector2i(24,10),Vector2i(25,11),Vector2i(20,12)]:
		var livre:=true
		for y in range(c.y-1,c.y+2):
			for x in range(c.x-1,c.x+2):
				if lay.terreno(Vector2i(x,y))!="g" or leito.has(Vector2i(x,y)):
					livre=false
		if livre:
			mato[c]=true
	return mato

static func _soleira(piso: Image) -> void:
	# A trama é a mesma vista ao entrar na casa. O fundo plano entre as
	# franjas sai por chave de cor, preservando o contorno do capacho.
	var interior := Art.tex("sprites/interior_casa_d")
	var fachada := Art.tex("sprites/casa_d")
	if interior == null or fachada == null:
		return
	var sala := interior.get_image()
	var fundo := sala.get_pixel(0, CAPACHO.position.y).to_rgba32()
	var capacho := Materiais.recortar(sala.get_region(CAPACHO), {fundo: true})
	# Alinhar com a última linha visível, acima da margem vazia da fachada.
	var centro := (PORTA + Vector2i.ONE) * T
	centro.y += Apoio.linha(fachada) - fachada.get_height()
	var destino := centro - ORIGEM - Vector2i(CAPACHO.size.x >> 1, 0)
	piso.blend_rect(capacho, Rect2i(Vector2i.ZERO, CAPACHO.size), destino)
