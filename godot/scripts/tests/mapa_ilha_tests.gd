extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const UI=preload("res://scripts/ui/menu_jogo.gd")
const G=preload("res://scripts/sim/guia_mundo.gd")
var s=F.new()
var menu:=UI.new()
var erros:=0
var testes:=0
var pasta:=OS.get_environment("MAPA_OUT")

func _init():
	call_deferred("rodar")

func conferir(v:bool,t:String):
	testes+=1
	if not v:
		erros+=1
		push_error(t)

func foto(id:String):
	if pasta!="" and DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
		conferir(root.get_texture().get_image().save_png(pasta.path_join(id+".png"))==OK,id)

func toque(m:Control, ponto:Vector2) -> void:
	for iniciar in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.position=ponto
		ev.pressed=iniciar
		ev.index=0
		m._gui_input(ev)

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu.find_child("aba_mapa",true,false).pressed.emit()
	var m:=menu.corpo.get_node("MapaIlha")
	await create_timer(0.25).timeout
	conferir(m.alvos.size()==21,"Todos os destinos presentes")
	conferir(m.jogador==s.celula() and m.base!=null,"posição real")
	var espacos: Array[Rect2]=[]
	for aba in UI.ABAS:
		var b:Button=menu.find_child("aba_"+aba[0],true,false)
		for r in espacos:
			conferir(not b.get_global_rect().intersects(r),"abas sobrepostas "+aba[0])
		espacos.append(b.get_global_rect())
	await foto("ilha")
	var de:Vector2=s.pos
	for id in m.alvos:
		toque(m,m.tela(m.alvos[id]))
		conferir(m.previa.destino==id and not m.selecionar.disabled,"alvo "+id)
		conferir(m.caminho.size()==m.previa.distancias.get(s.celula(),-1)+1,"distância "+id)
		for i in range(1,m.caminho.size()):
			var c:=Vector2i(m.caminho[i])
			conferir(not s.lay.bloqueada(c) and m.caminho[i-1].distance_to(m.caminho[i])==1.0,"trajeto "+id)
	conferir(s.pos==de and s.guia.destino=="","prévia sem deslocar ou mudar guia")
	toque(m,m.tela(m.alvos.mercearia))
	await foto("rota")
	m.aproximar.pressed.emit()
	conferir(m.escala==6 and Rect2(Vector2.ZERO,m.size).has_point(m.tela(m.alvos.mercearia)),"zoom no destino")
	await foto("detalhe")
	m.centrar()
	conferir(Rect2(Vector2.ZERO,m.size).has_point(m.tela(s.celula())),"localizar jogador")
	m.zoom(0.5)
	m.escolher(Vector2i(-1,-1))
	conferir(m.selecionar.disabled,"fora da ilha")
	m.escolher(Vector2i(7,8))
	conferir(not m.selecionar.disabled and m.previa.destino==G.MARCA,"marca livre")
	m.selecionar.pressed.emit()
	conferir(s.guia.destino==G.MARCA and s.pos==de,"guia da marca")
	s.day+=1
	conferir(s.guia.indicar(s,false)!="" and s.guia.marca==Vector2i(7,8),"recalcula de manhã")
	s.loc="casa"
	menu=UI.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("mapa")
	m=menu.corpo.get_node("MapaIlha")
	conferir(m.jogador==s.lay.portal_sala("casa").retorno,"posição externa da casa")
	m.parar()
	conferir(s.guia.destino=="" and m.caminho.is_empty(),"cancelar")
	menu._ir("rotas")
	menu.find_child("rota_oficina",true,false).pressed.emit()
	conferir(s.guia.destino=="oficina","lista de rotas preservada")
	await process_frame
	print("MAPA_ILHA checks=",testes," falhas=",erros)
	if erros==0:
		print("MAPA_ILHA_OK")
	quit(1 if erros>0 else 0)
