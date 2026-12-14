extends "rota_quadra_g2b.gd"
## Dois perfis novos. Caminho pelo planejador normal, A por evento de tela.
const T=preload("res://scripts/sim/tramas.gd")

func continuar_slot():
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	await quadros(8)

func posto(c:Vector2i):
	await trecho(c+Vector2i.DOWN)
	await mirar()
	assert(s.contexto().tipo=="trama")

func fazer(id:String):
	var ctx:Dictionary=s.contexto()
	var dinheiro:int=s.gold
	assert(ctx.get("acao")==id,str(ctx))
	await gravar(id)
	acao()
	acao()
	await quadros(8)
	assert(m.hud.confirmacao.visible)
	assert(s.gold==dinheiro)
	assert(not T.usar(s,ctx).ok)
	conferir_save()
	print("TRAMA ",id," ",s.day," ",s.hora_texto()," -> ",T.fase(s))

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	var umida:bool=s.avatar=="feminino"
	var inicial:Dictionary=s.inv.duplicate(true)
	arquivo="user://tramas_"+s.avatar+".json"
	assert(s.gold==250 and s.inv.semente_nabo==12 and s.salvar(arquivo))
	await continuar_slot()
	if s.loc=="casa": await sair()
	await trecho(Vector2i(60,19))
	await mirar()
	assert(s.contexto().tipo=="quadro")
	acao()
	await quadros(5)
	var q=m.get_child(-1)
	q.find_child("tramas",true,false).pressed.emit()
	await create_timer(0.25).timeout
	await gravar("quadro")
	q.find_child("guia_0",true,false).pressed.emit()
	await process_frame
	await quadros(8)
	assert(s.guia.marca==T.POMAR+Vector2i.DOWN and s.guia.distancias.has(s.celula()))
	await posto(T.POMAR)
	await fazer("flores")
	await posto(T.VILA)
	await fazer("tingir")
	await encerrar()
	m=Main.new()
	await continuar_slot()
	assert(T.fase(s)=="folhas" and s.celula()==T.VILA+Vector2i.DOWN)
	await posto(T.COSTA)
	if umida: esperar(720)
	elif s.Mares.alta(s): esperar(1080)
	assert(s.Mares.alta(s)==umida)
	await fazer("folhas")
	await posto(T.VILA)
	if umida:
		await fazer("estender")
		assert(T.fase(s)=="espera")
		await gravar("varal")
		await dormir()
		await sair()
		await posto(T.VILA)
	await fazer("tecer")
	await posto(T.COSTA if umida else T.POMAR)
	await fazer("cais" if umida else "horta")
	assert(T.fase(s)=="fim" and s.contexto().tipo!="trama")
	await gravar("entregue")
	await trecho(CASA)
	conferir_save()
	for id in ["semente_milho","semente_mandioca" if umida else "adubo"]:
		inicial[id]=inicial.get(id,0)+1
	assert(s.gold==(270 if umida else 250) and s.inv==inicial,str(s.inv))
	print("TRAMAS_OK ",s.avatar," saldo=",s.gold," dia=",s.day," ",s.hora_texto()," passos=",passos)
	await encerrar()
	quit()

func encerrar():
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
