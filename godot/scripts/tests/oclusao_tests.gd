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
	print("M18_OCLUSAO_TESTS ",JSON.stringify({"falhas":fails}))
	if fails==0:
		print("M18_OCLUSAO_TESTS_OK")
	quit(0 if fails==0 else 1)
