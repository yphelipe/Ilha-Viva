extends SceneTree
## Ensaio com posições preparadas no quadro e na cama. O caminho entre
## os canteiros usa o movimento da simulação, sem escrever no solo ou na meta.
const F=preload("res://scripts/sim/farm_sim.gd")
const M=preload("res://scripts/ui/menu_jogo.gd")
const R=preload("res://scripts/sim/roteiro_semana.gd")
const V=F.SemanaVila
var s:=F.new()
var m:M
var telas:=0
var passos:=0
var acoes:=0

func _init():
	call_deferred("rodar")

func tocar(id:String):
	var b:Button=m.find_child(id,true,false)
	assert(b!=null and not b.disabled,id)
	var pos:=b.get_global_transform_with_canvas()*(b.size*0.5)
	for p in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=pos
		e.pressed=p
		root.push_input(e,true)
	await process_frame
	await process_frame

func abrir(rotulo:String):
	var antes:=s.para_dict().duplicate(true)
	m=M.new()
	root.add_child(m)
	m.abrir(s,ThemeDB.fallback_font,{})
	await process_frame
	await tocar("aba_diario")
	assert(m.aba=="diario")
	await tocar("abrir_semana_diario")
	assert(m.aba=="semana" and s.para_dict()==antes)
	var vistos:Array[Rect2]=[]
	for item in m.corpo.get_children():
		var r:Rect2=item.get_rect()
		assert(Rect2(Vector2.ZERO,m.corpo.size).encloses(r),str([rotulo,item.name,r]))
		for z in vistos:
			assert(not z.intersects(r),str([rotulo,item.name,z,r]))
		vistos.append(r)
	assert(m.status.size.x<=m.corpo.size.x)
	assert(not m.find_child("semana_premio_1",true,false))
	assert(not m.find_child("semana_rota_1",true,false))
	var caminho:=OS.get_environment("DIARIO_ILHA")
	if caminho!="" and DisplayServer.get_name()!="headless":
		await create_timer(0.24).timeout
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(caminho.path_join("%s_%d.png"%[rotulo,root.size.x]))==OK)
	telas+=1

func quadro():
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(60,19))
	s.facing="cima"
	s.minute=600
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(V.Coop.acesso(s))

func seguir():
	for passo in 160:
		if s.celula()==s.guia.marca: break
		var partes:=s.guia.indicar(s).split(" · ")
		assert(partes.size()==3,str([s.celula(),partes]))
		var d:Vector2i=s.guia.RUMOS.find_key(partes[1])
		assert(s.mover(Vector2(d),16.0/70.0))
		assert(s._pe_livre(s.pos))
		passos+=1
	assert(s.celula()==s.guia.marca)
	var pista:=s.guia.indicar(s)
	var partes:=pista.split(" para ")
	assert(partes.size()==2,pista)
	s.facing={"cima":"cima","baixo":"baixo","a esquerda":"esq","a direita":"dir"}[partes[1]]
	s.tool_idx=F.Defs.TOOLS.find({"Enxada":"enxada","Regador":"regador","Sementes":"sementes","Mão":"mao"}[partes[0]])
	var ctx:=s.contexto()
	assert(ctx.ok and ctx.tipo==s.guia.nome().to_lower(),str([pista,s.celula(),s.alvo(),ctx]))
	assert(s.usar().ok)
	acoes+=1

func percurso(largura:int):
	root.content_scale_size=Vector2i(largura,270)
	root.size=root.content_scale_size*2
	s=F.nova_carreira_configurada(F.Perfis.criar("historia" if largura==480 else "vida_livre","classico",true))
	s.avatar="masculino" if largura==480 else "feminino"
	await abrir("01_vila")
	assert("8h" in m.status.text)
	await tocar("semana_quadro")
	assert(s.guia.destino=="praca" and s.guia.distancias.has(s.celula()))
	quadro()
	assert(V.iniciar(s,1))
	s.clima_forcado="sol"
	s.clima="sol"
	for dia in 5:
		await abrir("02_horta_%d"%dia)
		var a:=R.canteiro(s,dia==0)
		var antes:=s.para_dict().duplicate(true)
		await tocar("semana_canteiro")
		assert(s.para_dict()==antes and s.guia.caderno=="semana" and s.guia.marca==a.pe)
		for j in 16:
			if s.guia.caderno!="semana": break
			seguir()
		assert(V.avancos(s.prog.stats)==[4,4 if dia==4 else 0])
		if dia<4:
			var p:=R.horta(s,6-dia)
			assert(p.manual==4 and p.regar==0 and p.prontas==0,str(p))
			s.dormir(false)
			s.loc="fazenda"
			s.pos=F._centro(s.lay.spawn)
	assert(s.guia.destino=="praca" and V.estado(s)=="premio" and s.inv.nabo==4)
	await abrir("03_premio")
	await tocar("semana_voltar")
	assert(m.aba=="diario")
	m.free()
	quadro()
	assert(V.retirar(s,1))
	await abrir("04_lucia")
	m.free()
	for i in 3: s.dormir(false)
	quadro()
	assert(V.iniciar(s,2))
	await abrir("05_oficios")
	await tocar("semana_prensa")
	assert(m.aba=="queijaria")
	m.free()
	s.day+=6
	await abrir("06_prazo")
	assert("excede" in V.andamento(s)[2])
	await tocar("semana_secador")
	assert(m.aba=="secador")
	m.free()
	s.day+=1
	assert(V.estado(s)=="expirou")
	await abrir("07_prazo_passou")
	m.free()
	quadro()
	assert(V.iniciar(s,1))
	s.guia.definir(s,"casa")
	R.avancar(s)
	assert(s.guia.destino=="casa")
	s.day=85
	assert(R.canteiro(s,true).is_empty())
	assert(R.horta(s,0).manual==0)

func rodar():
	for largura in [480,585]:
		await percurso(largura)
	assert(telas==22 and passos>0 and acoes==56,str([telas,passos,acoes]))
	print("DIARIO_SEMANA_OK telas=",telas," passos=",passos," ações=",acoes)
	quit()
