extends "rota_pesqueiro.gd"
## M05 • duas carreiras independentes, cada uma por toque e analógico.
## Sem teletransporte, colheita pré-plantada ou injeção de insumos.
## ROTA_AVATAR=feminino|masculino ROTA_CONTROLE=analogico|toque
## COSTA_OUT opcional. Rodar com viewport 1170x540 e XDG_DATA_HOME isolado.
const Apoio = preload("res://scripts/world/apoio_solo.gd")
var controle:=OS.get_environment("ROTA_CONTROLE")
var toques_sala:=0
var arrastos:=0
var recargas:=0
var passos_rota:=0
var erro_pe:=0.0
var maior_passo:=0.0

func comparar_hud(nome:String):
	if DisplayServer.get_name()!="headless":
		await super.comparar_hud(nome)
		return
	# Motor sem render na CI. Mesmos 2 × 6 + 5 quadros das capturas.
	await quadros(17)
	assert(m.hud.visible and m.touch.visible)

func registrar_pe(pe:Vector2, local:String):
	if local!=s.loc: return
	var sprite:Sprite2D=m.world.jogador
	assert(m.hud.visible and m.touch.visible and sprite.visible and s._pe_livre(s.pos))
	var apoio:float=sprite.position.y+sprite.offset.y+Apoio.linha(sprite.texture)
	erro_pe=maxf(erro_pe,absf(apoio-m.world.pos_visual(s.pos).y))
	maior_passo=maxf(maior_passo,pe.distance_to(s.pos))
	assert(erro_pe<=1.01 and maior_passo<=3.9,str([local,pe,s.pos,erro_pe,maior_passo]))
	passos_rota+=1

func avancar():
	var pe:Vector2=s.pos
	var local:String=s.loc
	await quadros(1)
	registrar_pe(pe,local)

func tocar_piso(c:Vector2i)->bool:
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
	if not root.get_visible_rect().has_point(p) or m.touch.seletor_slot.call(p)>=0: return false
	dedo(p,true)
	dedo(p,false)
	if s.loc=="fazenda": toques+=1
	else: toques_sala+=1
	return not m.trajeto.pontos.is_empty()

func rumo(guia:Object,alcance:int)->Vector2i:
	var alvo:Vector2i=s.celula()
	for i in alcance:
		if guia.distancias[alvo]==0: break
		for d:Vector2i in GUIA.RUMOS:
			if guia.distancias.get(alvo+d,-1)==guia.distancias[alvo]-1:
				alvo+=d
				break
	return alvo

func trecho(fim:Vector2i,_travessia:="") -> void:
	assert(s.loc=="fazenda" and s.tool_name()=="mao")
	var guia=GUIA.new()
	guia.marcar(s,fim)
	assert(guia.distancias.has(s.celula()),str([s.celula(),fim]))
	if controle=="toque":
		for i in 60:
			if s.celula()==fim: break
			for alcance in [10,8,6,4,3,2,1]:
				if tocar_piso(rumo(guia,alcance)): break
			assert(not m.trajeto.pontos.is_empty(),str([s.celula(),fim]))
			for j in 160:
				if m.trajeto.pontos.is_empty(): break
				await avancar()
	else:
		var origem:=Vector2(52,root.get_visible_rect().size.y-56)
		dedo(origem,true)
		for i in 1600:
			if s.celula()==fim and s.pos.distance_to(s._centro(fim))<2.2: break
			var alvo:Vector2=s._centro(rumo(guia,1))
			var movimento:=InputEventScreenDrag.new()
			movimento.position=origem+s.pos.direction_to(alvo)*48
			m.touch._input(movimento)
			arrastos+=1
			await avancar()
		soltar()
	await quadros(3)
	assert(s.celula()==fim and s._pe_livre(s.pos) and m.trajeto.pontos.is_empty(),str([s.celula(),fim]))
	print("M05_TRECHO ",s.avatar," ",controle," ",s.day," ",s.hora_texto()," ",fim)

func eixo(dir:Vector2,alvo:int):
	var destino:Vector2i=s.celula()
	if dir.x: destino.x=alvo
	else: destino.y=alvo
	if destino==s.celula(): return
	if controle=="toque":
		var posto:bool=(s.loc=="moinho" and destino in [Vector2i(10,7),Vector2i(19,6)]) or (s.loc=="padaria" and destino==Vector2i(9,6))
		var estoque:Dictionary=s.inv.duplicate()
		if posto:
			# Interromper a aproximação não deve acionar o posto depois.
			assert(tocar_piso(destino+Vector2i.UP))
			await avancar()
			analogico(Vector2.DOWN)
			await avancar()
			soltar()
			await quadros(4)
			assert(m.trajeto.pontos.is_empty() and s.inv==estoque)
		assert(tocar_piso(destino+Vector2i.UP if posto else destino),str([s.loc,s.celula(),destino]))
		for i in 180:
			if m.trajeto.pontos.is_empty(): break
			await avancar()
		assert(s.inv==estoque,"aproximar não processa")
	else:
		analogico(dir)
		for i in 100:
			var pos:float=s.pos.x if dir.x else s.pos.y
			if (pos-alvo*16-8)*(dir.x+dir.y)>=-1: break
			await avancar()
		soltar()
	await quadros(2)
	assert(s.celula()==destino and s._pe_livre(s.pos),str([s.loc,s.pos,destino]))
	print("M05_DENTRO ",s.loc," ",destino," ",controle)

func entrar(local:String,linha:int):
	if controle=="analogico":
		await super.entrar(local,linha)
	else:
		var alvo:Vector2i=s.celula()+Vector2i.UP
		assert(tocar_piso(alvo),str([s.celula(),alvo]))
		await transpor(local,Vector2i(s.lay.salas[local].spawn[0],linha))
	assert(s.loc==local and s._pe_livre(s.pos))

func rua():
	if controle=="analogico":
		await super.rua()
	else:
		var sala:Dictionary=s.lay.salas[s.loc]
		var limiar:Vector2i=Vector2i(sala.saida[0][0],sala.saida[0][1])
		assert(tocar_piso(limiar),str([s.loc,s.celula(),limiar]))
		await transpor("fazenda",Vector2i(sala.fora[0],sala.fora[1]))
		conferir_save()

func usar_broa(id:String):
	if controle=="analogico" or id=="vender":
		await super.usar_broa(id)
		return
	var ctx:Dictionary=s.contexto()
	var alvo:Vector2i=s.celula()+Vector2i.UP
	var saldo:int=s.gold
	assert(ctx.op==id and ctx.ok and ctx.alvo==alvo)
	for i in 2:
		tocar_piso(alvo)
	await quadros(12)
	assert(s.gold==saldo and s.contexto().get("op")!=id and m.trajeto.pontos.is_empty())
	assert(not B.usar(s,ctx).ok)
	await lote_salvo()
	print("M05_DUPLO ",s.loc," ",alvo," ",id," ",s.hora_texto())

func lote_salvo():
	var pos:Vector2=s.pos
	conferir_save()
	assert(s.carregar(arquivo)=="")
	m.world.redesenhar()
	m.touch.limpar_entrada()
	await quadros(4)
	assert(s.pos.distance_to(pos)<0.5 and m.trajeto.pontos.is_empty())
	recargas+=1

# Reproduzir o limite de pilha da rota_broa em uma cópia descartável.
# A carreira que circula pelo mapa nunca recebe esses produtos.
func lotacao(id:String):
	var cheia=F.new()
	assert(cheia.de_dict(s.para_dict().duplicate(true))=="")
	var estado:Dictionary=cheia.prog.stats.duplicate()
	cheia.inv[id]=B.Tx.MAX_PILHA
	var ctx:Dictionary=cheia.contexto()
	assert(ctx.tipo=="broa" and not B.usar(cheia,ctx).ok)
	assert(cheia.prog.stats==estado and cheia.inv[id]==B.Tx.MAX_PILHA)

func duas_portas():
	await trecho(Vector2i(20,10))
	await tocar(s.lay.PORTEIRA)
	assert(s.lay.porteira_aberta)
	await trecho(Vector2i(18,10))
	await trecho(PORTA)
	var bolsa:Dictionary=s.inv.duplicate()
	if controle=="analogico":
		await entrar("aviario",9)
		await eixo(Vector2.UP,7)
		await limite()
		assert(s.contexto().rotulo=="Cocho")
		await eixo(Vector2.RIGHT,12)
		await eixo(Vector2.UP,4)
		await limite()
		assert(s.contexto().rotulo.begins_with("Poleiro"))
		await eixo(Vector2.LEFT,3)
		await limite()
		assert(s.contexto().rotulo=="Ninhos")
		await eixo(Vector2.DOWN,7)
		await eixo(Vector2.RIGHT,7)
		await rua()
		assert(s.celula()==PORTA)
	else: await abrigo()
	await trecho(Vector2i(19,8))
	await mirar()
	assert(s.contexto().rotulo=="Cocho vazio")
	tocar_abrigo(316,120)
	await quadros(10)
	await trecho(Vector2i(21,8))
	await limite()
	assert(s.loc=="fazenda" and s.contexto().rotulo.begins_with("Portinhola"))
	tocar_abrigo(343,124)
	await quadros(10)
	assert(s.loc=="fazenda" and s.celula()==Vector2i(21,8) and s.inv==bolsa)
	await lote_salvo()
	print("M05_PORTAS_OK ",s.avatar," ",controle)

func padaria_simples():
	await trecho(Vector2i(58,28))
	await comparar("padaria")
	await entrar("padaria",13)
	await rua()
	await lote_salvo()
	assert(s.inv.fuba==2 and s.celula()==Vector2i(58,28))
	await entrar("padaria",13)
	await eixo(Vector2.UP,10)
	await eixo(Vector2.LEFT,12)
	await eixo(Vector2.UP,6)
	await eixo(Vector2.LEFT,3)
	await eixo(Vector2.RIGHT,9)
	await limite()
	assert(s.contexto().op=="assar")
	await usar_broa("assar")
	await lote_salvo()
	assert(B.estado(s,B.FORNO)==1 and s.inv.get("fuba",0)==0)
	await comparar("forno")
	await aguardar(B.FORNO)
	lotacao("broa")
	await usar_broa("tirar")
	await lote_salvo()
	assert(s.inv.broa==1 and not s.prog.stats.has(B.FORNO))
	await eixo(Vector2.RIGHT,12)
	await eixo(Vector2.DOWN,10)
	await eixo(Vector2.RIGHT,15)
	await eixo(Vector2.DOWN,12)
	await eixo(Vector2.LEFT,9)
	await limite()
	assert(s.contexto().tipo=="ler")
	await comparar("balcao")
	await eixo(Vector2.RIGHT,16)
	await rua()
	assert(s.celula()==Vector2i(58,28))
	await trecho(Vector2i(52,18))
	analogico(Vector2.RIGHT)
	await quadros(3)
	soltar()
	await quadros(8)
	var valor:int=s.contexto().preco
	var saldo:int=s.gold
	await usar_broa("vender")
	await lote_salvo()
	assert(s.gold==saldo+valor and s.inv.get("broa",0)==0 and s.contexto().tipo!="broa")
	print("M05_VENDA_OK ",s.avatar," ",controle," valor=",valor)

func rodar():
	assert(controle in ["analogico","toque"])
	var avatar:=OS.get_environment("ROTA_AVATAR")
	assert(avatar in ["feminino","masculino"])
	var modo:="historia" if avatar=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=avatar
	arquivo="user://m05_"+avatar+"_"+controle+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	assert(s.lay.mundo.destinos.size()==50 and s.gold==250)
	await comparar("varanda")
	await trecho(Vector2i(9,14))
	await mirar()
	await comparar("canteiro")
	await duas_portas()
	await trecho(Vector2i(47,17))
	esperar(485)
	assert(s.comprar("semente_milho",true).ok and s.gold==110)
	await horta()
	for dia in 6: await amanhecer()
	assert(s.day==7 and s.inv.milho==3)
	await trecho(Vector2i(75,8))
	await entrar("moinho",9)
	await rua()
	await lote_salvo()
	assert(s.inv.milho==3 and s.celula()==Vector2i(75,8))
	await moagem()
	await lote_salvo()
	assert(s.celula()==Vector2i(75,8) and s.inv.fuba==2)
	await padaria_simples()
	await trecho(CASA)
	await lote_salvo()
	var casa:Dictionary=s.lay.portal_sala("casa")
	if controle=="toque":
		assert(tocar_piso(Vector2i(7,7)))
		await transpor("casa",casa.entrada)
		assert(tocar_piso(Vector2i(8,11)))
		await transpor("fazenda",casa.retorno)
	else:
		# O capítulo de primeira venda limpa a entrada ao abrir a página.
		# Soltar o analógico antes de avançar o texto, sem reinjetar direção.
		analogico(Vector2.UP)
		for i in 24:
			m._process(0.05)
			if s.loc=="casa": break
		soltar()
		await quadros(8)
		assert(not m.pausado and s.loc=="casa" and s.celula()==casa.entrada)
		await rua()
	assert(s.avatar==avatar and s.day==7 and s.celula()==casa.retorno)
	assert(s.prog.stats.ouro_vendido==360 and "vender" in s.prog.missoes_ok)
	var pago:int=s.gold
	await lote_salvo()
	assert(pago==590 and s.gold==pago and not s.inv.get("broa",0))
	print("M05_ROTA_OK ",avatar," ",modo," ",controle," passos=",passos_rota,
		" max_passo=",maior_passo," erro_pe=",erro_pe," recargas=",recargas,
		" toques_rua=",toques," toques_sala=",toques_sala," arrastos=",arrastos," ouro=",s.gold)
	await encerrar()
	quit()
