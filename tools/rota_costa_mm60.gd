extends "passeio_ponta_mm58.gd"
## Carreira real com estoque inicial. Tempo de espera avança em passos de jogo.
const V=preload("res://scripts/sim/costa_viva.gd")
const Pesca=preload("res://scripts/ui/pesca_view.gd")
const BAIXIO:=Vector2i(59,62)
var especie:String

func foto(nome:String):
	if nome in [V.INICIO,V.ALTA,V.PAUSA]:
		assert(m.hud.confirmacao.visible and not m.hud.rotulo_ctx.visible)
		assert(m.hud.raiz.get_rect().encloses(m.hud.confirmacao.get_rect()))
	print("VIGIA ",nome," ",s.day," ",s.hora_texto()," ",s.celula()," ",s.clima)
	await gravar(nome)

func mirar():
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.facing="cima"
	await quadros(10)
	print("ALVO ",s.loc,s.celula(),s.contexto()," ",s.hora_texto())

func recurso(c:Vector2i):
	await trecho(c+Vector2i.DOWN)
	await mirar()
	assert(s.contexto().tipo=="coletar_recurso")
	acao()
	await quadros(10)
	assert(s.contexto().tipo!="coletar_recurso")

func esperar(hora:int):
	for i in 1450:
		if s.minute>=hora:
			return
		passo()
	assert(false,"relógio parado")

func diario():
	m._abrir_menu("memorias_lugar")
	await process_frame
	var menu=m.get_child(-1)
	menu.find_child("vigia_abrir",true,false).pressed.emit()
	await create_timer(0.25).timeout
	await foto("diario")
	menu.find_child("vigia_rota",true,false).pressed.emit()
	await quadros(10)
	assert(s.guia.marca==V.POSTO+Vector2i.DOWN and s.guia.distancias.has(s.celula()))

func vigia(id:String,confirmar:bool):
	await quadros(10)
	print("CONVERSA ",id,s.contexto()," ",s.celula(),s.vizinhos.celula("teo")," ",s.hora_texto())
	assert(s.contexto().tipo=="conversar" and s._perto_do_morador(id))
	acao()
	await quadros(5)
	var tela=m.get_child(-1)
	assert(tela is Conversa and tela.id==id)
	tela.opcoes.get_node("vigia").pressed.emit()
	var sim=tela.opcoes.get_node_or_null("vigia_sim")
	assert(is_instance_valid(sim)==confirmar)
	if confirmar:
		sim.pressed.emit()
		assert(V.confirmar(s,id)=="")
	tela.texto.visible_ratio=1
	await create_timer(0.35).timeout
	assert(tela.texto.get_visible_line_count()==tela.texto.get_line_count())
	await foto(id+str(s.day))
	if confirmar:
		assert(not tela.opcoes.has_node("vigia_sim"))
	tela.fechar_menu()
	await process_frame
	await quadros(12)
	for i in 12:
		if not m.pausado: break
		var hist=m.get_child(-1)
		assert(hist is Main.Historia)
		hist.avancar()
		await process_frame
		await quadros(2)
	assert(not m.pausado)
	conferir_save()

func eixo(dir:Vector2,alvo:int):
	m.touch.vetor=dir
	for i in 42:
		var pos:float=s.pos.x if dir.x else s.pos.y
		if (pos-alvo*16-8)*(dir.x+dir.y)>=-1: break
		await quadros(1)
	m.touch.vetor=Vector2.ZERO
	await quadros(2)
	print("EIXO ",s.loc,s.celula(),s.pos,s.vizinhos.residente(s.loc))

func oficina():
	await trecho(Vector2i(69,19))
	assert(m.world.quintais.abertas.bento==80)
	esperar(440)
	m.touch.vetor=Vector2.UP
	for i in 30:
		await quadros(1)
		if s.loc=="oficina" and s.celula().y==7: break
	assert(s.loc=="oficina")
	m.touch.vetor=Vector2.LEFT
	for i in 22:
		if s.celula().x==8: break
		await quadros(1)
	m.touch.vetor=Vector2.ZERO
	await mirar()
	await vigia("bento",true)
	assert(V.fase(s)=="obra")
	m.touch.vetor=Vector2.RIGHT
	for i in 22:
		if s.pos.x>=11*16+8: break
		await quadros(1)
	m.touch.vetor=Vector2.DOWN
	for i in 38:
		await quadros(1)
		if s.loc=="fazenda": break
	m.touch.vetor=Vector2.ZERO
	await quadros(8)
	assert(s.loc=="fazenda")

func dedo(p:Vector2,pressionado:bool) -> void:
	var ev:=InputEventScreenTouch.new()
	ev.position=p
	ev.pressed=pressionado
	m.touch._input(ev)

func pescar() -> void:
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo=="pescar" and ctx.ok and s.Mares.alta(s),str(ctx))
	var quantidades:Dictionary=s._populacao(ctx.habitat).duplicate()
	var mochila:Dictionary=s.inv.duplicate()
	var lancamentos:int=s.pescas
	var energia:int=s.energy
	var custo:int=s.custo_pesca()
	acao()
	acao()
	assert(m.pesca!=null and s.pescas==lancamentos+1)
	var linha:Pesca=m.pesca
	linha.set_process(false)
	especie=s.peixe_da_linha()
	var espera:=true
	var fisgada:=true
	for i in 620:
		if m.pesca==null:
			break
		var puxar:=false
		if linha.fase==Pesca.Fase.MORDIDA and linha.t>=0.15:
			if espera:
				await foto("mordida")
				espera=false
			puxar=true
		elif linha.fase==Pesca.Fase.DUELO:
			var d:=linha.duelo
			if fisgada and d.tempo>1.0:
				await foto("fisgada")
				fisgada=false
			puxar=d.peixe>d.centro_zona()+d.zona_vel*0.14
		if puxar!=m.touch.segurando_a:
			dedo(m.touch.rect_a.get_center(),puxar)
		await quadros(1)
		linha._process(0.05)
	mochila[especie]=mochila.get(especie,0)+1
	quantidades[especie]-=1
	assert(m.pesca==null and not m.touch.segurando_a and not espera and not fisgada)
	assert(s.inv==mochila and s._populacao(ctx.habitat)==quantidades)
	assert(s.energy==energia-custo and s.pescas==lancamentos+1)
	assert(s.celula()==BAIXIO and s.Mares.estado(s)=="inicio")
	print("MARES_PESCA_OK ",especie," ",ctx.habitat)

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://mm60_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await quadros(8)
	print("CARREIRA ",s.day," ",s.inv," ",s.loc," ",s.celula())
	if s.loc=="casa": await sair()
	s.tool_idx=F.Defs.TOOLS.find("mao")
	await recurso(Vector2i(27,31))
	await placa(Vector2i(103,61),0)
	await placa(Vector2i(110,55),1)
	await placa(Vector2i(112,66),2)
	await diario()
	await trecho(Vector2i(112,52))
	await mirar()
	if s.minute>=710: esperar(1081)
	await atender(V.INICIO)
	await recurso(Vector2i(115,55))
	await recurso(Vector2i(117,61))
	await recurso(Vector2i(105,54))
	await trecho(Vector2i(88,63))
	await atender("redes_construir")
	await dormir()
	await sair()
	await oficina()
	await trecho(Vector2i(60,12))
	assert(m.world.quintais.abertas.teo==48)
	m.touch.vetor=Vector2.UP
	for i in 30:
		await quadros(1)
		if s.loc=="teo": break
	assert(s.loc=="teo")
	await eixo(Vector2.RIGHT,8)
	await eixo(Vector2.UP,5)
	await mirar()
	await vigia("teo",false)
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.LEFT,4)
	m.touch.vetor=Vector2.DOWN
	for i in 30:
		await quadros(1)
		if s.loc=="fazenda": break
	m.touch.vetor=Vector2.ZERO
	await quadros(7)
	assert(s.loc=="fazenda")
	assert(s.pesca_liberada())
	await trecho(BAIXIO)
	esperar(721)
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.facing="cima"
	await quadros(10)
	await pescar()
	await create_timer(1.6).timeout
	s.tool_idx=F.Defs.TOOLS.find("mao")
	await trecho(Vector2i(86,63))
	await mirar()
	await atender("redes_secar")
	await dormir()
	await sair()
	await trecho(Vector2i(86,63))
	await atender("redes_entregar")
	await trecho(Vector2i(112,52))
	await mirar()
	assert(s.contexto().tipo=="vigia_info")
	esperar(725)
	await atender(V.ALTA)
	await trecho(Vector2i(31,17))
	esperar(930)
	s.facing="esq"
	await quadros(10)
	var pontos:int=s.vizinhos.amizades.teo.pontos
	await vigia("teo",true)
	assert(s.vizinhos.amizades.teo.pontos>=pontos+10 and V.fase(s)=="aberta")
	await dormir()
	await sair()
	await trecho(Vector2i(114,58))
	s.tool_idx=F.Defs.TOOLS.find("foice")
	s.facing="cima"
	await quadros(10)
	var estoque:int=s.inv.racao
	assert(s.contexto().recurso=="pc_capim_alto_2")
	acao()
	await quadros(15)
	assert(not s.recurso_disponivel("pc_capim_alto_2") and s.inv.racao==estoque+1)
	await foto("ceifa")
	s.tool_idx=F.Defs.TOOLS.find("mao")
	await trecho(Vector2i(112,52))
	var energia:int=s.energy
	assert(energia<s.energia_max())
	await atender(V.PAUSA)
	assert(s.energy==mini(s.energia_max(),energia+12))
	await quadros(12)
	assert(s.contexto().tipo=="vigia_info")
	conferir_save()
	await trecho(CASA)
	print("ROTA60_OK ",s.avatar," ",passos," passos ",s.day)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
