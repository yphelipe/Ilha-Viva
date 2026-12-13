extends SceneTree
## Posições preparadas só para exercitar a interação real e o formato do save.
const F = preload("res://scripts/sim/farm_sim.gd")
const S = F.Secador
const LIMITE = F.EstoqueTx.MAX_PILHA
var s:=F.new()
var testes:=0
var falhas:=0

func _init() -> void:
	call_deferred("rodar")

func checar(ok:bool, texto:String) -> void:
	testes+=1
	if not ok:
		falhas+=1
		push_error(texto)

func mirar(c:Vector2i) -> void:
	s.loc="fazenda"
	s.pos=F._centro(c+Vector2i.UP)
	s.facing="baixo"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	checar(s.alvo()==c and s._pe_livre(s.pos),"Acesso pelo norte: "+str(c))

func reabrir(fase:String) -> void:
	var d:Dictionary=JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true))
	var outra:=F.new()
	var erro:=outra.de_dict(d)
	checar(erro=="","Recarga "+fase+" "+erro)
	if erro!="":
		return
	checar(S.estado(outra)==fase and S.receita(outra)==S.receita(s),"Retomar a etapa "+fase)
	checar(outra.prog.stats==s.prog.stats and outra.inv==s.inv and outra.selecionados==s.selecionados,"Preservar saldos e graus "+fase)
	s=outra

func bloquear(c:Vector2i,erro:String="") -> void:
	mirar(c)
	var d:=s.para_dict().duplicate(true)
	var r:=s.usar()
	checar(not r.ok and (erro=="" or r.motivo==erro) and d==s.para_dict(),"Bloqueio sem débito "+str(r))

func aplicar(c:Vector2i, acao:String) -> Dictionary:
	mirar(c)
	var ctx:=s.contexto()
	var r:=s.usar()
	checar(ctx.tipo=="secador_"+acao and ctx.ok and r.ok,"Uso de "+acao+" "+str(ctx)+str(r))
	var d:=s.para_dict().duplicate(true)
	checar(not S.usar(s,ctx).ok and d==s.para_dict(),"Toque repetido em "+acao)
	return ctx

func recusar(adulteracao:Dictionary) -> void:
	var original:=s.para_dict().duplicate(true)
	var d:=original.duplicate(true)
	d.progresso.stats.merge(adulteracao,true)
	checar(s.de_dict(d)!="" and original==s.para_dict(),"Recusar save inválido "+str(adulteracao))

func campanha(modo:String) -> void:
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.day=28
	s.inv.merge({"madeira":4,"pedra":1,"milho":2,"laranja":1},true)
	s.selecionados={"inv":{"milho":{"selecionado":1}}}
	reabrir("inicio")
	for dados in [{S.TETO:1},{S.LOTE:1},{S.DATA:1},{S.BASE:29},{"secador_pulo":1},{S.BASE:2.1}]:
		recusar(dados)
	bloquear(S.DIR)
	mirar(S.ESQ)
	var ctx:=s.contexto()
	s.facing="cima"
	checar(S.contexto(s,S.ESQ).is_empty() and not S.usar(s,ctx).ok,"Virado de costas")
	s.pos=F._centro(S.ESQ+Vector2i.LEFT)
	s.facing="dir"
	checar(S.contexto(s,S.ESQ).is_empty() and not S.usar(s,ctx).ok,"Atalho lateral")
	mirar(S.ESQ)
	s.tool_idx=0
	checar(S.contexto(s,S.ESQ).is_empty() and not S.usar(s,ctx).ok,"Enxada no lugar da mão")
	mirar(S.ESQ)
	s.loc="casa"
	checar(S.contexto(s,S.ESQ).is_empty() and not S.usar(s,ctx).ok,"Interior")
	mirar(S.ESQ)
	s.inv.pedra=0
	checar(not S.usar(s,ctx).ok and s.inv.madeira==4,"Pedra retirada antes do contato")
	s.inv.pedra=1
	aplicar(S.ESQ,"base")
	checar(s.inv.madeira==2 and s.inv.pedra==0,"Preço da base")
	reabrir("base")
	recusar({S.TETO:27})
	bloquear(S.DIR)
	s.inv.pedra=1
	bloquear(S.ESQ)
	aplicar(S.DIR,"cobrir")
	checar(s.inv.madeira==0 and s.inv.pedra==0,"Preço da cobertura")
	reabrir("livre")
	for dados in [{S.DATA:28},{S.LOTE:1},{S.DATA:27,S.LOTE:1},{S.DATA:28,S.LOTE:3},{S.TOTAL:1,S.ULTIMO:28}]:
		recusar(dados)
	var antigo:=aplicar(S.ESQ,"milho")
	checar(s.inv.milho==1 and s.selecionados.inv.milho.selecionado==1,"Usar primeiro o milho normal")
	bloquear(S.ESQ)
	bloquear(S.DIR)
	reabrir("secando")
	s.dormir(false)
	checar(s.day==29 and S.receita(s)=="milho","Secagem na virada da estação")
	reabrir("pronto")
	bloquear(S.DIR)
	var racao:int=s.inv.racao
	s.inv.racao=LIMITE-17
	bloquear(S.ESQ,"limite_quantidade")
	s.inv.racao=racao
	var coleta:=aplicar(S.ESQ,"recolher")
	checar(s.inv.racao==racao+18 and S.ciclos(s)==1,"Ração integral")
	checar(not S.usar(s,antigo).ok and s.inv.milho==1,"Reuso de comando antigo")
	reabrir("livre")
	recusar({S.TOTAL:2})
	recusar({S.DATA:28,S.LOTE:1})
	aplicar(S.DIR,"laranja")
	checar(s.inv.laranja==0 and S.receita(s)=="laranja","Uma laranja por lote")
	reabrir("secando")
	s.dormir(false)
	s.dormir(false)
	reabrir("pronto")
	bloquear(S.ESQ)
	var adubo:int=s.inv.get("adubo",0)
	s.inv.adubo=LIMITE-1
	bloquear(S.DIR,"limite_quantidade")
	s.inv.adubo=adubo
	aplicar(S.DIR,"recolher")
	checar(s.inv.adubo==adubo+2 and S.ciclos(s)==2,"Adubo com retirada adiada")
	bloquear(S.DIR)
	aplicar(S.ESQ,"milho")
	checar(s.inv.milho==0 and s.selecionados.is_empty(),"Consumo do milho selecionado")
	s.dormir(false)
	mirar(S.ESQ)
	checar(not S.usar(s,coleta).ok and S.ciclos(s)==2,"Recibo antigo recusado na mesma bandeja")
	aplicar(S.ESQ,"recolher")
	reabrir("livre")
	checar(S.ciclos(s)==3 and S.receita(s)=="" and s.inv.racao==racao+36,"Três lotes completos")

func tocar(m:Node, c:Vector2i) -> void:
	mirar(c)
	s.facing="esq"
	m._process(0.04)
	m.world.camera.force_update_scroll()
	var alvo:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
	checar(root.get_visible_rect().has_point(alvo),"Bandeja dentro da tela")
	for dedo in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=alvo
		e.index=1
		e.pressed=dedo
		m.touch._input(e)

func toques() -> void:
	root.content_scale_size=Vector2i(585,270)
	root.size=Vector2i(1170,540)
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.inv.merge({"madeira":4,"pedra":2,"milho":2,"laranja":1},true)
	mirar(S.ESQ)
	var m:=preload("res://scripts/main.gd").new()
	m.save_path="user://qa_secador_mm48.json"
	checar(s.salvar(m.save_path),"Preparar arquivo de percurso")
	root.add_child(m)
	m.set_process(false)
	await process_frame
	checar(m._escolher_titulo(true),"Iniciar percurso por toque")
	s=m.sim
	await process_frame
	tocar(m,S.ESQ)
	checar(S.estado(s)=="base","Toque na base")
	tocar(m,S.DIR)
	tocar(m,S.DIR)
	checar(S.estado(s)=="livre" and s.inv.laranja==1,"Toque duplo na cobertura")
	for i in 5:
		m._process(0.09)
	tocar(m,S.DIR)
	checar(S.receita(s)=="laranja" and s.inv.laranja==0,"Toque no lote de laranja")
	s.dormir(false)
	var antes:int=s.inv.get("adubo",0)
	tocar(m,S.DIR)
	tocar(m,S.DIR)
	checar(S.estado(s)=="livre" and s.inv.adubo==antes+2 and S.ciclos(s)==1,"Retirada única por toque")
	for player in m.find_children("*","AudioStreamPlayer",true,false):
		player.stop()
		player.stream=null
	await create_timer(0.32).timeout
	m.queue_free()
	await process_frame
	await create_timer(0.35).timeout

func rodar() -> void:
	for modo in ["historia","vida_livre"]:
		campanha(modo)
	await toques()
	print("SECADOR_MM48 testes=%d falhas=%d" % [testes,falhas])
	quit(int(falhas>0))
