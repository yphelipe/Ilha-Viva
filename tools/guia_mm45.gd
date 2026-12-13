extends SceneTree
## Pontos de serviço no mapa completo e em foco. A rota escolhida leva
## aos pés de cada posto, sem pisar no canteiro ou acionar uma porta.
const Farm=preload("res://scripts/sim/farm_sim.gd")
const Menu=preload("res://scripts/ui/menu_jogo.gd")
const Guia=preload("res://scripts/sim/guia_mundo.gd")
const Perfil=preload("res://scripts/sim/perfis_carreira.gd")
const POSTOS:={"travessia":Vector2i(37,57),"viveiro":Vector2i(27,64),"entregas":Vector2i(33,64)}
var pasta:=OS.get_environment("GUIA_MM45_OUT")

func _init():
	call_deferred("rodar")

func foto(nome:String):
	if pasta!="" and DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK)

func toque(m:Control, ponto:Vector2, cancelar:=false):
	for inicio in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.pressed=inicio
		ev.position=ponto
		ev.canceled=cancelar and not inicio
		m._gui_input(ev)

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	for id in POSTOS:
		var modo:="historia" if id=="travessia" else "vida_livre"
		var s:=Farm.nova_carreira_configurada(Perfil.criar(modo,"classico",true))
		s.clima="chuva" if id=="entregas" else "sol"
		var menu:=Menu.new()
		root.add_child(menu)
		menu.abrir(s,ThemeDB.fallback_font,{})
		menu._ir("mapa")
		var mapa=menu.corpo.get_node("MapaIlha")
		await process_frame
		await process_frame
		var geral:float=mapa.escala
		var inicio:Vector2=mapa.origem
		var pe:Vector2i=POSTOS[id]+Vector2i.DOWN
		assert(mapa.alvos[id]==pe and mapa.grade==Vector2(128,72))
		var tela:=Rect2(Vector2.ZERO,mapa.size)
		assert(tela.has_point(mapa.tela(Vector2i.ZERO)) and tela.has_point(mapa.tela(Vector2i(127,71))))
		if id=="travessia":
			await foto("ilha_inteira")
		var ponto:Vector2=mapa.tela(pe)
		toque(mapa,ponto,true)
		assert(mapa.alvo.x<0)
		toque(mapa,ponto)
		assert(mapa.previa.destino==id and not mapa.selecionar.disabled and s.guia.destino=="")
		assert(Vector2i(mapa.caminho[-1])==pe and not s.lay.bloqueada(pe))
		for escala in [6,12,6,geral]:
			mapa.zoom(2.0 if escala>mapa.escala else 0.5)
			assert(mapa.escala==escala and tela.has_point(mapa.tela(pe)))
			if escala==6:
				await foto(id)
		assert(mapa.origem==inicio)
		mapa.selecionar.pressed.emit()
		assert(s.guia.destino==id and s.guia.distancias[pe]==0)
		var n:int=s.guia.distancias[s.celula()]
		for passo in n:
			var instrucao:String=s.guia.indicar(s,false)
			var vetor:Vector2i=Guia.RUMOS.find_key(instrucao.get_slice(" · ",1))
			var prox:Vector2i=s.celula()+vetor
			assert(s.guia.distancias[prox]==n-passo-1 and not s.lay.bloqueada(prox))
			s.pos=Farm._centro(prox)
		s.facing="cima"
		assert(s.alvo()==POSTOS[id] and s.guia.indicar(s)=="Chegou · Mão para cima")
		s.day+=1
		assert(s.guia.indicar(s).begins_with("Chegou") and s.guia.dia==s.day)
		print("GUIA_POSTO ",id," ",n," passos ",pe)
		await process_frame
	print("GUIA_MM45_OK")
	quit()
