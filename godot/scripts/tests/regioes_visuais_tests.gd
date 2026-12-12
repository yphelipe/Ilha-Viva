extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const L = preload("res://scripts/world/luz_regional.gd")
const World = preload("res://scripts/world/world_view.gd")
var n: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	n+=1
	if not ok:
		falhas+=1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func capturar(w: Node, intensidade: float, arquivo: String) -> Image:
	w.definir_luz_regional(intensidade)
	w.atualizar(0.0)
	w.terreno.material.set_shader_parameter("reflexo",0.0)
	await process_frame
	await RenderingServer.frame_post_draw
	var im: Image = root.get_texture().get_image()
	if arquivo!="":
		check(im.save_png(arquivo)==OK,"captura "+arquivo)
	return im

func rodar() -> void:
	var s = F.new()
	var d: Variant = L.ler()
	var ids: Array = L.ids_de(s.lay)
	check(ids.size()==10 and L.validar(d,ids)=="","dez perfis do mapa real")
	if falhas>0:
		quit(1)
		return
	var mal: Dictionary = d.duplicate(true)
	mal.perfis.erase("vila")
	check(L.validar(mal,ids)!="","região faltante recusada")
	mal=d.duplicate(true)
	mal.perfis.vila.s=1.9
	check(L.validar(mal,ids)!="","saturação fora do limite recusada")
	mal=d.duplicate(true)
	mal.perfis.vila.acento=["vermelho"]
	check(L.validar(mal,ids)!="","referência cromática inválida")
	var antes: Dictionary = s.para_dict().duplicate(true)
	var campo: Image = L.campo(s.lay,d)
	check(campo.get_size()==Vector2i(s.lay.w,s.lay.h),"uma amostra por célula")
	check(campo.get_data()==L.campo(s.lay,d).get_data(),"determinístico")
	var valores := {}
	for y in range(campo.get_height()):
		for x in range(campo.get_width()):
			var c: Vector3 = L.decodificar(campo.get_pixel(x,y))
			valores[campo.get_pixel(x,y).to_rgba32()]=true
			check(c.x>=L.MINIMO.x-0.00001 and c.x<=L.MAXIMO.x+0.00001 and c.y>=L.MINIMO.y-0.00001 and c.y<=L.MAXIMO.y+0.00001 and c.z>=L.MINIMO.z-0.00001 and c.z<=L.MAXIMO.z+0.00001,"ajuste limitado")
			for off in [Vector2i.RIGHT,Vector2i.DOWN]:
				var q: Vector2i = Vector2i(x,y)+Vector2i(off)
				if q.x>=campo.get_width() or q.y>=campo.get_height():
					continue
				var viz: Vector3 = L.decodificar(campo.get_pixelv(q))
				var delta: Vector3 = (viz-c).abs()
				check(delta.x<=0.009 and delta.y<=0.027 and delta.z<=0.023,"sem salto entre regiões")
	check(valores.size()>10,"transições intermediárias, não dez blocos de cor")
	check(s.para_dict()==antes,"campo não altera save")
	for p in [Vector2i(8,7),Vector2i(20,8)]:
		var a: Vector3 = L.decodificar(campo.get_pixelv(p))
		var b: Vector3 = Vector3(d.perfis.fazenda.h,d.perfis.fazenda.s,d.perfis.fazenda.v)
		check(a.distance_to(b)<0.003,"interior do perfil da fazenda")
	if DisplayServer.get_name()!="headless":
		root.content_scale_size=Vector2i(480,270)
		root.size=Vector2i(960,540)
		var w := World.new()
		root.add_child(w)
		w.iniciar(s)
		check(w.materiais_regionais.size()==3,"material por função")
		var saida: String = OS.get_environment("REGIOES_VISUAIS_OUT")
		var casos := [
			["fazenda","casa",1],["vila","praca",1],["mata","clareira",29],
			["vale","pomar",29],["costa","enseada",29],["outono","pomar",57],
			["inverno","casa",85]]
		for caso in casos:
			s.day=int(caso[2])
			s.minute=720
			s.clima="sol"
			s.loc="fazenda"
			var xy: Array = s.lay.mundo.destinos[caso[1]]
			s.pos=F._centro(Vector2i(xy[0],xy[1]))
			w.foco_camera=s.pos
			w.mostrar_local(s.loc)
			var save_antes: Dictionary = s.para_dict().duplicate(true)
			var caminho: String = saida+"/"+String(caso[0]) if saida!="" else ""
			var a: Image = await capturar(w,0.0,caminho+"_antes.png" if caminho!="" else "")
			var b: Image = await capturar(w,1.0,caminho+"_depois.png" if caminho!="" else "")
			check(a.get_size()==b.get_size(),"câmera fixa "+String(caso[0]))
			check(s.para_dict()==save_antes,"iluminação não altera gameplay")
			var diferentes: int = 0
			var total: int = 0
			for y in range(0,a.get_height(),8):
				for x in range(0,a.get_width(),8):
					var c1: Color = a.get_pixel(x,y)
					var c2: Color = b.get_pixel(x,y)
					if absf(c1.r-c2.r)+absf(c1.g-c2.g)+absf(c1.b-c2.b)>0.03:
						diferentes+=1
					total+=1
			if s.estacao()<2:
				check(diferentes>total*0.01,"perfil visível em "+String(caso[0]))
			print("REGIAO_VISUAL ",caso[0]," amostras=",total," diferentes=",diferentes)
		w.queue_free()
		await process_frame
	print("REGIOES_VISUAIS checks=",n," falhas=",falhas)
	if falhas==0:
		print("REGIOES_VISUAIS_OK")
	quit(int(falhas>0))
