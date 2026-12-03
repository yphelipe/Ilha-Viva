extends RefCounted
## M18: quando o herói está ATRÁS de uma construção ou copa (pés mais ao norte que o pé do elemento) e o desenho cobre o corpo, o elemento esmaece
## (alfa 0,42) em vez de engolir o protagonista; nunca eleva o herói acima do mundo. Lógica pura (testável) + atualizador barato (só nós perto do herói).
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

## Atualiza o alfa dos candidatos perto do herói. cands: Array de Sprite2D (fatias de construção) e de Node2D com Sprite2D filho (árvores).
static func atualizar(pes: Vector2,cands: Array,delta: float) -> int:
	var ativos: int=0
	for n in cands:
		if not is_instance_valid(n):
			continue
		var sp: Sprite2D=n as Sprite2D
		var alvo: float=1.0
		if sp==null and n is Node2D and n.get_child_count()>0 and n.get_child(0) is Sprite2D:
			sp=n.get_child(0)
		if sp!=null and absf(n.global_position.x-pes.x)<260.0 and absf(n.global_position.y-pes.y)<260.0 and n.visible:
			if deve_esmaecer(pes,n.global_position.y,rect_do_sprite(sp)):
				alvo=ALFA_ATRAS
				ativos+=1
		# alfa da oclusão guardado à parte (meta occ_a); o alfa final = oclusão x fade de porta (meta room_fade), então os dois efeitos nunca brigam pela mesma propriedade
		var occ: float=float(n.get_meta("occ_a",1.0))
		if absf(occ-alvo)>0.004:
			occ=move_toward(occ,alvo,VELOCIDADE*delta)
			n.set_meta("occ_a",occ)
		compor(n)
	return ativos

## Aplica ao modulate.a de n o produto dos dois fatores independentes (oclusão x fade de porta).
static func compor(n: CanvasItem) -> void:
	var a: float=float(n.get_meta("occ_a",1.0))*float(n.get_meta("room_fade",1.0))
	if absf(n.modulate.a-a)>0.001:
		var c: Color=n.modulate
		c.a=a
		n.modulate=c

## Fade de porta (fachada/interior): define o fator e recompõe.
static func definir_fade_sala(n: CanvasItem,v: float) -> void:
	n.set_meta("room_fade",clampf(v,0.0,1.0))
	compor(n)
