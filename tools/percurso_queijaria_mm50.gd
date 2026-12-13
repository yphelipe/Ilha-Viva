extends SceneTree
## godot --headless --path godot -s "$PWD/tools/percurso_queijaria_mm50.gd"
## Dia 1 normal com insumos já na mochila. O resto passa pela tela, inclusive
## analógico, menus, cama e postos. Não escreve posição, mira, dia nem preços.
const F=preload("res://scripts/sim/farm_sim.gd")
const Q=F.Queijaria
const S=F.Secador
const CENA=preload("res://scenes/main.tscn")
## ROTA_AVATAR=feminino e TELA_MM50=16x9 selecionam o segundo cenário.
const JOY:=Vector2(52,214)
const NOMES:={Q.PRENSA:"prensa",Q.LOJA:"mercearia",Q.RANCHO:"rancho"}
var m:=CENA.instantiate()
var s:=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
var passos:=0
var quadros:=0
var acoes:=0
var contatos:=0
var receita:=0

func _init():
	call_deferred("rodar")

func dedo(p:Vector2,pressionado:bool,cancelado:=false):
	assert(root.get_visible_rect().has_point(p),str(p))
	var e:=InputEventScreenTouch.new()
	e.index=0
	e.position=p
	e.pressed=pressionado
	e.canceled=cancelado
	root.push_input(e,true)

func tocar(p:Vector2,cancelado:=false):
	dedo(p,true)
	dedo(p,false,cancelado)

func botao(id:String):
	await process_frame
	await process_frame
	var b:Button=m.find_child(id,true,false)
	assert(is_instance_valid(b) and b.is_visible_in_tree() and not b.disabled,id)
	var p:=b.get_global_transform_with_canvas()*(b.size*0.5)
	if id in ["mapa_lista","abrir_secador","abrir_queijaria","queijaria_voltar","secador_voltar"]:
		# Conservar o alvo até o fim do despacho, bloquear toque duplicado e
		# confirmar a remoção antes de procurar qualquer controle da nova página.
		var alvo:WeakRef=weakref(b)
		tocar(p)
		assert(is_instance_valid(b) and b.is_inside_tree() and b.disabled,id)
		tocar(p)
		await process_frame
		var antigo=alvo.get_ref()
		assert(antigo==null or not antigo.is_inside_tree(),id)
	else:
		tocar(p)

func quadro(dt:=4.0/70.0):
	m._process(dt)
	quadros+=1
	assert(s._pe_livre(s.pos),str([s.loc,s.pos,s.celula()]))

func andar(d:Vector2i,n:=4,distancia:=4.0):
	var origem:Vector2i=s.celula()
	var local:String=s.loc
	dedo(JOY,true)
	var e:=InputEventScreenDrag.new()
	e.index=0
	e.position=JOY+Vector2(d)*m.touch.RAIO
	root.push_input(e,true)
	assert(m.touch.vetor==Vector2(d))
	for i in n:
		var p:Vector2=s.pos
		quadro(distancia/70.0)
		if s.loc!=local:
			break
		assert(s.pos.distance_to(p)<=4.01)
	dedo(e.position,false)
	assert(m.touch.vetor==Vector2.ZERO)
	if n==4 and s.loc==local:
		assert(s.pos.distance_to(F._centro(origem+d))<0.01,str([origem,d,s.pos,s.contexto()]))
		passos+=1

func testar_balcao():
	var p:Vector2=s.pos
	var c:Vector2i=s.celula()
	andar(Vector2i.UP,3)
	assert(s.pos!=p and s.celula()==c)
	var contato:Vector2=s.pos
	andar(Vector2i.UP,1)
	assert(s.pos==contato and s._pe_livre(s.pos))
	andar(Vector2i.DOWN,3,(p.y-contato.y)/3.0)
	assert(s.pos.distance_to(p)<0.01 and s.facing=="baixo")
	contatos+=1

func guiar(c:Vector2i):
	var inicio:Vector2i=s.celula()
	var antes:=passos
	tocar(m.touch.rect_mapa.get_center())
	await botao("mapa_lista")
	if c==Vector2i(7,8):
		await botao("rota_casa")
	elif c==S.ESQ+Vector2i.UP:
		await botao("abrir_secador")
		if contatos==1:
			await botao("secador_voltar")
			await botao("abrir_secador")
		await botao("guia_secador")
		assert(s.guia.destino=="secador")
	else:
		await botao("abrir_queijaria")
		if contatos==0:
			await botao("queijaria_voltar")
			await botao("abrir_queijaria")
		await botao("queijaria_"+NOMES[c+Vector2i.UP])
		assert(s.guia.marca==c)
	await process_frame
	assert(not m.pausado and s.guia.distancias.get(c,-1)==0)
	for i in 200:
		if s.celula()==c:
			break
		var pista:String=s.guia.indicar(s)
		if pista=="Espere a passagem liberar":
			quadro(0.1)
			continue
		var partes:=pista.split(" · ")
		assert(partes.size()==3,pista)
		var d:Vector2i=s.guia.RUMOS.find_key(partes[1])
		andar(d)
		assert(s.loc=="fazenda")
	assert(s.celula()==c and s.guia.indicar(s).begins_with("Chegou"),str([s.celula(),c]))
	if NOMES.has(c+Vector2i.UP):
		testar_balcao()
	print("TRECHO ",inicio," -> ",c," passos=",passos-antes," dia=",s.day)
	quadro()
	m.world.camera.force_update_scroll()

func dormir_em_casa(noites:int):
	await guiar(Vector2i(7,8))
	andar(Vector2i.UP)
	assert(s.loc=="casa" and s.celula()==Vector2i(8,9))
	for i in 3: andar(Vector2i.UP)
	for i in 5: andar(Vector2i.LEFT)
	for i in noites:
		andar(Vector2i.UP,1)
		assert(s.contexto().tipo=="dormir")
		var dia:int=s.day
		tocar(m.touch.rect_a.get_center())
		quadro()
		assert(s.day==dia+1 and s.loc=="casa")
		if noites==2:
			assert(Q.estado(s)==("curando" if i==0 else "pronto"))
		else:
			assert(S.estado(s)=="pronto")
		# Uma única etiqueta serve a manhã inteira. Conferir as linhas da
		# página que o jogador vê, inclusive a ausência de avisos prematuros.
		var aviso:Label=m.hud.boletim
		assert(aviso.is_visible_in_tree() and s.data_texto() in aviso.text,aviso.text)
		var prefixo:String="Queijo pronto na prensa" if noites==2 else "Secador · "
		var ocorrencias:=0
		for linha in aviso.text.split("\n"):
			if linha.begins_with(prefixo):
				ocorrencias+=1
		assert(ocorrencias==(1 if noites==1 or i==1 else 0),aviso.text)
		assert(Rect2(Vector2.ZERO,m.hud.raiz.size).encloses(aviso.get_rect()))
		assert(not aviso.get_rect().intersects(m.hud._topo))
		for filho in m.hud.raiz.get_children():
			if filho!=aviso and filho is Label and filho.visible:
				assert(not prefixo in filho.text,filho.text)
		var manha:=F.new()
		assert(manha.carregar(m.save_path)=="" and manha.day==s.day)
		assert(manha.prog.stats==s.prog.stats and manha.inv==s.inv)
	for i in 5: andar(Vector2i.RIGHT)
	for i in 5: andar(Vector2i.DOWN)
	assert(s.loc=="fazenda" and s.celula()==s.lay.spawn)
	quadro()

func acionar(c:Vector2i,esperado:String):
	var cais:=c in [S.ESQ,S.DIR]
	assert(s.celula()==c+(Vector2i.UP if cais else Vector2i.DOWN))
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
	var antes:Dictionary=s.para_dict().duplicate(true)
	tocar(p,true)
	assert(antes==s.para_dict())
	tocar(p)
	assert((S.estado(s) if cais else Q.estado(s))==esperado,str([c,esperado,s.contexto()]))
	var depois:Dictionary=s.para_dict().duplicate(true)
	tocar(p)
	tocar(m.touch.rect_a.get_center())
	assert(depois==s.para_dict())
	for i in 7: quadro()
	assert(m.hud.lbl_ouro.text=="%d moedas"%s.gold)
	acoes+=1

func abrir(insumos:Dictionary):
	var largura:=480 if OS.get_environment("TELA_MM50")=="16x9" else 585
	root.content_scale_size=Vector2i(largura,270)
	root.size=2*root.content_scale_size
	s.avatar="feminino" if OS.get_environment("ROTA_AVATAR")=="feminino" else "masculino"
	s.inv.merge(insumos,true)
	m.save_path="user://percurso_mm50_%d.json"%OS.get_process_id()
	assert(s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	await process_frame
	for b in m.titulo.find_children("*","Button",true,false):
		if b.text=="Continuar":
			tocar(b.get_global_transform_with_canvas()*(b.size*0.5))
			break
	await process_frame
	s=m.sim
	assert(not m.pausado and s.celula()==s.lay.spawn and s.day==1)
	quadro()
	tocar(m.hud._rect_slot(F.Defs.TOOLS.find("mao"),m.hud.raiz.size).get_center())
	assert(s.tool_name()=="mao")

func encerrar():
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	m.queue_free()
	await process_frame
	await create_timer(0.35).timeout

func rodar():
	await abrir({"queijo_fresco":2,"madeira":2,"pedra":1})
	for destino in [Q.LOJA,Q.RANCHO]:
		await guiar(Q.PRENSA+Vector2i.DOWN)
		if destino==Q.LOJA:
			acionar(Q.PRENSA,"livre")
			assert(s.inv.madeira==0 and s.inv.pedra==0)
		acionar(Q.PRENSA,"curando")
		await dormir_em_casa(2)
		await guiar(Q.PRENSA+Vector2i.DOWN)
		acionar(Q.PRENSA,"cesta")
		await guiar(destino+Vector2i.DOWN)
		var ouro:int=s.gold
		var racao:int=s.inv.racao
		var valor:int=s.valor_item(Q.QUEIJO,1)+(44 if destino==Q.LOJA else 12)
		acionar(destino,"livre")
		ouro+=valor
		receita+=valor
		assert(s.prog.stats.ouro_vendido==receita and s.prog.stats.receita_processado==receita)
		assert(s.gold==ouro and s.inv.racao==racao+(0 if destino==Q.LOJA else 8))
		print("ENTREGA ",NOMES[destino]," ouro=",valor," saldo=",ouro," racao=",s.inv.racao)
		assert(m._salvar_sessao())
		var salvo:=F.new()
		assert(salvo.carregar(m.save_path)=="" and salvo.inv==s.inv and salvo.gold==ouro)
		assert(salvo.prog.stats==s.prog.stats and salvo.celula()==s.celula())
	assert(acoes==7 and contatos==6 and s.inv.queijo_fresco==0 and s.prog.stats[Q.TOTAL]==2 and s.day==5)
	await encerrar()
	print("PERCURSO_QUEIJARIA_MM50_OK passos=",passos," quadros=",quadros," acoes=",acoes," contatos=",contatos," avatar=",s.avatar," tela=",root.size)
	quit()
