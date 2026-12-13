extends "percurso_queijaria_mm50.gd"
## Ensaio independente de uma partida iniciada na criação, sem escrever no estado da carreira.
const V=F.SemanaVila
var blocos:={}
var recargas:=0
var espera:=0
var chuva:=0
var premio:=1
var avatar:=""

func contar(k:String):
	blocos[k]=int(blocos.get(k,0))+1
	acoes+=1

func equipar(id:String):
	var idx:=F.Defs.TOOLS.find(id)
	if s.tool_idx!=idx:
		tocar(m.hud._rect_slot(idx,m.hud.raiz.size).get_center())
	assert(s.tool_name()==id,str([id,s.tool_name()]))

func reabrir():
	var novo:=F.new()
	var err:=novo.carregar(m.save_path)
	assert(err=="",str([s.day,err]))
	assert(novo.day==s.day and novo.inv==s.inv and novo.prog.stats==s.prog.stats)
	# A leitura materializa os padrões saude_solo=50 e ultima_cultura="".
	# As duas tabelas canônicas preservam todos os campos de cada célula.
	var antes:Dictionary=s.para_dict()
	var depois:=novo.para_dict()
	assert(depois.solo==antes.solo and depois.manejo_solo==antes.manejo_solo)
	assert(V.estado(novo)==V.estado(s))
	recargas+=1

func criar():
	var largura:=480 if OS.get_environment("TELA_MM50")=="16x9" else 585
	root.content_scale_size=Vector2i(largura,270)
	root.size=2*root.content_scale_size
	avatar="feminino" if OS.get_environment("ROTA_AVATAR")=="feminino" else "masculino"
	premio=1 if avatar=="feminino" else 2
	m.save_path="user://semana_jogada_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await botao("avatar_"+avatar)
	await botao("modo_vida_livre")
	await botao("dificuldade_classico")
	await botao("opcao_intro")
	await botao("comecar")
	await process_frame
	await process_frame
	s=m.sim
	assert(not m.pausado and s.celula()==s.lay.spawn and s.day==1)
	assert(s.avatar==avatar and s.carreira==F.Perfis.criar("vida_livre","classico",true))
	assert(s.inv.semente_nabo==12 and s.inv.get("adubo",0)==0 and s.inv.racao==0)
	print("CRIACAO ",s.avatar," ",root.size," ",s.hora_texto()," ",s.carreira," inv=",s.inv)
	quadro()
	reabrir()
	equipar("mao")

func ao_quadro():
	equipar("mao")
	var inicio:=passos
	tocar(m.touch.rect_mapa.get_center())
	await botao("mapa_lista")
	await botao("rota_praca")
	await process_frame
	assert(not m.pausado and s.guia.destino=="praca")
	for i in 220:
		if s.celula()==Vector2i(60,19):
			break
		var pista:String=s.guia.indicar(s)
		if pista=="Espere a passagem liberar":
			espera+=1
			quadro(0.1)
			continue
		var partes:=pista.split(" · ")
		assert(partes.size()==3,pista)
		andar(s.guia.RUMOS.find_key(partes[1]))
		assert(s.loc=="fazenda")
	assert(s.celula()==Vector2i(60,19) and s.guia.indicar(s).begins_with("Chegou"))
	print("QUADRO dia=",s.day," chegada=",s.hora_texto()," passos=",passos-inicio," indicacao=",s.guia.indicar(s))
	var pos:Vector2=s.pos
	andar(Vector2i.UP,1,1.0)
	assert(s.contexto().tipo=="quadro")
	if s.minute<480:
		var salvo:Dictionary=s.para_dict().duplicate(true)
		tocar(m.touch.rect_a.get_center())
		await botao("abrir_semana")
		await process_frame
		await process_frame
		var chave:="semana_rota_1" if s.day==1 else "semana_premio_"+str(premio)
		var indisponivel:Button=m.find_child(chave,true,false)
		assert(indisponivel.disabled and indisponivel.is_visible_in_tree())
		tocar(indisponivel.get_global_transform_with_canvas()*(indisponivel.size*0.5))
		await process_frame
		assert(s.para_dict()==salvo)
		print("QUADRO_FECHADO_OK hora=",s.hora_texto()," botao=",chave)
		await botao("semana_voltar")
		await botao("fechar")
		await process_frame
		assert(not m.pausado)
	# Aguardar abertura das 8h com o relógio real da simulação.
	for i in 400:
		if s.minute>=480: break
		quadro(0.1)
	assert(s.minute>=480 and not m.pausado)
	assert(s.contexto().tipo=="quadro" and V.Coop.acesso(s),str(s.contexto()))
	tocar(m.touch.rect_a.get_center())
	await botao("abrir_semana")
	await process_frame
	assert(m.pausado)
	if s.day==1:
		await botao("semana_rota_1")
		await process_frame
		assert(V.estado(s)=="ativo" and V.avancos(s.prog.stats)==[0,0])
		contar("inscricao")
	else:
		assert(V.estado(s)=="premio" and V.avancos(s.prog.stats)==[4,4])
		var item:Array=V.PREMIOS[premio]
		var antes:int=s.inv.get(item[0],0)
		await botao("semana_premio_"+str(premio))
		await process_frame
		assert(V.estado(s)=="recebido" and s.inv[item[0]]==antes+item[1])
		var autor:Label=m.find_child("semana_autor",true,false)
		var mensagem:Label=m.find_child("semana_recado",true,false)
		assert(autor.text.begins_with("Lúcia") and mensagem.text.contains("adubo" if premio==1 else "ração"))
		contar("resgate")
	reabrir()
	print("QUADRO dia=",s.day," hora=",s.hora_texto()," estado=",V.estado(s)," inv=",s.inv)
	await botao("semana_voltar")
	await botao("fechar")
	await process_frame
	assert(not m.pausado)
	var dist:float=pos.y-s.pos.y
	if dist>0.01: andar(Vector2i.DOWN,1,dist)
	assert(s.pos.distance_to(pos)<0.01)
	quadro()

func dormir():
	equipar("mao")
	await guiar(Vector2i(7,8))
	andar(Vector2i.UP)
	assert(s.loc=="casa" and s.celula()==Vector2i(8,9))
	for i in 3: andar(Vector2i.UP)
	for i in 5: andar(Vector2i.LEFT)
	andar(Vector2i.UP,1)
	assert(s.contexto().tipo=="dormir")
	var dia:int=s.day
	tocar(m.touch.rect_a.get_center())
	quadro()
	assert(s.day==dia+1 and s.loc=="casa")
	contar("noite")
	reabrir()
	for i in 5: andar(Vector2i.RIGHT)
	for i in 5: andar(Vector2i.DOWN)
	assert(s.loc=="fazenda" and s.celula()==s.lay.spawn)
	quadro()

func cultivo(c:Vector2i,ferramenta:String,tipo:String):
	equipar(ferramenta)
	assert(s.alvo_agricola(c),str([c,s.celula(),s.tool_name()]))
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
	var antes:int=s.prog.stats.get(tipo,0)
	tocar(p)
	for i in 40:
		quadro(0.04)
		if m.acao_bloqueio<=0.0 and not m.world.acao_ativa(): break
	assert(not m.pausado and s.prog.stats.get(tipo,0)==antes+1,str([s.day,c,tipo,p,s.contexto(),s.energy,s.water,s.soil.get(c)]))
	contar(tipo)

func horta():
	var inicio:Vector2i=s.celula()
	assert(inicio in [Vector2i(7,8),Vector2i(7,9)])
	for i in range(inicio.y,12): andar(Vector2i.DOWN)
	for x in range(8,12):
		andar(Vector2i.RIGHT)
		var c:=Vector2i(x,13)
		assert(s.celula()==c+Vector2i.UP)
		if s.day==1:
			cultivo(c,"enxada","lavrar")
			cultivo(c,"sementes","plantar")
		if s.day<5:
			if s.soil[c].molhado:
				chuva+=1
			else:
				cultivo(c,"regador","regar")
			assert(s.soil[c].molhado and s.soil[c].cultura=="nabo" and s.soil[c].idade==s.day-1,str([s.day,s.soil[c]]))
		else:
			cultivo(c,"mao","colher")
	print("HORTA dia=",s.day," clima=",s.clima," hora=",s.hora_texto()," agua=",s.water," energia=",s.energy," avancos=",V.avancos(s.prog.stats)," acoes=",blocos)

func rodar():
	await criar()
	await ao_quadro()
	await guiar(Vector2i(7,8))
	for i in 4:
		horta()
		await dormir()
	horta()
	assert(s.day==5 and s.inv.nabo==4 and s.inv.semente_nabo==8)
	await ao_quadro()
	assert(s.prog.stats[V.P]==premio and s.prog.stats[V.FIM]==5)
	assert(recargas==7 and acoes==30 and s.day==5 and chuva==4)
	await encerrar()
	print("PARTIDA_SETE_DIAS_OK avatar=",s.avatar," dia=",s.day," passos=",passos," quadros=",quadros," acoes=",acoes," chuva=",chuva," espera=",espera," saves_relidos=",recargas," premio=",V.PREMIOS[premio][2]," detalhes=",blocos)
	quit()
