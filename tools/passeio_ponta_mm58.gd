extends "costa_mm45.gd"
## Rota da fazenda à Ponta. Não injeta notas, amizade, trajetos do NPC ou posição.
const Ponta = preload("res://scripts/sim/ponta_costa.gd")
const Conversa = preload("res://scripts/ui/dialogo.gd")
var passos:=0

func passo():
	super.passo()
	passos+=1

func gravar(nome:String):
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	if saida!="":
		var im:=root.get_texture().get_image()
		assert(im.get_size()==Vector2i(1170,540))
		assert(im.save_png(saida.path_join(s.avatar+"_"+nome+".png"))==OK)

func conferir_placa(txt:String):
	var l:Label=m.hud.leitura
	assert(l.visible and l.text==txt,l.text)
	assert(m.hud.raiz.get_rect().encloses(l.get_rect()),str(l.get_rect()))
	assert(not m.hud._topo.intersects(l.get_rect()) and not m.hud.boletim.visible)
	assert(l.get_visible_line_count()==l.get_line_count() and l.mouse_filter==Control.MOUSE_FILTER_IGNORE)

func placa(c:Vector2i, i:int):
	var sentido:=Vector2i.RIGHT if i==1 else Vector2i.UP
	await trecho(c-sentido)
	s.facing=F.Defs.DIRS.find_key(sentido)
	await quadros(7)
	assert(s.contexto().tipo=="ler" and s.alvo()==c,str(s.contexto()))
	assert(Ponta.lidas(s.prog.stats)==i)
	m.world.camera.force_update_scroll()
	acao()
	await quadros(14)
	assert(Ponta.lidas(s.prog.stats)==i+1,str(s.contexto()))
	conferir_placa("Memória anotada · "+s.contexto().texto)
	await gravar("nota_"+str(i+1))
	acao()
	await quadros(8)
	assert(Ponta.lidas(s.prog.stats)==i+1)
	conferir_placa(s.contexto().texto)
	conferir_save()

func teo(fase:String, frase:String):
	await trecho(Vector2i(109,56 if fase=="inicio" else 65))
	s.facing="dir"
	for i in 600:
		if Ponta.presente(s) or s.minute>=1140:
			break
		passo()
	await quadros(7)
	print("TEO ",s.hora_texto()," ",s.vizinhos.celula("teo")," ",s.contexto())
	assert(Ponta.presente(s) and s.contexto().tipo=="conversar")
	acao()
	await quadros(4)
	var tela=m.get_child(-1)
	assert(not m.hud.leitura.visible)
	assert(tela is Conversa and tela.id=="teo")
	assert(frase in tela.texto.text,tela.texto.text)
	tela.texto.visible_ratio=1
	await create_timer(0.35).timeout
	await gravar(fase)
	tela.fechar_menu()
	await process_frame
	await quadros(10)
	assert(not m.pausado)
	conferir_save()

func rodar():
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["masculino","feminino"])
	arquivo="user://mm58_ponta_"+s.avatar+".json"
	s.day=7
	s.clima="sol"
	s.minute=420
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await quadros(6)
	var inicio:Vector2i=s.celula()
	await trecho(Vector2i(98,60))
	await teo("inicio","Faltam 3")
	assert(not s.prog.stats.has(Ponta.CHAVE))
	await placa(Vector2i(103,61),0)
	await placa(Vector2i(110,55),1)
	await placa(Vector2i(112,66),2)
	var pontos:int=s.vizinhos.amizades.teo.pontos
	await teo("caderno","caderno")
	assert(s.prog.stats[Ponta.CHAVE]==7 and s.vizinhos.amizades.teo.pontos==pontos+15)
	var salvo=F.new()
	assert(salvo.carregar(arquivo)=="" and salvo.prog.stats[Ponta.CHAVE]==7)
	await teo("retorno","descansar")
	assert(s.vizinhos.amizades.teo.pontos==pontos+15)
	await trecho(inicio)
	conferir_save()
	print("PASSEIO_MM58_OK ",s.avatar," passos=",passos," notas=3 bonus=15 casa=",inicio)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()

## Desde d69a532a os vãos não dependem da proximidade de quem passa.
## Medir o piso realmente livre e conferir a continuidade das divisas fixas.
func largura_livre(id:String) -> int:
	var vao:Rect2i=m.world.quintais.VAOS[id]
	assert(not m.world.objetos_nodes.has("portao_"+id))
	var largura:=0
	for x in range(vao.position.x,vao.end.x):
		var celula:=Vector2i(x,vao.position.y)
		assert(not s.lay.bloqueada(celula),str(id,celula))
		largura+=16
	return largura

func conferir_divisas():
	for x in [60,62]:
		var no:Node2D=m.world.objetos_nodes["divisa"+str(Vector3i(x,15,1))]
		assert(no.is_visible_in_tree() and no.position==Vector2(x,16)*16)
		assert(s.lay.bloqueada(Vector2i(x,15)))
	assert(not s.lay.bloqueada(Vector2i(61,15)))
