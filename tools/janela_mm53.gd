extends "percurso_queijaria_mm50.gd"
## Fornece só dois produtos na mochila inicial. Sem escrever em posição,
## dia, água ou estado dos vasos. O resto é controlado por toque.
const J=F.Janela
var recargas:=0

func conferir():
	var novo:=F.new()
	var erro:=novo.carregar(m.save_path)
	assert(erro=="",erro)
	assert(novo.prog.stats==s.prog.stats and novo.inv==s.inv and novo.water==s.water and novo.loc==s.loc)
	for i in 2:
		assert(J.estado(novo,i)==J.estado(s,i) and J.cultura(novo,i)==J.cultura(s,i))
	recargas+=1

func foto(id:String):
	var dir:=OS.get_environment("JANELA53")
	if not dir.is_empty() and DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(dir.path_join(id+".png"))==OK)

func clicar(id:String):
	await botao(id)
	await process_frame
	await process_frame
	for c in m.find_children("*","Label",true,false):
		if c.is_visible_in_tree() and c.get_parent() is Control and c.get_parent().size.x==428:
			assert(c.position.x+c.size.x<=423 and c.position.y+c.size.y<=233,str([c.text,c.position,c.size]))

func descansar():
	for i in 2: andar(Vector2i.DOWN)
	for i in 5: andar(Vector2i.LEFT)
	andar(Vector2i.UP,1)
	assert(s.contexto().tipo=="dormir",str(s.contexto()))
	var antes:int=s.day
	tocar(m.touch.rect_a.get_center())
	quadro()
	assert(s.day==antes+1 and s.loc=="casa")
	conferir()
	for i in 5: andar(Vector2i.RIGHT)
	for i in 2: andar(Vector2i.UP)
	assert(s.contexto().tipo=="janela")

func rodar():
	await abrir({"nabo":1,"milho":1})
	var n:int=s.inv.get("semente_nabo",0)
	var agua:int=s.water
	await guiar(Vector2i(7,8))
	andar(Vector2i.UP)
	assert(s.loc=="casa" and s.celula()==Vector2i(8,9))
	for i in 5: andar(Vector2i.UP)
	assert(s.contexto().tipo=="janela",str([s.contexto(),s.pos,s.facing,s.tool_name()]))
	for i in 6: quadro()
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*Vector2(140,31)
	var atrasado:Callable=m._mirar_solo(p)
	assert(atrasado.is_valid())
	tocar(p,true)
	assert(not m.pausado)
	andar(Vector2i.DOWN)
	atrasado.call()
	assert(not m.pausado)
	andar(Vector2i.UP)
	m.world.camera.force_update_scroll()
	await foto("01_chegada")
	tocar(m.world.get_global_transform_with_canvas()*Vector2(140,31))
	assert(m.tela_aberta and m.pausado)
	await clicar("escolher_milho")
	await foto("02_escolha")
	assert(s.water==agua and s.inv.milho==1)
	await clicar("janela_confirmar")
	assert(s.water==agua-1 and J.estado(s,1)=="regado")
	conferir()
	await clicar("vaso_0")
	await clicar("escolher_nabo")
	await clicar("janela_confirmar")
	assert(s.water==agua-2 and J.estado(s,0)=="regado")
	conferir()
	await clicar("janela_fechar")
	assert(not m.tela_aberta)
	quadro()
	await foto("03_plantio")
	descansar()
	assert(m.hud.boletim.visible and "Hora de regar" in m.hud.boletim.text)
	tocar(m.touch.rect_a.get_center())
	assert(m.tela_aberta and J.estado(s,0)=="seco")
	await clicar("vaso_0")
	await clicar("janela_confirmar")
	conferir()
	assert(s.water==s.capacidade_agua()-1 and J.estado(s,0)=="brotou" and J.estado(s,1)=="seco")
	await clicar("janela_fechar")
	descansar()
	assert(J.estado(s,0)=="pronto" and J.estado(s,1)=="seco")
	quadro()
	var aviso:Label=m.hud.boletim
	assert(aviso.visible and s.data_texto() in aviso.text and not "Hora de regar" in aviso.text)
	assert("colha no vaso 1 e regue o vaso 2" in aviso.text,aviso.text)
	assert(aviso.text.count("Nova correspondência")<=1)
	assert(aviso.get_rect().end.y<48 and not aviso.get_rect().intersects(m.hud._topo))
	assert(not aviso.get_rect().intersects(m.hud.rotulo_ctx.get_rect()))
	await foto("04_dois_ritmos")
	tocar(m.touch.rect_a.get_center())
	await clicar("vaso_0")
	await foto("05_colher")
	await clicar("janela_confirmar")
	assert(s.inv.semente_nabo==n+3 and J.total(s)==1 and J.estado(s,0)=="vazio" and J.estado(s,1)=="seco")
	conferir()
	await clicar("janela_fechar")
	for i in 7: andar(Vector2i.DOWN)
	assert(s.loc=="fazenda" and s.celula()==s.lay.spawn)
	quadro()
	assert(not m.world.janela.grupo.is_visible_in_tree())
	print("JANELA_MM53_OK ",s.avatar," passos=",passos," recargas=",recargas," dia=",s.day)
	await encerrar()
	quit(0)
