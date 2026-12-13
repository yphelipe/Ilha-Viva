extends SceneTree
## Cenário dirigido na margem da feira, com a mesma câmera nas duas receitas.
## Em headless, verifica as transições da cena sem solicitar uma imagem à GPU.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
const S=F.Secador
const TAMANHO:=Vector2i(288,162)
var s:=F.new()
var w:=W.new()
var pasta:=OS.get_environment("VISTA50")
var capturar:=DisplayServer.get_name()!="headless"

const Menu=preload("res://scripts/ui/menu_jogo.gd")
const Redes=preload("res://scripts/sim/casa_redes.gd")
const GuiaSecador=preload("res://scripts/ui/guia_secador.gd")

func botao(menu:CanvasLayer,id:String) -> Button:
	var b:Button=menu.corpo.find_child(id,true,false)
	assert(b!=null and not b.disabled and b.is_visible_in_tree(),id)
	return b

func rota(menu:CanvasLayer,id:String) -> Button:
	# Os destinos agora sao paginados. Sempre procurar a rota pelo ID, sem
	# presumir a pagina inicial ou aceitar um botao ausente como sucesso.
	assert(menu.aba=="rotas")
	for i in range(20):
		var anterior:Button=menu.corpo.find_child("rotas_anterior",true,false)
		if anterior==null or anterior.disabled:
			break
		anterior.pressed.emit()
	for i in range(20):
		var b:Button=menu.corpo.find_child("rota_"+id,true,false)
		if b!=null:
			assert(not b.disabled and b.is_visible_in_tree(),"rota_"+id)
			return b
		var proxima:Button=menu.corpo.find_child("rotas_proxima",true,false)
		assert(proxima!=null and not proxima.disabled,"rota_"+id)
		if proxima==null or proxima.disabled:
			return null
		proxima.pressed.emit()
	assert(false,"Rota fora das paginas: "+id)
	return null

func painel(menu:CanvasLayer,nome:String):
	await process_frame
	await process_frame
	var ocupados:Array[Rect2]=[]
	for c in menu.corpo.get_children():
		if not (c is Button or c is Label or c is TextureRect) or not c.visible:
			continue
		var area:Rect2=c.get_rect()
		assert(Rect2(Vector2(0,-4),menu.corpo.size+Vector2(0,4)).encloses(area),str([c.name,"fora",area]))
		for outra in ocupados:
			assert(not area.intersects(outra),str([c.name,"sobreposição",area,outra]))
		ocupados.append(area)
		if c is TextureRect:
			assert(c.texture!=null)
	assert(menu.status.size.x<=menu.corpo.size.x)
	if capturar:
		await RenderingServer.frame_post_draw
		var imagem:=root.get_texture().get_image()
		assert(imagem.save_png(pasta.path_join(nome+".png"))==OK)

func guia(largura:int,via_ficha:bool):
	root.content_scale_size=Vector2i(largura,270)
	root.size=root.content_scale_size*2
	var sim:=F.new()
	var menu:=Menu.new()
	root.add_child(menu)
	menu.abrir(sim,ThemeDB.fallback_font,{})
	menu._ir("mapa")
	var mapa=menu.corpo.get_node("MapaIlha")
	var pe:=S.ESQ+Vector2i.UP
	assert(mapa.alvos.secador==pe and not sim.lay.bloqueada(pe))
	assert(mapa.alvos.casa_redes==Redes.ALVO+Vector2i.DOWN)
	mapa.apontar(mapa.tela(pe))
	assert(mapa.previa.destino=="secador" and not mapa.selecionar.disabled)
	assert(Vector2i(mapa.caminho[-1])==pe)
	botao(menu,"mapa_lista").pressed.emit()
	await painel(menu,"rotas_%d"%largura)
	var antes:=sim.para_dict().duplicate(true)
	rota(menu,"casa_redes").pressed.emit()
	assert(menu.aba=="redes" and sim.guia.destino=="")
	botao(menu,"redes_voltar").pressed.emit()
	assert(menu.aba=="rotas" and menu._origem_rotas=="mapa")
	botao(menu,"abrir_secador").pressed.emit()
	await painel(menu,"guia_%d"%largura)
	assert(menu.aba=="secador" and sim.guia.destino=="")
	var pista:Label=menu.corpo.find_child("pista_secador",true,false)
	assert(pista!=null and pista.text==GuiaSecador.pista(sim))
	botao(menu,"secador_voltar").pressed.emit()
	assert(menu.aba=="rotas" and menu._origem_rotas=="mapa")
	assert(sim.para_dict()==antes)
	rota(menu,"secador")
	if via_ficha:
		botao(menu,"abrir_secador").pressed.emit()
		botao(menu,"guia_secador").pressed.emit()
	else:
		rota(menu,"secador").pressed.emit()
	assert(sim.guia.destino=="secador" and sim.guia.distancias.has(sim.celula()))
	assert(sim.guia.distancias.has(pe) and sim.guia.distancias[pe]==0)
	sim.pos=F._centro(pe)
	assert(sim.guia.indicar(sim)=="Chegou · Mão para baixo")
	if not menu.is_queued_for_deletion():
		menu.queue_free()
	await process_frame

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
		assert(p.texture!=null)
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
			pasta=ProjectSettings.globalize_path("res://../qa_out/mm50/secador").simplify_path()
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
	await guia(480,true)
	await guia(585,false)
	print("VISTAS_SECADOR_MM50_OK")
	quit()
