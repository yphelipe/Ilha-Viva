extends SceneTree
## Ensaio local com o analógico tátil e o solo da carreira. O atraso simula
## quadros finais sem amostra de arrasto antes de soltar o dedo.
const F=preload("res://scripts/sim/farm_sim.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
const T=preload("res://scripts/ui/touch.gd")

func _init():
	call_deferred("rodar")

func deslizar(painel, avatar, duracao, dt, atraso, partida=null,origem=180.0):
	var s=partida if partida!=null else F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	s.avatar=avatar
	var inicio=InputEventScreenTouch.new()
	inicio.index=0
	inicio.pressed=true
	inicio.position=Vector2(52,origem)
	painel._input(inicio)
	var tempo=0.0
	while tempo+dt<duracao-atraso:
		tempo+=dt
		var drag=InputEventScreenDrag.new()
		drag.index=0
		drag.position=Vector2(52,origem+(252-origem)*tempo/duracao)
		painel._input(drag)
		s.mover(painel.vetor,dt)
		s.tick_mundo(dt)
	inicio.pressed=false
	inicio.position=Vector2(52,252)
	painel._input(inicio)
	var p=s.pos.y
	if not s.alvo().y in range(12,18):
		return [p,false]
	for i in [0,2,1]:
		s.tool_idx=i
		if not s.usar().ok:
			return [p,false]
	var solo=s.para_dict()["solo"]
	return [p,solo.size()==1 and solo[0].slice(2,5)==[1,1,"nabo"]]

func rodar():
	root.content_scale_size=Vector2i(585,270)
	var p=T.new()
	root.add_child(p)
	p.iniciar(ThemeDB.fallback_font)
	await process_frame
	p._layout()
	for d in [1.05,1.45]:
		var total:=0
		var ok:=0
		var menor:=1000.0
		var maior:=0.0
		for avatar in ["feminino","masculino"]:
			for dt in [.016,.05,.0833,.125,.20,.24]:
				for atraso in [.0,.12,.24,.40,.55]:
					var resultado=deslizar(p,avatar,d,dt,atraso)
					total+=1
					menor=minf(menor,resultado[0])
					maior=maxf(maior,resultado[0])
					ok+=int(resultado[1])
		print("GESTO ",d," s ",ok,"/",total," y=",menor," até ",maior)
		if d==1.45 and ok!=total:
			push_error("O gesto da CI não chegou ao canteiro")
			quit(1)
			return
	# Reproduzir as três paradas reais e completar só pelo analógico.
	var corrigidos:=0
	for avatar in ["feminino","masculino"]:
		for y in [174.58,168.18,175.122772216797]:
			for dt in [.016,.05,.0833,.125,.20,.24]:
				var sim=F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
				sim.pos.y=y
				sim.facing="baixo"
				assert(sim.alvo().y<12 and sim.alvo().x==7)
				var resultado=deslizar(p,avatar,.9,dt,.22,sim)
				assert(resultado[1] and sim.alvo().x==7)
				corrigidos+=1
	assert(corrigidos==36)
	print("PARADAS_MM47_OK ",corrigidos)
	# Confirmar as paradas de e8ad690 sem disparar a mira de solo.
	# No headless a janela padrão é 16:9. Reproduzir o canvas de 1170×540 do aparelho.
	p.ctl.size=Vector2(585,270)
	p._layout()
	assert(p.ctl.size==Vector2(585,270))
	var miras:=[0]
	p.toque_solo=func(_p):
		miras[0]+=1
		return Callable()
	var ensaios:=0
	for avatar in ["masculino","feminino"]:
		for dt in [.016,.05,.0833,.125,.20,.24]:
			for atraso in [.0,.12,.24,.40,.55]:
				for y in [158.0,171.718,174.075]:
					var sim=F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
					sim.pos.y=y
					var duracao:=1.45 if y==158.0 else 1.25
					var r=deslizar(p,avatar,duracao,dt,atraso,sim,192.0)
					assert(r[1] and sim.alvo().x==7,str([avatar,y,dt,atraso,r]))
					ensaios+=1
	assert(ensaios==180 and miras[0]==0)
	print("TINTURA_PARADAS_OK ",ensaios)
	print("GESTO_MM46_OK")
	p.queue_free()
	await process_frame
	quit()
