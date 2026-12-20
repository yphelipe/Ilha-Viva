extends "ciclo_m09.gd"
## M10 · Carreira criada pelos botões normais. Só o jogo movimenta o personagem,
## recebe moedas, confirma as obras, salva e entrega os animais no amanhecer.
## ROTA_AVATAR=feminino|masculino, --resolution 585x270 e XDG_DATA_HOME isolado.
## M10_SLOTS guarda o save junto à Lúcia. M10_RETORNO aceita esse arquivo para
## repetir só a compra. Com janela, M10_OUT grava vistas e M10_FILME grava a 20 Hz.
const Guia = preload("res://scripts/sim/guia_mundo.gd")
const POMAR := [Vector2i(23,4),Vector2i(27,3),Vector2i(30,4),Vector2i(34,4),Vector2i(32,9),Vector2i(27,10)]
const LUCIA := Vector2i(50,18)
const BENTO := Vector2i(69,19)
const OBRA := Vector2i(6,33)
const CUSTO := 600 + 4 * 72 + 4 * 84 + 900 + 300 + 1100
var slots := OS.get_environment("M10_SLOTS")
var saida := OS.get_environment("M10_OUT")
var passos := 0

func registrar(id:String):
	if saida.is_empty(): return
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.save_png(saida.path_join(id+".png"))==OK)

func salvar_na_loja():
	assert(m._salvar_sessao())
	if not slots.is_empty():
		var destino:=slots.path_join(avatar+".json")
		assert(not FileAccess.file_exists(destino))
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(slot),destino)==OK)
	print("M10_SLOT ",avatar," ",s.day," ",s.hora_texto()," ",s.loc," ",s.celula()," alvo=",s.alvo()," ouro=",s.gold," ",s.entregas)

func marcha():
	var pe:=s.pos
	var local:=s.loc
	m._process(PASSO)
	if local==s.loc:
		assert(pe.distance_to(s.pos)<=3.9 and s._pe_livre(s.pos),str([local,pe,s.pos]))
		if s.pos!=pe:passos+=1

func pulso():
	marcha()
	await foto()
	if m.pausado:await passar(1)

func frente():
	var origem:Vector2=m.touch.centro_direcional()
	dedo(origem,true)
	var e:=InputEventScreenDrag.new()
	e.position=origem+Vector2.UP*48
	root.push_input(e,true)
	assert(m.touch.vetor.y < -0.94)
	await pulso()
	dedo(origem,false)
	await passar(2)
	assert(s.facing=="cima" and m.touch.vetor==Vector2.ZERO)

func ate(destino:Vector2i):
	assert(s.loc=="fazenda" and s.tool_name()=="mao")
	var g:=Guia.new()
	g.marcar(s,destino)
	for trecho in 80:
		if s.celula()==destino:break
		assert(g.distancias.has(s.celula()),str([s.celula(),destino]))
		var proximo:=s.celula()
		for i in 2:
			if proximo==destino:break
			for r:Vector2i in Guia.RUMOS:
				if g.distancias.get(proximo+r,-1)==g.distancias[proximo]-1:
					proximo+=r
					break
		var origem:Vector2=m.touch.centro_direcional()
		dedo(origem,true)
		for i in 14:
			var dir:=s.pos.direction_to(Farm._centro(proximo))
			var arrasto:=InputEventScreenDrag.new()
			arrasto.position=origem+dir*48
			root.push_input(arrasto,true)
			await pulso()
			if m.pausado or s.pos.distance_to(Farm._centro(proximo))<=2.0:break
		dedo(origem,false)
	assert(s.celula()==destino,str([s.celula(),destino]))
	await passar(3)

func cama():
	if s.loc=="fazenda":
		await ate(Vector2i(7,9))
		await andar(Vector2i(7,7),"casa",s.lay.portal_sala("casa").entrada)
	await andar(Vector2i(3,5),"casa",Vector2i(3,6))
	assert(s.contexto().tipo=="dormir")

func noite():
	var hoje:=s.day
	if s.contexto().tipo!="dormir":await cama()
	tocar(m.touch.rect_a.get_center())
	await passar(6)
	assert(s.day==hoje+1 and s.loc=="casa",str([s.day,s.celula(),s.contexto()]))

func sair():
	await andar(Vector2i(8,11),"fazenda",s.lay.portal_sala("casa").retorno)

func escolher(nome:String):
	var btn:Button=m.find_child(nome,true,false)
	assert(btn!=null and btn.is_visible_in_tree() and not btn.disabled,nome)
	await botao(btn)

func entregar():
	await ate(Vector2i(4,11))
	await frente()
	var frutas:int=s.inv.laranja
	var valor:=s.cotar_remessa({"laranja":frutas})
	assert(valor>0)
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await escolher("tudo_laranja")
	var tudo:Button=m.find_child("tudo_laranja",true,false)
	assert(tudo.disabled and str(frutas)+" / "+str(frutas) in tudo.get_parent().get_node("quantia_laranja").text)
	await escolher("confirmar")
	assert(not m.tela_aberta and s.remessa.laranja==frutas)
	var antes:=s.gold
	await noite()
	assert(s.gold>=antes+valor and s.remessa.is_empty())
	print("M10_VENDA ",s.day," laranjas=",frutas," venda=",valor," saldo=",s.gold," ",s.hora_texto())

func faturar():
	# Dormir até o verão. Colher as seis árvores e receber cada remessa
	# na virada do dia, até pagar materiais, obras e os dois animais.
	await cama()
	while s.day<29:await noite()
	for volta in 14:
		await sair()
		for tronco in POMAR:
			await ate(tronco+Vector2i.DOWN)
			await frente()
			var ctx:=s.contexto()
			assert(ctx.tipo=="colher_fruta",str([s.day,tronco,s.pos,ctx]))
			var frutas:=int(s.inv.get("laranja",0))
			tocar(m.touch.rect_a.get_center())
			await passar(12)
			assert(s.inv.get("laranja",0)>=frutas+2)
		await entregar()
		if s.gold>=CUSTO:break
		for i in s.prazo_pomar()-1:await noite()
	assert(s.gold>=CUSTO)
	await sair()

func loja(local:String,fora:Vector2i,posto:Vector2i,abre:int):
	await ate(fora)
	for i in 2000:
		if s.minute>=abre:break
		marcha()
	assert(s.minute>=abre)
	await andar(fora+Vector2i.UP,local,s.lay.portal_sala(local).entrada)
	await andar(posto,local,posto)
	await frente()
	print("M10_BALCAO ",local," ",s.day," ",s.hora_texto()," ",s.contexto())

func rua(local:String,fora:Vector2i):
	await escolher("fechar")
	var pe:Vector2i=s.lay.portal_sala(local).entrada
	await andar(pe,local,pe)
	await andar(pe+Vector2i.DOWN,"fazenda",fora)

func item(id:String):
	for i in 4:
		if m.find_child("item_"+id,true,false)!=null:break
		await escolher("seguinte")
	await escolher("item_"+id)

func obra():
	await loja("oficina",BENTO,Vector2i(12,5),571)
	tocar(m.touch.rect_a.get_center())
	await process_frame
	var ouro:=s.gold
	await item("ampliacao")
	assert(s.gold==ouro and not s.entregas.has("ampliacao"))
	await escolher("cancelar_reforma")
	assert(s.gold==ouro and not s.entregas.has("ampliacao"))
	await item("ampliacao")
	var xy:= (m.find_child("confirmar_reforma",true,false) as Button).get_global_rect().get_center()
	tocar(xy)
	tocar(xy)
	await process_frame
	assert(s.gold==ouro-600 and s.entregas.ampliacao==1)
	await escolher("voltar_reforma")
	for id in ["madeira","pedra"]:
		for i in 4:await item(id)
	assert(s.gold==ouro-600-4*72-4*84)
	await rua("oficina",BENTO)
	await noite()
	assert(s.inv.madeira>=16 and s.inv.pedra>=10 and s.vagas_galinheiro==6)
	await sair()
	await ate(OBRA)
	await frente()
	tocar(m.touch.rect_a.get_center())
	await process_frame
	if m.get_child(-1).projeto!="celeiro":await escolher("proj_celeiro")
	ouro=s.gold
	await escolher("construir")
	assert(s.gold==ouro-900 and s.obras.celeiro.estado=="andamento")
	if m.tela_aberta:await escolher("fechar")
	for i in 4:await noite()
	await sair()
	assert(s.obras.celeiro.estado=="pronta" and s.gado.is_empty() and s.galinhas==0)

func documentar(id:String):
	await registrar(avatar+"_"+id)
	await ver_painel()
	await ver_painel()
	print("M10_TELA ",avatar," ",id," quadro=",frames," minuto=",s.minute," ouro=",s.gold," ",s.entregas)

func retomar(arquivo:String):
	# Opcional: repetir a gravação a partir da própria carreira deste ensaio.
	assert(not FileAccess.file_exists(slot))
	assert(DirAccess.copy_absolute(arquivo,ProjectSettings.globalize_path(slot))==OK)
	await iniciar()
	assert(m.pausado and m.titulo!=null)
	for b:Button in m.titulo.find_children("*","Button",true,false):
		if b.text=="Continuar":
			await botao(b)
			break
	s=m.sim
	assert(not m.pausado and s.avatar==avatar and s.loc=="mercearia" and s.celula()==Vector2i(7,8))
	await passar(6)

func conferir_recibo():
	# Ler antes de sair do balcão, sem provocar um novo salvamento.
	var gravado:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(slot))
	assert(gravado.loc=="mercearia" and gravado.dia==s.day and gravado.ouro==s.gold)
	assert(gravado.entregas.size()==s.entregas.size())
	for id in s.entregas:
		assert(gravado.entregas[id]==s.entregas[id])

func encomendar(id:String,preco:int,abrigo:String):
	var antes:=s.gold
	var reservas:=s.entregas.duplicate()
	var vagas:=int(s.previa_animal(id).vagas)
	await item(id)
	assert(s.gold==antes and s.entregas==reservas and vagas>=1)
	var painel:=m.find_child("previa_animal",true,false)
	assert(painel and painel.get_node("destino").text==abrigo)
	assert(str(preco) in painel.get_node("preco").text and str(antes) in painel.get_node("saldo").text)
	assert("Amanhã" in painel.get_node("prazo").text and str(vagas) in painel.get_node("vagas").text)
	await documentar("previa_"+id)
	await escolher("cancelar_animal")
	assert(s.gold==antes and s.entregas==reservas and s.previa_animal(id).vagas==vagas)
	conferir_recibo()
	await ver_painel()
	await item(id)
	await ver_painel()
	var confirmar:Button=m.find_child("confirmar_animal",true,false)
	assert(confirmar and not confirmar.disabled)
	var centro:=confirmar.get_global_rect().get_center()
	tocar(centro)
	tocar(centro)
	await process_frame
	await process_frame
	reservas[id]=1
	assert(m.find_child("recibo_animal",true,false) and s.gold==antes-preco and s.entregas==reservas)
	assert(s.previa_animal(id).vagas==vagas-1 and s.galinhas==0 and s.gado.is_empty())
	conferir_recibo()
	await documentar("recibo_"+id)
	await escolher("voltar_animal")

func checar_entrega(dia:int,saldo:int):
	assert(s.day==dia and s.gold==saldo and s.entregas.is_empty())
	assert(s.galinhas==1 and s.bando.birds.size()==1 and s.previa_animal("galinha").vagas==5)
	assert(s.bando.birds[0].home==Vector2i(21,8))
	assert(s.gado.size()==1 and s.gado[0].id==0 and s.previa_animal("zebu").vagas==1)
	assert(s.obras.celeiro.estado=="pronta" and s.obras.celeiro.lote=="sul_a")
	assert(s.rebanho.donos[0].ativo and not s.rebanho.donos[1].ativo)
	print("M10_ENTREGA ",s.day," galinhas=",s.galinhas," gado=",s.gado.size()," ouro=",s.gold," ",s.clima," terreiro=",s.bando.birds[0].home," zebu=",s.rebanho.donos[0].pos)

func ver_animais():
	await sair()
	await ate(Vector2i(20,10))
	await registrar(avatar+"_porteira")
	await frente()
	if not s.lay.porteira_aberta:
		tocar(tela(s.lay.PORTEIRA))
		await passar(7)
	assert(s.lay.porteira_aberta)
	await ate(Vector2i(19,8))
	await frente()
	var ave:Dictionary=m.world._galinhas[0]
	print("M10_GALINHEIRO ",s.bando.birds[0].pos)
	assert(ave.no.is_visible_in_tree() and ave.sp.texture!=null)
	await documentar("galinheiro")
	await ate(Vector2i(20,10))
	await ate(Vector2i(68,20))
	var zebu:Dictionary=m.world._zebus[s.rebanho.animais.size()]
	var animal:Dictionary=s.rebanho.donos[0]
	print("M10_PASTO ",animal.id," ",animal.pos)
	assert(zebu.no.is_visible_in_tree() and zebu.sp.texture!=null)
	assert(zebu.no.position==animal.pos.round() and s.rebanho.pe_livre(animal.pos,true))
	assert(s.zebu_no_alvo()==s.gado[0].id and s.contexto().tipo=="escovar_zebu")
	await documentar("pasto")

func rodar():
	assert(avatar in ["feminino","masculino"])
	slot="user://carreira_m10_%d.json"%OS.get_process_id()
	seed(10)
	filme=""
	var retorno:=OS.get_environment("M10_RETORNO")
	if retorno.is_empty():
		await criar()
		await ferramenta("mao")
		await faturar()
		await obra()
		await loja("mercearia",LUCIA,Vector2i(7,8),481)
		salvar_na_loja()
	else:
		await retomar(retorno)
	filme=OS.get_environment("M10_FILME")
	assert(s.contexto().tipo=="catalogo" and s.galinhas==0 and s.gado.is_empty() and s.entregas.is_empty())
	var dia:=s.day
	var saldo:=s.gold-1400
	await documentar("loja")
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await ver_painel()
	await encomendar("galinha",300,"Galinheiro")
	await encomendar("zebu",1100,"Celeiro")
	await rua("mercearia",LUCIA)
	await cama()
	assert(s.gold==saldo and s.day==dia)
	await recarregar(false)
	var pedido:={"galinha":1,"zebu":1}
	assert(s.day==dia and s.gold==saldo and s.entregas==pedido and s.galinhas==0 and s.gado.is_empty())
	await documentar("vespera")
	await noite()
	assert(s.ultima_entrega==pedido)
	assert("Galinha" in m.hud.boletim.text and "Zebu" in m.hud.boletim.text)
	checar_entrega(dia+1,saldo)
	await documentar("amanhecer")
	await recarregar(true)
	checar_entrega(dia+1,saldo)
	await ver_animais()
	assert(s.galinhas==1 and s.gado.size()==1 and s.entregas.is_empty() and s.gold==saldo)
	print("M10_CARREIRA_OK ",avatar," ",modo," dia=",s.day," saldo=",saldo," passos=",passos+andando," toques=",toques," recargas=",recargas," frames=",frames," inicio=","menu" if retorno.is_empty() else "loja")
	await preload("encerrar_m08.gd").liberar(m)
	quit()
