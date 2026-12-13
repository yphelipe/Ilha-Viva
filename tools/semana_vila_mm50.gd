extends SceneTree
## Testes com ação da simulação, insumos e posições preparados para isolar as metas.
const F=preload("res://scripts/sim/farm_sim.gd")
const V=F.SemanaVila
const Q=F.Queijaria
const S=F.Secador
const Tela=preload("res://scripts/ui/quadro_povoado.gd")
var s:=F.new()
var q:Tela
var salvos:=0
var toques:=0
var acoes:=0
var recargas:=0

func _init():
	call_deferred("rodar")

func mirar(c:Vector2i,baixo:=false,ferramenta:=3):
	s.loc="fazenda"
	s.pos=F._centro(c+(Vector2i.UP if baixo else Vector2i.DOWN))
	s.facing="baixo" if baixo else "cima"
	s.tool_idx=ferramenta
	assert(s._pe_livre(s.pos) and s.alvo()==c,str([c,s.celula(),s.tool_name()]))

func quadro():
	mirar(Vector2i(60,18),false,F.Defs.TOOLS.find("mao"))
	s.minute=600
	assert(s.contexto().tipo=="quadro" and V.Coop.acesso(s),str(s.contexto()))

func usar(c:Vector2i,baixo:=false,ferramenta:=3):
	mirar(c,baixo,ferramenta)
	var ctx:=s.contexto()
	assert(s.usar().ok,str([ctx,c,s.tool_name()]))
	acoes+=1

func reabrir():
	var path:="user://semv_%d.json"%OS.get_process_id()
	assert(s.salvar(path),F.validar(s.para_dict()))
	var novo:=F.new()
	assert(novo.carregar(path)=="")
	assert(novo.prog.stats==s.prog.stats and novo.inv==s.inv and V.estado(novo)==V.estado(s))
	s=novo
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	recargas+=1

func abrir():
	q=Tela.new()
	root.add_child(q)
	q.abrir(s,ThemeDB.fallback_font)
	q.salvar_pedido.connect(func():salvos+=1)
	await process_frame
	await process_frame
	await tocar("abrir_semana")

func tocar(id:String):
	var b:Button=q.painel.get_node(id)
	assert(b.is_visible_in_tree() and not b.disabled,id)
	var p:=b.get_global_transform_with_canvas()*(b.size*0.5)
	for dedo in [true,false,true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=dedo
		e.position=p
		root.push_input(e,true)
	toques+=1
	await process_frame
	await process_frame
	for ctrl in q.painel.get_children():
		assert(Rect2(Vector2.ZERO,q.painel.size).encloses(ctrl.get_rect()),str([ctrl.name,ctrl.get_rect()]))
		if ctrl is Button:
			assert(ctrl.size.x<=300 and ctrl.size.y<=26,ctrl.text)

func rodar():
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(960,540)
	s=F.nova_carreira_configurada(F.Perfis.criar("historia","classico",true))
	assert(V.estado(s)=="livre" and not V.iniciar(s,1))
	quadro()
	assert(not V.iniciar(s,9))
	s.minute=420
	assert(not V.iniciar(s,1))
	s.minute=600
	await abrir()
	await tocar("semana_voltar")
	await tocar("abrir_semana")
	await tocar("semana_rota_1")
	assert(salvos==1 and V.estado(s)=="ativo" and not V.iniciar(s,2) and not V.retirar(s,1))
	q.queue_free()
	s.clima_forcado="sol"
	s.clima="sol"
	for x in range(8,12):
		usar(Vector2i(x,13),true,0)
		usar(Vector2i(x,13),true,2)
	for dia in 4:
		for x in range(8,12):
			usar(Vector2i(x,13),true,1)
		s.dormir(false)
	for x in range(8,12):
		usar(Vector2i(x,13),true,F.Defs.TOOLS.find("mao"))
	assert(V.estado(s)=="premio" and not V.retirar(s,1))
	reabrir()
	quadro()
	s.inv.adubo=F.EstoqueTx.MAX_PILHA
	assert(not V.retirar(s,1) and V.estado(s)=="premio")
	s.inv.adubo=0
	await abrir()
	await tocar("semana_premio_1")
	assert(salvos==2 and s.inv.adubo==3 and not V.retirar(s,2) and not V.iniciar(s,2))
	q.queue_free()
	reabrir()
	for i in 3: s.dormir(false)
	quadro()
	assert(V.iniciar(s,1) and V.avancos(s.prog.stats)==[0,0])
	for i in 7: s.dormir(false)
	quadro()
	assert(V.estado(s)=="expirou" and not V.retirar(s,2))
	assert(V.iniciar(s,2))
	var d:=s.para_dict().duplicate(true)
	d.progresso.stats[V.FIM]=s.day
	assert(F.validar(d)!="")
	d=s.para_dict().duplicate(true)
	d.progresso.stats[V.A]=99
	assert(F.validar(d)!="")
	root.content_scale_size=Vector2i(585,270)
	root.size=Vector2i(1170,540)
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar="masculino"
	s.inv.merge({"queijo_fresco":1,"milho":1,"laranja":1,"madeira":6,"pedra":3},true)
	quadro()
	await abrir()
	await tocar("semana_rota_2")
	q.queue_free()
	var mao:=F.Defs.TOOLS.find("mao")
	usar(Q.PRENSA,false,mao)
	usar(Q.PRENSA,false,mao)
	usar(S.ESQ,true,mao)
	usar(S.DIR,true,mao)
	usar(S.ESQ,true,mao)
	s.dormir(false)
	usar(S.ESQ,true,mao)
	usar(S.DIR,true,mao)
	reabrir()
	s.dormir(false)
	usar(S.DIR,true,mao)
	usar(Q.PRENSA,false,mao)
	assert(V.estado(s)=="ativo")
	usar(Q.LOJA,false,mao)
	assert(V.estado(s)=="premio")
	for i in 5: s.dormir(false)
	reabrir()
	quadro()
	assert(V.estado(s)=="premio" and not V.iniciar(s,1))
	var antes:int=s.inv.racao
	await abrir()
	await tocar("semana_premio_2")
	assert(salvos==4 and s.inv.racao==antes+8 and not V.retirar(s,2))
	q.queue_free()
	reabrir()
	await process_frame
	await process_frame
	print("SEMANA_VILA_MM50_OK rotas=2 acoes=",acoes," toques=",toques," recargas=",recargas," pedidos_save=",salvos)
	quit()
