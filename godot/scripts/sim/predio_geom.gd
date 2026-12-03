extends RefCounted
## M18: geometria de ordenação das construções oblíquas. Um sprite único ordena (y-sort) por UM ponto e cobre o herói ao lado da fachada lateral;
## cada fatia vertical da construção ordena pela altura do PÉ DA PAREDE naquele x (aresta esquerda→frente→direita do losango de cantos).
const STRIP_W=3

## Altura da linha de base (pé da parede) no x dado. corners = [esquerda, frente, direita, fundo] em coordenadas de mundo.
static func baseline_y(corners: Array,x: float) -> float:
	var l: Vector2=Vector2(float(corners[0][0]),float(corners[0][1]))
	var f: Vector2=Vector2(float(corners[1][0]),float(corners[1][1]))
	var r: Vector2=Vector2(float(corners[2][0]),float(corners[2][1]))
	if x<=l.x:
		return l.y
	if x<=f.x:
		return lerpf(l.y,f.y,(x-l.x)/maxf(1.0,f.x-l.x))
	if x<=r.x:
		return lerpf(f.y,r.y,(x-f.x)/maxf(1.0,r.x-f.x))
	return r.y

## Linha de base de cada fatia lida da PRÓPRIA ARTE: a linha de pixels opacos mais baixa da coluna (o pé real da parede/varanda/degrau), não o losango legado
## de cantos (a arte PixelLab é maior que o polígono antigo). Fatias totalmente transparentes não geram nó. Posição do nó = (x do centro, y do pé);
## o desenho continua no mesmo lugar do mundo (offset compensa). Devolve os nós (ainda sem pai).
const ALFA_PE=0.5
static func fatias(tex: Texture2D,origem: Vector2,_corners: Array=[],largura: int=STRIP_W) -> Array:
	var out: Array=[]
	var img: Image=tex.get_image()
	var w_all: int=tex.get_width()
	var h_all: int=tex.get_height()
	var x: int=0
	while x<w_all:
		var w: int=mini(largura,w_all-x)
		var pe: int=-1
		for yy in range(h_all-1,-1,-1):
			var visto: bool=false
			for xx in range(x,x+w):
				if img.get_pixel(xx,yy).a>=ALFA_PE:
					visto=true
					break
			if visto:
				pe=yy
				break
		if pe>=0:
			var cx: float=origem.x+float(x)+float(w)*0.5
			var y: float=origem.y+float(pe)+1.0
			var at: AtlasTexture=AtlasTexture.new()
			at.atlas=tex
			at.region=Rect2(x,0,w,h_all)
			at.filter_clip=true
			var sp: Sprite2D=Sprite2D.new()
			sp.texture=at
			sp.centered=false
			sp.position=Vector2(cx,y)
			sp.offset=Vector2(origem.x+float(x)-cx,origem.y-y)
			out.append(sp)
		x+=w
	return out
