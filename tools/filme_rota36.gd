extends "rota36.gd"
## Mesmo segundo dia obtido jogando desde o título. Uma tomada sem saltos
## de posição. 10 amostras de tela por segundo da simulação até voltar à vila.
var filmando:=false
var quadro:=0
var meio:=0

func registrar():
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1170,540))
	assert(img.save_png(saida.path_join("f%05d.png"%quadro))==OK)
	quadro+=1

func quadros(q:int) -> void:
	if not filmando:
		await super.quadros(q)
		return
	for i in q:
		await super.quadros(1)
		meio+=1
		if meio%2==0: await registrar()

func seguir(fim:Vector2i):
	# Trechos locais pelo mesmo traçador de toque. A fila nunca atravessa portas.
	var guia:=GUIA.new()
	guia.marcar(s,fim)
	for tentativa in 40:
		if s.celula()==fim: break
		var c:Vector2i=s.celula()
		for i in 9:
			if c==fim: break
			for delta in GUIA.RUMOS:
				if guia.distancias.get(c+delta,-1)==guia.distancias[c]-1:
					c+=delta
					break
		m.trajeto.planejar(s,c)
		for i in 90:
			if m.trajeto.pontos.is_empty(): break
			passo()
			await registrar()
	assert(s.celula()==fim,str([s.celula(),fim]))
	print("FILME ",quadro," ",fim," ",s.hora_texto())

func levar_muda():
	await trecho(Vector2i(24,53))
	await quadros(10)
	filmando=true
	await seguir(Vector2i(30,59))
	await quadros(20)
	await entrar("estufim",10)
	await eixo(Vector2.LEFT,4)
	await eixo(Vector2.UP,7)
	await limite()
	await quadros(24)
	acao()
	await quadros(20)
	assert(s.inv.muda_salina==1)
	await eixo(Vector2.RIGHT,8)
	await eixo(Vector2.DOWN,10)
	await rua()
	await seguir(Vector2i(37,58))
	await seguir(Vector2i(50,18))
	await seguir(Vector2i(82,16))
	await quadros(12)
	await entrar("entreposto",9)
	await eixo(Vector2.UP,5)
	await limite()
	await tocar_posto(0,"pesar")
	await eixo(Vector2.DOWN,8)
	await eixo(Vector2.RIGHT,15)
	await limite()
	assert(s.prog.stats.has(R.PESO) and s.contexto().tipo=="ler")
	acao()
	await quadros(40)
	await eixo(Vector2.LEFT,5)
	await eixo(Vector2.DOWN,9)
	await rua()
	await seguir(Vector2i(69,19))
	await quadros(16)
	filmando=false
	print("FILME36_OK ",quadro)

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar="feminino"
	arquivo="user://filme_mudas.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	await horta_nabo()
	await estufa_rio()
	await dormir()
	await sair()
	await horta_nabo()
	await levar_muda()
	await encerrar()
	quit()
