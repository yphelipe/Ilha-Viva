extends RefCounted
## M18: quando o herói está ATRÁS de uma construção ou copa (pés mais ao norte que o pé do elemento) e o desenho cobre o corpo, o elemento esmaece
## (alfa combinado no máximo 0,42 após convergência) em vez de engolir o
## protagonista; nunca eleva o herói acima do mundo.
## PF41: camadas sobrepostas compartilham a opacidade. Aplicar 0,42 a cada
## copa acumulava a ocultação (quatro camadas transmitiam apenas 0,58^4).
const ALFA_ATRAS=0.42
const VELOCIDADE=7.0           ## alfa por segundo (entrada e saída suaves)
const CORPO=Vector2(24.0,40.0) ## caixa do herói acima dos pés (px de mundo)

static func caixa_heroi(pes: Vector2) -> Rect2:
	return Rect2(pes.x-CORPO.x*0.5,pes.y-CORPO.y,CORPO.x,CORPO.y)

## sort_y: altura de ordenação do elemento; rect: retângulo desenhado em coordenadas de mundo.
static func deve_esmaecer(pes: Vector2,sort_y: float,rect: Rect2) -> bool:
	return sort_y>pes.y+0.5 and rect.intersects(caixa_heroi(pes))

static func rect_do_sprite(sp: Sprite2D) -> Rect2:
	if sp.texture==null:
		return Rect2()
	# get_rect() respeita região, quadros, centragem e offset em coordenadas locais.
	# Transformar os quatro cantos evita subestimar/deslocar a copa escalada,
	# inclusive sob um nó pai transformado ou com escala negativa.
	var r: Rect2=sp.get_rect()
	var xf: Transform2D=sp.global_transform
	var out: Rect2=Rect2(xf*r.position,Vector2.ZERO)
	out=out.expand(xf*Vector2(r.end.x,r.position.y))
	out=out.expand(xf*r.end)
	out=out.expand(xf*Vector2(r.position.x,r.end.y))
	return out

## Cada retângulo já está recortado à caixa do herói. Fatias lado a lado
## preservam o alfa original; só candidatos com área sobreposta o repartem.
## Se d camadas cobrem um pixel, cada uma tem pelo menos d vizinhas contando
## a própria. Logo o produto das transmissões é >= 1-ALFA_ATRAS mesmo com
## texturas opacas. Buracos no PNG e room_fade apenas aumentam a transmissão.
## A contagem conservadora por retângulos evita ler pixels de textura na CPU
## a cada frame e custa O(k²), onde k são apenas os oclusores junto ao herói.
static func alfas_sobrepostos(recortes: Array[Rect2]) -> PackedFloat64Array:
	var alfas: PackedFloat64Array=PackedFloat64Array()
	for i in range(recortes.size()):
		var camadas: int=1
		for j in range(recortes.size()):
			if i!=j and recortes[i].intersects(recortes[j]):
				camadas+=1
		alfas.append(1.0-pow(1.0-ALFA_ATRAS,1.0/float(camadas)))
	return alfas

## Atualiza o alfa dos candidatos perto do herói. cands: Array de Sprite2D (fatias de construção) e de Node2D com Sprite2D filho (árvores).
static func atualizar(pes: Vector2,cands: Array,delta: float) -> int:
	var ativos: Array=[]
	var recortes: Array[Rect2]=[]
	var indices: Dictionary={}
	var vistos: Dictionary={}
	var validos: Array=[]
	for n in cands:
		if not is_instance_valid(n) or not n is Node2D or vistos.has(n):
			continue
		vistos[n]=true
		validos.append(n)
		var sp: Sprite2D=n as Sprite2D
		if sp==null and n is Node2D and n.get_child_count()>0 and n.get_child(0) is Sprite2D:
			sp=n.get_child(0)
		if sp!=null and absf(n.global_position.x-pes.x)<260.0 and absf(n.global_position.y-pes.y)<260.0 and n.visible and sp.visible:
			var rect: Rect2=rect_do_sprite(sp)
			if deve_esmaecer(pes,n.global_position.y,rect):
				indices[n]=ativos.size()
				ativos.append(n)
				recortes.append(rect.intersection(caixa_heroi(pes)))
	var alfas: PackedFloat64Array=alfas_sobrepostos(recortes)
	for n in validos:
		var alvo: float=alfas[int(indices[n])] if indices.has(n) else 1.0
		# alfa da oclusão guardado à parte (meta occ_a); o alfa final = oclusão x fade de porta (meta room_fade), então os dois efeitos nunca brigam pela mesma propriedade
		var occ: float=float(n.get_meta("occ_a",1.0))
		if not is_equal_approx(occ,alvo):
			occ=move_toward(occ,alvo,VELOCIDADE*delta)
			n.set_meta("occ_a",occ)
		compor(n)
	return ativos.size()

## Aplica ao modulate.a de n o produto dos dois fatores independentes (oclusão x fade de porta).
static func compor(n: CanvasItem) -> void:
	var a: float=float(n.get_meta("occ_a",1.0))*float(n.get_meta("room_fade",1.0))
	if not is_equal_approx(n.modulate.a,a):
		var c: Color=n.modulate
		c.a=a
		n.modulate=c

## Fade de porta (fachada/interior): define o fator e recompõe.
static func definir_fade_sala(n: CanvasItem,v: float) -> void:
	n.set_meta("room_fade",clampf(v,0.0,1.0))
	compor(n)
