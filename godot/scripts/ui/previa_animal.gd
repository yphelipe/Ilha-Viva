extends Control
## Mostruário do próprio abrigo. Texturas e passadas iguais às da fazenda.
## A animação é local ao painel. Não avança tempo, fome ou posição do bando.
const Art = preload("res://scripts/art.gd")
const Anima = preload("res://scripts/world/catalogo_animacoes.gd")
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

func montar(id: String, capacidade: int) -> void:
	name = "abrigo_animal"
	_ave = id == "galinha"
	size = Vector2(160,112)
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = TEXTURE_FILTER_NEAREST
	var fachada := "celeiro_f3"
	if _ave:
		fachada = "galinheiro_casa_poedeiras"
		if capacidade >= 8:
			fachada = "galinheiro_casa_amp_completo"
		elif capacidade >= 6:
			fachada = "galinheiro_casa_amp_abrigo"
	_casa = Art.tex("sprites/"+fachada)
	add_child(_pe)
	_pe.add_child(Sombra.new(5 if _ave else 14, 2 if _ave else 4, 0.27))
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
		_passada = {"sp":_corpo, "patas":patas, "anterior":Vector2(56,102), "andou":0.0}
	_process(0.0)

func _draw() -> void:
	# Faixa de argila entre relva e terreiro, na grade nativa.
	for y in 7:
		for x in 10:
			var piso := "llll"
			if y >= 5:
				if x in [3,4,5,6]:
					piso = "uuuu"
				elif x == 2:
					piso = "luul"
				elif x == 7:
					piso = "ullu"
			draw_texture(Art.tex("terrain/grass_dirt/"+piso), Vector2(x*16,y*16))
	draw_texture(_casa, Vector2((160-_casa.get_width())/2,88-_casa.get_height()).round())

func _process(dt: float) -> void:
	_tempo = fmod(_tempo+dt, 8.0)
	var volta := _tempo >= 4.0
	var trecho := fmod(_tempo, 4.0)
	var t := clampf((trecho-0.8)/2.4,0.0,1.0)
	var anda := t>0.0 and t<1.0
	_pe.position = Vector2(roundf(lerpf(56,104,1.0-t if volta else t)),102)
	if _ave:
		_corpo.flip_h = volta
		_corpo.position = Apoio.deslocamento(_corpo.texture)
		_aviario.animar(_passada,{"pos":_pe.position, "id":0, "estado":"andando" if anda else "parada"},false,_tempo)
	else:
		var rumo := "esq" if volta else "dir"
		var tx := Anima.por_tempo("zebu_f1","walk",rumo,trecho) if anda else Anima.repouso("zebu_f1",rumo)
		if _corpo.texture != tx:
			_corpo.texture = tx
			_corpo.position = Apoio.deslocamento(tx)
		_corpo.flip_h = Anima.espelha("zebu_f1",rumo)
