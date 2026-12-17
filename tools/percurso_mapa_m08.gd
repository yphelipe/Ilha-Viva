extends SceneTree
## O guia fornece o rumo, o trajeto é percorrido pelo analógico.
## M08_FILME grava a janela a cada dois passos de simulação para revisão.

const Jogo = preload("res://scripts/main.gd")
const Farm = preload("res://scripts/sim/farm_sim.gd")
var jogo := Jogo.new()
var s:Farm
var pasta:=OS.get_environment("COSTA_OUT")
var filmar:=OS.has_environment("M08_FILME")
var fotos:=0
var passos:=0
var curvas:=0
var total:=0
var mini:=0
var toque:=Vector2(52,214)

func _init():
	call_deferred("iniciar")

func dedo(p:Vector2,baixo:bool):
	var e:=InputEventScreenTouch.new()
	e.position=p
	e.pressed=baixo
	root.push_input(e,true)

func gravar(n:=1):
	await process_frame
	await RenderingServer.frame_post_draw
	if not filmar:return
	var img:=root.get_texture().get_image()
	var buffer:=img.save_png_to_buffer()
	for i in n:
		var f:=FileAccess.open(pasta.path_join("%05d.png"%fotos),FileAccess.WRITE)
		f.store_buffer(buffer)
		f.close()
		fotos+=1

func tocar(p:Vector2):
	dedo(p,true)
	dedo(p,false)
	await process_frame
	await process_frame

func prova(id:String):
	assert(s.loc=="fazenda" and not jogo.pausado)
	var antigo:=s.para_dict().duplicate(true)
	var ponto:=s.pos
	var rotavel:String=s.guia.destino
	var atalho:Vector2=jogo.touch.rect_mapa.get_center()
	if jogo.hud.minimapa!=null and jogo.hud.minimapa.visible:atalho=jogo.hud.minimapa.get_global_rect().get_center()
	await tocar(atalho)
	assert(jogo.pausado and jogo.get_child(-1).aba=="mapa")
	var painel:=jogo.get_child(-1)
	var mapa:Control=painel.corpo.get_node("MapaIlha")
	await create_timer(.3).timeout
	assert(s.celula()==mapa.jogador)
	await gravar(11)
	await tocar(mapa.global_position+mapa.tela(mapa.alvos[id]))
	await gravar(12)
	assert(mapa.previa.destino==id and s.guia.destino==rotavel)
	await tocar(mapa.aproximar.get_global_rect().get_center())
	await gravar(9)
	await tocar(mapa.selecionar.get_global_rect().get_center())
	assert(not jogo.pausado and s.guia.destino==id and s.pos==ponto and antigo==s.para_dict())
	jogo._process(0)
	await gravar(9)
	var fim:Vector2i=mapa_destino(id)
	var inicial:int=s.guia.distancias.get(s.celula(),-1)
	var antes:=s.celula()
	var alvo:=antes
	var anterior:=Vector2i.ZERO
	var lista:Array[Vector2i]=[antes]
	dedo(toque,true)
	for i in 1160:
		var c:=s.celula()
		var distancia:float=s.pos.distance_to(Farm._centro(alvo))
		if c==alvo and distancia<=2.3:
			if c==fim:break
			var c2:Vector2i=c
			var texto:String=s.guia.indicar(s)
			for d in s.guia.RUMOS:
				if (" · "+s.guia.RUMOS[d]+" · ") in texto:
					c2=c+d
					break
			assert(c2!=c,str([c,alvo,texto]))
			if anterior!=c2-c:
				curvas+=1
				anterior=c2-c
			alvo=c2
		var e:=InputEventScreenDrag.new()
		e.position=toque+s.pos.direction_to(Farm._centro(alvo))*44
		root.push_input(e,true)
		var pe:=s.pos
		jogo._process(1.0/30)
		passos+=1
		assert(s.pos.distance_to(pe)<4.0 and s.loc=="fazenda" and not jogo.pausado,str([s.pos,s.loc]))
		var agora:=s.celula()
		assert(s._pe_livre(s.pos))
		if jogo.hud.minimapa.visible:
			var carta=jogo.hud._carta
			assert(carta.celula==agora and carta.caminho[0]==carta._tela(agora))
			mini+=1
		if agora!=lista.back():
			lista.append(agora)
			total+=1
		if i%2==0 and filmar:await gravar()
		elif i%4==0:await process_frame
	dedo(toque,false)
	jogo._process(0)
	print("PERCURSO ",id," ",s.avatar," ",s.hora_texto()," ",antes," -> ",s.celula()," esperado=",fim," distancia=",inicial," feitas=",lista.size()-1," guia=",jogo.hud.lbl_guia.text)
	assert(s.celula()==fim and "Chegou" in jogo.hud.lbl_guia.text)
	await gravar(14)
	assert(lista.size()-1==inicial)

func mapa_destino(id:String)->Vector2i:
	var a:Array=s.lay.mundo.destinos[id]
	return Vector2i(a[0],a[1])

func iniciar():
	var pessoa:=OS.get_environment("ROTA_AVATAR")
	assert(pessoa in ["feminino","masculino"])
	if filmar:
		assert(not pasta.is_empty() and DirAccess.dir_exists_absolute(pasta))
	var modo:="vida_livre" if pessoa=="masculino" else "historia"
	root.size=Vector2i(1170,540)
	seed(808)
	s=Farm.nova_carreira_configurada(Farm.Perfis.criar(modo,"classico",true))
	s.avatar=pessoa
	jogo.save_path="user://volta_m08_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(jogo.save_path) and s.salvar(jogo.save_path))
	root.add_child(jogo)
	jogo.set_process(false)
	await process_frame
	assert(jogo._escolher_titulo(true))
	s=jogo.sim
	await create_timer(0.7).timeout
	jogo._process(0)
	var inventario:=s.inv.duplicate(true)
	var energia:=s.energy
	var ouro:=s.gold
	await gravar(9)
	await prova("mercearia")
	await prova("casa")
	assert(total==109 and passos==mini and mini>0)
	assert(inventario==s.inv and s.energy==energia and s.gold==ouro)
	print("VOLTA_OK ",modo," ",pessoa," celulas=",total," curvas=",curvas," passos=",passos," mini=",mini," fotos=",fotos)
	await preload("encerrar_m08.gd").liberar(jogo)
	quit()
