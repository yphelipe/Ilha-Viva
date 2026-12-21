extends SceneTree
## Avaliação externa, sem registrar imagens no catálogo exportado.
const F=preload("res://scripts/sim/farm_sim.gd")
const W=preload("res://scripts/world/world_view.gd")
var pasta:=OS.get_environment("MM43_OUT")
var s: F
var w: W
var etapa:="base"

func _init():
	call_deferred("rodar")

func foto(nome:String):
	for fator in [1,2]:
		root.size=Vector2i(576,324)*fator
		await process_frame
		w.atualizar(0.0)
		w.redesenhar()
		w.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==root.size)
		assert(im.save_png(pasta.path_join("%s_%s_%dx.png"%[etapa,nome,fator]))==OK)

func rodar():
	root.content_scale_size=Vector2i(576,324)
	for modo in ["base","piloto"]:
		etapa=modo
		s=F.new()
		w=W.new()
		s.day=68
		s.minute=675
		s.clima="sol"
		s.pos=F._centro(Vector2i(18,10))
		s.tool_idx=F.Defs.TOOLS.find("mao")
		root.add_child(w)
		w.iniciar(s)
		w.foco_camera=Vector2(288,162)
		if etapa=="piloto":
			fachada()
			laranjeira()
		for i in 35:
			s.tick_mundo(0.05)
		w.atualizar(0.25)
		await foto("patio")
		await conferir()
		w.queue_free()
		await process_frame
	print("MM43_VISTA_OK")
	quit()

# Reaplica apenas os pixels de fruta que diferem entre os dois estados
# ativos. Os deslocamentos locais mantêm cada grupo dentro da nova copa.
const POSICOES := [
	Vector2i(17,4),Vector2i(25,7),Vector2i(9,10),Vector2i(31,14),
	Vector2i(19,13),Vector2i(8,17),Vector2i(36,21),Vector2i(27,20),
	Vector2i(4,24),Vector2i(11,25),Vector2i(21,24),Vector2i(28,27)
]

func suporte_safra(original:Image) -> Image:
	return original

func laranjeira():
	var tx:=textura("copa_citrus")
	assert(tx.get_size()==Vector2(46,55))
	var original:=tx.get_image()
	var suporte:=suporte_safra(original)
	var cheia:=W.Art.tex("sprites/arvore_fruta_f1").get_image()
	var vazia:=W.Art.tex("sprites/arvore_fruta_f2").get_image()
	var arvore: Dictionary
	for pm in w._pomares:
		if pm.id=="pomar1":
			arvore=pm
	assert(not arvore.is_empty())
	arvore.f2=tx
	var sp: Sprite2D=arvore.sp
	sp.position=Vector2(420,-55)
	sp.set_meta("eixo_tronco",20.0)
	var variantes: Array=[]
	for grupo in [range(12)]+W.GRUPOS_SAFRA:
		var copa:=original.duplicate() as Image
		for i in grupo:
			var r: Rect2i=W.FRUTOS_COPA[i]
			var total:=0
			for y in r.size.y:
				for x in r.size.x:
					var p:=r.position+Vector2i(x,y)
					if cheia.get_pixelv(p).a==0.0 or cheia.get_pixelv(p)==vazia.get_pixelv(p):
						continue
					var alvo: Vector2i=POSICOES[i]+Vector2i(x,y)
					assert(original.get_pixelv(alvo).a>0.9,"fruta fora da copa "+str(i))
					if suporte.get_pixelv(alvo)==cheia.get_pixelv(p):
						continue
					copa.set_pixelv(alvo,cheia.get_pixelv(p))
					total+=1
			assert(total>0)
		var chave:=copa.get_data().hex_encode()
		assert(not variantes.has(chave))
		variantes.append(chave)
		if variantes.size()==2:
			arvore.f1=ImageTexture.create_from_image(copa)
	assert(variantes.size()==6)
	print("SAFRAS_MM43_OK 6")

func conferir():
	var srv:=w._servico
	assert(s.bando.acesso==Vector2i(21,8) and srv.abertura.visible)
	for x in range(18,22):
		var alvo:=Vector2i(x,7)
		assert(s.lay.bloqueada(alvo)==(x!=18))
		var toque: Vector2=[Vector2(294,109),Vector2(311,121),Vector2(325,121),Vector2(342,121)][x-18]
		assert(w.manejo_sob_toque(toque,alvo+Vector2i.DOWN)==alvo)
	var no: Node2D=w.objetos_nodes.pomar1
	var sp: Sprite2D=no.get_child(-1)
	var sombra: Node2D=no.get_node("Sombra")
	var base:=sombra.global_position
	assert(base==Vector2(440,64))
	assert(not s._pe_livre(F._centro(Vector2i(27,3))))
	s.pos=F._centro(Vector2i(27,2))
	for i in 4:
		s.mover(Vector2.DOWN,1.0/64,64.0)
		w.atualizar(0.05)
		assert(s._pe_livre(s.pos) and s.celula()!=Vector2i(27,3))
	assert(sp.self_modulate.a<0.5)
	await foto("atras")
	s.pos=F._centro(Vector2i(27,4))
	s.facing="cima"
	for i in 4:
		w.atualizar(0.05)
	assert(sp.self_modulate.a==1.0)
	assert(w.manejo_sob_toque(Vector2(440,31),s.celula())==Vector2i(27,3))
	assert(w.manejo_sob_toque(sp.global_position,s.celula())==s.celula())
	var inicio:=sp.global_position
	var antes:=sp.texture.get_image()
	assert(s.contexto().tipo=="colher_fruta" and s.usar().ok)
	w.atualizar(0.05)
	var depois:=sp.texture.get_image()
	assert(inicio==sp.global_position and sombra.global_position==base)
	var mudancas:=0
	for x in antes.get_width():
		for y in antes.get_height():
			var a:=antes.get_pixel(x,y)
			var b:=depois.get_pixel(x,y)
			if a!=b:
				assert(y<34 and a.a==b.a,str([x,y,a,b]))
				mudancas+=1
	assert(mudancas>0)
	await foto("colhido")
	s.pos=F._centro(Vector2i(19,8))
	s.facing="cima"
	s.alimentadas=0
	assert(s.contexto().tipo=="alimentar" and s.usar().ok)
	w.atualizar(0.1)
	assert(srv.racao_servida.is_visible_in_tree())
	await foto("servido")
	s.gold=5000
	assert(s.comprar("ampliacao").ok and not srv.abrigo.visible)
	s.dormir(false)
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(Vector2i(18,10))
	s.loc="fazenda"
	w.atualizar(0.1)
	assert(srv.abrigo.visible and not srv.racao_servida.visible)
	for i in 20:
		s.tick_mundo(0.05)
	var copia:=F.new()
	assert(copia.de_dict(JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true)))=="")
	assert(copia.vagas_galinheiro==s.vagas_galinheiro and copia.ovos_prontos==2)
	assert(copia.bando.birds.size()==s.galinhas and not copia.fruta_disponivel("pomar1"))
	assert(copia.lay.bloqueada(Vector2i(27,3)) and copia.bando.acesso==Vector2i(21,8))
	await foto("ampliado")
	s.clima="chuva"
	for i in 700:
		s.tick_mundo(0.05)
	w.atualizar(0.1)
	assert(not srv.abertura.visible)
	await foto("chuva")
	s.minute=1280
	s.clima="sol"
	w.atualizar(0.1)
	assert(w.varanda.pontos.galinheiro.janela.visible and not srv.abertura.visible)
	await foto("noite")
	print("APOIOS_MM43_OK ",etapa," pixels de fruta=",mudancas)

func textura(nome:String) -> Texture2D:
	var man: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	var a: Dictionary=man["candidatos/mm43/"+nome+"_mm43"]
	var caminho:=OS.get_environment("MM43_RAIZ").path_join(a.file)
	# Arquivo histórico da comparação, nunca carregado no jogo.
	assert(a.status=="reprovado" and FileAccess.get_sha256(caminho)==a.sha256)
	var original:=Image.load_from_file(caminho)
	var regua: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/regua_escala.json"))
	var faixa: Dictionary=regua.classes["galinheiro" if nome=="abrigo_aves" else "arvore"]
	var util:=original.get_used_rect().size
	assert(util.x>=faixa.w[0] and util.x<=faixa.w[1] and util.y>=faixa.h[0] and util.y<=faixa.h[1])
	return ImageTexture.create_from_image(original)

func fachada():
	var sp: Sprite2D=w.objetos_nodes.galinheiro.get_child(-1)
	var tx:=textura("abrigo_aves")
	assert(tx.get_size()==Vector2(94,75))
	sp.texture=tx
	sp.position=Vector2(272,-75)
	w._alinhar_sombra_cenario(sp)
	var ponto: Dictionary=w.varanda.pontos.galinheiro
	ponto.janela.texture=tx
	ponto.luz.position=Vector2(22,72)
	ponto.material.set_shader_parameter("casa",4)
	var srv:=w._servico
	srv.porta_ovos=Rect2(286,99,17,30)
	srv.rampa=Rect2(335,110,16,28)
	var frente: Node2D=srv.abertura.get_parent()
	# Preservar soleira, rampa e respiro. O piloto já inclui telhas e cocho.
	for item in frente.get_children():
		if item==srv.abertura or item.position.y>=0:
			continue
		# A lâmina de 21/12 traz o próprio rodapé entre as portas. Ela
		# pertence à fachada atual e encobriria a cuba do piloto histórico.
		item.visible=item.position.y<=-64 and item.texture!=W.Art.tex("sprites/r21_acessos")
	srv.abertura.position=Vector2(64,-15)
	# As travessas de madeira acompanham o alargamento da rampa até o terreiro.
	var madeira:=W.Art.tex("sprites/interior_celeiro_f1")
	for i in 3:
		srv._parte(frente,madeira,Rect2i(81,119,12+2*i,3),Vector2(64-i,i*4))
	# O beiral da baia usa o mesmo plano de telhas do piloto.
	for parte in srv.abrigo.get_children():
		if parte is Sprite2D and parte.region_rect.size==Vector2(21,18):
			parte.texture=tx
			parte.region_rect=Rect2(8 if parte.position.x<0 else 29,21,21,18)
			parte.self_modulate=Color(0.93,0.90,0.88)
	srv.cocho.self_modulate.a=0
	srv.cocho.position=Vector2(319,129)
	for detalhe in srv.cocho.get_children():
		detalhe.position=Vector2(-6,-11)
