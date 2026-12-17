extends "carreira_m10.gd"
## Prova em janela Godot a 1×. As fotos posicionam o jogador em solo caminhável,
## nas mesmas células e luz da base. Cada trecho do filme começa em uma pose.
## A partir dela, deslocamento, colisões, câmera e relógio são todos do jogo.
## ROTA_AVATAR=feminino OITO_OUT=/tmp/oito/base XDG_DATA_HOME=/tmp/oito/save1 \
##   godot --path ... --resolution 585x270 --fixed-fps 20 -s "$PWD/tools/vistas_oito_ilha.gd"
## OITO_NOVO=1 acrescenta a ponta sobre a água, inacessível na revisão anterior.
## OITO_REVISAO=1 acrescenta os acessos do Vale, da padaria e da nascente da queda.
## OITO_CONTROLE=1 confere a Serra sem o deslocamento, só para isolar a paisagem.
## OITO_FILME=1 grava os trechos em quadros/ para a montagem a 20 fps.
## ffmpeg -framerate 20 -i quadros/%05d.png -vf scale=1170:540:flags=neighbor \
##   -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart passeio.mp4
const RESOLUCAO:=Vector2i(585,270)
## OITO_INVERNO=1 repete as mesmas vistas no sétimo dia do inverno.
var dia_vista:=91 if OS.get_environment("OITO_INVERNO")=="1" else 11
const MANHA:=610
const TARDE:=850
const POENTE:=1100
const NOITE:=1250
# No litoral, 120,62 permanece em terra nas duas revisões. O farol e o
# píer ficam na área que era água. Não colocar o avatar sobre o mar antigo.
const VISTAS:=[
	["varanda",7,9,"cima"],
	["mercearia",50,18,"cima"],
	["praca",55,20,"cima"],
	["praca_poente",55,20,"cima",POENTE],
	["porteira",40,14,"cima"],
	["portal",39,17,"cima"],
	["ponte",43,20,"dir"],
	["ponte_sul",42,21,"dir"],
	["ponte_poente",43,20,"dir",POENTE],
	["nascente",66,9,"dir"],
	["ponte_alta",66,2,"dir"],
	["moinho",72,9,"dir"],
	["mata",99,11,"dir"],
	["serra",108,4,"esq"],
	["vale",22,39,"cima"],
	["mangue_baixa",8,58,"dir"],
	["mangue_alta",8,58,"dir",TARDE],
	["mangue_chuva",8,58,"dir",TARDE,"chuva"],
	["litoral_baixa",120,62,"dir"],
	["litoral_alta",120,62,"dir",TARDE],
	["litoral_poente",120,62,"dir",POENTE],
	["litoral_noite",120,62,"dir",NOITE],
]
const REVISAO:=[
	["mirante_mata",88,15,"cima"],
	["escadaria",108,7,"cima"],
	["pinguela",112,5,"cima"],
	["gruta_noite",107,4,"cima",NOITE],
	["orla",116,4,"esq"],
	["vau",16,43,"cima"],
	["placas",16,34,"cima"],
	["margem",13,49,"cima"],
	["padaria",58,28,"cima"],
	["padaria_chuva",58,28,"cima",MANHA,"chuva"],
	["padaria_noite",58,28,"cima",NOITE],
]
const NOVAS:=[
	["travessia",68,2,"dir"],
	["gruta",107,4,"cima"],
	["farol",124,62,"cima"],
	["farol_noite",124,62,"cima",NOITE],
	["pier_baixa",123,66,"baixo"],
	["pier_alta",123,66,"baixo",TARDE],
]
# Um corte a cada mudança de ponto de partida/hora. Os alvos de cada trecho
# são alcançados pelo direcional virtual. A visita ao farol usa toque na porta.
const PASSEIO:=[
	[["fazenda",7,9,"dir"],[Vector2i(39,18),Vector2i(39,17),Vector2i(40,13),Vector2i(40,10)]],
	[["vila",37,20,"dir",POENTE],[Vector2i(42,21),Vector2i(43,20),Vector2i(49,20),Vector2i(49,18),Vector2i(55,20)]],
	[["ponte_alta",66,2,"dir"],[Vector2i(68,2),Vector2i(70,2)]],
	[["nascente",65,10,"dir"],[Vector2i(66,9),Vector2i(72,9),Vector2i(75,8)]],
	[["mata_serra",97,11,"dir"],[Vector2i(99,11),Vector2i(108,10),Vector2i(108,4),Vector2i(107,4)]],
	[["vale",24,34,"baixo"],[Vector2i(24,39),Vector2i(18,39)]],
	[["mangue",17,57,"esq",TARDE],[Vector2i(8,58),Vector2i(8,61),Vector2i(6,61)]],
	[["litoral",116,62,"dir",POENTE],[Vector2i(121,62),Vector2i(123,61),Vector2i(123,66)]],
	[["farol",124,62,"cima"],[]],
]
var diretorio:=OS.get_environment("OITO_OUT")
var nova:=OS.get_environment("OITO_NOVO")=="1"
var controle_fixo:=OS.get_environment("OITO_CONTROLE")=="1"
var video:=OS.get_environment("OITO_FILME")=="1"
var diario:FileAccess
var falhas:=0
var vistas:=0
var trechos:=0
var visitas:=0

func posar(v:Array) -> bool:
	var celula:=Vector2i(v[1],v[2])
	var hora:=int(v[4]) if v.size()>=5 else MANHA
	var tempo:=String(v[5]) if v.size()>=6 else "sol"
	s.pos=Farm._centro(celula)
	s.facing=v[3]
	s.day=dia_vista
	s.minute=hora
	s.clima=tempo
	s.clima_forcado=tempo
	s.tool_idx=Farm.Defs.TOOLS.find("mao")
	m.world.redesenhar()
	for i in 8:m.world.atualizar(PASSO)
	m._process(0.0)
	await process_frame
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	m._process(0.0)
	await process_frame
	if not s._pe_livre(s.pos) or s.celula()!=celula:
		print("POSE_BLOQUEADA ",v, " real=",s.celula())
		falhas+=1
		return false
	assert(s.loc=="fazenda" and s.minute==hora and s.day==dia_vista and s.clima==tempo)
	assert(m.touch.visible and m.hud.visible and not m.pausado)
	assert(m.world.camera.zoom==Vector2.ONE and m.world.foco_camera==null)
	return true

func capturar(v:Array):
	if not await posar(v):return
	if controle_fixo:
		assert(not video)
		m.world.camera.offset=Vector2.ZERO
		m.world.camera.force_update_scroll()
		await process_frame
	await registrar_vista(v[0])

func registrar_vista(id:String):
	assert(m.world.camera.zoom==Vector2.ONE and m.hud.visible and m.touch.visible)
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	var centro:Vector2=m.world.camera.get_screen_center_position()
	assert(img.get_size()==RESOLUCAO)
	assert(img.save_png(diretorio.path_join(id+".png"))==OK)
	diario.store_csv_line(PackedStringArray([id,avatar,s.day,s.hora_texto(),s.clima,
		"alta" if Farm.Mares.alta(s) else "baixa",s.celula().x,s.celula().y,s.facing,
		centro.x,centro.y,m.world.camera.zoom.x,m.world.luz.color.to_html(false),
		img.get_width(),img.get_height()]))
	vistas+=1
	print("OITO_VISTA ",id," ",s.celula()," ",s.hora_texto()," ",centro," ",m.world.luz.color)

func gravar_trecho(trecho:Array):
	var v:Array=trecho[0]
	if not await posar(v):return
	var inicio:=frames
	var hora:=s.hora_texto()
	filme=diretorio.path_join("quadros")
	await passar(8)
	if v[0]=="farol":await visitar_farol(false)
	for destino:Vector2i in trecho[1]:
		await ate(destino)
		assert(s.celula()==destino and s.loc=="fazenda" and not m.pausado)
	await passar(14)
	filme=""
	diario.store_csv_line(PackedStringArray([v[0],inicio,frames-1,s.day,hora,s.hora_texto(),
		v[1],v[2],s.celula().x,s.celula().y]))
	trechos+=1
	print("OITO_TRECHO ",v[0]," ",inicio," a ",frames-1," ",s.celula())

func visitar_farol(png:bool):
	var p:Dictionary=s.lay.portal_sala("farol")
	assert(not p.is_empty() and p.portas.has(Vector2i(124,61)))
	assert(s.celula()==Vector2i(124,62))
	await andar(Vector2i(124,61),"farol",p.entrada)
	if png:await create_timer(0.65).timeout
	else:await passar(22)
	m._process(0.0)
	await process_frame
	assert(s.loc=="farol" and s.celula()==p.entrada and s._pe_livre(s.pos))
	if png:await registrar_vista("sala_farol")
	else:
		# Aproximação e observação da lente usando o mesmo controle da partida.
		await andar(Vector2i(5,4),"farol",Vector2i(5,4))
		var leitura:=s.contexto()
		assert(leitura.tipo=="ler" and leitura.ok and s.alvo()==Vector2i(5,3),str(leitura))
		tocar(m.touch.rect_a.get_center())
		await passar(35)
		print("OITO_LENTE ",leitura.texto)
	await andar(p.saidas[0],"fazenda",p.retorno)
	if png:await create_timer(0.65).timeout
	else:await passar(10)
	assert(s.loc=="fazenda" and s.celula()==p.retorno and s._pe_livre(s.pos))
	visitas+=1
	print("OITO_ENTROU_SAIU ",p.portas," → ",p.entrada," → ",p.saidas[0]," → ",p.retorno)

func rodar():
	if DisplayServer.get_name()=="headless" or DisplayServer.window_get_size()!=RESOLUCAO:
		push_error("Rodar em janela 585×270 para validar a câmera a 1×.")
		quit(1)
		return
	seed(1712)
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	assert(avatar in ["feminino","masculino"])
	assert(filme.is_empty() and saida.is_empty())
	root.size=RESOLUCAO
	slot="user://oito_vistas_%d.json"%OS.get_process_id()
	s=Farm.new()
	s.day=dia_vista
	s.minute=MANHA
	s.avatar=avatar
	s.tool_idx=Farm.Defs.TOOLS.find("mao")
	assert(not FileAccess.file_exists(slot) and s.salvar(slot))
	await iniciar()
	assert(m._escolher_titulo(true))
	s=m.sim
	await create_timer(0.65).timeout
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	diario.store_line("vista,avatar,dia,hora,clima,mare,pe_x,pe_y,olhar,camera_x,camera_y,zoom,luz_rgb,largura,altura")
	var revisao:=OS.get_environment("OITO_REVISAO")=="1"
	for v in VISTAS:await capturar(v)
	if revisao:
		for v in REVISAO:await capturar(v)
	if nova:
		for v in NOVAS:await capturar(v)
		if await posar(["entrada",124,62,"cima"]):await visitar_farol(true)
	diario.close()
	if video:
		var pasta:=diretorio.path_join("quadros")
		assert(nova and DirAccess.make_dir_recursive_absolute(pasta)==OK)
		assert(DirAccess.get_files_at(pasta).is_empty(),"Use outra pasta para não misturar duas gravações")
		diario=FileAccess.open(diretorio.path_join("trechos.csv"),FileAccess.WRITE)
		diario.store_line("trecho,primeiro,ultimo,dia,hora_inicio,hora_fim,de_x,de_y,ate_x,ate_y")
		for trecho in PASSEIO:
			if revisao and trecho[0][0]=="mata_serra":
				trecho=trecho.duplicate(true)
				trecho[1].append_array([Vector2i(107,5),Vector2i(112,5),Vector2i(116,5)])
			if revisao and trecho[0][0]=="vale":
				trecho=trecho.duplicate(true)
				trecho[1].append_array([Vector2i(16,43)])
			await gravar_trecho(trecho)
		diario.close()
	var esperadas:=VISTAS.size()+(REVISAO.size() if revisao else 0)+(NOVAS.size()+1 if nova else 0)
	if falhas or vistas!=esperadas or visitas!=int(nova)+int(video) or (video and trechos!=PASSEIO.size()):
		push_error("Faltaram capturas. Conferir as duas versões.")
		quit(1)
		return
	await preload("encerrar_m08.gd").liberar(m)
	print("OITO_FIM ",avatar," vistas=",vistas," trechos=",trechos," passos=",passos," quadros=",frames)
	quit()
