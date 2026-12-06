extends SceneTree
## M18 P0: oclusão do protagonista. Lógica pura do esmaecimento e das fatias de construção (pé lido da própria arte). A varredura visual completa (herói ao redor
## de cada construção, imagem normal x elevada x sem herói) roda no motor real: -- --campaign --oclusao (CI, passo de capturas).
const Fade=preload("res://scripts/sim/oclusao_fade.gd")
const Pred=preload("res://scripts/sim/predio_geom.gd")
var fails: int=0

func check(ok: bool,msg: String) -> void:
	if not ok:
		fails+=1
		print("FALHA: ",msg)

func _initialize() -> void:
	var pes: Vector2=Vector2(100,200)
	var rect: Rect2=Rect2(80,150,60,80)              # desenho que cobre o corpo do herói (x 88..112, y 160..200)
	check(Fade.deve_esmaecer(pes,230.0,rect),"atrás (pé do elemento ao sul) e cobrindo: esmaece")
	check(not Fade.deve_esmaecer(pes,199.0,rect),"à frente (pé do elemento ao norte): nunca esmaece nem cobre")
	check(not Fade.deve_esmaecer(Vector2(300,200),230.0,rect),"longe lateralmente: não esmaece")
	check(not Fade.deve_esmaecer(Vector2(100,300),330.0,rect),"abaixo do desenho: não esmaece")
	# fatias da arte: o pé de cada coluna é a linha opaca mais baixa; colunas vazias não geram nó; o desenho não se desloca
	var img: Image=Image.create(12,10,false,Image.FORMAT_RGBA8)
	for x in range(3,12):
		for y in range(0,4+x):                         # losango aproximado: coluna x vai do topo até y=3+x
			if y<10:
				img.set_pixel(x,y,Color(1,0,0,1))
	var tex: ImageTexture=ImageTexture.create_from_image(img)
	var fs: Array=Pred.fatias(tex,Vector2(500,100),[],3)
	check(fs.size()==3,"colunas vazias não geram fatia (%d)" % fs.size())
	var ant: float=-1.0
	for sp in fs:
		check(sp.position.y>=ant,"pé não decresce ao longo da parede")
		ant=sp.position.y
		check(sp.position.y>=100.0+1.0 and sp.position.y<=110.0,"pé dentro da arte")
	var sp0: Sprite2D=fs[0]
	var tl: Vector2=sp0.position+sp0.offset
	var at: AtlasTexture=sp0.texture
	check(absf(tl.x-(500.0+at.region.position.x))<0.01 and absf(tl.y-100.0)<0.01,"canto da fatia coincide com a arte original")
	# M18 pente-fino (PF-03): fade de porta e oclusão não podem brigar pelo mesmo modulate.a. O fade de porta desce 1->0 enquanto a oclusão (herói não está atrás) pede alfa 1.
	var fn: Sprite2D=Sprite2D.new()
	fn.texture=ImageTexture.create_from_image(Image.create(60,80,false,Image.FORMAT_RGBA8))
	var tr: Array=[]
	for i in range(0,12):
		Fade.definir_fade_sala(fn,1.0-float(i)/11.0)
		Fade.atualizar(Vector2(900,900),[fn],1.0/60.0)
		tr.append(fn.modulate.a)
	var mono: bool=true
	for i in range(1,tr.size()):
		if tr[i]>tr[i-1]+0.0005:
			mono=false
	check(mono and tr[tr.size()-1]<0.01,"fade de porta desce a zero mesmo com a oclusão ativa no mesmo quadro (%.3f)" % tr[tr.size()-1])
	# produto: oclusão atrás (0,42) x fade de porta pela metade = 0,21
	var fp: Sprite2D=Sprite2D.new()
	fp.texture=fn.texture
	fp.global_position=Vector2(100,230)
	var pes2: Vector2=Vector2(100,200)
	for i in range(0,40):
		Fade.atualizar(pes2,[fp],1.0/30.0)
	Fade.definir_fade_sala(fp,0.5)
	Fade.atualizar(pes2,[fp],1.0/30.0)
	check(absf(fp.modulate.a-Fade.ALFA_ATRAS*0.5)<0.01,"alfa final = oclusão x fade de porta (%.3f)" % fp.modulate.a)
	# NEGATIVO: o esquema antigo (escrever direto no modulate e deixar a oclusão empurrar para 1) NÃO chega a zero: prova que o teste enxerga o defeito
	var fo: Sprite2D=Sprite2D.new()
	var naive: float=1.0
	for i in range(0,12):
		naive=1.0-float(i)/11.0
		fo.modulate.a=naive
		var c2: Color=fo.modulate
		c2.a=move_toward(c2.a,1.0,Fade.VELOCIDADE/60.0)
		fo.modulate=c2
	check(fo.modulate.a>0.05,"negativo: o esquema antigo ficaria preso acima de zero (%.3f), logo o teste detecta a briga" % fo.modulate.a)
	# esmaecimento suave e retorno
	var n: Sprite2D=Sprite2D.new()
	var it: ImageTexture=ImageTexture.create_from_image(Image.create(60,80,false,Image.FORMAT_RGBA8))
	n.texture=it
	n.centered=false
	n.position=Vector2(80,230)
	n.offset=Vector2(0,-80)
	root.add_child(n)
	var a0: float=n.modulate.a
	Fade.atualizar(pes,[n],0.05)
	check(n.modulate.a<a0 and n.modulate.a>Fade.ALFA_ATRAS,"esmaece gradualmente")
	for i in range(30):
		Fade.atualizar(pes,[n],0.05)
	check(absf(n.modulate.a-Fade.ALFA_ATRAS)<0.01,"estabiliza no alfa de trás")
	for i in range(60):
		Fade.atualizar(Vector2(100,400),[n],0.05)
	check(absf(n.modulate.a-1.0)<0.01,"volta a 100% quando o herói sai de trás")
	# PF-22: copa com escala 2x e offset. A caixa antiga (60x80, offset
	# sem transformar) não cobria o herói; a arte real cobre.
	var pai: Node2D=Node2D.new()
	root.add_child(pai)
	pai.position=Vector2(100,230)
	var copa: Sprite2D=Sprite2D.new()
	copa.texture=it
	copa.centered=false
	copa.offset=Vector2(-30,-80)
	copa.scale=Vector2(2,2)
	pai.add_child(copa)
	var real: Rect2=Fade.rect_do_sprite(copa)
	check(real.is_equal_approx(Rect2(40,70,120,160)),"retangulo mundial considera escala e offset da copa: %s" % str(real))
	var heroi_alto: Vector2=Vector2(100,125)
	var caixa_antiga: Rect2=Rect2(copa.global_position+copa.offset,copa.texture.get_size())
	check(not Fade.deve_esmaecer(heroi_alto,pai.position.y,caixa_antiga),"fixture negativa: caixa antiga nao detecta copa")
	check(Fade.deve_esmaecer(heroi_alto,pai.position.y,real),"copa real cobre heroi atras")
	for i in range(30):
		Fade.atualizar(heroi_alto,[pai],0.05)
	check(absf(pai.modulate.a-Fade.ALFA_ATRAS)<0.01,"copa transformada esmaece")
	# Região de atlas/frame deve usar o retângulo desenhado, não a textura inteira.
	copa.scale=Vector2.ONE
	copa.offset=Vector2.ZERO
	copa.region_enabled=true
	copa.region_rect=Rect2(0,0,20,30)
	check(Fade.rect_do_sprite(copa).is_equal_approx(Rect2(100,230,20,30)),"sprite com regiao usa tamanho desenhado")
	copa.region_enabled=false
	copa.scale=Vector2(-2,1)
	check(Fade.rect_do_sprite(copa).is_equal_approx(Rect2(-20,230,120,80)),"escala negativa conserva retangulo positivo")
	pai.free()
	# PF41: estas fixtures nunca entram na SceneTree; liberar explicitamente
	# evita que um ensaio aprovado termine com seis CanvasItems vazando.
	for slice in fs:
		slice.free()
	fn.free()
	fp.free()
	fo.free()
	print("M18_OCLUSAO_TESTS ",JSON.stringify({"falhas":fails}))
	if fails==0:
		print("M18_OCLUSAO_TESTS_OK")
	quit(0 if fails==0 else 1)
