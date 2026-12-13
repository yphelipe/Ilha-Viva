extends RefCounted
## Ponta da Costa. Os contornos de areia e o caminho são duas malhas
## independentes. O litoral e a circulação continuam no layout da MM56.
const Art=preload("res://scripts/art.gd")
const Materiais=preload("res://scripts/world/materiais_terreno.gd")
const TRILHA={
	52:[112],53:[111,112],54:[111],55:[110,111],56:[108,109,110],
	57:[108,109],58:[108],59:[102,103,108,109],
	60:[98,99,100,101,102,103,104,107,108,109,110,111,112,113,114],
	61:[104,105,106,107,110],62:[110],63:[109,110],
	64:[108,109],65:[108,109,110,111,112],66:[111]
}
# Primeira célula da praia oriental em cada linha. Continua sob a lâmina.
const ORLA=[109,110,113,114,114,115,114,112,113,113,115,114,113,111,110,110]

static func areia(c:Vector2i)->bool:
	if c.x<99 or c.y<51 or c.y>68:
		return false
	if c.x>=ORLA[clampi(c.y-52,0,15)]:
		return true
	return (c.y>=65 and c.x<=104) or (c.y==64 and c.x in [101,102,103]) or (c.x<=102 and c.y<=54)

static func texturas()->Dictionary:
	var pisos:={}
	var relva:=Materiais.paleta(Art.tex("terrain/coral_mm60/uuuu").get_image())
	for k in Materiais.CHAVES:
		# llll é areia, uuuu é grama. Só recortar a relva da base PixelLab.
		if k=="uuuu":
			continue
		var im:=Art.tex("terrain/coral_mm60/"+k).get_image()
		im.convert(Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var cor:=im.get_pixel(x,y)
				if relva.has(cor.to_rgba32()) or cor.r<=cor.g:
					im.set_pixel(x,y,Color.TRANSPARENT)
		pisos[k]=im
	return pisos

static func compor(base:Image,pisos:Dictionary,i:int,j:int,pos:Vector2i):
	var k:=""
	for canto in [Vector2i(-1,-1),Vector2i(0,-1),Vector2i(-1,0),Vector2i.ZERO]:
		k+="l" if areia(Vector2i(i,j)+canto) else "u"
	if k=="llll":
		# Areia inteira sem bordas. Deslocar apenas a origem de amostragem
		# da textura periódica, preservando os pixels e os cantos mistos.
		var origem:=Vector2i(absi(hash(Vector2i(i,j)))%16,absi(hash(Vector2i(j,i)))%16)
		for pedaco in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
			var alvo:Vector2i=pos-origem+pedaco*16
			var area:=Rect2i(alvo,Vector2i(16,16)).intersection(Rect2i(pos,Vector2i(16,16)))
			if area.has_area():
				base.blend_rect(pisos[k],Rect2i(area.position-alvo,area.size),area.position)
	elif pisos.has(k):
		base.blend_rect(pisos[k],Rect2i(0,0,16,16),pos)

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
