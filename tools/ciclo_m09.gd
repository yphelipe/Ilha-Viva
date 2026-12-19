extends SceneTree
## M09 · Três nabos do menu de criação à colheita, por toques na janela.
## ROTA_AVATAR=feminino (História) ou masculino (Vida Livre).
## FILME_M09 opcional, pasta vazia para os PNGs a 20 fps. Use XDG_DATA_HOME isolado.
const Main := preload("res://scripts/main.gd")
const Farm := preload("res://scripts/sim/farm_sim.gd")
const FERRAMENTAS := {"lavrar":"enxada","plantar":"sementes","regar":"regador","colher":"mao"}
const LINHA := [Vector2i(8,12), Vector2i(9,12), Vector2i(10,12)]
const PASSO := 0.05
var m:Main
var s:Farm
var avatar := OS.get_environment("ROTA_AVATAR")
var modo := "historia" if avatar=="feminino" else "vida_livre"
var filme := OS.get_environment("FILME_M09")
var slot := "user://ciclo_m09_%d.json"%OS.get_process_id()
var frames := 0
var toques := 0
var recargas := 0
var regas := 0
var chuva := 0
var energia := 0
var andando := 0

func _init():
	call_deferred("rodar")

func foto():
	if filme.is_empty():return
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.save_png(filme.path_join("%05d.png"%frames))==OK)
	frames+=1

func ver_painel():
	if not filme.is_empty():
		for i in 12:await foto()

func dedo(p:Vector2,baixo:bool):
	assert(root.get_visible_rect().has_point(p),str(p))
	var e:=InputEventScreenTouch.new()
	e.position=p
	e.pressed=baixo
	root.push_input(e,true)
	if baixo:toques+=1

func tocar(p:Vector2):
	dedo(p,true)
	dedo(p,false)

func botao(b:Button):
	assert(b and b.is_visible_in_tree() and not b.disabled)
	tocar(b.get_global_rect().get_center())
	await process_frame
	await process_frame

func tela(c:Vector2i)->Vector2:
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*Farm._centro(c)
	assert(m.hud.slot_em(p)<0 and m.hud.visible and m.touch.visible,str([c,p]))
	return p

func passar(q:int):
	for i in q:
		var pe:=s.pos
		var local:=s.loc
		m._process(PASSO)
		if local==s.loc and pe!=s.pos:
			andando+=1
			assert(s.pos.distance_to(pe)<=3.9 and s._pe_livre(s.pos))
		await foto()
		if m.pausado:
			for pagina in 16:
				if not m.pausado:break
				var historia:=m.get_child(-1)
				assert(historia is Main.Historia)
				await ver_painel()
				await botao(historia.botao)
			assert(not m.pausado)
	# Sem filmagem, as caminhadas ainda avançam todos os passos da simulação.
	if q>1 or andando%8==0 or m.trajeto.pontos.is_empty():await process_frame

func iniciar():
	m=Main.new()
	m.save_path=slot
	root.add_child(m)
	m.set_process(false)
	await process_frame
	await process_frame

func criar():
	assert(not FileAccess.file_exists(slot))
	await iniciar()
	var painel:=m.get_child(-1)
	for id in ["avatar_"+avatar,"modo_"+modo,"opcao_intro","comecar"]:
		if id=="comecar":await ver_painel()
		await botao(painel.find_child(id,true,false))
	s=m.sim
	assert(not m.pausado and s.carreira==Farm.Perfis.criar(modo,"classico",true))
	assert(s.avatar==avatar and s.day==1 and s.inv.semente_nabo==12 and s.gold==250 and s.inv.get("nabo",0)==0 and s.soil.is_empty())
	await passar(10)
	print("M09_INICIO ",avatar," ",modo," ",s.celula()," ",s.loc," ",s.clima)

func recarregar(auto_sono:bool):
	# Depois de dormir, só o jogo pode ter escrito o estado do novo dia.
	if not auto_sono:assert(m._salvar_sessao())
	var antes:=s.para_dict().duplicate(true)
	var pe:=s.pos
	var local:=s.loc
	await preload("encerrar_m08.gd").liberar(m)
	await iniciar()
	assert(m.pausado and m.titulo!=null)
	var continuar:Button
	for b:Button in m.titulo.find_children("*","Button",true,false):
		if b.text=="Continuar":continuar=b
	await ver_painel()
	await botao(continuar)
	s=m.sim
	assert(not m.pausado and s.avatar==avatar and s.loc==local and s.pos.distance_to(pe)<0.5)
	var depois:=s.para_dict()
	for chave in ["dia","ouro","agua","energia","solo","inv","manejo_solo"]:
		assert(antes.has(chave) and antes[chave]==depois[chave],str([chave,antes.get(chave),depois.get(chave)]))
	recargas+=1
	print("M09_REABRIU ",s.day," ",s.loc," ",s.celula()," recarga=",recargas," quadro=",frames)
	await passar(5)

func ferramenta(nome:String):
	if s.tool_name()==nome:return
	var id:int=Farm.Defs.TOOLS.find(nome)
	assert(id>=0)
	var p:Vector2=m.hud._rect_slot(id,m.hud.raiz.size).get_center()
	assert(m.hud.slot_em(p)==id)
	tocar(p)
	await passar(3)
	assert(s.tool_name()==nome)

func andar(destino:Vector2i,local:String,chegada:Vector2i):
	await ferramenta("mao")
	tocar(tela(destino))
	for i in 120:
		await passar(1)
		if m.trajeto.pontos.is_empty():break
	await passar(3)
	assert(m.trajeto.pontos.is_empty() and s.loc==local and s.celula()==chegada,str([destino,local,chegada,s.loc,s.celula()]))
	assert(s._pe_livre(s.pos))

func dormir():
	var dia:=s.day
	await andar(Vector2i(7,7),"casa",s.lay.portal_sala("casa").entrada)
	# Primeira entrada em casa paga 20, mais 10 por cada uma das três metas.
	assert(s.gold==300 and s.prog.cumprida("regar"))
	await andar(Vector2i(3,5),"casa",Vector2i(3,6))
	assert(s.contexto().tipo=="dormir" and s.day==dia)
	tocar(m.touch.rect_a.get_center())
	assert(s.day==dia+1 and s.loc=="casa")
	await passar(5)
	await recarregar(true)
	assert(s.day==dia+1 and s.energy==s.energia_max() and s.water==s.capacidade_agua())
	for c in LINHA:
		assert(s.soil[c].cultura=="nabo" and s.soil[c].idade==dia)
	await andar(Vector2i(8,11),"fazenda",s.lay.portal_sala("casa").retorno)

func operar(c:Vector2i,tipo:String):
	await ferramenta(FERRAMENTAS[tipo])
	var pe:=s.pos
	var vizinhos:=s.soil.duplicate(true)
	vizinhos.erase(c)
	var inv:=s.inv.duplicate(true)
	var custo:=s.custo_energia(tipo)
	var antes:=s.energy
	var agua:=s.water
	var p:=tela(c)
	dedo(p,true)
	await passar(3)
	assert(m.world.previa==c and s.energy==antes and s.water==agua and s.inv==inv)
	dedo(p,false)
	# Uma segunda batida não pode cobrar outra vez nem executar a próxima ação.
	tocar(p)
	await passar(18)
	assert(not m.world.acao_ativa() and m.trajeto.pontos.is_empty() and s.pos==pe)
	assert(s.energy==antes-custo and s.water==agua-int(tipo=="regar"),str([tipo,c,custo,antes,s.energy,agua,s.water]))
	var premio:=30 if tipo=="colher" and inv.nabo==2 else 0
	assert(s.gold==(250 if s.day==1 else 300)+premio,str([tipo,c,s.gold]))
	energia+=custo
	var depois:=s.soil.duplicate(true)
	depois.erase(c)
	assert(depois==vizinhos and s.soil[c].lavrado)
	match tipo:
		"lavrar":assert(s.soil[c].cultura=="" and not s.soil[c].molhado)
		"plantar":
			inv.semente_nabo-=1
			assert(s.soil[c].cultura=="nabo" and s.soil[c].idade==0)
		"regar":
			regas+=1
			assert(s.soil[c].molhado and s.soil[c].idade==s.day-1)
		"colher":
			inv.nabo=inv.get("nabo",0)+1
			assert(s.soil[c].cultura=="" and s.soil[c].idade==0)
	assert(s.inv==inv,str([tipo,c,s.inv,inv]))
	print("M09_ACAO ",s.day," ",c," ",tipo," ",s.clima," energia=",s.energy," agua=",s.water," sementes=",s.inv.semente_nabo," nabos=",s.inv.get("nabo",0)," quadro=",frames)

func chuva_ja_regou(c:Vector2i):
	await ferramenta("regador")
	var estoque:=s.inv.duplicate(true)
	var solo:=s.soil.duplicate(true)
	var agua:=s.water
	var vigor:=s.energy
	assert(s.clima=="chuva" and s.soil[c].molhado)
	tocar(tela(c))
	await passar(9)
	assert(s.alvo()==c and not m.world.acao_ativa())
	assert(s.soil==solo and s.inv==estoque and s.energy==vigor and s.water==agua)
	chuva+=1
	print("M09_CHUVA ",s.day," ",c," agua=",agua," energia=",vigor," quadro=",frames)

func rodar():
	assert(avatar in ["feminino","masculino"])
	assert(filme.is_empty() or (DisplayServer.get_name()!="headless" and DirAccess.dir_exists_absolute(filme) and DirAccess.get_files_at(filme).is_empty()))
	seed(909)
	await criar()
	for dia in range(1,6):
		assert(s.day==dia)
		for c in LINHA:
			await andar(c+Vector2i.UP,"fazenda",c+Vector2i.UP)
			if dia==1:
				await operar(c,"lavrar")
				await operar(c,"plantar")
			assert(s.soil[c].idade==dia-1)
			if dia==5:await operar(c,"colher")
			elif s.soil[c].molhado:
				await chuva_ja_regou(c)
			else:await operar(c,"regar")
		if dia==1:await recarregar(false)
		if dia<5:await dormir()
	await recarregar(false)
	assert(recargas==6 and regas==9 and chuva==3 and energia==33)
	assert(s.prog.stats.lavrar==3 and s.prog.stats.plantar==3 and s.prog.stats.regar==9 and s.prog.stats.colher==3)
	assert(s.day==5 and s.inv.nabo==3 and s.inv.semente_nabo==9 and s.gold==330 and s.prog.cumprida("colheita"))
	for c in LINHA:assert(s.soil[c].cultura=="")
	await passar(12)
	print("CICLO_M09_OK ",avatar," ",modo," dia=",s.day," ouro=",s.gold," nabos=",s.inv.nabo," sementes=",s.inv.semente_nabo," regas=",regas," chuva=",chuva," energia_gasta=",energia," recargas=",recargas," passos=",andando," toques=",toques," frames=",frames)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
