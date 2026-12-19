extends "costa_mm45.gd"
## Rota contínua pelo planejador do toque com trechos manuais. Uma carreira
## por execução. A simulação nunca recebe posição, vara ou madeira do teste.
const PIER := Vector2i(123,66)
const PORTA := Vector2i(124,61)
const PONTA := Vector2i(121,62)
const BANCO := Vector2i(6,61)
const RAIZES := Vector2i(8,58)
var passos := 0

func passo() -> void:
	super.passo()
	passos += 1

func eixo(dir:Vector2, alvo:Vector2i) -> void:
	for i in 28:
		# O centro do pé fica a dois pixels da borda sul. Um passo inteiro
		# de 100 ms pode ultrapassá-la. Reduzir o curso do analógico ao parar.
		var resta:float=(F._centro(alvo)-s.pos).dot(dir)
		if s.celula()==alvo and resta<1.8: break
		m.touch.vetor=dir*clampf(resta/7.0,0.2,1.0)
		passo()
	m.touch.vetor = Vector2.ZERO
	passo()
	assert(s.celula()==alvo, str([dir, s.celula(), alvo]))

func conferir_borda(dir:Vector2) -> void:
	var de:Vector2i = s.celula()
	assert(s.lay.bloqueada(de+Vector2i(dir)))
	m.touch.vetor = dir
	for i in 6: passo()
	m.touch.vetor = Vector2.ZERO
	passo()
	assert(s.celula()==de)

func tocar_solo(c:Vector2i) -> void:
	m.world.camera.force_update_scroll()
	var tela:Vector2 = m.world.get_global_transform_with_canvas()*F._centro(c)
	assert(root.get_visible_rect().has_point(tela) and c!=s.celula())
	assert(not m.touch.rect_a.has_point(tela) and not m.touch.rect_b.has_point(tela))
	for pressionado in [true, false]:
		var e:=InputEventScreenTouch.new()
		e.position=tela
		e.pressed=pressionado
		m.touch._input(e)
	for i in 26:
		if m.trajeto.pontos.is_empty(): break
		passo()
	passo()
	assert(s.celula()==c, str([s.celula(), c, tela]))
	assert(m.trajeto.pontos.is_empty())
	toques+=1

func mar_alto():
	for i in 800:
		if s.Mares.alta(s): break
		passo()
	assert(s.Mares.alta(s))

func conferir_pier(cheia:bool) -> void:
	var sul: Object = m.world.sul_ilha
	assert(sul.raizes.size()==3 and sul.passadico.visible and sul.pier.visible)
	assert(sul.pier.region_rect.size == Vector2(48,50 if cheia else 56))
	# A maré cobre seis pixels dos mourões. Os dois pés continuam na
	# água e toda a largura caminhável fica livre, da areia à ponta.
	var tabuleiro:=Rect2(122*16,64*16,48,48)
	assert(sul.amarras.size()==2)
	var lados:={}
	for poste:Sprite2D in sul.amarras:
		assert(poste.visible and poste.scale==Vector2.ONE and not poste.centered)
		assert(poste.region_enabled and poste.region_rect==Rect2(0,0,21,25 if cheia else 31))
		var corpo:=Rect2(poste.position,poste.region_rect.size)
		assert(not corpo.intersects(tabuleiro),str(corpo))
		var apoio:=Vector2i(corpo.get_center().x,corpo.end.y-1)
		assert(s.lay.terreno(apoio/16)=="w",str(apoio))
		lados[apoio.x<tabuleiro.position.x]=true
	assert(lados.size()==2)
	for y in range(64,67):
		for x in range(122,125):
			var centro:Vector2=F._centro(Vector2i(x,y))
			assert(tabuleiro.has_point(centro) and s._pe_livre(centro),str(centro))
	assert(sul.passadico.region_rect.size == Vector2(32,36 if cheia else 40))
	for raiz in sul.raizes:
		assert(raiz.region_rect.size == Vector2(32,20 if cheia else 24))
	# Ao mirar a água, o pé continua nas tábuas, acima das estacas.
	var pe:Vector2 = s.pos - sul.pier.position
	assert(pe.x>=0 and pe.x<48 and pe.y>=0 and pe.y<32,str(pe))
	var torre:Sprite2D = sul.lampada.get_parent()
	var canico:Sprite2D = torre.get_node("oficio_pesqueiro_canico")
	var cesto:=Rect2(canico.global_position,canico.texture.get_size())
	assert(canico.visible and canico.scale==Vector2.ONE and not canico.centered)
	assert(cesto.end.y==PORTA.y*16 and cesto.end.x<F._centro(PORTA).x)
	assert(s.lay.bloqueada(Vector2i(cesto.get_center()/16)),str(cesto))
	var tela := Rect2(torre.get_global_transform_with_canvas().origin,torre.texture.get_size())
	assert(not m.hud._topo.intersects(tela),str([tela,m.hud._topo]))

func cruzar_porta(dir:Vector2, sala:String, alvo:Vector2i) -> void:
	m.touch.vetor = dir
	for i in 15:
		await quadros(1)
		if s.loc==sala: break
	m.touch.vetor = Vector2.ZERO
	await quadros(7)
	if saida != "":
		# A câmera e a cortina da sala usam o relógio do renderer.
		await create_timer(m.world.fade_s + 0.05).timeout
	assert(s.loc==sala and s.celula()==alvo and s._pe_livre(s.pos),str([s.loc,s.celula(),alvo]))
	assert(m.trajeto.pontos.is_empty() and m.hud.visible and not m.pausado)
	conferir_save()

func andar_farol(dir:Vector2,alvo:Vector2i) -> void:
	for i in 40:
		var resta:float=(F._centro(alvo)-s.pos).dot(dir)
		if s.celula()==alvo and resta<1.8: break
		m.touch.vetor=dir*clampf(resta/3.5,0.2,1.0)
		await quadros(1)
		assert(s.loc=="farol" and s._pe_livre(s.pos))
	m.touch.vetor=Vector2.ZERO
	await quadros(2)
	assert(s.celula()==alvo,str([s.celula(),alvo]))

func ler_no_farol(dir:Vector2,trecho_texto:String) -> void:
	var origem:Vector2i=s.celula()
	m.touch.vetor=dir
	await quadros(6)
	m.touch.vetor=Vector2.ZERO
	assert(s.celula()==origem and s.lay.sala_bloqueada(s.alvo(),s.loc))
	assert(s.contexto().tipo=="ler" and trecho_texto in s.contexto().texto)
	var estoque:Dictionary=s.inv.duplicate(true)
	acao()
	await quadros(5)
	assert(s.inv==estoque and s.celula()==origem)
	conferir_save()

func rodar():
	var avatar := OS.get_environment("ROTA_AVATAR")
	assert(avatar in ["feminino","masculino"])
	var modo := "vida_livre" if avatar=="feminino" else "historia"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"tranquilo",true))
	s.avatar=avatar
	arquivo="user://sul_ilha_"+avatar+".json"
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	await quadros(8)
	if s.loc=="casa": await sair()
	var guia:=GUIA.new()
	guia.marcar(s,PIER)
	assert(s.lay.mundo.destinos.size()==50)
	for xy in s.lay.mundo.destinos.values():
		assert(guia.distancias.has(Vector2i(xy[0],xy[1])),str(xy))
	var portal:Dictionary=s.lay.portal_sala("farol")
	assert(not portal.is_empty())
	assert(s.lay.gatilho(PORTA).tipo=="sala:farol" and not s.lay.bloqueada(PORTA))
	for x in [17,18,19,27,28,29]:
		assert(s.lay.bloqueada(Vector2i(x,37)))
	# A saída a leste da primeira cerca mantém a volta entre os dois troncos.
	for c in [Vector2i(19,36),Vector2i(20,36),Vector2i(20,37)]:
		assert(guia.distancias.has(c) and s._pe_livre(F._centro(c)),str(c))
	await trecho(Vector2i(28,38))
	conferir_borda(Vector2.UP)
	await trecho(Vector2i(24,36))
	eixo(Vector2.DOWN,Vector2i(24,39))
	await foto("vale")
	await trecho(Vector2i(11,43))
	await trecho(Vector2i(20,52))
	await trecho(Vector2i(14,57))
	assert(not s.Mares.alta(s),s.hora_texto())
	await trecho(RAIZES)
	tocar_solo(Vector2i(8,61))
	await trecho(BANCO)
	await foto("mangue_baixa")
	conferir_save()
	await trecho(Vector2i(8,61))
	eixo(Vector2.UP,RAIZES)
	await trecho(Vector2i(17,54))
	await trecho(Vector2i(24,53))
	await trecho(Vector2i(37,60))
	await trecho(Vector2i(59,62))
	await trecho(Vector2i(102,60))
	await trecho(PONTA)
	await trecho(Vector2i(123,63))
	eixo(Vector2.DOWN,PIER+Vector2i.UP)
	assert(s.alvo()==PIER and s.contexto().rotulo=="Encaixes no cais")
	var estoque:Dictionary=s.inv.duplicate(true)
	acao()
	await quadros(5)
	assert(not s.prog.stats.has("trilha_pier") and s.inv==estoque)
	tocar_solo(PIER)
	conferir_borda(Vector2.DOWN)
	assert(s.lay.habitat(s.alvo())=="enseada" and s.contexto().tipo=="pescar")
	assert(not s.contexto().ok and not s.pesca_liberada())
	assert(not s.Mares.alta(s),s.hora_texto())
	await foto("pier_baixa")
	conferir_pier(false)
	conferir_save()
	mar_alto()
	assert(s.celula()==PIER and s.lay.habitat(s.alvo())=="enseada")
	await foto("pier_alta")
	conferir_pier(true)
	conferir_save()
	eixo(Vector2.UP,Vector2i(123,63))
	await trecho(PORTA+Vector2i.DOWN)
	await foto("farol")
	await cruzar_porta(Vector2.UP,"farol",portal.entrada)
	await foto("dentro")
	await andar_farol(Vector2.UP,Vector2i(5,4))
	await ler_no_farol(Vector2.UP,"lente")
	await andar_farol(Vector2.LEFT,Vector2i(3,4))
	await andar_farol(Vector2.DOWN,Vector2i(3,5))
	await ler_no_farol(Vector2.LEFT,"madeiras")
	await andar_farol(Vector2.RIGHT,Vector2i(5,5))
	await andar_farol(Vector2.DOWN,portal.entrada)
	await cruzar_porta(Vector2.DOWN,"fazenda",portal.retorno)
	await trecho(Vector2i(122,60))
	conferir_borda(Vector2.RIGHT)
	await trecho(PONTA)
	await trecho(Vector2i(59,62))
	await trecho(Vector2i(37,60))
	await trecho(Vector2i(24,53))
	await trecho(Vector2i(14,57))
	await trecho(RAIZES)
	eixo(Vector2.DOWN,Vector2i(8,61))
	await trecho(BANCO)
	assert(s.Mares.alta(s))
	await foto("mangue_alta")
	await trecho(Vector2i(8,61))
	tocar_solo(RAIZES)
	await trecho(Vector2i(14,57))
	await trecho(Vector2i(20,52))
	await trecho(Vector2i(24,39))
	await trecho(CASA)
	conferir_save()
	print("SUL_ILHA_OK ",avatar," ",modo," passos=",passos," toques=",toques," destinos=",s.lay.mundo.destinos.size()," guia=",guia.distancias.size()," ",s.hora_texto())
	await preload("encerrar_m08.gd").liberar(m)
	quit()
