extends SceneTree
## Auditoria de candidatas fora do projeto exportado. Nunca altera os PNGs.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
const M=preload("res://scripts/world/materiais_terreno.gd")
var s=F.new()
var w=W.new()
var saida:=OS.get_environment("MM33_OUT")+"/"
var raiz:=OS.get_environment("MM33_RAIZ")+"/"
var man: Dictionary

func _init():
	call_deferred("rodar")

func carregar(id: String) -> Image:
	var a: Dictionary=man["candidatos/"+id]
	assert(a.status=="candidato")
	return Image.load_from_file(raiz+a.file)

func salvar(id: String):
	w.foco_camera=s.pos
	w.atualizar(0.1)
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(saida+id+".png")==OK)

func terreno(fam: String,local: String):
	var xy: Array=s.lay.mundo.destinos[local]
	var c:=Vector2i(xy[0],xy[1])
	s.pos=F._centro(c)
	var pasta:="terrain/"+fam+"_mm33/"
	# Identificação visual das extremidades originais. No piloto da areia
	# o solo de interesse está em llll, grama em uuuu.
	var base:=M.paleta(carregar(pasta+"uuuu"))
	for cor in M.paleta(carregar(pasta+"llll")):
		assert(not base.has(cor))
	var tex:={}
	for k in M.CHAVES:
		tex[k]=ImageTexture.create_from_image(M.recortar(carregar(pasta+k),base))
	var mascara:=func(p: Vector2i)->bool:
		if not s.lay.dentro(p):
			return true
		if fam=="areia":
			return not (s.lay.terreno(p)=="g" and s.lay.regiao(p).id=="costa" and w._junto_agua(s.lay,p))
		return true
	var lote:=Node2D.new()
	w.terreno.add_child(lote)
	for j in range(c.y-10,c.y+11):
		for i in range(c.x-16,c.x+17):
			var k:=w._chave_tile({},i,j,mascara)
			if k=="uuuu":
				continue
			var sp:=Sprite2D.new()
			sp.texture=tex[k]
			sp.position=Vector2(i*16,j*16)
			lote.add_child(sp)
	await salvar("ensaio_"+fam)
	lote.queue_free()

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	man=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	root.add_child(w)
	w.iniciar(s)
	s.clima="sol"
	s.minute=720
	w.mostrar_local("fazenda")
	w.terreno.material.set_shader_parameter("reflexo",0.0)
	await terreno("areia","enseada")
	s.pos=F._centro(Vector2i(60,19))
	var tela:=CanvasLayer.new()
	root.add_child(tela)
	var painel:=preload("res://scripts/ui/estilo.gd").painel(tela,Vector2(85,159),Vector2(310,83))
	var x:=45
	for id in ["retrato_vola","pilao","ciperus","retrato_tovo"]:
		var sp:=Sprite2D.new()
		sp.texture=ImageTexture.create_from_image(carregar("mm33/"+id+"_mm33"))
		sp.position=Vector2(x,41)
		painel.add_child(sp)
		x+=73
	await salvar("irmãos")
	for id in s.lay.mundo.regioes.values():
		var par:=Image.create(1920,540,false,Image.FORMAT_RGB8)
		for i in 2:
			var im:=Image.load_from_file(saida+("antes/" if i==0 else "")+id.id+".png")
			im.convert(Image.FORMAT_RGB8)
			par.blit_rect(im,Rect2i(0,0,960,540),Vector2i(960*i,0))
		assert(par.save_png(saida+"par_"+id.id+".png")==OK)
	print("REVISAO_MM33_OK")
	quit()
