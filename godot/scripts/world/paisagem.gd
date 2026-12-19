extends RefCounted
## Informação de luz por célula para o shader. Nenhum pixel de sprite é gerado.
## R = profundidade, G = sombra da copa, B = influência da mata úmida, A = bacia congelável.
const COPAS := ["arvore","pomar","pinheiro","baoba","mangueira","tamarindo","acacia",
	"ravenala","coqueiro","jacaranda","palmeira_rafia","bananeira","flamboyant",
	"bambu","pandano","frangipani"]
const SAZONAIS := ["arvore","arbusto","jacaranda","acacia","flamboyant","pomar","tamarindo","baoba","mangueira"]
const FORRACAO := ["girassol","capim_alto","samambaia"]
var setores := {}
var atenuadas := {}

static func luz(l: Object) -> Image:
	var dados := Image.create(l.w,l.h,false,Image.FORMAT_RGBA8)
	# Campo contínuo de umidade no solo e opacidade de geada sobre a água.
	# Amostrado só ao montar a paisagem, sem ruído por quadro.
	var clima := FastNoiseLite.new()
	clima.seed = 3131
	clima.frequency = 0.105
	clima.fractal_octaves = 3
	var fila: Array[Vector2i] = []
	var dist := {}
	for y in l.h:
		for x in l.w:
			var c := Vector2i(x,y)
			if l.terreno(c) != "w":
				fila.append(c)
				dist[c] = 0
				var mata := 1.0 if l.regiao(c).get("id") in ["riacho","nascente","vale_sul"] else 0.0
				dados.set_pixelv(c,Color(0,0,mata))
	var i := 0
	while i < fila.size():
		var c := fila[i]
		i += 1
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var v: Vector2i = c+d
			if not l.dentro(v) or dist.has(v):
				continue
			dist[v] = dist[c]+1
			fila.append(v)
			dados.set_pixelv(v,Color(minf(1.0,dist[v]/6.0),0,0))
	for o in l.objects:
		if not o.tipo in COPAS or o.has("cond"):
			continue
		var pe := Vector2i(o.x,o.y)
		var raio := 2.8 if o.tipo in ["baoba","tamarindo","mangueira"] else 2.1
		for y in range(-2,3):
			for x in range(-2,4):
				var p := pe+Vector2i(x,y)
				if l.dentro(p):
					var valor := dados.get_pixelv(p)
					var peso := maxf(0.0,1.0-Vector2(x-0.65,(y+0.15)*1.18).length()/raio)
					valor.g = minf(1,valor.g+peso)
					dados.set_pixelv(p,valor)
	# Incluir a franja do Wang na terra, sem contaminar água corrente.
	for y in l.h:
		for x in l.w:
			var c := Vector2i(x,y)
			var valor := dados.get_pixelv(c)
			var variacao := clampf(0.5+clima.get_noise_2d(x,y),0.0,1.0)
			if l.terreno(c)=="w":
				valor.b = variacao
			else:
				valor.b = valor.b*0.66 + 0.34*variacao
			valor.a = 1.0 if l.congela(c) else 0.0
			if l.terreno(c) != "w":
				for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
					if l.congela(c+d):
						valor.a = 1.0
						break
			dados.set_pixelv(c,valor)
	return dados

## Girassóis e capim na campina podem ocupar toda a silhueta de uma
## zebu. Acionar a mesma atenuação das copas, só nas áreas de manejo.
static func folhagem_manejo(o: Dictionary) -> bool:
	if o.tipo not in FORRACAO:
		return false
	var c := Vector2i(o.x,o.y)
	return preload("res://scripts/sim/rebanho.gd").REGIAO.has_point(c) or Rect2i(18,8,5,5).has_point(c)

## Só consultar copas no setor dos pés. A sombra de contato fica no chão.
func registrar(sp: Sprite2D, base: float) -> void:
	var caixa := Rect2(sp.position+Vector2(0,base),sp.texture.get_size())
	var inicio := Vector2i(caixa.position/64.0)
	var fim := Vector2i((caixa.end+Vector2(0,32))/64.0)
	for y in range(inicio.y,fim.y+1):
		for x in range(inicio.x-1,fim.x+2):
			var k := Vector2i(x,y)
			if not setores.has(k):
				setores[k] = []
			setores[k].append([sp,caixa])

func atualizar(pe: Vector2, fora: bool, dt: float, zebus: Array = [], aves: Array = []) -> void:
	var atuais := {}
	if fora:
		var corpo := Rect2(pe-Vector2(6,26),Vector2(12,17))
		for par in setores.get(Vector2i(pe/64.0),[]):
			var caixa: Rect2 = par[1]
			var sp:Sprite2D=par[0]
			var citrica:bool=sp.get_meta("tipo","")=="pomar"
			if citrica:
				# O apoio continua no mesmo setor. Consultar o enquadramento
				# real da textura atual, inclusive após uma troca de copa.
				caixa=Rect2(sp.global_position,sp.texture.get_size())
			if pe.y < caixa.end.y and caixa.intersects(corpo) and sp.is_visible_in_tree():
				# Entre duas cítricas, o chapéu pode tocar só a margem
				# transparente. Usar a folha projetada, com o pé de referência.
				if citrica and not _cobre(sp,corpo):
					continue
				atuais[par[0]] = true
				atenuadas[par[0]] = true
		# Ceder só sobre o animal de manejo próximo. Nem o gado silvestre
		# nem as aves nos poleiros precisam abrir as copas do pasto.
		for z in zebus:
			if z.ativo and pe.distance_squared_to(z.pos) <= 64.0 * 64.0:
				_proteger_animal(atuais, z.pos.round(), false)
		for ave in aves:
			if not ave.abrigada and pe.distance_squared_to(ave.pos) <= 64.0 * 64.0:
				_proteger_animal(atuais, ave.pos.round(), true)
	for sp in atenuadas.keys():
		var alvo := 1.0
		if atuais.has(sp):
			alvo = 0.15 if sp.get_meta("especie_visual","") in FORRACAO else 0.32
		sp.self_modulate.a = move_toward(sp.self_modulate.a,alvo,dt*6.0)
		if sp.self_modulate.a >= 1.0:
			atenuadas.erase(sp)

func _proteger_animal(atuais: Dictionary, pe: Vector2, ave: bool) -> void:
	var corpo := Rect2(pe - Vector2(4,9),Vector2(8,8)) if ave else Rect2(pe - Vector2(12,22),Vector2(24,25))
	for par in setores.get(Vector2i(pe/64.0), []):
		var sp: Sprite2D = par[0]
		var caixa: Rect2 = par[1]
		if atuais.has(sp) or pe.y >= caixa.end.y or not caixa.intersects(corpo) or not sp.is_visible_in_tree():
			continue
		if _cobre(sp, corpo, ave):
			atuais[sp] = true
			atenuadas[sp] = true

func _cobre(sp:Sprite2D,corpo:Rect2,ave:=false) -> bool:
	var origem:=corpo.position-sp.global_position
	# Incluir os cascos das zebus, sem aumentar o teste do chapéu nem o das aves.
	var xs := [0,2,5,7] if ave else [0,4,8,11]
	var ys := [0,2,5,7] if ave else [0,5,10,16]
	if corpo.size.x>12:
		xs.append_array([15,19,23])
		ys.append_array([20,24])
	for y in ys:
		for x in xs:
			var p:=origem+Vector2(x,y)
			if sp.get_rect().has_point(p) and sp.is_pixel_opaque(p):
				return true
	return false
