extends "rota_cabo.gd"
const N=preload("res://scripts/sim/rotas_natureza.gd")

func foto_mare(id:String):
	for tam in [Vector2i(585,270),Vector2i(1170,540)]:
		root.size=tam
		await process_frame
		m._process(0)
		m.world.camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		assert(m.touch.visible and m.hud.visible)
		var img:=root.get_texture().get_image()
		assert(img.get_size()==tam and img.save_png(saida.path_join(id+"_%dx.png"%(tam.y/270)))==OK)

func executar(op:String):
	await mirar()
	var ctx:Dictionary=s.contexto()
	assert(ctx.get("op")==op,str(ctx))
	acao()
	acao()
	await quadros(9)
	assert(not N.usar(s,ctx).ok)
	conferir_save()

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://mangue_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	var ouro:int=s.gold
	for c in N.RAMOS: assert(s.lay.bloqueada(c))
	await trecho(Vector2i(20,52))
	await trecho(Vector2i(17,54))
	await trecho(Vector2i(14,56))
	await mirar()
	assert(not s.Mares.alta(s) and s.contexto().get("op")=="cortar",str([s.minute,s.contexto()]))
	await foto_mare("raizes")
	s.inv.salicornia=N.Tx.MAX_PILHA
	assert(not N.usar(s,s.contexto()).ok and N.livre(s,0))
	s.inv.erase("salicornia")
	if OS.has_environment("NATUREZA_SLOT"):
		conferir_save()
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("NATUREZA_SLOT"))==OK)
	await executar("cortar")
	assert(s.inv.salicornia==1 and not m.world.mangue_view.plantas[0].visible)
	await trecho(Vector2i(8,57))
	await trecho(Vector2i(6,61))
	await mirar()
	await foto_mare("banco")
	await executar("cortar")
	assert(s.inv.salicornia==2 and not m.world.mangue_view.plantas[1].visible)
	esperar(721)
	await quadros(4)
	assert(s.Mares.alta(s) and s._pe_livre(s.pos))
	assert(not m.world.mangue_view.bancos[0].visible)
	await foto_mare("cheia")
	await trecho(Vector2i(8,57))
	await trecho(Vector2i(17,54))
	await trecho(Vector2i(20,52))
	await trecho(Vector2i(47,17))
	await executar("entregar")
	assert(s.gold==ouro+N.PAGA and s.inv.get("salicornia",0)==0)
	await foto_mare("lucia")
	await trecho(CASA)
	conferir_save()
	assert(not N.validar({N.ENTREGA:s.day+1},s.day))
	print("MANGUE_OK ",s.avatar," passos=",passos," ouro=",s.gold," ",s.hora_texto())
	await encerrar()
	quit()
