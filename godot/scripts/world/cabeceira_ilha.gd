extends RefCounted
## Cenário de fundo da crista. Não acrescenta células jogáveis nem muda
## as coordenadas das pistas, dos pés e da margem em saves anteriores.
const Art = preload("res://scripts/art.gd")
const T := 16
const OESTE := 62
const ALTURA := 7
const LESTE := 140
const SUL := 19
const CORREDEIRA := [[116,118],[115,118],[113,116],[112,114],[111,113],[111,113],[112,112],[112,112]]

static func _leito(c: Vector2i) -> bool:
	if c.y>=0 and c.x>=127:
		return c.y in [3,4] if c.x<131 else c.y in [2,3] and c.x<134
	var faixa: Array = CORREDEIRA[clampi(c.y + ALTURA, 0, ALTURA)]
	return c.y<=0 and c.x >= faixa[0] and c.x <= faixa[1]

## O limite norte travava a vista a meio caminho. Ao chegar ao degrau,
## abre-se a vista até a curva do rio. Restam ao menos 20 px entre os pés
## e o aviso e há margem para manobrar dos dois lados da personagem.
static func desvio(pe:Vector2, janela:Vector2) -> Vector2:
	if pe.y>=10*T or pe.x<=94*T or janela.x>64*T or janela.y>300:
		return Vector2.ZERO
	var perto:=smoothstep(94*T,107*T,pe.x)
	var norte := clampf((janela.y*0.5-pe.y)*1.72,0,minf(98.0,janela.y*0.36))
	var leste := minf(174.0,janela.x*0.30)*(1.0-smoothstep(4*T,10*T,pe.y))
	return (perto*Vector2(leste,-norte)).round()

## Composição única, sem nós por árvore nem chamadas de desenho por célula.
## Tanto o gramado quanto a água vêm dos mesmos pisos assados para a partida.
static func compor(w: Object, chao: Image) -> Texture2D:
	var origem := Vector2i(OESTE,-ALTURA)*T
	for j in range(-ALTURA,6):
		for i in range(111,135):
			var chave: String = w._chave_tile({},i,j,_leito)
			if chave == "llll": continue
			chao.blend_rect(w._imagem_agua(chave),Rect2i(0,0,T,T),Vector2i(i,j)*T-origem-Vector2i(8,8))
	var cache := {}
	var assentar := func(id:String,x:int,pe:int,esq:bool=false) -> void:
		var chave := id+str(esq)
		if not cache.has(chave):
			var original := Art.tex("sprites/"+id).get_image()
			original.convert(Image.FORMAT_RGBA8)
			if esq: original.flip_x()
			cache[chave] = original
		var im: Image = cache[chave]
		var pos := Vector2i(x-im.get_width()/2,pe-im.get_height())-origem
		chao.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),pos)
	# Cristas de comprimentos distintos e pequenos vales arborizados.
	for xy in [[77,-61],[82,-45],[89,-59],[93,-53],[106,-67],
			[122,-48],[125,-35],[131,-62],[136,-22],[139,-12]]:
		assentar.call("escarpa_1712",xy[0]*T,xy[1],xy[0]%3==0)
	for xy in [[84,-26],[91,-29],[98,-55],[100,-40],[102,-51],[110,-39],
			[103,-67],[108,-50],[118,-28],[120,-42],[126,-45],[134,-6],[139,-4]]:
		assentar.call("oficio_encosta_sombreiro",xy[0]*T+5,xy[1])
	for xy in [[88,-4],[94,-7],[97,-15],[103,-22],[106,-11],[109,-4],
			[118,-6],[124,-15],[127,-12],[133,22],[137,16]]:
		assentar.call("escarpa_1712",xy[0]*T,xy[1],xy[0]%2==0)
	for xy in [[90,-27],[96,-46],[101,-6],[107,-72],[111,-74],[117,-68],[121,-16],
			[124,-28],[128,-34],[132,-12],[137,-57],[130,12],[135,60],[133,108]]:
		assentar.call("oficio_rota_ramagem",xy[0]*T+9,xy[1],xy[0]%2==0)
	for xy in [[98,-5],[104,-32],[122,-33],[129,-18],[136,48],
			[138,107],[134,157],[131,189]]:
		assentar.call("oficio_serra_barranco",xy[0]*T+3,xy[1])
	for xy in [[96,-20],[105,-21],[111,-58],[114,-29],[123,-13],
			[129,25],[133,85],[135,117]]:
		assentar.call("oficio_serra_quartzito",xy[0]*T,xy[1],xy[0]%2==1)
	for xy in [[97,-45],[100,-9],[106,-16],[110,-7],[115,-37],[120,-13],[126,-25],[130,21]]:
		assentar.call("oficio_serra_roselha",xy[0]*T,xy[1])
	for xy in [[111,-30],[116,-42],[122,-38],[128,-13],[130,119],[132,101],[136,93],[138,57]]:
		assentar.call("oficio_rota_samambaia",xy[0]*T,xy[1])
	for xy in [[109,-35],[116,-33],[119,-74],[120,-2],[124,-9],[130,-38],[127,-23],[132,25],[132,86],[136,70]]:
		assentar.call("oficio_rota_junco",xy[0]*T,xy[1])
	for xy in [[127,-4],[129,14],[135,59],[130,94],[134,104]]:
		assentar.call("oficio_serra_urze",xy[0]*T,xy[1])
	for xy in [[127,-8],[126,-4],[125,-8],[129,25],[129,91],[131,22],[133,29]]:
		assentar.call("oficio_serra_roselha",xy[0]*T,xy[1])
	for y in range(110,340,39):
		assentar.call("oficio_encosta_sombreiro",129*T+(y*11)%24,y+14)
		assentar.call("oficio_rota_ramagem",132*T+(y*5)%41,y)
		assentar.call("oficio_rota_samambaia",135*T+(y*5)%35,y+29)
		assentar.call("oficio_encosta_sombreiro",138*T+(y*3)%42,y+15)
	for xy in [[102,-3],[105,-44],[110,-15],[115,-46],[118,-77],[119,-21],[124,-3],[125,-40],[129,-5],[136,21]]:
		assentar.call("oficio_rota_samambaia",xy[0]*T,xy[1])
	for xy in [[111,-74],[114,-18],[116,-33],[119,-66],[133,76],[112,-9]]:
		assentar.call("oficio_pesqueiro_seixos",xy[0]*T,xy[1])
	return ImageTexture.create_from_image(chao)


## A vereda aproveita a sombra das caixas. Manter contínuos o eixo da
## passarela, a porta do apiário e a bifurcação em torno da casca riscada.
static func clareira(w:Object) -> void:
	var arvore: Node2D = w.objetos_nodes.baoba_duplo_1712.get_child(-1)
	# Compor no próprio grupo da copa para partilhar o desvanecimento.
	for dados in [["oficio_serra_roselha",23,94],["oficio_mangue_suculenta",61,91]]:
		var erva:=Sprite2D.new()
		erva.texture = Art.tex("sprites/"+dados[0])
		erva.centered = false
		erva.position = Vector2(dados[1]-erva.texture.get_width()/2,dados[2]-erva.texture.get_height())
		erva.material = w.materiais_regionais[1]
		arvore.add_child(erva)
	# Marcador de observação das colmeias e chão de leitura do mirante.
	for id in ["mb_placa_220","mb_placa_219"]:
		var sp: Sprite2D = w.objetos_nodes[id].get_child(-1)
		var centro := roundi(sp.position.x+sp.texture.get_width()*0.5)
		sp.texture = Art.tex("sprites/oficio_mercearia_catalogo" if id=="mb_placa_220" else "sprites/oficio_mercearia_feirinha")
		sp.position = Vector2(centro-sp.texture.get_width()/2,-sp.texture.get_height())
		w._alinhar_sombra_cenario(sp)
	w.sul_ilha._por(w.terreno,"oficio_pesqueiro_seixos",Vector2i(86*T-8,18*T-6),7)

static func contorno(terra:Dictionary) -> void:
	# Ombros do descampado em torno do mirante. A faixa de uso original
	# permanece inteira na simulação, inclusive a área de coleta.
	for linha in [[15,83,84],[16,83,85],[17,83,83],[17,85,87],[17,92,94],
			[18,81,82],[18,86,87],[18,91,93],[18,102,104],[19,92,92],[19,103,105],
			[20,85,88],[20,91,94],[20,100,101],[21,90,93],[21,98,101],[22,91,94]]:
		for x in range(linha[1],linha[2]+1):
			terra.erase(Vector2i(x,linha[0]))
