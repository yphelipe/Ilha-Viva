extends RefCounted
## Ponta da Costa. Os contornos de areia e o caminho são duas malhas
## independentes. O litoral e a circulação continuam no layout da MM56.
const Art=preload("res://scripts/art.gd")
# Remover a junta de grama da textura de água só onde o piso é praia.
# Os pixels de água, espuma e fundo são os originais.
static func margem(im:Image,kw:String,cache:Dictionary)->Image:
	if not cache.has(kw):
		var limpa:Image=im.duplicate()
		for y in 16:
			for x in 16:
				var cor:=im.get_pixel(x,y)
				if cor.g>cor.b:
					limpa.set_pixel(x,y,Color.TRANSPARENT)
		cache[kw]=limpa
	return cache[kw]

const Vigia=preload("res://scripts/sim/costa_viva.gd")
const Luzes=preload("res://scripts/world/luzes_locais.gd")
const Sombra=preload("res://scripts/world/sombra.gd")
var base:Node2D
var luz:PointLight2D
var anterior:=""

func montar(mundo:Node2D,objetos:Dictionary,s:Object):
	if not objetos.has("pc_placa_mirante"):
		return
	base=Node2D.new()
	base.position=Vector2(Vigia.POSTO+Vector2i.DOWN)*16+Vector2(8,0)
	mundo.add_child(base)
	objetos["vigia"]=base
	luz=PointLight2D.new()
	luz.texture=Luzes.textura()
	luz.position=base.position+Vector2(-12,-21)
	luz.color=Color(1,0.82,0.61)
	luz.texture_scale=0.85
	mundo.add_child(luz)
	atualizar(s,true)

func _por(arte:String,x:int,y:int,recorte:=Rect2()):
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+arte)
	sp.centered=false
	sp.position=Vector2(x,y)
	if recorte.has_area():
		sp.region_enabled=true
		sp.region_rect=recorte
	base.add_child(sp)

func atualizar(s:Object,exterior:bool):
	if base==null:
		return
	var perto:bool=exterior and s.pos.x>85*16 and s.pos.y>32*16
	var intensidade:=Luzes.intensidade(int(s.minute)) if perto else 0.0
	luz.enabled=intensidade>0
	luz.energy=intensidade*0.65
	var fase:=Vigia.fase(s)
	if fase==anterior:
		return
	anterior=fase
	for filho in base.get_children():
		base.remove_child(filho)
		filho.queue_free()
	# Travessas e estacas sobre a água. A prancha de acesso termina
	# na areia do apoio 112,52. O livro deixa o centro do vão livre.
	var sombra:=Sombra.new(28,6,0.39)
	sombra.position=Vector2(1,-1)
	base.add_child(sombra)
	for x in [-23,15]:
		_por("moirao_amarra_mm48",x,-17,Rect2(6,9,8,20))
	for x in [-24,0]:
		_por("kit_naval_pisoB",x,-5,Rect2(0,0,24,7))
		_por("kit_naval_pisoA",x,-17,Rect2(0,0,24,13))
	_por("kit_naval_pisoA",-12,-4,Rect2(2,11,24,9))
	for x in [-25,18]:
		_por("moirao_amarra_mm48",x,-15,Rect2(6,8,8,18))
	if fase in ["inicio","marca","obra"]:
		_por("moirao_amarra_mm48",-20,-39)
		if fase=="marca":
			_por("teo_int_cesto",1,-25)
		if fase=="obra":
			_por("lenha_f1",-5,-27)
			_por("kit_naval_pisoB",-14,-12,Rect2(0,0,28,5))
	else:
		_por("vigia_mare_mm60",-20,-40)
		if fase=="aberta":
			_por("teo_int_cesto",6,-22)
