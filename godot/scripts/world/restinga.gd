extends RefCounted
## Composição estática da Ponta. Coordenadas em pixels a partir do canto de
## (98,52). As cotas são amostras de 16 em 16 px, interpoladas entre si.
## Não substituem o mapa navegável nem o atlas de água da maré.
const Art = preload("res://scripts/art.gd")
const ORIGEM := Vector2i(98,52)*16
# Começo da areia a leste e recuo do verde nas duas enseadas do poente.
const DUNA := [128,158,185,214,213,206,198,164,174,185,210,197,164,149,101,58,10]
const OESTE := [147,113,66,54,23,9,-18,-26,-30,-23,-18,4,44,103,127,97,52]
# Trilha da entrada até a bifurcação (y por x), do mirante ao bosque (x por y).
const ENTRADA := [136,135,131,128,128,132,135,142,144,140,133,132]
const RAMOS := [232,230,220,213,210,199,182,172,162,167,186,192,183,197,231]
# Alameda de areia compactada a partir de (110,60). A curva contorna
# galhos e pervinca pelo sul. Na ponta há uma bifurcação para o farol.
const ALAMEDA := [132,134,139,137,136,146,160,170,174,174,167,164,167,163,155]
const DEQUE := [399,402,408,409]

static func _cota(valores:Array,p:int)->float:
	var u:=clampf(p/16.0,0.0,valores.size()-1.0)
	var i:=mini(floori(u),valores.size()-2)
	return lerpf(valores[i],valores[i+1],smoothstep(0,1,u-i))

var areia:=Art.tex("terrain/coral_mm60/llll").get_image()
var graos:=PackedColorArray()
var paleta:={}
var terra:Image
var sombra:=Art.tex("terrain/grama_c/uuuu").get_image()
var ruido:=FastNoiseLite.new()

func _init(piso:Image):
	terra=piso
	# Os tons mais densos da própria areia marcam o passo e o vaivém do mar.
	for v in 16:
		for u in 16:
			var cor:=areia.get_pixel(u,v)
			paleta[cor.to_rgba32()]=true
			if cor.g8<=214:
				graos.append(cor)
	ruido.seed=518
	ruido.frequency=0.044
	ruido.fractal_octaves=3

# A maré já possui seu próprio contorno. Retirar a junta de grama somente
# na praia. No istmo permanece a margem verde do trecho anterior.
static func praia(i:int,j:int)->bool:
	return i>=102 or j<=55 or j>=65

func compor(base:Image,pos:Vector2i):
	var local:=pos-ORIGEM
	var inicio:=Vector2i(absi(hash(pos))%16,absi(hash(-pos))%16)
	var linha:=PackedFloat32Array()
	for x in 16:
		var dx:=local.x+x
		linha.append(_cota(ENTRADA,dx) if dx<192 else _cota(ALAMEDA,dx-192))
	for v in 16:
		var y:=local.y+v
		var leste:=_cota(DUNA,y)
		var oeste:=_cota(OESTE,y)
		var curva:=_cota(RAMOS,y)
		var tabuleiro:=_cota(DEQUE,y-160) if local.x>=360 else 408.0
		for u in 16:
			var x:=local.x+u
			var p:=pos+Vector2i(u,v)
			var uv:=(inicio+Vector2i(u,v))%16
			if y<0 or y>=254 or (x>367 and (y<86 or y>=208)):
				base.set_pixelv(p,areia.get_pixelv(uv))
				continue
			var onda:=ruido.get_noise_2d(x,y)
			var semente:=absi(hash(p))
			var grao:=(semente%17-8)*0.32
			var faixa:=maxf(x-leste,oeste-x)+onda*18+grao
			# Bolsões de vegetação à sombra das duas copas e do costão.
			if x>175:
				var norte:=Vector2(x-328,(y-118)*1.6).length()-33
				var sul:=Vector2(x-260,(y-230)*1.53).length()-36
				var recuo:=minf(norte,sul)
				if x>353:
					recuo=minf(recuo,Vector2(x-435,(y-125)*1.6).length()-51)
				elif y<126:
					recuo=minf(recuo,Vector2(x-253,(y-87)*1.4).length()-34)
				faixa=minf(faixa,recuo+onda*16+grao)
			var distancia:=absf(x-curva)
			if y>222:
				distancia+=y-222
			if x<210:
				distancia=minf(distancia,absf(y-linha[u]))
			var leito:=distancia+onda*5+grao*0.55
			# A terra da vila afina na borda da restinga. Na praia, deixar
			# grãos claros no leito e bordas esparsas ao redor do pisado.
			if leito<7.5+maxf(0,5-Vector2(x-160,y-135).length()*0.20) and faixa<18-absf(y-130)*0.06:
				base.set_pixelv(p,terra.get_pixelv(uv))
			elif faixa>0:
				var tom:=areia.get_pixelv(uv)
				if x>=182 and y>=108 and not graos.is_empty():
					var pista:=maxf(absf(y-linha[u]),x-424)
					if y>=158:
						pista=minf(pista,absf(x-tabuleiro))
					if pista+onda*8+grao<8 and semente%13!=0:
						tom=graos[semente%graos.size()]
				base.set_pixelv(p,tom)
			elif faixa>-3.5 and grao<1.4:
				base.set_pixelv(p,terra.get_pixelv(uv))
			elif leito>10 and onda*9+grao*0.23>minf(5,0.12*(absf(y-71)-7)):
				base.set_pixelv(p,sombra.get_pixelv(uv))

# A faixa úmida segue o contorno final do mar, inclusive através das
# juntas do atlas. Selecionar somente os grãos mais escuros da própria
# areia. Não tingir a água, a relva, as sombras nem a trilha.
var margens:Array[Vector2i]=[]

func molhar(base:Image):
	if graos.is_empty():
		return
	for canto in margens:
		for v in 16:
			for u in 16:
				var p:=canto+Vector2i(u,v)
				if not paleta.has(base.get_pixelv(p).to_rgba32()):
					continue
				var onda:=ruido.get_noise_2d(p.x,p.y)
				var alcance:=clampi(4+roundi(4*onda)+absi(hash(-p))%2,2,7)
				for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
					var vizinho:Color=base.get_pixelv(p+d*alcance)
					if vizinho.b>vizinho.r:
						base.set_pixelv(p,graos[absi(hash(p))%graos.size()])
						break

const Sombra=preload("res://scripts/world/sombra.gd")
# Bancos rochosos na água. Imersão medida a partir da base de cada arte.
const COSTOES := [
	[98,55,"pedra",3], [99,54,"pedra_grande",1], [100,53,"pedra",4],
	[106,51,"pedra",4], [116,53,"pedra",7], [121,58,"pedra_grande",9],
	[122,58,"pedra",4],
	[118,65,"pedra",5], [108,68,"pedra",3],
	[101,66,"pedra_grande",5], [100,66,"pedra",4], [99,65,"pedra",7]
]
# As copas usam as bases das placas ou o costão noroeste.
# O sub-bosque rasteiro não se confunde com o capim da foice ou o aloé.
const COPAS := [[99,54,"ravenala"],[103,61,"coqueiro"],[112,66,"ravenala"]]
const FOLHAS := [
	[98,55,"salina",5,-3], [99,54,"arbusto",3,-5],
	[100,56,"arbusto",4,0],
	[102,55,"arbusto",5,4], [103,56,"samambaia",11,-5],
	[104,57,"flor2",4,-3], [103,58,"flor",-2,-7],
	[106,53,"arbusto",-7,-3], [107,53,"flor2",9,3],
	[105,56,"flor2",4,-5],
	[109,55,"salina",-7,1],
	[120,61,"flor2",-3,-3],
	[101,66,"salina",-2,-6], [101,65,"arbusto",7,2],
	[102,64,"flor",-3,-1], [103,63,"flor2",-5,2],
	[109,67,"salina",8,0], [111,66,"arbusto",-1,1],
	[114,66,"flor2",-8,2]
]

static func _apoio(w:Object,c:Vector2i,tipo:String,dx:int,dy:int,imersao:=0):
	var grupo:=Node2D.new()
	grupo.position.y=(c.y+1)*16+dy
	var sp:=Sprite2D.new()
	sp.texture=Art.tex(w.SPRITES[tipo].arte)
	sp.centered=false
	var h:=sp.texture.get_height()-imersao
	if imersao>0:
		sp.region_enabled=true
		sp.region_rect=Rect2(0,0,sp.texture.get_width(),h)
	var x:=c.x*16+8+dx
	sp.position=Vector2(x-floori(sp.texture.get_width()*0.5),-h)
	if tipo in w.Paisagem.COPAS:
		grupo.name="CopaRestinga_%d_%d"%[c.x,c.y]
		sp.name="Copa"
		w.paisagem.registrar(sp,grupo.position.y)
	if tipo not in ["pedra","pedra_grande"]:
		sp.material=w.materiais_regionais[1 if tipo in ["samambaia","arbusto"] else 2]
	var contato:=Sombra.new(w.SOMBRAS.get(tipo,{}).get("rx",5),3,0.21)
	contato.position=Vector2(x,-2)
	grupo.add_child(contato)
	grupo.add_child(sp)
	w.mundo.add_child(grupo)

static func montar(w:Object):
	for sitio in COSTOES:
		var c:=Vector2i(sitio[0],sitio[1])
		assert(w.sim.lay.terreno(c)=="w",str(c))
		_apoio(w,c,sitio[2],0,-1,sitio[3])
	for copa in COPAS:
		var c:=Vector2i(copa[0],copa[1])
		assert(w.sim.lay.bloqueada(c),str(c))
		_apoio(w,c,copa[2],-4,-5)
	for folha in FOLHAS:
		_apoio(w,Vector2i(folha[0],folha[1]),folha[2],folha[3],folha[4])
	# A placa da entrada mantém o acabamento da vila. A do mirante
	# recebe os dois mourões do cais. A do bosque fica sob a ravenala.
	# Reduzir a sinalização rosa que compete com o cenário. Usar a mesma
	# arte PixelLab em tons de madeira costeira, sem mudar ID ou colisão.
	var sinais:Dictionary={
		"pc_placa_ponta":Color(0.68,0.76,0.55),
		"pc_placa_mirante":Color(0.64,0.73,0.52),
		"pc_placa_bosque":Color(0.67,0.75,0.54)
	}
	for id in sinais:
		if w.objetos_nodes.has(id):
			var sinal:Sprite2D=w.objetos_nodes[id].get_child(-1)
			sinal.self_modulate=sinais[id]
	var placa:Sprite2D=w.objetos_nodes.pc_placa_mirante.get_child(-1)
	for x in [0,15]:
		var apoio:=Sprite2D.new()
		apoio.texture=Art.tex("sprites/moirao_amarra_mm48")
		apoio.region_enabled=true
		apoio.region_rect=Rect2(6,9,7,19)
		apoio.centered=false
		apoio.position=Vector2(x,9)
		apoio.show_behind_parent=true
		placa.add_child(apoio)

