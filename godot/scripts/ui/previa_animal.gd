extends Control
## Mostruário do próprio abrigo. Texturas e passadas iguais às da fazenda.
## A animação é local ao painel. Não avança tempo, fome ou posição do bando.
const Art = preload("res://scripts/art.gd")
const Marcha = preload("res://scripts/world/marcha_zebu.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const Aves = preload("res://scripts/world/aviario_view.gd")
var _ave: bool
var _casa: Texture2D
var _pe := Node2D.new()
var _corpo := Sprite2D.new()
var _passada := {}
var _aviario := Aves.new()
var _tempo := 0.0
var _marcha := Marcha.new()
var _sombra: Sombra

func montar(id: String, capacidade: int) -> void:
	name = "abrigo_animal"
	_ave = id == "galinha"
	size = Vector2(160,112)
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = TEXTURE_FILTER_NEAREST
	var fachada := "celeiro_m10"
	if _ave:
		fachada = "galinheiro_casa_poedeiras"
		if capacidade >= 8:
			fachada = "galinheiro_casa_amp_completo"
		elif capacidade >= 6:
			fachada = "galinheiro_casa_amp_abrigo"
	_casa = Art.tex("sprites/"+fachada)
	add_child(_pe)
	_sombra = Sombra.new(5 if _ave else 14, 2 if _ave else 4, 0.27)
	_pe.add_child(_sombra)
	_corpo.name = "corpo"
	_corpo.centered = false
	_pe.add_child(_corpo)
	if _ave:
		_corpo.texture = Art.tex("sprites/galinha_b")
		var patas := Sprite2D.new()
		patas.centered = false
		patas.texture = _corpo.texture
		patas.region_enabled = true
		_pe.add_child(patas)
		_passada = {"no":_pe, "sp":_corpo, "patas":patas, "anterior":Vector2(56,102), "andou":0.0}
	_process(0.0)

func _draw() -> void:
	# Faixa de argila entre relva e terreiro, na grade nativa.
	for y in 7:
		for x in 10:
			var piso := "llll"
			if y >= 5:
				var faixa := x if _ave else x - 1
				if faixa in [3,4,5,6]:
					piso = "uuuu"
				elif faixa == 2:
					piso = "luul"
				elif faixa == 7:
					piso = "ullu"
			draw_texture(Art.tex("terrain/grass_dirt/"+piso), Vector2(x*16,y*16))
	if _ave:
		draw_texture(_casa, Vector2((160-_casa.get_width())/2,88-_casa.get_height()).round())
		draw_texture(Art.tex("sprites/r21_acessos"),Vector2(32,20))
	else:
		draw_texture(_casa, Vector2(16,0))
		draw_texture(Art.tex("sprites/r21_sotao_feno"),Vector2(16,0))
		draw_texture(Art.tex("sprites/feno_baia_m10"), Vector2(2,67))
	if not _ave and OS.has_feature("android") and OS.is_debug_build():
		print("ILHA_VIVA_CELEIRO ", _casa.resource_path)

func _process(dt: float) -> void:
	_tempo = fmod(_tempo+dt, 8.0)
	var volta := _tempo >= 4.0
	var trecho := fmod(_tempo, 4.0)
	var t := clampf((trecho-0.8)/2.4,0.0,1.0)
	var pos := Vector2(lerpf(56,104,1.0-t if volta else t),102)
	_pe.position = pos.round()
	if _ave:
		_corpo.flip_h = volta
		_corpo.position = Apoio.deslocamento(_corpo.texture)
		_aviario.animar(_passada,{"pos":_pe.position, "id":0, "estado":"andando" if t>0.0 and t<1.0 else "parada"},false,_tempo)
	else:
		_marcha.animar(_corpo, _sombra, pos, "west" if volta else "east", dt)
