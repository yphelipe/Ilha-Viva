extends "partida_mm40.gd"
## Dois dias com o HUD ativo. Todos os deslocamentos usam as regras do jogo.
## Iniciar com ROTA_AVATAR=feminino ou masculino e COSTA_OUT opcional.
const RANCHO:=Vector2i(37,51)
const POMAR:=Vector2i(24,53)
const PASSAGEM:=Vector2i(37,58)
const PLANTIO:=Vector2i(27,65)
const BANCA:=Vector2i(33,65)
const ATALHO:=Vector2i(24,58)
const CASA:=Vector2i(7,9)
const GUIA=preload("res://scripts/sim/guia_mundo.gd")
var saida:=OS.get_environment("COSTA_OUT")
var toques:=0
var arquivo:String

func foto(nome:String) -> void:
	if saida=="":
		return
	assert(m.hud.visible and m.touch.visible)
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.save_png(saida.path_join("%s_%s_%s.png"%[s.avatar,s.clima,nome]))==OK)

func acao() -> void:
	m.touch._layout()
	for pressionado in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=m.touch.rect_a.get_center()
		e.pressed=pressionado
		m.touch._input(e)

func conferir_save() -> void:
	assert(m._salvar_sessao())
	var copia:=F.new()
	assert(copia.carregar(arquivo)=="")
	assert(copia.day==s.day and copia.celula()==s.celula() and copia.avatar==s.avatar)
	assert(copia.inv==s.inv and copia.prog.stats==s.prog.stats and copia.loc==s.loc)

func passo() -> void:
	var pe:Vector2=s.pos
	m._process(0.10)
	assert(s.loc=="fazenda" and s._pe_livre(s.pos) and pe.distance_to(s.pos)<=7.001)
	assert(not m.pausado and m.hud.visible)

func trecho(fim:Vector2i,travessia:="") -> void:
	# O toque no chão é local. Dividir os percursos longos em segmentos
	# curtos do guia e tocar na tela na hora de atravessar as pontes.
	var guia:=GUIA.new()
	guia.marcar(s,fim)
	assert(guia.distancias.has(s.celula()),str(fim))
	var gravou:=false
	for tentativa in 30:
		if s.celula()==fim:
			break
		var alvo:Vector2i=s.celula()
		for i in 12:
			if alvo==fim:
				break
			for d:Vector2i in GUIA.RUMOS:
				if guia.distancias.get(alvo+d,-1)==guia.distancias[alvo]-1:
					alvo+=d
					break
		if travessia!="":
			m.world.camera.force_update_scroll()
			var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(alvo*16)+Vector2(8,8))
			if int(m.touch.seletor_slot.call(p))>=0:
				# Na tela alongada a barra cobre a outra margem. O
				# toque seleciona ferramenta sem dar um passo na ponte.
				var pe:Vector2=s.pos
				var ferramenta:int=s.tool_idx
				for apertado in [true,false]:
					var evento:=InputEventScreenTouch.new()
					evento.position=p
					evento.pressed=apertado
					m.touch._input(evento)
				passo()
				assert(s.pos==pe and m.trajeto.pontos.is_empty())
				m._selecionar_ferramenta(ferramenta)
				print("BARRA_OK ",p)
				m.touch.vetor=Vector2.DOWN
				for i in 8:
					passo()
				m.touch.vetor=Vector2.ZERO
				passo()
				m.world.camera.force_update_scroll()
				p=m.world.get_global_transform_with_canvas()*(Vector2(alvo*16)+Vector2(8,8))
			assert(root.get_visible_rect().has_point(p) and int(m.touch.seletor_slot.call(p))<0)
			for pressionado in [true,false]:
				var e:=InputEventScreenTouch.new()
				e.position=p
				e.pressed=pressionado
				m.touch._input(e)
			assert(not m.trajeto.pontos.is_empty(),str([p,alvo,s.celula()]))
			toques+=1
		else:
			m.trajeto.planejar(s,alvo)
		for i in 140:
			if m.trajeto.pontos.is_empty():
				break
			passo()
			if travessia!="" and not gravou and s.celula().y==55:
				assert(m._se_moveu and s.celula().x==fim.x)
				gravou=true
				await foto(travessia)
		passo()
	print("COSTA_TRECHO ",s.celula()," alvo=",fim," ",s.clima)
	assert(s.celula()==fim and (travessia=="" or gravou))

func dormir() -> void:
	await trecho(CASA)
	m.touch.vetor=Vector2.UP
	for i in 40:
		await quadros(1)
		if s.loc=="casa" and s.pos.y<=105.5:
			break
	assert(s.loc=="casa")
	m.touch.vetor=Vector2.LEFT
	for i in 30:
		if s.pos.x<=88.5:
			break
		await quadros(1)
	m.touch.vetor=Vector2.UP
	await quadros(1)
	m.touch.vetor=Vector2.ZERO
	await quadros(5)
	assert(s.contexto().tipo=="dormir")
	var dia:int=s.day
	acao()
	await quadros(5)
	var copia:=F.new()
	assert(copia.carregar(arquivo)=="" and copia.day==dia+1 and copia.loc=="casa")
	assert(copia.avatar==s.avatar and copia.inv==s.inv and copia.prog.stats==s.prog.stats)
	assert(s.carregar(arquivo)=="" and s.day==dia+1)
	m.world.redesenhar()
	print("COSTA_SONO ",s.avatar," dia=",s.day)

func sair() -> void:
	m.touch.vetor=Vector2.RIGHT
	for i in 30:
		if s.pos.x>=135.0:
			break
		await quadros(1)
	m.touch.vetor=Vector2.DOWN
	for i in 35:
		await quadros(1)
		if s.loc=="fazenda":
			break
	m.touch.vetor=Vector2.ZERO
	await quadros(4)
	assert(s.loc=="fazenda")

func atender(tipo:String) -> void:
	s.facing="cima"
	await quadros(3)
	assert(s.contexto().tipo==tipo and s.contexto().ok,str([tipo,s.contexto()]))
	if s.avatar=="masculino":
		m.world.camera.force_update_scroll()
		var centro:=Vector2(s.alvo()*16)+Vector2(8,8)
		var p:Vector2=m.world.get_global_transform_with_canvas()*centro
		assert(root.get_visible_rect().has_point(p),str([tipo,p,root.get_visible_rect()]))
		print("COSTA_MAO ",tipo," alvo=",s.alvo()," tela=",p)
		# Confirmar ao soltar no canteiro e no ponto de entrega.
		for pressionado in [true,false]:
			var e:=InputEventScreenTouch.new()
			e.position=p
			e.pressed=pressionado
			m.touch._input(e)
	else:
		acao()
	assert(s.contexto().tipo!=tipo and m.trajeto.pontos.is_empty(),tipo)
	var saldo:Dictionary=s.inv.duplicate()
	var registro:Dictionary=s.prog.stats.duplicate(true)
	var retorno:String=m.hud.confirmacao.text
	# Repetir A antes dos 300 ms não semeia nem dá segunda recompensa.
	await quadros(2)
	acao()
	assert(saldo==s.inv and registro==s.prog.stats and retorno==m.hud.confirmacao.text)
	await foto(tipo)
	conferir_save()

func rodar() -> void:
	s.avatar="feminino" if OS.get_environment("ROTA_AVATAR")=="feminino" else "masculino"
	arquivo="user://mm45_costa_"+s.avatar+".json"
	s.day=13
	s.minute=675
	s.clima="sol"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	s.clima_forcado="chuva"
	await quadros(6)
	assert(s.feira_aberta())
	await trecho(RANCHO)
	await trecho(PASSAGEM,"rancho")
	await atender("viveiro_abrir")
	await trecho(PLANTIO)
	await atender("viveiro_plantar")
	await trecho(ATALHO)
	await trecho(POMAR,"pomar")
	await dormir()
	assert(s.clima=="chuva")
	await sair()
	# O percurso acelera o deslocamento sem desenhar todos os passos.
	# Deixe o HUD concluir os avisos de amanhecer antes da foto na costa.
	if saida!="":
		await create_timer(1.5).timeout
	await trecho(POMAR)
	await trecho(ATALHO,"pomar")
	await foto("pronto")
	var levar:bool=s.avatar=="feminino"
	var inv:Dictionary=s.inv.duplicate()
	var item:="semente_nabo" if levar else "adubo"
	inv[item]=inv.get(item,0)+(2 if levar else 1)
	await trecho(PLANTIO if levar else BANCA)
	await atender("viveiro_levar" if levar else "viveiro_entregar")
	assert(s.inv==inv)
	await trecho(PASSAGEM)
	await trecho(RANCHO,"rancho")
	await dormir()
	assert(s.inv==inv and toques==4)
	print("COSTA_MM45_OK ",s.avatar," ",item," toques=",toques)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
