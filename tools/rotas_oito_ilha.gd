extends "carreira_m10.gd"
## Dez ligações e vinte sentidos em dois dias, mais um dia de serviços.
## Da criação ao sono por controles, sem editar posição, tempo nem inventário.
## Cada execução joga só por um controle na rua. Portas e menus recebem toques.
const Arte = preload("res://scripts/art.gd")
const Trilhas = preload("res://scripts/ui/trilhas_ilha.gd")
const VOLTAS := [[0,1,7,6,5,6,7,1,2,1,0],[0,5,0,3,4,3,2,3,1,3,0]]
const NORTE := [Vector2i(36,19),Vector2i(39,17),Vector2i(39,13),Vector2i(39,8),Vector2i(40,2),Vector2i(59,2),
	Vector2i(68,2),Vector2i(80,3),Vector2i(93,5),Vector2i(94,10),Vector2i(99,11)]
var pelo_norte:=0
var controle:=OS.get_environment("ROTA_CONTROLE")
var percorridos:={}
var celulas:=0
var quadros:=0
var via:Array[Vector2i]=[]
var ponte:=0
var recuos:=0
var dia_rota:=0

func polo(i:int)->Vector2i:
	return Trilhas.celula(s,i)

func abrir_carta():
	var p:Vector2=m.touch.rect_mapa.get_center()
	if m.hud.minimapa!=null and m.hud.minimapa.visible:p=m.hud.minimapa.get_global_rect().get_center()
	tocar(p)
	await process_frame
	await process_frame
	assert(m.pausado and m.get_child(-1).aba=="mapa")

func orientar(i:int,botao_destino:String,destino:Vector2i):
	var antes:=s.para_dict().duplicate(true)
	var pe:=s.pos
	await abrir_carta()
	await escolher("mapa_trilhas")
	await escolher("trilha_"+Trilhas.POLOS[i])
	await escolher(botao_destino)
	assert(not m.pausado and s.pos==pe and antes==s.para_dict())
	assert(s.guia.distancias.get(destino,-1)==0,str([i,botao_destino,s.guia.destino,s.guia.marca,destino]))
	m._process(0.0)

func passo_rota(dt:float):
	var pe:=s.pos
	var c:=s.celula()
	m._process(dt)
	quadros+=1
	assert(s.day==dia_rota and s.loc=="fazenda" and not m.pausado,str([s.day,s.hora_texto(),s.loc,s.celula(),m.pausado]))
	assert(s.pos.distance_to(pe)<=70*dt+.01 and s._pe_livre(s.pos),str([pe,s.pos,s.celula()]))
	if c!=s.celula():
		assert(c.distance_squared_to(s.celula())==1)
		via.append(s.celula())
		celulas+=1
	if quadros%16==0:await process_frame

func rumo()->Vector2i:
	var guia:String=s.guia.indicar(s)
	for d:Vector2i in Guia.RUMOS:
		if (" · "+Guia.RUMOS[d]+" · ") in guia:return d
	assert(guia=="Espere a passagem liberar",str([s.celula(),guia]))
	return Vector2i.ZERO

func pelo_analogico(fim:Vector2i):
	var base:Vector2=m.touch.centro_direcional()
	dedo(base,true)
	for trecho in 230:
		if s.celula()==fim:break
		var d:=rumo()
		var alvo:=Farm._centro(s.celula()+d)
		var e:=InputEventScreenDrag.new()
		e.position=base+s.pos.direction_to(alvo)*46
		root.push_input(e,true)
		if d==Vector2i.ZERO:
			await passo_rota(.1)
			continue
		for i in 6:
			var falta:=s.pos.distance_to(alvo)
			if falta<.05:break
			await passo_rota(minf(.1,falta/70.0))
	dedo(base,false)
	assert(m.touch.vetor==Vector2.ZERO)

func barreira(d:Vector2i):
	var de:=s.celula()
	var antes:=s.pos
	var alvo:=de+d
	assert(s.lay.bloqueada(alvo) and not s._pe_livre(Farm._centro(alvo)))
	if controle=="toque":
		# O poço, a face da gruta e o mar não são alvos de marcha.
		var p:=tela(alvo)-Vector2(0,6)
		assert(not m.touch.rect_a.has_point(p) and not m.touch.rect_b.has_point(p))
		tocar(p)
		await passo_rota(.1)
		assert(m.trajeto.pontos.is_empty() and s.pos==antes)
	else:
		var base:Vector2=m.touch.centro_direcional()
		dedo(base,true)
		var e:=InputEventScreenDrag.new()
		e.position=base+Vector2(d)*46
		root.push_input(e,true)
		assert(m.touch.vetor.dot(Vector2(d))>.9)
		for i in 5:await passo_rota(.1)
		dedo(base,false)
		assert(m.touch.vetor==Vector2.ZERO and s.pos.distance_to(antes)<16)
	assert(s.celula()==de and s._pe_livre(s.pos))
	recuos+=1
	print("COLISAO ",de," em direção a ",alvo," ",controle)

func proximo_toque(d:Vector2i)->Vector2i:
	# Apontar o próximo chão visível, sem atravessar a tela com um toque.
	# Em um desvio ocupado, o primeiro passo indicado pelo guia tem prioridade.
	m.world.camera.force_update_scroll()
	var c:=s.celula()
	var alvo:=c+d
	var corpos:=s._corpos_exteriores()
	var dist:Dictionary=s.guia.distancias
	for i in 5:
		if alvo in NORTE or dist[alvo]==0 or dist[alvo]>=dist[c]:break
		c=alvo
		for r:Vector2i in Guia.RUMOS:
			if dist.get(c+r,-1)!=dist[c]-1 or not s.guia._livre(s,c,c+r,corpos):continue
			var p:Vector2=m.world.get_global_transform_with_canvas()*Farm._centro(c+r)
			if Rect2(112,0,350,209).has_point(p) and m.hud.slot_em(p)<0 and not m.hud.tocou_mini(p):alvo=c+r
			break
		if c==alvo:break
	return alvo

func por_toque(fim:Vector2i):
	for trecho in 175:
		if s.celula()==fim:break
		var d:=rumo()
		if d==Vector2i.ZERO:
			await passo_rota(.1)
			continue
		var inicio:=s.celula()
		var alvo:=proximo_toque(d)
		tocar(tela(alvo))
		for i in 70:
			await passo_rota(.1)
			if m.trajeto.pontos.is_empty():break
		assert(m.trajeto.pontos.is_empty() and s.celula()!=inicio,str([s.hora_texto(),inicio,alvo,tela(alvo),s.celula(),s.guia.indicar(s),s.loc]))

func seguir(i:int,j:int):
	assert(s.celula()==polo(i) and j in Trilhas.vizinhos(i) and not percorridos.has(Vector2i(i,j)))
	dia_rota=s.day
	await orientar(i,"ligacao_"+Trilhas.POLOS[j],polo(j))
	assert(s.guia.destino==(Guia.MARCA if j==4 else Trilhas.POLOS[j]))
	var minimo:=await trecho(polo(j))
	var cruzou:=false
	for c in via:
		if c.x==42 and c.y in [20,21]:
			cruzou=via.has(Vector2i(43,20)) or via.has(Vector2i(43,21))
	if (i==0 and j==1) or (i==1 and j==0):
		assert(cruzou,str(via))
		for x in [42,43]:
			for y in [19,22]:
				assert(s.lay.terreno(Vector2i(x,y))=="w" and not s._pe_livre(Farm._centro(Vector2i(x,y))))
		ponte+=1
	if (i==0 and j==3) or (i==3 and j==0):
		var ordem:=NORTE.duplicate()
		if i==3:ordem.reverse()
		var ultimo:=-1
		for c:Vector2i in ordem:
			ultimo=via.find(c,ultimo+1)
			assert(ultimo!=-1,str([c,via]))
		pelo_norte+=1
		assert(not cruzou)
		print("TRILHA_NORTE ",ordem)
	print("TRILHA ",Trilhas.POLOS[i]," > ",Trilhas.POLOS[j]," ",s.celula()," ",s.hora_texto()," minimo=",minimo," passos=",via.size()-1," ponte=",cruzou)
	percorridos[Vector2i(i,j)]=true
	if j==4:await barreira(Vector2i.UP)
	if j==4 or (i==7 and j==6):await recarregar(false)

func trecho(fim:Vector2i)->int:
	var de:=s.celula()
	via.assign([de])
	assert(s.guia.distancias.has(de),str([de,fim]))
	var minimo:int=s.guia.distancias[de]
	if controle=="toque":await por_toque(fim)
	else:await pelo_analogico(fim)
	m._process(0.0)
	assert(s.celula()==fim and via.size()-1>=minimo and s._pe_livre(s.pos),str([via,fim]))
	assert("Chegou" in m.hud.lbl_guia.text,m.hud.lbl_guia.text)
	return minimo

func placa(i:int,id:String,fim:Vector2i):
	var de:=s.celula()
	await orientar(i,"trilha_"+id,fim)
	var minimo:=await trecho(fim)
	print("TRILHA_EXTRA ",de," > ",fim," ",s.hora_texto()," minimo=",minimo," passos=",via.size()-1)

func procurar_mercearia():
	await abrir_carta()
	var mapa=m.get_child(-1).corpo.get_node("MapaIlha")
	tocar(mapa.global_position+mapa.tela(LUCIA))
	await process_frame
	await process_frame
	assert(mapa.previa.destino=="mercearia")
	await escolher("mapa_guiar")
	assert(not m.pausado and s.guia.destino=="mercearia")
	await trecho(LUCIA)

func ler_farol():
	# A aproximação por baixo define o olhar sem alterar posição ou direção.
	var mochila:=s.inv.duplicate(true)
	var saldo:=s.gold
	for pe:Vector2i in [Vector2i(5,4),Vector2i(2,6)]:
		await andar(pe+Vector2i.DOWN,"farol",pe+Vector2i.DOWN)
		await andar(pe,"farol",pe)
		var item:=pe+Vector2i.UP
		assert(s.alvo()==item and not s._pe_livre(Farm._centro(item)))
		var alvo:=s.contexto()
		assert(alvo.tipo=="ler" and alvo.ok and not alvo.texto.is_empty(),str(alvo))
		tocar(m.touch.rect_a.get_center())
		await passar(5)
		var l:Label=m.hud.leitura
		assert(l.is_visible_in_tree() and alvo.texto in l.text and root.get_visible_rect().encloses(l.get_global_rect()),str([l.visible,l.text,l.get_global_rect()]))
		assert(not m.hud.rotulo_ctx.visible, "O aviso de ação cobre o objeto durante a leitura")
		assert(s.celula()==pe and s.inv==mochila and s.gold==saldo)
		print("FAROL_LEITURA ",item," ",l.text)

func visitar(local:String):
	var p:Dictionary=s.lay.portal_sala(local)
	assert(not p.is_empty() and s.celula()==p.retorno and s.lay.sala_aberta(local,s.minute),str([p,s.celula(),s.hora_texto()]))
	var fachada:="venda_verde_1712" if local=="mercearia" else "farol_1712"
	assert(p.portas.size()==(2 if local=="mercearia" else 1))
	for porta:Vector2i in p.portas:
		var corpo:Sprite2D=m.world.objetos_nodes[p.obj].get_child(-1)
		assert(corpo.is_visible_in_tree() and corpo.scale==Vector2.ONE)
		assert(corpo.texture==Arte.tex("sprites/"+fachada))
		assert(not s.lay.bloqueada(porta) and not s.lay.bloqueada(porta+Vector2i.DOWN))
		assert(s.lay.bloqueada(porta+Vector2i.UP) and s.lay.gatilho(porta).tipo=="sala:"+local)
		await andar(porta,local,p.entrada)
		assert(not corpo.is_visible_in_tree())
		await recarregar(false)
		assert(s.loc==local and s.celula()==p.entrada)
		var sala:Node2D=m.world._salas_nodes[local]
		var interior:Sprite2D=sala.get_child(1)
		assert(interior.is_visible_in_tree() and interior.texture!=null and interior.scale==Vector2.ONE)
		if local=="farol":
			assert(interior.texture.get_size()==Vector2(176,160))
			var pecas:Array=m.world._moveis_nodes[local]
			assert(pecas.size()==2)
			for k in pecas.size():
				var nome:String=["lente","cartas"][k]
				assert(pecas[k].is_visible_in_tree() and pecas[k].scale==Vector2.ONE)
				assert(pecas[k].texture==Arte.tex("sprites/torre_"+nome+"_1712"))
			await ler_farol()
		await andar(p.entrada+Vector2i.DOWN,"fazenda",p.retorno)
		assert(not sala.is_visible_in_tree() and m.world.objetos_nodes[p.obj].is_visible_in_tree())
		print("SOLEIRA ",local," ",porta," entrada=",p.entrada," volta=",s.celula()," ",s.hora_texto())

func leste():
	dia_rota=s.day
	await placa(1,"guiar",polo(1))
	await placa(2,"moinho",Vector2i(75,8))
	await placa(1,"poco",Trilhas.POCO)
	await barreira(Vector2i.UP)
	await procurar_mercearia()
	await visitar("mercearia")
	await placa(7,"farol",Trilhas.FAROL)
	await visitar("farol")
	await placa(7,"pier",Trilhas.PIER)
	await barreira(Vector2i.DOWN)
	await placa(0,"guiar",polo(0))

func amanhecer():
	await andar(Vector2i(7,7),"casa",s.lay.portal_sala("casa").entrada)
	await noite()
	await recarregar(true)
	await sair()
	assert(s.loc=="fazenda" and s._pe_livre(s.pos))

func rodar():
	var tempo:=Time.get_ticks_msec()
	assert(controle in ["analogico","toque"] and avatar in ["feminino","masculino"])
	root.size=Vector2i(585,270)
	await process_frame
	slot="user://rotas_oito_%d.json"%OS.get_process_id()
	seed(1712)
	await criar()
	await ferramenta("mao")
	for volta in VOLTAS:
		if s.celula()!=polo(0):await andar(polo(0),"fazenda",polo(0))
		for k in range(1,volta.size()):await seguir(volta[k-1],volta[k])
		await amanhecer()
	assert(percorridos.size()==20 and Trilhas.LIGACOES.size()==10 and recargas==4 and s.day==3 and ponte==2 and pelo_norte==2)
	await leste()
	await amanhecer()
	assert(s.day==4 and recargas==8 and recuos==3 and s.lay.mundo.destinos.size()==50)
	assert(Arte.faltando.is_empty(),str(Arte.faltando))
	await preload("encerrar_m08.gd").liberar(m)
	print("ROTAS_OITO_OK ",avatar," ",controle," sentidos=",percorridos.size()," celulas=",celulas," ponte=",ponte," norte=",pelo_norte," colisoes=",recuos," quadros=",quadros," recargas=",recargas," ms=",Time.get_ticks_msec()-tempo)
	quit()
