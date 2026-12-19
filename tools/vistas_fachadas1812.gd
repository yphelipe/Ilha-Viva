extends "vistas_oito_ilha.gd"
## As poses são comparáveis com efda7445. Após cada foto de entrada, a
## travessia, a saída e a reabertura passam pelos controles da partida.
## OITO_OUT=pasta ROTA_AVATAR=feminino|masculino FACHADA_BASE=1 só antes.
## Janela 585×270, --fixed-fps 20 e XDG_DATA_HOME isolado por sessão.
const CASAS := {"padaria":[58,27,77], "moinho":[75,7,46], "apiario":[98,9,47]}
const APOIO := preload("res://scripts/world/apoio_solo.gd")
var anterior := OS.get_environment("FACHADA_BASE")=="1"

func apoio(id:String,porta:Vector2i):
	var no:Node2D=m.world.objetos_nodes[id]
	var sp:Sprite2D=no.get_child(-1)
	var linha:int=APOIO.linha(sp.texture)
	var pe:Vector2=sp.global_position+Vector2(CASAS[id][2],linha)
	var sombra:Node2D=no.get_node("Sombra")
	var alvo:=Vector2(16*porta.x+8,16*porta.y)
	assert(sp.scale==Vector2.ONE and sp.modulate.a>0.99 and is_equal_approx(pe.y,sombra.global_position.y))
	assert(pe==alvo,str([id,pe,alvo]))
	var solidos:=0
	for y in range(porta.y-3,porta.y):
		for x in range(porta.x-(5 if id=="padaria" else 3),porta.x+3):
			assert(not s._pe_livre(Farm._centro(Vector2i(x,y))),str([id,x,y]))
			solidos+=1
	print("APOIO ",id," ",pe," sombra=",sombra.global_position," solidos=",solidos)

func visitar(id:String):
	var p:Dictionary=s.lay.portal_sala(id)
	var c:=Vector2i(CASAS[id][0],CASAS[id][1])
	assert(p.portas.has(c))
	var rua:Vector2i=p.retorno
	for luz in [["sol",MANHA,"sol"],["chuva",MANHA,"chuva"],["poente",POENTE,"sol"],["noite",NOITE,"sol"]]:
		await capturar([id+"_"+luz[0],rua.x,rua.y,"cima",luz[1],luz[2]])
		if not anterior:apoio(id,c)
	await capturar([id+"_costas",c.x-1 if id=="apiario" else c.x,c.y-4,"baixo"])
	if not anterior:
		var sp:Sprite2D=m.world.objetos_nodes[id].get_child(-1)
		assert(sp.modulate.a<0.5,id)
	assert(await posar([id,rua.x,rua.y,"cima"]))
	if video:
		filme=diretorio.path_join("quadros")
		await passar(12)
	await andar(c,id,p.entrada)
	await passar(18)
	await registrar_vista(id+"_dentro")
	filme=""
	await recarregar(false)
	await passar(16)
	if video:filme=diretorio.path_join("quadros")
	await andar(p.saidas[0],"fazenda",rua)
	await passar(18)
	filme=""
	await registrar_vista(id+"_volta")
	assert(m.trajeto.pontos.is_empty())
	print("VISITA ",avatar," ",id," ",c," → ",p.entrada," → Continuar → ",s.celula())

func rodar():
	assert(avatar in ["feminino","masculino"] and DisplayServer.get_name()!="headless")
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	seed(1812)
	root.size=RESOLUCAO
	if video:
		var gravacao:=diretorio.path_join("quadros")
		assert(DirAccess.make_dir_recursive_absolute(gravacao)==OK and DirAccess.get_files_at(gravacao).is_empty())
	slot="user://portas_%d.json"%OS.get_process_id()
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	diario.store_line("vista,avatar,dia,hora,clima,mare,pe_x,pe_y,olhar,camera_x,camera_y,zoom,luz_rgb,largura,altura")
	for luz in [["sol",MANHA,"sol"],["chuva",MANHA,"chuva"],["poente",POENTE,"sol"],["noite",NOITE,"sol"]]:
		await capturar(["casa_"+luz[0],7,9,"cima",luz[1],luz[2]])
	await capturar(["praca",55,20,"cima"])
	for id in CASAS:await visitar(id)
	diario.close()
	assert(not falhas and vistas==26 and recargas==3)
	await preload("encerrar_m08.gd").liberar(m)
	print("PORTAS_OK ",avatar," fotos=",vistas," recargas=",recargas," quadros=",frames)
	quit()
