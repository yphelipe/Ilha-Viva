extends "vistas_fazenda_mm49.gd"
## Bancada externa de avaliação. Não grava nem inclui textura no jogo.
const D = preload("res://scripts/ui/dialogo.gd")
# Cada ensaio coloca a referência da régua e o piloto no mesmo chão livre.
# Usamos a lagoa de água doce, não o mar, para a taboa.
const CASOS = {
	"pandano": ["pandano",Vector2i(106,64),1],
	"banco": ["banco",Vector2i(112,54),2],
	"rocha": ["pedra_grande",Vector2i(117,55),1],
	"rede": ["rack_peixe",Vector2i(114,61),3],
	"taboa": ["taboa",Vector2i(26,16),0]
}

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=7
	s.minute=600
	s.clima="sol"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.avatar=OS.get_environment("ROTA_AVATAR")
	var arq:=OS.get_environment("AMOSTRA58")
	var caso:=arq.get_file().get_slice("_",0)
	var img:=Image.load_from_file(arq)
	assert(img!=null and not img.is_empty())
	root.add_child(w)
	if caso=="retrato":
		await lucia(img)
	else:
		assert(await comparar(caso,img))
	w.queue_free()
	await process_frame
	print("ENSAIO58_OK ",caso," ",s.avatar)
	quit()

func lucia(img:Image):
	s.pos=F._centro(Vector2i(51,19))
	w.iniciar(s)
	w.clima_view.set_process(false)
	var d:=D.new()
	root.add_child(d)
	d.abrir(s,ThemeDB.fallback_font,"lucia")
	d.texto.visible_ratio=1
	await create_timer(0.4).timeout
	var quadro:=d.retrato
	var ref:Texture2D=quadro.texture
	var antigo:=Image.load_from_file(OS.get_environment("RINDO58"))
	for par in [["base",ref],["mm32",ImageTexture.create_from_image(antigo)],["piloto",ImageTexture.create_from_image(img)]]:
		quadro.texture=par[1]
		print("LUCIA ",par[0]," ",quadro.texture.get_size()," quadro=",quadro.size)
		assert(quadro.stretch_mode==TextureRect.STRETCH_KEEP_CENTERED)
		await foto("lucia_"+par[0],s.pos)
	d.queue_free()

func comparar(caso:String,img:Image) -> bool:
	var dados:Array=CASOS[caso]
	var c:Vector2i=dados[1]
	var n:int=dados[2]
	var blocos:=[]
	for i in n:
		assert(not s.lay.bloqueada(c+Vector2i(i,0)))
		blocos.append([i,0])
	if caso!="taboa":
		s.lay.objects.append({"id":"ensaio","tipo":dados[0],"x":c.x,"y":c.y,"bloqueia":blocos,"gatilhos":[]})
		s.lay._indexar()
	else:
		assert(not s.lay.bloqueada(c) and s.lay.terreno(c+Vector2i.RIGHT)=="w")
		assert(s.lay.terreno(Vector2i(30,11))=="w" and not s.lay.bloqueada(Vector2i(30,10)))
		s.lay.objects.append({"id":"norte","tipo":"taboa","x":30,"y":10,"bloqueia":[],"gatilhos":[]})
	s.pos=F._centro(c+Vector2i.DOWN)
	w.iniciar(s)
	w.clima_view.set_process(false)
	var grupo:Node2D=w.objetos_nodes["taboa3" if caso=="taboa" else "ensaio"]
	var sp:Sprite2D=grupo.get_child(-1)
	var original:=sp.texture
	var pe:=Vector2(c.x*16+maxi(1,n)*8,(c.y+1)*16)
	assert(w.mundo.y_sort_enabled and not grupo.y_sort_enabled and grupo.position.y==pe.y)
	sp.flip_h=false
	sp.modulate=Color.WHITE
	sp.material=null
	for par in [["base",original],["piloto",ImageTexture.create_from_image(img)]]:
		sp.texture=par[1]
		sp.position=Vector2(pe.x-floori(sp.texture.get_width()/2.0),-sp.texture.get_height())
		W._alinhar_sombra_cenario(sp)
		assert(sp.scale==Vector2.ONE and sp.global_position.y+sp.get_rect().end.y==pe.y)
		print(caso," ",par[0]," ",sp.texture.get_size()," pe=",pe," faixas=",n)
		if caso=="taboa":
			var norte:Sprite2D=w.objetos_nodes.norte.get_child(-1)
			norte.texture=sp.texture
			norte.position=Vector2(488-floori(sp.texture.get_width()/2.0),-sp.texture.get_height())
			norte.flip_h=false
			norte.modulate=Color.WHITE
			norte.material=null
			W._alinhar_sombra_cenario(norte)
			s.pos=F._centro(Vector2i(28,10))
			assert(s._pe_livre(s.pos))
			await foto(caso+"_"+par[0]+"_norte",Vector2(488,176))
			s.pos=F._centro(c+Vector2i.LEFT*2)
			assert(s._pe_livre(s.pos))
			await foto(caso+"_"+par[0]+"_margem",pe)
		for lado in [Vector2i.DOWN,Vector2i.UP]:
			var inicio:Vector2i=c+lado+Vector2i.LEFT
			s.pos=F._centro(inicio)
			assert(s._pe_livre(s.pos),str(inicio))
			for i in 8:
				assert(s.mover(Vector2.RIGHT,0.025,80.0),str(s.pos))
				w.atualizar(0.025)
			assert(s.celula()==c+lado and s._pe_livre(s.pos))
			await foto(caso+"_"+par[0]+("_frente" if lado.y>0 else "_atras"),pe)
			for i in 10:
				s.mover(-Vector2(lado),0.02,80.0)
			assert((s.celula()==c)==(n==0),str([s.pos,c]))
	return true
