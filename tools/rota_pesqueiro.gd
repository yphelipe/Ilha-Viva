extends "rota36.gd"
## Duas partidas desde criação. Nenhuma semente, ave, moeda ou vara de ensaio.
const DEQUE=Vector2i(31,10)
const PORTA=Vector2i(18,8)

func abrigo(servir:=false,retirar:=false):
	await trecho(PORTA)
	await mirar()
	if s.day==1:
		tocar_abrigo(296,101)
		await transpor("aviario",Vector2i(7,9))
	else:
		await entrar("aviario",9)
	assert(s.lay.sala_bloqueada(Vector2i(6,6),s.loc))
	reabrir()
	await create_timer(1.3).timeout
	await comparar_hud("interior"+str(s.day))
	await caminhar(Vector2i(7,7),true)
	await limite()
	if servir:
		var racao:int=s.inv.racao
		assert(s.contexto().tipo=="alimentar")
		tocar_abrigo(120,102)
		tocar_abrigo(120,102)
		await quadros(8)
		assert(s.alimentadas==1 and s.inv.racao==racao-1)
		reabrir()
	await caminhar(Vector2i(12,4),true)
	await limite()
	assert(s.contexto().tipo=="ler")
	acao()
	await quadros(10)
	await caminhar(Vector2i(3,4),true)
	await limite()
	if retirar:
		assert(s.ovos_prontos==1 and s.contexto().tipo=="ovos")
		await create_timer(1.6).timeout
		await comparar_hud("ninho")
		if OS.has_environment("SLOTS38"):
			conferir_save()
			assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("SLOTS38").path_join(s.avatar+".json"))==OK)
		tocar_abrigo(56,51)
		tocar_abrigo(56,51)
		await quadros(6)
		assert(s.inv.ovo==1 and s.ovos_prontos==0 and s.chocando.is_empty())
		reabrir()
		assert(s.prog.stats.has(s.Primeiros.OVO))
	await caminhar(Vector2i(7,9),true)
	if s.day==1:
		tocar_abrigo(120,166)
		await transpor("fazenda",PORTA)
	else:
		await rua()
	assert(s.celula()==PORTA)
	print("ABRIGO_OK ",s.day," ",s.alimentadas," ",s.inv.get("ovo",0))

func tocar_abrigo(x:int,y:int):
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*Vector2(x,y)
	dedo(p,true)
	dedo(p,false)

func canteiros():
	for x in [9,10,11,12,13,14]:
		await trecho(Vector2i(x,14))
		await mirar()
		var c:=Vector2i(x,13)
		if s.day==1:
			await ferramenta("enxada","lavrar")
			m._selecionar_ferramenta(F.Defs.TOOLS.find("sementes"))
			await quadros(4)
			assert(s.semente_sel=="nabo" and s.contexto().tipo=="plantar")
			acao()
			await quadros(18)
		assert(s.soil[c].cultura=="nabo")
		if s.day==5:
			await ferramenta("mao","colher")
		elif not s.soil[c].molhado:
			await ferramenta("regador","regar")
			assert(s.soil[c].molhado)
	reabrir()

func amanhece():
	await dormir()
	await sair()
	await quadros(10)

func vender(plano:Dictionary):
	await trecho(Vector2i(4,11))
	await mirar()
	assert(s.lay.gatilho(s.alvo()).get("tipo")=="remessa")
	var preco:int=s.cotar_remessa(plano)
	var ouro:int=s.gold
	var premio:=40 if "colheita" in s.prog.missoes_ok and "vender" not in s.prog.missoes_ok else 0
	var receita:int=s.prog.stats.get("ouro_vendido",0)
	assert(preco>0 and s.configurar_remessa(plano).ok)
	reabrir()
	assert(s.cotar_remessa(s.remessa)==preco)
	await amanhece()
	assert(s.gold==ouro+preco+premio and s.remessa.is_empty())
	assert(s.prog.stats.ouro_vendido==receita+preco)
	print("PAGO ",plano," ",preco," ",s.gold)

func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://primeiros_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa": await sair()
	print("INICIO ",s.avatar,modo,s.gold,s.inv,s.galinhas)
	assert(s.galinhas==0 and s.inv.get("racao",0)==0 and not s.pesca_liberada())
	assert(s.lay.mundo.destinos.size()==50)
	var orcamento:Dictionary=s.Primeiros.orcamento(s)
	assert(orcamento.total==324 and orcamento.falta==74)
	m._abrir_menu("diario")
	await create_timer(0.21).timeout
	await gravar("orcamento")
	m.get_child(-1).fechar_menu()
	await quadros(10)
	await trecho(Vector2i(20,10))
	await mirar()
	await tocar(s.lay.PORTEIRA)
	assert(s.lay.porteira_aberta)
	await trecho(Vector2i(19,10))
	await trecho(Vector2i(18,10))
	await trecho(Vector2i(19,8))
	await mirar()
	assert(s.contexto().tipo=="nada" and s._pe_livre(s.pos))
	await comparar_hud("cocho_vazio")
	await abrigo()
	await canteiros()
	var cedo:=OS.has_environment("SEM_PESCA")
	if cedo:
		await comprar_aves(true,true)
		await amanhece()
		assert(not s.pesca_liberada() and s.inv.racao==6)
	else:
		await trecho(DEQUE)
		s.facing="baixo"
		await quadros(10)
		print("PIER ",s.contexto())
		assert(s.contexto().tipo=="pescar" and not s.pesca_liberada())
		acao()
		await quadros(10)
		assert(s.prog.stats.has(s.Primeiros.PISTA))
		reabrir()
		await comparar_hud("pista")
		await mapa_vara()
		m._abrir_menu("diario")
		await process_frame
		var menu=m.get_child(-1)
		assert(menu.find_child("achar_teo",true,false)!=null)
		await gravar("diario")
		menu.find_child("achar_teo",true,false).pressed.emit()
		await quadros(10)
		assert(s.guia.marca==s.Primeiros.local_teo(s))
		await amanhece()
		await aprender()
		await trecho(DEQUE)
		s.facing="baixo"
		await quadros(12)
		await pescar()
		await vender({especie:1})
		print("ENCOMENDA ",s.pedido)
		assert(s.prog.stats.receita_peixe>0)
		assert(s.pedido_ativo().get("item")==especie,str(s.pedido))
		reabrir()
		await segundo_lance()
	while s.day<5:
		await canteiros()
		await amanhece()
	await canteiros()
	await vender({"nabo":6})
	await comprar_aves(cedo)
	await amanhece()
	assert(s.galinhas==1)
	await abrigo(true)
	await amanhece()
	await abrigo(false,true)
	await vender({"ovo":1})
	if cedo: assert(not s.pesca_liberada() and s.pescas==0)
	print("PRIMEIROS_OK ",s.avatar," ",modo," ",s.day," ",s.gold)
	await encerrar()
	quit()

func aprender():
	await trecho(Vector2i(60,12))
	esperar(544)
	var pos:Vector2i=s.vizinhos.celula("teo")
	print("TEO ",s.hora_texto(),s.clima,s.vizinhos.presente("teo"),pos)
	if s.vizinhos.presente("teo"):
		await trecho(pos+Vector2i.DOWN)
	else:
		await entrar("teo",7)
		pos=s.vizinhos.residente("teo").cell
		print("TEO_ABRIGO ",pos)
		await caminhar(pos+Vector2i.DOWN)
	await falar("teo")
	assert(s.pesca_liberada())
	if s.loc=="teo":
		await caminhar(Vector2i(4,7))
		await rua()
	reabrir()

func pescar() -> void:
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo=="pescar" and ctx.ok,str(ctx))
	var quantidades:Dictionary=s._populacao(ctx.habitat).duplicate()
	var mochila:Dictionary=s.inv.duplicate()
	var lancamentos:int=s.pescas
	var energia:int=s.energy
	var custo:int=s.custo_pesca()
	acao()
	acao()
	assert(m.pesca!=null and s.pescas==lancamentos+1)
	var linha:Pesca=m.pesca
	linha.set_process(false)
	especie=s.peixe_da_linha()
	var espera:=true
	var fisgada:=true
	for i in 620:
		if m.pesca==null:
			break
		var puxar:=false
		if linha.fase==Pesca.Fase.MORDIDA and linha.t>=0.15:
			if espera:
				await foto("mordida")
				espera=false
			puxar=true
		elif linha.fase==Pesca.Fase.DUELO:
			var d:=linha.duelo
			if fisgada and d.tempo>1.0:
				await foto("fisgada")
				fisgada=false
			puxar=d.peixe>d.centro_zona()+d.zona_vel*0.14
		if puxar!=m.touch.segurando_a:
			dedo(m.touch.rect_a.get_center(),puxar)
		await quadros(1)
		linha._process(0.05)
	mochila[especie]=mochila.get(especie,0)+1
	quantidades[especie]-=1
	assert(m.pesca==null and not m.touch.segurando_a and not espera and not fisgada)
	assert(s.inv==mochila and s._populacao(ctx.habitat)==quantidades)
	assert(s.energy==energia-custo and s.pescas==lancamentos+1)
	assert(s.celula()==DEQUE)
	print("TRAPICHE_OK ",especie," ",ctx.habitat)

func comprar_aves(cedo:bool,so_racao:=false):
	await trecho(Vector2i(50,18))
	esperar(481)
	await entrar("mercearia",8)
	await eixo(Vector2.LEFT,7)
	await mirar()
	var antes:int=s.gold
	if so_racao:
		assert(not s.comprar_servico("galinha","mercearia").ok)
		assert(s.comprar_servico("racao","mercearia").ok)
		var o:Dictionary=s.Primeiros.orcamento(s)
		print("RACAO_ANTES ",s.gold," ",o)
		assert(o.total==300 and o.falta==74 and s.gold==226)
	else:
		assert(s.comprar_servico("galinha","mercearia").ok)
		if not cedo: assert(s.comprar_servico("racao","mercearia").ok)
	assert(s.galinhas==0 and s.inv.racao==6 and s.gold==antes-(24 if so_racao else (300 if cedo else 324)))
	reabrir()
	await eixo(Vector2.RIGHT,8)
	await rua()

func segundo_lance():
	await trecho(DEQUE)
	await mirar()
	s.facing="baixo"
	await quadros(5)
	for i in s.prog.limite_pesca():
		if s.inv.get(s.pedido.item,0)>0: break
		await pescar()
		await quadros(10)
	print("SEGUNDO ",s.inv,s.pedido)
	assert(s.inv.get(s.pedido.item,0)>0)
	await trecho(Vector2i(60,12))
	esperar(540)
	if s.vizinhos.presente("teo"):
		await trecho(s.vizinhos.celula("teo")+Vector2i.DOWN)
	else:
		await entrar("teo",7)
		await caminhar(s.vizinhos.residente("teo").cell+Vector2i.DOWN)
	await mirar()
	var valor:int=s.gold
	var entrega:Dictionary=s.entregar_pedido("teo")
	print("PEDIDO ",entrega)
	assert(entrega.ok and not s.entregar_pedido("teo").ok)
	reabrir()
	assert(s.gold==valor+entrega.ouro and not s.entregar_pedido("teo").ok)
	if s.loc=="teo":
		await caminhar(Vector2i(4,7))
		await rua()

func transpor(destino:String,chegada:Vector2i):
	for i in 40:
		await quadros(1)
		if s.loc==destino: break
	await quadros(5)
	assert(s.loc==destino and s.celula()==chegada and s._pe_livre(s.pos),str([s.loc,s.pos]))
	assert(m.trajeto.pontos.is_empty())
	print("PORTA_TOQUE ",s.avatar," ",destino," ",s.pos)

func mapa_vara():
	m._abrir_menu("mapa")
	await create_timer(0.3).timeout
	var menu=m.get_child(-1)
	var mapa_ui=menu.corpo.get_node("MapaIlha")
	var ocupados:Array[Rect2]=[]
	for id in ["mais","menos","aqui","texto","teo","lista"]:
		var b:Button=menu.corpo.get_node("mapa_"+id)
		assert(b.is_visible_in_tree() and b.size.y>=28)
		for outro in ocupados: assert(not b.get_rect().intersects(outro),id)
		ocupados.append(b.get_rect())
	menu.corpo.get_node("mapa_teo").pressed.emit()
	assert(mapa_ui.alvo==s.Primeiros.local_teo(s) and not mapa_ui.caminho.is_empty())
	await gravar("procurar")
	mapa_ui.selecionar.pressed.emit()
	await quadros(8)
	assert(s.guia.caderno=="primeira_vara" and s.guia.marca==s.Primeiros.local_teo(s))
	print("MAPA_TEO_OK ",s.avatar)
