extends "percurso_queijaria_mm50.gd"
## Os insumos e as posições são dirigidos. Os toques passam pelo HUD e pela
## câmera da cena principal. O percurso contínuo da prensa está na MM50.
const I=F.Irrigacao
const Retratos=preload("res://scripts/ui/retratos.gd")
const Itens=preload("res://scripts/ui/itens_ui.gd")

func situar(c:Vector2i):
	s.loc="fazenda"
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	m.world.mostrar_local(s.loc)
	for i in 10: quadro()
	m.world.camera.force_update_scroll()
	assert(s._pe_livre(s.pos) and s.alvo()==c)

func foto(nome:String):
	var pasta:=OS.get_environment("OFICIOS51")
	if pasta.is_empty() or DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK)

func rodar():
	await abrir({"madeira":2,"pedra":1,"queijo_fresco":1})
	var v=m.world.oficios
	assert(Retratos.textura("bento")!=null)
	for item in F.Defs.ITENS:
		assert(Itens.dados_slot(item,12).icone!=null,str(item))
	situar(I.BICA)
	assert(not v.bomba.is_visible_in_tree() and s.contexto().tipo!="bombear")
	await foto("01_sem_rede")
	s.prog.melhorias.irrigacao=1
	situar(I.BICA)
	assert(v.bomba.is_visible_in_tree() and s.contexto().tipo=="bombear",str(s.contexto()))
	await foto("02_vazio")
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(I.BICA*16)+Vector2(6,-12))
	var antes:Dictionary=s.para_dict().duplicate(true)
	var atraso:Callable=m._mirar_solo(p)
	assert(atraso.is_valid())
	tocar(p,true)
	assert(s.para_dict()==antes)
	var en:int=s.energy
	var ctx:Dictionary=s.contexto()
	tocar(p)
	assert(s.irrigacao.agua==6 and s.energy==en-2,str([s.irrigacao,s.energy,s.contexto(),p]))
	tocar(p)
	tocar(m.touch.rect_a.get_center())
	assert(s.irrigacao.agua==6 and s.energy==en-2)
	for i in 7: quadro()
	atraso.call()
	assert(not I.bombear(s,ctx).ok and s.irrigacao.agua==6 and s.energy==en-2)
	await foto("03_abastecido")
	assert(s.salvar(m.save_path))
	var l:=F.new()
	assert(l.carregar(m.save_path)=="" and l.irrigacao==s.irrigacao and l.energy==s.energy)
	s.energy=1
	assert(not s.usar().ok and s.energy==1 and s.irrigacao.agua==6)
	s.energy=en
	s.irrigacao.agua=23
	assert(s.usar().ok and s.energy==en-2 and s.irrigacao.agua==24)
	assert(not s.usar().ok and s.energy==en-2)
	situar(I.BICA+Vector2i.LEFT)
	assert(s.contexto().tipo=="reservatorio_info" and "24/24" in s.contexto().rotulo)
	situar(Q.PRENSA)
	assert(v.lenha.visible and not v.bancada.visible)
	await foto("04_lenha")
	acionar(Q.PRENSA,"livre")
	assert(not v.lenha.visible and v.bancada.is_visible_in_tree() and not v.queijo.visible)
	await foto("05_montada")
	acionar(Q.PRENSA,"curando")
	assert(v.queijo.is_visible_in_tree())
	var posicao:float=v.fuso.position.y
	situar(Q.PRENSA+Vector2i(2,0))
	await foto("06_em_cura")
	for i in 2:
		s.dormir(false)
		situar(Q.PRENSA)
		assert(v.fuso.position.y<posicao)
		posicao=v.fuso.position.y
	assert(Q.estado(s)=="pronto")
	situar(Q.PRENSA+Vector2i(2,0))
	await foto("07_retirada")
	situar(Q.PRENSA)
	# A extremidade do eixo pronto ultrapassa o retângulo antigo por 7 px.
	var eixo:Sprite2D=v.fuso.get_child(0)
	var ponta:Vector2=eixo.get_global_transform_with_canvas()*Vector2(2,1)
	assert(v.toque_fuso(ponta) and not v.toque_fuso(ponta+Vector2(10,0)))
	assert(m._mirar_solo(ponta).is_valid())
	tocar(ponta,true)
	assert(Q.estado(s)=="pronto")
	tocar(ponta)
	assert(Q.estado(s)=="cesta")
	tocar(ponta)
	for i in 7: quadro()
	assert(Q.estado(s)=="cesta")
	assert(not v.queijo.visible and v.bancada.visible)
	situar(Q.LOJA)
	acionar(Q.LOJA,"livre")
	assert(s.prog.stats[Q.TOTAL]==1)
	await encerrar()
	print("OFICIOS_MM51_OK")
	quit()
