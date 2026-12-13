extends SceneTree
## godot --headless --path godot -s "$PWD/tools/inicio_oficios.gd"
## Partida configurada, relógio, colisão, rotas do mapa, cama e recarga.
## O quadro usa os sinais dos botões. O toque é testado em semana_vila_mm50.
const F=preload("res://scripts/sim/farm_sim.gd")
const V=F.SemanaVila
const Q=F.Queijaria
const S=F.Secador
const I=preload("res://scripts/ui/guia_insumos.gd")
const Quadro=preload("res://scripts/ui/quadro_povoado.gd")
const C=Vector2i(60,18)
const DT:=16.0/70.0
var s:Object
var passos:=0
var acoes:=0
var recargas:=0
var concluidas:=0

func _init():
	call_deferred("rodar")
	# Se uma asserção interromper rodar() antes de quit(), falhar no próximo quadro.
	call_deferred("vigiar")

func vigiar():
	if concluidas!=6:
		quit(1)

func tempo(segundos:float):
	var dia:int=s.day
	while segundos>0.000001:
		var dt:=minf(0.25,segundos)
		s.avancar_minutos(dt*s.minutos_por_segundo())
		s.tick_mundo(dt)
		segundos-=dt
	assert(dia==s.day and s._pe_livre(s.pos),str([s.loc,s.pos,s.day,s.minute]))

func andar(d:Vector2i,n:=1):
	for i in n:
		var local:String=s.loc
		var de:Vector2i=s.celula()
		assert(s.mover(Vector2(d),DT),str([de,d,s.day]))
		tempo(DT)
		if local==s.loc:
			assert(s.pos.distance_to(F._centro(de+d))<0.01,str([de,d,s.pos]))
		passos+=1

func ir(c:Vector2i):
	assert(s.loc=="fazenda" and not s.lay.bloqueada(c),str(c))
	if s.celula()==c:
		return
	if s.celula().distance_squared_to(c)==1 and not s.bloqueada(c):
		andar(c-s.celula())
		return
	s.guia.marcar(s,c)
	assert(s.guia.distancias.has(s.celula()),str([s.celula(),c]))
	for i in 300:
		if s.celula()==c:
			break
		var pista:String=s.guia.indicar(s)
		if pista=="Espere a passagem liberar":
			tempo(0.25)
			continue
		var partes:=pista.split(" · ")
		assert(partes.size()==3,pista)
		andar(s.guia.RUMOS.find_key(partes[1]))
	assert(s.celula()==c and s.loc=="fazenda",str([s.celula(),c]))

func mirar(c:Vector2i,ferramenta:="mao"):
	var baixo:bool=c in [S.ESQ,S.DIR]
	ir(c+(Vector2i.UP if baixo else Vector2i.DOWN))
	s.facing="baixo" if baixo else "cima"
	s.tool_idx=F.Defs.TOOLS.find(ferramenta)
	assert(s.alvo()==c and s._pe_livre(s.pos))

func acao(c:Vector2i,tipo:String,ferramenta:="mao"):
	mirar(c,ferramenta)
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo==tipo and ctx.ok,str([s.day,c,tipo,ctx]))
	var r:Dictionary=s.usar()
	assert(r.ok and r.tipo==tipo,str(r))
	acoes+=1
	tempo(1.0)

func reabrir():
	var path:="user://inicio_oficios_%d.json"%OS.get_process_id()
	assert(s.salvar(path),F.validar(s.para_dict()))
	var novo:=F.new()
	assert(novo.carregar(path)=="")
	assert(novo.day==s.day and novo.inv==s.inv and novo.gold==s.gold)
	assert(novo.prog.stats==s.prog.stats)
	# A leitura completa chaves opcionais do solo. Compare o formato persistido.
	var antes:Dictionary=s.para_dict()
	var depois:Dictionary=novo.para_dict()
	assert(antes.solo==depois.solo and antes.manejo_solo==depois.manejo_solo)
	assert(V.estado(novo)==V.estado(s) and S.estado(novo)==S.estado(s) and Q.estado(novo)==Q.estado(s))
	s=novo
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	recargas+=1

func dormir():
	ir(Vector2i(7,8))
	andar(Vector2i.UP)
	assert(s.loc=="casa" and s.celula()==Vector2i(8,9))
	andar(Vector2i.UP,3)
	andar(Vector2i.LEFT,5)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	var dia:int=s.day
	assert(s.contexto().tipo=="dormir" and s.usar().ok)
	assert(s.day==dia+1 and not s.dormiu_tarde)
	reabrir()
	andar(Vector2i.RIGHT,5)
	andar(Vector2i.DOWN,5)
	assert(s.loc=="fazenda" and s.celula()==s.lay.spawn)

func quadro():
	mirar(C)
	if s.minute<480:
		tempo((481.0-s.minute)/s.minutos_por_segundo())
	assert(V.Coop.acesso(s),str([s.day,s.minute,s.contexto()]))

## Tanto a cesta de nabos quanto a de peixes financiam Do vale ao cais.
## O autor depende do desafio inscrito, e não do caminho até a prensa.
func bilhete(premio:int)->String:
	var antes:Dictionary=s.para_dict().duplicate(true)
	var tela:=Quadro.new()
	root.add_child(tela)
	tela.abrir(s,ThemeDB.fallback_font)
	var painel:=tela.painel
	painel.get_node("abrir_semana").pressed.emit()
	if V.estado(s)=="livre":
		var ler:Button=painel.get_node("semana_bilhete")
		var cesta:Button=painel.get_node("semana_troca")
		assert(not ler.disabled and not ler.get_rect().intersects(cesta.get_rect()))
		ler.pressed.emit()
	assert(painel.get_node("semana_autor").text.begins_with("Bento"))
	var texto:String=painel.get_node("semana_recado").text
	assert("queijo" in texto.to_lower() and ("adubo" if premio==1 else "ração") in texto)
	assert(V.PREMIOS[premio][2] in painel.get_node("semana_recebido").text)
	assert(not painel.has_node("semana_premio_1") and not painel.has_node("semana_premio_2"))
	tela.free()
	assert(not V.retirar(s,1) and not V.retirar(s,2) and s.para_dict()==antes)
	return texto

func proxima_semana(via:int,premio:int,texto:String)->bool:
	assert(not texto.is_empty() and bilhete(premio)==texto)
	var dia_troca:int=s.prog.stats[V.TROCA]
	for noite in range(s.day,8):
		dormir()
	quadro()
	assert(s.day==8 and V.estado(s)=="livre" and bilhete(premio)==texto)
	assert(V.iniciar(s,1) and V.avancos(s.prog.stats)==[0,0])
	reabrir()
	assert(V.estado(s)=="ativo" and not s.prog.stats.has(V.P))
	assert(s.prog.stats[V.TROCA]==dia_troca and s.prog.stats[V.VIA]==via)
	var antes:Dictionary=s.para_dict().duplicate(true)
	for id in [1,2]:
		assert("já recebeu" in V.oferta(s,id).motivo and not V.trocar(s,id))
	assert(s.para_dict()==antes)
	print("BILHETE_REABERTO via=",via," premio=",premio," dia=",s.day," cesta_unica=1")
	return true

func materiais(id:String,qtd:int):
	for i in qtd:
		if s.inv.get(id,0)>=qtd:
			break
		var pe:Vector2i=I._coleta(s,id)
		assert(pe.x>=0)
		acao(pe+Vector2i.UP,"coletar_recurso")
	assert(s.inv.get(id,0)>=qtd)

func horta():
	for x in range(8,16):
		var c:=Vector2i(x,13)
		if s.day==1:
			acao(c,"lavrar","enxada")
			acao(c,"plantar","sementes")
		if s.day==5:
			acao(c,"colher")
		elif not s.soil[c].molhado:
			acao(c,"regar","regador")

func carreira(perfil:String,avatar:String):
	var inicio_passos:=passos
	var inicio_acoes:=acoes
	var inicio_recargas:=recargas
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre" if avatar=="masculino" else "historia",perfil,true))
	s.avatar=avatar
	assert(s.day==1 and s.inv.nabo==0)
	for item in ["madeira","pedra",Q.QUEIJO,"milho"]:
		assert(s.inv.get(item,0)==0)
	horta()
	materiais("madeira",6)
	materiais("pedra",3)
	quadro()
	assert(V.iniciar(s,2))
	acao(S.ESQ,"secador_base")
	acao(S.DIR,"secador_cobrir")
	for dia in range(2,6):
		dormir()
		horta()
	assert(s.day==5 and s.inv.nabo==8)
	quadro()
	assert(s.inv.madeira==2 and s.inv.pedra==1)
	assert(V.trocar(s,1))
	assert(s.inv.nabo==0 and s.inv[Q.QUEIJO]==1 and s.inv.milho==2)
	reabrir()
	assert(not V.trocar(s,1))
	acao(Q.PRENSA,"queijaria_instalar")
	acao(Q.PRENSA,"queijaria_prensar")
	acao(S.ESQ,"secador_milho")
	assert(s.inv.get(Q.QUEIJO,0)==0 and s.inv.milho==1)
	dormir()
	assert(Q.estado(s)=="curando" and S.estado(s)=="pronto")
	acao(S.ESQ,"secador_recolher")
	acao(S.ESQ,"secador_milho")
	assert(s.inv.racao==18 and s.inv.get("milho",0)==0)
	dormir()
	assert(s.day==7 and Q.estado(s)=="pronto" and S.estado(s)=="pronto")
	acao(S.ESQ,"secador_recolher")
	assert(s.inv.racao==36 and V.estado(s)=="ativo")
	acao(Q.PRENSA,"queijaria_retirar")
	var rancho:=avatar=="masculino"
	var ouro:int=s.gold
	var preco:int=s.valor_item(Q.QUEIJO,1)+(12 if rancho else 44)
	acao(Q.RANCHO if rancho else Q.LOJA,"queijaria_rancho" if rancho else "queijaria_vender")
	assert(s.gold==ouro+preco and s.inv.racao==(44 if rancho else 36))
	assert(V.estado(s)=="premio" and V.avancos(s.prog.stats)==[1,2])
	quadro()
	var premio:=1 if rancho else 2
	assert(V.retirar(s,premio))
	assert(s.inv.racao==44 and s.inv.get("adubo",0)==(3 if rancho else 0))
	var texto:=bilhete(premio)
	reabrir()
	assert(V.estado(s)=="recebido" and not V.retirar(s,premio))
	assert(s.day==7 and passos>inicio_passos and acoes-inicio_acoes>=32 and recargas-inicio_recargas==8)
	print("INICIO_OFICIOS ",perfil," ",avatar," dia=",s.day," minuto=",int(s.minute),
		" passos=",passos-inicio_passos," acoes=",acoes-inicio_acoes," recargas=",recargas-inicio_recargas)
	assert(proxima_semana(1,premio,texto))
	concluidas+=1

func rodar():
	for perfil in ["desafio","classico","tranquilo"]:
		for avatar in ["masculino","feminino"]:
			carreira(perfil,avatar)
	if concluidas==6:
		print("INICIO_OFICIOS_OK partidas=",concluidas," passos=",passos," acoes=",acoes," recargas=",recargas)
		quit()
	else:
		quit(1)
