extends SceneTree
## Mapa e caderno da feira. Estados preparados para conferir o fluxo de tela.
const F=preload("res://scripts/sim/farm_sim.gd")
const UI=preload("res://scripts/ui/menu_jogo.gd")
const Roteiro=preload("res://scripts/ui/guia_mares.gd")
const M=preload("res://scripts/sim/feira_mares.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
const Mesa=preload("res://scripts/sim/mesa_mares.gd")
const DESTINOS:={"baixio":M.BAIXIO,"banca_mares":M.BANCA,"mesa_mares":M.MESA}
var pasta:=OS.get_environment("GUIA_MM47_OUT")
var s:=F.nova_carreira_configurada(P.criar("historia","classico",true))
var menu:=UI.new()

func _init():
	call_deferred("rodar")

func conferir(nome:String):
	await process_frame
	await process_frame
	var ocupados:Array[Rect2]=[]
	for c in menu.corpo.get_children():
		if not (c is Button or c is Label) or not c.visible:
			continue
		var area:Rect2=c.get_rect()
		assert(Rect2(Vector2(0,-4),menu.corpo.size+Vector2(0,4)).encloses(area), c.text+" fora")
		for outra in ocupados:
			assert(not area.intersects(outra),c.text+" sobreposição")
		ocupados.append(area)
	if pasta!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK)

## A lista passou a ser paginada na MM56. Percorrer os botoes reais
## garante que o destino ainda existe e pode ser escolhido pelo jogador.
func rota_visivel(id: String) -> Button:
	assert(menu.aba == "rotas")
	for i in range(20):
		var anterior: Button = menu.find_child("rotas_anterior",true,false) as Button
		if anterior == null or anterior.disabled:
			break
		anterior.pressed.emit()
	for i in range(20):
		var rota: Button = menu.find_child("rota_" + id,true,false) as Button
		if rota != null:
			return rota
		var proxima: Button = menu.find_child("rotas_proxima",true,false) as Button
		if proxima == null or proxima.disabled:
			break
		proxima.pressed.emit()
	return null

func cozinha():
	for id in ["truta","carpa","bagre"]:
		var j:=F.new()
		j.day=4
		j.prog.stats[M.ABERTURA]=1
		j.prog.stats[M.PESCA]=2
		j.prog.stats[j.Viveiro.ABERTURA]=2
		j.prog.stats[j.Viveiro.PLANTIO]=3
		j.inv[id]=1
		j.inv.ovo=1
		j.tool_idx=j.Defs.TOOLS.find("mao")
		assert(not Mesa.cozinhar(j).ok)
		j.pos=F._centro(M.MESA+Vector2i.DOWN)
		j.facing="cima"
		j.inv.caldo_peixe=2147483647
		var inicial:Dictionary=j.inv.duplicate()
		assert(Mesa.cozinhar(j).motivo=="limite_quantidade" and j.inv==inicial)
		j.inv.caldo_peixe=0
		var antes:int=j.xp.culinaria
		var ctx:Dictionary=j.contexto()
		assert(ctx.tipo=="mares_cozinhar" and j.usar().ok)
		assert(j.inv[id]==0 and j.inv.ovo==0 and j.inv.caldo_peixe==1 and j.xp.culinaria==antes+5)
		assert(not M.usar(j,ctx).ok and j.inv.caldo_peixe==1)
	print("PANELA_MM47_OK")

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("mapa")
	var mapa=menu.corpo.get_node("MapaIlha")
	for id in DESTINOS:
		var pe:Vector2i=DESTINOS[id]+Vector2i.DOWN
		assert(mapa.alvos[id]==pe and not s.lay.bloqueada(pe))
		mapa.apontar(mapa.tela(pe))
		assert(mapa.previa.destino==id and not mapa.selecionar.disabled)
		assert(Vector2i(mapa.caminho[-1])==pe and mapa.previa.distancias[s.celula()]==mapa.caminho.size()-1)
		mapa.zoom(2)
		assert(Rect2(Vector2.ZERO,mapa.size).has_point(mapa.tela(pe)))
		await conferir("mapa_"+id)
		mapa.zoom(0.5)
		print("ROTA_MARES ",id," ",mapa.caminho.size()-1)
	menu.find_child("mapa_lista",true,false).pressed.emit()
	await conferir("rotas")
	var pre_secador:Dictionary=s.para_dict().duplicate(true)
	menu.find_child("abrir_secador",true,false).pressed.emit()
	await conferir("guia_secador")
	assert(menu.find_child("pista_secador",true,false).text.contains("esquerda"))
	assert(s.para_dict()==pre_secador and s.guia.destino=="")
	menu.find_child("secador_voltar",true,false).pressed.emit()
	assert(menu.aba=="rotas" and menu._origem_rotas=="mapa")
	var secador: Button = rota_visivel("secador")
	assert(secador != null and not secador.disabled, "Rota do secador ausente ou desabilitada")
	print("GUIA_SECADOR_OK")
	for minuto in [360,719,720,1079,1080,1439,1440]:
		s.minute=minuto
		assert(Roteiro.mare(s).contains("alta")==M.alta(s))
	s.minute=690
	var st:Dictionary=s.prog.stats
	var v=s.Viveiro
	for fase in ["inicio","sem_vara","pesca","abrir","plantar","crescer","cozinha","escolha","espera","premio"]:
		match fase:
			"sem_vara": st[M.ABERTURA]=1
			"pesca":
				s.day=2
				s.minute=730
				st.vara_entregue=1
			"abrir": st[M.PESCA]=2
			"plantar": st[v.ABERTURA]=2
			"crescer": st[v.PLANTIO]=2
			"cozinha":
				s.day=3
				s.inv.ovo=1
				s.inv.truta=1
			"escolha":
				s.inv.ovo=0
				s.inv.truta=0
				s.inv.caldo_peixe=1
				st[M.CALDO]=3
			"espera":
				st[M.DECISAO]=3
				st[M.ESCOLHA]=2
				s.inv.caldo_peixe=0
			"premio": s.day=4
		var antes:Dictionary=s.para_dict().duplicate(true)
		menu.find_child("abrir_mares",true,false).pressed.emit()
		await conferir(fase)
		assert(menu.aba=="mares" and s.guia.destino=="" and antes==s.para_dict())
		for id in Roteiro.passo(s).slice(2):
			assert(menu.find_child("mares_"+id,true,false)!=null)
		if fase!="premio":
			menu.find_child("mares_voltar",true,false).pressed.emit()
	menu.find_child("mares_banca_mares",true,false).pressed.emit()
	assert(s.guia.destino=="banca_mares" and s.guia.distancias.has(s.celula()))
	await process_frame
	cozinha()
	print("GUIA_MM47_OK")
	quit()
