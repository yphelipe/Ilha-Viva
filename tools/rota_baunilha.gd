extends "rota_mel.gd"
## Sem atribuição de insumos, ouro ou culturas. O ramo da receita clássica
## e o da encomenda partem do mesmo save, logo após misturar o mel.
const Orquidea=preload("res://scripts/sim/baunilha.gd")

func ferramenta(nome:String,op:String):
	m._selecionar_ferramenta(F.Defs.TOOLS.find(nome))
	if nome=="sementes":
		for i in F.Defs.CROPS.size():
			if s.semente_sel=="milho": break
			m._selecionar_ferramenta(F.Defs.TOOLS.find(nome))
	await quadros(3)
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo==op and ctx.ok,str([s.day,s.celula(),s.water,ctx]))
	acao()
	await quadros(18)
	m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	await quadros(8)

func horta():
	for x in [9,10,11]:
		var c:=Vector2i(x,13)
		await trecho(c+Vector2i.DOWN)
		await mirar()
		if s.day==1:
			await ferramenta("enxada","lavrar")
			await ferramenta("sementes","plantar")
		assert(s.soil[c].cultura=="milho" and s.soil[c].idade==s.day-1)
		if s.day==7:
			if x==9: await comparar("milharal")
			await ferramenta("mao","colher")
		elif not s.soil[c].molhado:
			await ferramenta("regador","regar")
			assert(s.soil[c].molhado)
	if s.day==1:
		assert(s.inv.semente_milho==2)
		await comparar("semeado")
	reabrir()

func amanhecer():
	await dormir()
	await sair()
	await horta()

func sinal(estado:String):
	var v=m.world.encosta_view
	if estado in ["flor","polen","verde","repouso"]:
		assert(v.flores[0].is_visible_in_tree()==(estado=="flor"))
		assert(v.frutos[0].is_visible_in_tree()==(estado=="polen"))
		assert(v.vagens[0].is_visible_in_tree()==(estado=="verde"))
		return
	assert(v.trave.is_visible_in_tree())
	assert(v.verde.is_visible_in_tree()==(estado=="secando"))
	assert(v.seca.is_visible_in_tree()==(estado=="curada"))
	if estado=="vazia": return
	# Medir a interseção alfa no plano do mundo, incluindo a aba do chapéu.
	var lote:Sprite2D=v.verde if estado=="secando" else v.seca
	var pessoa:Sprite2D=m.world.jogador
	var produto:=lote.texture.get_image()
	var corpo:=pessoa.texture.get_image()
	var d:=Vector2i(lote.global_position+lote.offset-pessoa.global_position-pessoa.offset)
	var pixels:=0
	var cobertos:=0
	for x in produto.get_width():
		for y in produto.get_height():
			if produto.get_pixel(x,y).a<0.5: continue
			pixels+=1
			var ponto:=d+Vector2i(x,y)
			if not Rect2i(Vector2i.ZERO,corpo.get_size()).has_point(ponto): continue
			if pessoa.flip_h: ponto.x=corpo.get_width()-1-ponto.x
			if corpo.get_pixelv(ponto).a>=0.5: cobertos+=1
	print("CARGA ",s.avatar," ",estado," sobrepostos=",cobertos," de ",pixels)
	assert(pixels>0 and cobertos==0 and lote.modulate.a==1.0)

func encosta():
	await mapa("orquideas")
	await trecho(Vector2i(98,10))
	await trecho(Vector2i(101,17))
	await mirar()
	await comparar("tutores")
	sinal("flor")
	await manejar("polinizar")
	sinal("polen")
	assert(Orquidea.fase(s,0)=="polen")
	await trecho(Vector2i(104,17))
	await manejar("polinizar")
	await amanhecer()
	assert(s.clima=="chuva")
	await trecho(Vector2i(101,17))
	await mirar()
	await create_timer(1.25).timeout
	await comparar("vagens")
	sinal("verde")
	assert(Orquidea.fase(s,0)=="verde")
	await manejar("colher_vagem")
	sinal("repouso")
	assert(s.inv.vagem_verde==1 and Orquidea.fase(s,0)=="repouso")
	await conferir_produto("vagem_verde")
	await mapa("cura")
	await trecho(Vector2i(109,19))
	await comparar("casa_cura")
	await entrar("cura",9)
	await eixo(Vector2.UP,6)
	await limite()
	await comparar("tina")
	if OS.has_environment("NATUREZA_SLOT"):
		conferir_save()
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("NATUREZA_SLOT")+".tina")==OK)
	await manejar("escaldar")
	assert(not s.inv.get("vagem_verde",0) and s.prog.stats.has(Orquidea.TINA))
	await eixo(Vector2.RIGHT,13)
	await limite()
	await create_timer(1.25).timeout
	await comparar("arca")
	if OS.has_environment("NATUREZA_SLOT"):
		conferir_save()
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("NATUREZA_SLOT"))==OK)
	await manejar("abafar")
	assert(s.prog.stats[Orquidea.ARCA]==s.day)
	await eixo(Vector2.LEFT,6)
	await rua()
	await mapa("terreiro_cura")
	await trecho(Vector2i(113,18))
	await mirar()
	assert(s.contexto().tipo=="ler")
	await amanhecer()
	await trecho(Vector2i(113,18))
	await manejar("estender")
	assert(s.prog.stats[Orquidea.SOL]==s.day)
	await comparar("secando")
	sinal("secando")
	await amanhecer()
	await trecho(Vector2i(113,18))
	await mirar()
	await create_timer(1.25).timeout
	await comparar("curada")
	sinal("curada")
	await manejar("recolher")
	sinal("vazia")
	assert(s.inv.baunilha==1 and not s.prog.stats.has(Orquidea.SOL))
	await conferir_produto("baunilha")

func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://baunilha_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	await trecho(Vector2i(47,17))
	esperar(485)
	var saldo:int=s.gold
	assert(s.comprar("semente_milho",true).ok and s.gold==saldo-140)
	await horta()
	await encosta()
	await amanhecer()
	await mel()
	await amanhecer()
	assert(s.inv.milho==3 and s.inv.mel_serra==1 and s.inv.baunilha==1)
	await moagem()
	await padaria()
	assert(s.loc=="fazenda" and s.celula()==CASA and s.prog.stats[Orquidea.PAGO]==7)
	print("BAUNILHA_OK ",s.avatar," ",modo," passos=",passos," dia=",s.day," ouro=",s.gold)
	await encerrar()
	quit()

func mel():
	await trecho(Vector2i(89,17))
	await trecho(Vector2i(88,15))
	await trecho(Vector2i(89,15))
	await manejar("vista")
	await comparar("mirante")
	await mapa("colmeias")
	for x in [89,92]:
		await trecho(Vector2i(x,12))
		await manejar("quadro")
		assert(N.fase(s,int(x==92))==1)
	var voo:Sprite2D=m.world.serra_view.abelhas[1]
	var origem:=voo.position
	await comparar("voo")
	assert(voo.visible==(s.clima!="chuva") and origem!=voo.position)
	await amanhecer()
	for x in [89,92]:
		await trecho(Vector2i(x,12))
		assert(N.fase(s,int(x==92))==2)
		assert(not voo.visible and m.world.serra_view.favos[int(x==92)].visible)
		if x==89: await comparar("favos")
		await manejar("favo")
		assert(N.fase(s,int(x==92))==0)
	assert(s.inv.favo_serra==2)
	await mapa("apiario")
	await trecho(Vector2i(98,10))
	await comparar("melaria")
	await entrar("apiario",9)
	await eixo(Vector2.UP,6)
	await manejar("extrair")
	assert(B.estado(s,N.FILTRO)==1)
	assert(m.world.serra_view.filtro.is_visible_in_tree())
	await comparar("extracao")
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.RIGHT,12)
	await eixo(Vector2.UP,6)
	await aguardar(N.FILTRO)
	assert(m.world.serra_view.pote.is_visible_in_tree())
	await comparar("envase")
	await manejar("envasar")
	assert(s.inv.mel_serra==1)
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.LEFT,4)
	await rua()
	assert(s.celula().x==98)

func moagem():
	await trecho(Vector2i(75,8))
	var angulo:float=m.world.fornada.roda.rotation
	await comparar("moinho")
	assert(m.world.fornada.roda.rotation!=angulo)
	await entrar("moinho",9)
	await comparar("moega")
	await eixo(Vector2.UP,7)
	await eixo(Vector2.RIGHT,10)
	await limite()
	conferir_oclusao(m.world.mundo.get_node("Moega"),false)
	await usar_broa("moer")
	assert(B.estado(s,B.MOAGEM)==1 and not s.inv.get("milho",0))
	await comparar("moendo")
	await eixo(Vector2.RIGHT,14)
	await eixo(Vector2.UP,6)
	await eixo(Vector2.RIGHT,19)
	await aguardar(B.MOAGEM)
	await limite()
	lotacao("fuba")
	await comparar("sacos")
	await usar_broa("levar")
	assert(s.inv.get("fuba",0)==2)
	await eixo(Vector2.LEFT,14)
	await eixo(Vector2.UP,4)
	await eixo(Vector2.LEFT,10)
	conferir_oclusao(m.world.mundo.get_node("Moega"),true)
	await eixo(Vector2.LEFT,8)
	await eixo(Vector2.DOWN,7)
	await eixo(Vector2.LEFT,3)
	await rua()

func padaria():
	await trecho(Vector2i(58,28))
	await entrar("padaria",13)
	await eixo(Vector2.UP,10)
	await eixo(Vector2.LEFT,12)
	await eixo(Vector2.UP,5)
	await manejar("adoçar")
	assert(s.prog.stats.has(B.MEL) and not s.inv.get("mel_serra",0))
	await eixo(Vector2.DOWN,6)
	var ponto:Dictionary=s.para_dict().duplicate(true)
	await fornada(false)
	await trecho(Vector2i(52,18))
	analogico(Vector2.RIGHT)
	await quadros(3)
	soltar()
	await quadros(8)
	var preco:int=s.gold
	for i in 2:
		await usar_broa("vender")
		await quadros(12)
	assert(s.gold==preco+720 and not s.inv.get("broa",0))
	await comparar("venda_mel")
	print("MEL_VENDIDO ",s.avatar," valor=",s.gold-preco)
	# Repetir a escolha a partir do mesmo ponto, sem acumular os ganhos.
	assert(s.de_dict(ponto)=="" and s.loc=="padaria" and s.gold==preco)
	m.world.redesenhar()
	await quadros(12)
	await eixo(Vector2.LEFT,6)
	await eixo(Vector2.LEFT,2)
	await eixo(Vector2.UP,5)
	await manejar("perfumar")
	assert(s.prog.stats.has(B.AROMA) and not s.inv.get("baunilha",0))
	await eixo(Vector2.DOWN,6)
	await fornada(true)
	# Ao sair, a missão de primeira venda também paga 40 moedas.
	assert(s.prog.missoes_ok.has("vender") and s.gold==preco+Orquidea.PRECO+40)
	assert(s.prog.stats.ouro_vendido==Orquidea.PRECO and not s.inv.get("broa_flor",0))
	await trecho(CASA)
	reabrir()

func fornada(perfume:bool):
	await eixo(Vector2.RIGHT if perfume else Vector2.LEFT,9)
	await limite()
	await usar_broa("assar")
	await aguardar(B.FORNO)
	var item:="broa_flor" if perfume else "broa"
	lotacao(item)
	var bolsa:Dictionary=s.inv.duplicate()
	s.inv[item]=N.Tx.MAX_PILHA-1
	assert(not B.usar(s,s.contexto()).ok and s.inv[item]==N.Tx.MAX_PILHA-1)
	assert(B.estado(s,B.FORNO)==2 and s.prog.stats.has(B.MEL))
	s.inv=bolsa
	await comparar("perfumada" if perfume else "mel")
	acao()
	acao()
	await quadros(14)
	assert(s.inv[item]==2 and not s.prog.stats.has(B.MEL) and not s.prog.stats.has(B.FORNO))
	if perfume: await conferir_produto("broa_flor")
	reabrir()
	await eixo(Vector2.RIGHT,12)
	await eixo(Vector2.DOWN,10)
	await eixo(Vector2.RIGHT,15)
	await eixo(Vector2.DOWN,12)
	if perfume:
		await eixo(Vector2.LEFT,9)
		await limite()
		await create_timer(1.25).timeout
		await comparar("balcao")
		var caixa:int=s.gold
		await manejar("encomenda")
		assert(s.gold==caixa+Orquidea.PRECO and s.prog.stats[Orquidea.PAGO]==s.day)
		await comparar("encomenda")
	await eixo(Vector2.RIGHT,16)
	await rua()

func quadros(q:int) -> void:
	for i in q:
		var direcao:Vector2=m.touch.vetor
		var origem:String=s.loc
		await super.quadros(1)
		if m.pausado and m.get_child(-1) is Main.Historia:
			var narrativa=m.get_child(-1)
			for pagina in 24:
				if not m.pausado: break
				narrativa.avancar()
			await process_frame
			if s.loc=="casa" or s.loc==origem: m.touch.vetor=direcao

func conferir_produto(item:String):
	var antes:Dictionary=s.inv.duplicate()
	m._abrir_menu("mochila")
	var menu=m.get_child(-1)
	await process_frame
	var botao=menu.corpo.find_child("slot_"+item,true,false)
	assert(botao!=null and botao.dados.icone and botao.dados.qtd==antes[item])
	botao.pressed.emit()
	await process_frame
	assert(menu.sel_item==item)
	await gravar(item)
	menu._ir("diario")
	await process_frame
	await gravar("diario_"+item)
	menu.fechar_menu()
	await process_frame
	await quadros(4)
	assert(antes==s.inv)
