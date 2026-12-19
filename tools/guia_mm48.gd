extends SceneTree
## Ensaios do mapa e da ficha. O percurso a pé está em rota_mm48.
const F=preload("res://scripts/sim/farm_sim.gd")
const UI=preload("res://scripts/ui/menu_jogo.gd")
const R=preload("res://scripts/sim/casa_redes.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
const POSTOS:={"obra":R.ALVO,"venda":R.VENDA,"secagem":R.SECAGEM,"banca":R.BANCA,"coleta":R.COLETA}
var pasta:=OS.get_environment("GUIA_MM48_OUT")
var s:=F.nova_carreira_configurada(P.criar("historia","classico",true))
var menu:CanvasLayer

func _init():
	call_deferred("rodar")

func abrir(aba:String):
	menu=UI.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir(aba)

## O menu passa a paginar as rotas quando o mundo cresce.
## Nunca assumir que um botao fora da pagina esta desabilitado ou ausente.
func localizar_rota(id: String) -> Button:
	assert(menu.aba == "rotas", "Rota consultada fora da lista")
	# Voltar para a primeira pagina sem alterar o guia nem a simulacao.
	for i in range(20):
		var anterior: Button = menu.find_child("rotas_anterior",true,false) as Button
		if anterior == null or anterior.disabled:
			break
		anterior.pressed.emit()
	# Avancar usando os botoes reais do menu (inclusive na largura 585).
	for i in range(20):
		var alvo: Button = menu.find_child(id,true,false) as Button
		if alvo != null:
			return alvo
		var proxima: Button = menu.find_child("rotas_proxima",true,false) as Button
		if proxima == null or proxima.disabled:
			break
		proxima.pressed.emit()
	return null

func tocar(id:String,cancelar:=false):
	var b:Button=localizar_rota(id) if id.begins_with("rota_") else menu.corpo.find_child(id,true,false) as Button
	if b == null or b.disabled:
		push_error("Botao nao acessivel na UI real: " + id)
		quit(1)
		return
	var e:=InputEventScreenTouch.new()
	e.position=b.size/2
	e.pressed=true
	e.canceled=cancelar
	b.gui_input.emit(e)

func conferir(nome:String):
	await process_frame
	await process_frame
	var ocupados:Array[Rect2]=[]
	for c in menu.corpo.get_children():
		if not (c is Button or c is Label) or not c.visible:
			continue
		var area:Rect2=c.get_rect()
		assert(Rect2(Vector2(0,-4),menu.corpo.size+Vector2(0,4)).encloses(area),c.text+" fora")
		for outra in ocupados:
			assert(not area.intersects(outra),c.text+" sobreposição")
		ocupados.append(area)
	assert(menu.status.size.x<=menu.corpo.size.x)
	if pasta!="" and nome!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK)

func usar(alvo:Vector2i,tipo:String):
	s.pos=F._centro(alvo+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=s.Defs.TOOLS.find("mao")
	assert(s.contexto().tipo=="redes_"+tipo and s.usar().ok,tipo)

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	s.inv.madeira=4
	s.inv.pedra=2
	s.inv.carpa=2
	abrir("mapa")
	var mapa=menu.corpo.get_node("MapaIlha")
	var pe:=R.ALVO+Vector2i.DOWN
	assert(mapa.alvos.casa_redes==pe and not s.lay.bloqueada(pe))
	mapa.apontar(mapa.tela(pe))
	mapa.zoom(2)
	for x in range(85,91):
		for y in range(60,63):
			var c:=Vector2i(x,y)
			assert(s.lay.bloqueada(c))
			mapa.apontar(mapa.tela(c))
			assert(mapa.previa.destino=="casa_redes" and not mapa.selecionar.disabled)
			assert(Vector2i(mapa.caminho[-1])==pe)
	print("REDES_MAPA ",mapa.caminho.size()-1," passos")
	await conferir("mapa")
	var vista:Vector2=mapa.origem
	var escala:float=mapa.escala
	tocar("mapa_lista")
	await conferir("rotas")
	tocar("rota_casa_redes",true)
	assert(menu.aba=="rotas")
	for etapa in ["terreno","obra","aberta","secando","pronto","ampliando","ampliada","feira"]:
		match etapa:
			"obra": usar(R.ALVO,"construir")
			"aberta": s.day+=1
			"secando": usar(R.SECAGEM,"secar")
			"pronto": s.day+=1
			"ampliando":
				usar(R.BANCA,"entregar")
				usar(R.ALVO,"ampliar")
			"ampliada":
				s.day+=1
				usar(R.SECAGEM,"secar")
				s.day+=1
				usar(R.SECAGEM,"entregar")
				assert(R.sobras(s)==1)
			"feira": s.prog.stats[s.Mares.ABERTURA]=s.day
		var antes:Dictionary=s.para_dict().duplicate(true)
		tocar("rota_casa_redes")
		await conferir(etapa)
		assert(menu.aba=="redes" and s.guia.destino=="" and s.para_dict()==antes)
		tocar("redes_voltar")
		assert(menu.aba=="rotas")
	# O botão de voltar é retirado da árvore depois do despacho do toque.
	# Limitar a espera à mesma janela de renderização usada nas outras telas.
	var salvo:Dictionary=s.para_dict().duplicate(true)
	tocar("voltar_rotas")
	await conferir("volta_mapa")
	assert(menu.aba=="mapa")
	var volta:Control=menu.corpo.get_node("MapaIlha")
	assert(volta.escala==escala and volta.origem==vista and volta.alvo==pe)
	assert(volta.previa.destino=="casa_redes" and not volta.selecionar.disabled)
	assert(Vector2i(volta.caminho[-1])==pe and s.guia.destino=="" and s.para_dict()==salvo)
	menu.queue_free()
	await process_frame
	s.inv.madeira=999
	s.inv.pedra=999
	root.content_scale_size=Vector2i(585,270)
	root.size=Vector2i(1170,540)
	for id in POSTOS:
		abrir("rotas")
		tocar("rota_casa_redes")
		await conferir("larga" if id=="venda" else "")
		var antes:Dictionary=s.para_dict().duplicate(true)
		tocar("redes_"+id)
		assert(s.para_dict()==antes and s.guia.marca==POSTOS[id]+Vector2i.DOWN)
		assert(s.guia.distancias.has(s.celula()) and s.guia.distancias[s.guia.marca]==0)
		s.pos=F._centro(s.guia.marca)
		assert(s._pe_livre(s.pos) and s.alvo()==POSTOS[id] and s.guia.indicar(s)=="Chegou · Mão para cima")
		await process_frame
	print("GUIA_MM48_OK")
	quit()
