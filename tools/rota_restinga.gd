extends "rota_tramas.gd"
const R=preload("res://scripts/sim/restinga.gd")

func visitar(c:Vector2i,id:String):
	var lado:=Vector2i.UP if c==R.CASCA else Vector2i.DOWN
	await trecho(c+lado)
	s.facing="baixo" if c==R.CASCA else "cima"
	await quadros(10)
	var ctx:Dictionary=s.contexto()
	print("RESTINGA ",s.day," ",s.hora_texto()," ",ctx)
	assert(ctx.get("acao")==id,str(ctx))
	await create_timer(1.08).timeout
	await quadros(2)
	assert(m.hud.rotulo_ctx.visible)
	var corpo:=Rect2(s.pos-Vector2(6,26),Vector2(12,26))
	for sp in m.world.bordas.values():
		assert(not sp.visible or not corpo.intersects(Rect2(sp.get_rect().position+sp.position,sp.get_rect().size)))
	await gravar(id+str(s.day))
	var saldo:int=s.gold
	var antes:int=s.composto.residuos
	if id=="casca":
		var p:Vector2=m.world.get_global_transform_with_canvas()*Vector2(c*16+Vector2i(8,8))
		dedo(p,true)
		dedo(p,false)
	else: acao()
	acao()
	await quadros(9)
	assert(s.gold==saldo and s.composto.residuos==antes+int(id=="podar"))
	if id!="esperar": assert(not R.usar(s,ctx).ok)
	conferir_save()

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar="feminino"
	arquivo="user://restinga.json"
	assert(s.gold==250 and s.composto.residuos==0 and s.salvar(arquivo))
	await continuar_slot()
	if s.loc=="casa": await sair()
	await trecho(Vector2i(60,19))
	await mirar()
	acao()
	await quadros(5)
	var q=m.get_child(-1)
	q.find_child("tramas",true,false).pressed.emit()
	await create_timer(0.25).timeout
	await gravar("quadro")
	q.find_child("restinga",true,false).pressed.emit()
	await process_frame
	await quadros(8)
	for c in [R.MUDA,R.CASCA,R.LEITO]:
		assert(s.guia.distancias.has(s.celula()) and s.guia.marca.distance_to(c)==1.0)
		await visitar(c,{R.MUDA:"broto",R.CASCA:"casca",R.LEITO:"plantar"}[c])
	assert(R.falta(s)==1)
	await encerrar()
	m=Main.new()
	await continuar_slot()
	assert(s.celula()==R.LEITO+Vector2i.DOWN and R.falta(s)==1)
	await dormir()
	await sair()
	await visitar(R.LEITO,"podar")
	assert(R.falta(s)==3)
	await gravar("podado")
	await dormir()
	await sair()
	await visitar(R.LEITO,"esperar")
	assert(R.falta(s)==2 and s.composto.residuos==1)
	for i in 2:
		await dormir()
		await sair()
	await visitar(R.LEITO,"podar")
	await trecho(CASA)
	conferir_save()
	var copia:=F.new()
	assert(copia.carregar(arquivo)=="" and copia.composto.residuos==2 and copia.day==5)
	print("RESTINGA_OK ",s.day," ",s.hora_texto()," residuos=",s.composto.residuos," moedas=",s.gold)
	await encerrar()
	quit()
