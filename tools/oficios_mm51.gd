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
	await estabilizar()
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
	await estabilizar()
	assert(not m.hud.confirmacao.visible)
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
	await vila()
	await encerrar()
	print("OFICIOS_MM51_OK")
	quit()

func estabilizar():
	# A simulação avança duas noites em alguns quadros. Deixar passar o tempo
	# real do aviso da ação anterior sem esconder o HUD nem alterar a captura.
	await create_timer(1.6).timeout

func vila():
	s.dormir(false)
	s.minute=600
	s.loc="oficina"
	s.pos=F._centro(Vector2i(8,7))
	s.facing="cima"
	m.world.mostrar_local(s.loc)
	for i in 4: quadro()
	m.world.camera.force_update_scroll()
	var menu=preload("res://scripts/ui/menu_jogo.gd").new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ler_carta("convite_lucia_rodela")
	assert(menu.carta_selecionada=="convite_lucia_rodela")
	await estabilizar()
	await foto("08_carta")
	menu.fechar_menu()
	await process_frame
	var dlg=preload("res://scripts/ui/dialogo.gd").new()
	root.add_child(dlg)
	dlg.abrir(s,ThemeDB.fallback_font,"bento")
	await estabilizar()
	print("BENTO_MM51 ",dlg.texto.text)
	assert(dlg.retrato.texture!=null and "chapéu" in dlg.texto.text and dlg.texto.visible_ratio>=1.0)
	await foto("09_bento")
	dlg.fechar_menu()
	await process_frame
	# Fornecer os ingredientes da técnica já liberada pela mesma entrega.
	s.loc="casa"
	s.pos=F._centro(Vector2i(12,6))
	m.world.mostrar_local(s.loc)
	for i in 4: quadro()
	s.inv.merge({"queijo_fresco":1,"ovo":4,"tomate":1},true)
	menu=preload("res://scripts/ui/menu_jogo.gd").new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	await estabilizar()
	await foto("10_mochila")
	menu.fechar_menu()
	await process_frame
	var fogao=preload("res://scripts/ui/cozinha.gd").new()
	root.add_child(fogao)
	fogao.abrir(s,ThemeDB.fallback_font)
	fogao.find_child("cat_variantes",true,false).pressed.emit()
	for i in 4: fogao.seguinte.pressed.emit()
	fogao.botoes.omelete_rancho.pressed.emit()
	await estabilizar()
	await foto("11_omelete")
	var bt:Button=fogao.find_child("flex_confirmar",true,false)
	assert(not bt.disabled)
	bt.pressed.emit()
	assert(s.inv.omelete==8)
	fogao.fechar_menu()
	await process_frame
