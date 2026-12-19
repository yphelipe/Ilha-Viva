extends "vistas_m07.gd"
## Segunda-feira, dia 8 das quatro estações. Posição inicial do jogador
## fixada na calçada para a inspeção. A agenda e os pés de Teo são do jogo.
const ESPERA := Vector2i(60,13)
const PORTA := Vector2i(60,11)
const LAGOA := Vector2i(30,17)
const DT := 0.1

func avancar():
	s.avancar_minutos(s.minutos_por_segundo()*DT)
	s.tick_mundo(DT)

func registrar(nome:String,local:String):
	m._process(0.0)
	await process_frame
	while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
		await RenderingServer.frame_post_draw
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	m._process(0.0)
	await process_frame
	var ator:Dictionary=m.world._moradores.teo
	assert(ator.no.is_visible_in_tree() and ator.sp.texture!=null)
	assert(m.hud.visible and m.touch.visible and s.loc==local and s._pe_livre(s.pos))
	var centro:Vector2=m.world.camera.get_screen_center_position()
	if not centros.has(local): centros[local]=centro
	assert(centros[local]==centro and m.world.camera.zoom==Vector2.ONE)
	var fora:=local=="fazenda"
	var luz:Dictionary=m.world.varanda.pontos.casa_teo
	assert(luz.luz.is_visible_in_tree()==fora and luz.janela.is_visible_in_tree()==fora)
	if not fora: assert(m.world.fornada.candeia.is_visible_in_tree())
	assert(s.vizinhos.presente("teo")==fora and s.vizinhos.residente("teo").is_empty()==fora)
	var pe:Vector2=ator.no.get_global_transform_with_canvas().origin
	assert(Rect2(0,30,TELA.x,TELA.y-70).has_point(pe),str(pe))
	await gravar(nome)
	print("M07_TEO ",nome," dia=",s.day," minuto=",s.minute," rotina=",s.vizinhos.estado.teo.tipo_rotina," pe_tela=",pe," luz_externa=",fora," centro=",centro)

func observar(i:int):
	if i>0:
		s=Farm.new()
		m=Main.new()
	s.day=8+28*i
	s.minute=840
	s.clima=s.clima_do_dia(s.day)
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["masculino","feminino"])
	s.pos=Farm._centro(ESPERA)
	s.facing="cima"
	s.tool_idx=Farm.Defs.TOOLS.find("mao")
	m.save_path="user://teo_m07_%d_%d.json"%[OS.get_process_id(),i]
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	assert(s.estacao()==i and s.clima=="sol" and s._pe_livre(s.pos) and s.feira_evento().is_empty())
	while s.minute<1079:
		avancar()
	print("M07_TEO_LAGOA ",s.day," ",s.vizinhos.celula("teo")," ",s.vizinhos.estado.teo.tipo_rotina)
	assert(s.vizinhos.presente("teo") and s.vizinhos.celula("teo")==LAGOA)
	assert(s.vizinhos.estado.teo.tipo_rotina=="util")
	var viu:=false
	while s.vizinhos.presente("teo") and s.minute<1260:
		var pos:Vector2=s.vizinhos.estado.teo.pos
		avancar()
		assert(pos.distance_to(s.vizinhos.estado.teo.pos)<=s.vizinhos.VEL*DT+0.001)
		if not viu and s.vizinhos.celula("teo").distance_to(PORTA)<=1.0:
			assert(s.vizinhos.estado.teo.saindo)
			await registrar("porta_"+ESTACOES[i],"fazenda")
			viu=true
	assert(viu and not s.vizinhos.presente("teo") and s.vizinhos.celula("teo")==PORTA)
	assert(s.lay.sala_aberta("teo",s.minute))
	# Seguir o morador pela porta e aguardar a etapa das 21h na alcova.
	for passo in 40:
		if s.loc=="teo": break
		s.mover(Vector2.UP,DT)
		avancar()
	assert(s.loc=="teo" and s._pe_livre(s.pos),str([s.loc,s.celula()]))
	while s.minute<1290:
		avancar()
	var dentro:Dictionary=s.vizinhos.residente("teo")
	assert(dentro.id=="teo" and dentro.cell==Vector2i(12,6) and not dentro.andando,str(dentro))
	await registrar("alcova_"+ESTACOES[i],"teo")
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	m.queue_free()
	await process_frame
	await process_frame

func rodar():
	seed(707)
	assert(not pasta.is_empty() and DirAccess.make_dir_recursive_absolute(pasta)==OK)
	root.size=TELA
	for i in 4: await observar(i)
	assert(provas==8)
	# Dias 11 do outono e inverno: o tempo ruim chama a rotina de abrigo.
	for d in [67,95]:
		var teste:=Farm.new()
		teste.day=d
		teste.clima=Farm.clima_do_dia(d)
		teste.minute=840
		teste.tick_mundo(DT)
		assert(teste.clima in ["chuva","neve"] and teste.vizinhos.estado.teo.tipo_rotina=="abrigo")
		assert(not teste.vizinhos.presente("teo") and teste.vizinhos.residente("teo").id=="teo")
		print("M07_TEO_ABRIGO ",d," ",teste.clima)
	print("ANO_MORADOR_M07_OK ",s.avatar)
	quit()
