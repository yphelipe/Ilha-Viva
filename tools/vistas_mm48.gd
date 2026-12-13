extends SceneTree
## Cenário dirigido na margem da feira, com a mesma câmera nas duas receitas.
## Em headless, verifica as transições da cena sem solicitar uma imagem à GPU.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
const S=F.Secador
const TAMANHO:=Vector2i(288,162)
var s:=F.new()
var w:=W.new()
var pasta:=OS.get_environment("VISTA48")
var capturar:=DisplayServer.get_name()!="headless"

func _init():
	call_deferred("rodar")

func mirar(c:Vector2i):
	s.pos=F._centro(c+Vector2i.UP)
	s.facing="baixo"
	assert(s.alvo()==c and s._pe_livre(s.pos))

func agir(c:Vector2i,tipo:String):
	mirar(c)
	var ctx:=s.contexto()
	assert(ctx.ok and ctx.tipo=="secador_"+tipo,str(ctx))
	var resultado:=s.usar()
	assert(resultado.ok,str(resultado))

func verificar_margem():
	var v:=w.mares_view
	var quadro:=Rect2(Vector2(w.foco_camera)-Vector2(TAMANHO)/2,Vector2(TAMANHO))
	for c in [S.ESQ,S.DIR]:
		for j in 3:
			assert(s.lay.terreno(c+j*Vector2i.DOWN)=="w")
	for p:Sprite2D in v.secador.find_children("*","Sprite2D",true,false):
		var area:=p.global_transform*p.get_rect()
		assert(quadro.encloses(area) and area.position.y>=S.ESQ.y*16)
		if p.region_enabled:
			assert(Rect2(Vector2.ZERO,p.texture.get_size()).encloses(p.region_rect))
		for outro:Sprite2D in v.terraco.get_children():
			var fora:=outro.global_transform*outro.get_rect()
			assert(quadro.encloses(fora) and not fora.intersects(area))
			assert(s.lay.terreno(F.cell_of(fora.get_center()))=="w")

func vista(cena:String,fase:String,lote:=""):
	w.atualizar(0.25)
	w.redesenhar()
	await process_frame
	w.camera.force_update_scroll()
	var v:=w.mares_view
	assert(S.estado(s)==fase and S.receita(s)==lote)
	assert(v.secador.is_visible_in_tree())
	assert(v.tablado.is_visible_in_tree()==(fase!="inicio"))
	assert(v.cobertura.is_visible_in_tree()==(fase in ["livre","secando","pronto"]))
	assert(v.milho.is_visible_in_tree()==(lote=="milho" and fase=="secando"))
	assert(v.laranjas.is_visible_in_tree()==(lote=="laranja" and fase=="secando"))
	assert(v.racao.is_visible_in_tree()==(lote=="milho" and fase=="pronto"))
	assert(v.saca.is_visible_in_tree()==(lote=="laranja" and fase=="pronto"))
	assert(v.terraco.is_visible_in_tree()==(s.Mares.ciclos(s)>0))
	if not capturar:
		return
	for zoom in [1,2]:
		root.size=TAMANHO*zoom
		await process_frame
		w.atualizar(0.15)
		w.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==root.size)
		var erro:=im.save_png(pasta.path_join("%s_%dx.png"%[cena,zoom]))
		assert(erro==OK)

func rodar():
	if capturar:
		if pasta.is_empty():
			pasta=ProjectSettings.globalize_path("res://../qa_out/mm45/secador").simplify_path()
		var erro:=DirAccess.make_dir_recursive_absolute(pasta)
		assert(erro==OK)
	root.content_scale_size=TAMANHO
	s.day=15
	s.minute=710
	s.clima="sol"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.inv.merge({"madeira":4,"pedra":2,"milho":1,"laranja":1},true)
	mirar(S.ESQ)
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	w.foco_camera=Vector2(1144,1070)
	verificar_margem()
	await vista("inicio","inicio")
	agir(S.ESQ,"base")
	await vista("base","base")
	agir(S.DIR,"cobrir")
	await vista("livre","livre")
	s.prog.stats["mares_ciclos"]=1
	agir(S.ESQ,"milho")
	await vista("milho","secando","milho")
	s.minute=1290
	await vista("noite","secando","milho")
	s.day+=1
	s.minute=720
	await vista("racao","pronto","milho")
	agir(S.ESQ,"recolher")
	agir(S.DIR,"laranja")
	await vista("laranja","secando","laranja")
	s.day+=1
	await vista("adubo","pronto","laranja")
	agir(S.DIR,"recolher")
	await vista("depois","livre")
	assert(S.ciclos(s)==2 and w.mares_view.Art.faltando.is_empty())
	w.queue_free()
	await process_frame
	print("VISTAS_MM48_OK")
	quit()
