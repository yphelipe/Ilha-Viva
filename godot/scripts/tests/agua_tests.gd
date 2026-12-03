extends SceneTree
## M10 água do protagonista: godot --headless --path godot -s res://scripts/tests/agua_tests.gd
const AguaH=preload("res://scripts/sim/agua_hero.gd")
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _init() -> void:
	var poly: PackedVector2Array=PackedVector2Array([Vector2(0,0),Vector2(40,0),Vector2(40,40),Vector2(0,40)])
	var polys: Array=[poly]
	check(AguaH.depth(Vector2(100,100),polys)==0.0,"fora do córrego não há água")
	var edge: float=AguaH.depth(Vector2(2,20),polys)
	var mid: float=AguaH.depth(Vector2(20,20),polys)
	check(edge>0.0 and edge<AguaH.SHALLOW,"perto da margem é vau (%.2f)" % edge)
	check(mid==1.0,"no meio do canal é fundo (%.2f)" % mid)
	var ford: PackedVector2Array=PackedVector2Array([Vector2(0,16),Vector2(40,16),Vector2(40,24),Vector2(0,24)])
	check(is_equal_approx(AguaH.travel_depth(Vector2(20,20),polys,[ford]),0.32),"vau limita profundidade sem apagar água")
	check(AguaH.travel_depth(Vector2(20,28),polys,[ford])==AguaH.depth(Vector2(20,28),polys),"fora da faixa rasa preserva profundidade")
	check(AguaH.travel_depth(Vector2(100,100),polys,[ford])==0.0,"vau nao cria agua")
	check(AguaH.state_of(0.0)=="terra" and AguaH.state_of(edge)=="vau" and AguaH.state_of(mid)=="nado","estados terra/vau/nado")
	check(AguaH.SPEED.nado<AguaH.SPEED.vau and AguaH.SPEED.vau<AguaH.SPEED.terra,"nadar é mais lento que vadear, que é mais lento que andar")
	check(AguaH.SUBMERGE.nado>AguaH.SUBMERGE.vau and AguaH.SUBMERGE.terra==0.0,"submersão visual cresce com a profundidade")
	check(AguaH.energy_per_min("nado",20.0)>AguaH.energy_per_min("vau",20.0) and AguaH.energy_per_min("terra",20.0)==0.0,"nadar cansa mais que vadear")
	check(AguaH.energy_per_min("nado",2.0)>AguaH.energy_per_min("nado",22.0)*1.5,"água fria cansa bem mais")
	check(not AguaH.can_start_deep(0.1) and AguaH.can_start_deep(0.6),"exausto não começa a nadar; descansado começa")
	# M17: entrada progressiva (profundidade em S), histerese de nado, submersão/velocidade contínuas e correnteza pela tangente do canal
	var prev: float=0.0
	var maxstep: float=0.0
	for xi in range(1,24):
		var dd: float=AguaH.depth(Vector2(float(xi),20.0),polys)
		maxstep=maxf(maxstep,absf(AguaH.submerge_of(dd)-AguaH.submerge_of(prev)))
		prev=dd
	check(maxstep<0.05,"a linha d'água sobe de forma contínua pela rampa de margem (maior salto %.3f por px)" % maxstep)
	check(AguaH.state_hyst(0.55,"vau")=="vau" and AguaH.state_hyst(0.55,"nado")=="nado","histerese: 0,55 é vau vindo da margem e nado vindo do fundo")
	check(AguaH.state_hyst(0.7,"vau")=="nado" and AguaH.state_hyst(0.3,"nado")=="vau" and AguaH.state_hyst(0.0,"nado")=="terra","histerese: limiares de entrada e saída do nado")
	check(AguaH.speed_of(0.0)==1.0 and AguaH.speed_of(0.5)<AguaH.speed_of(0.2) and AguaH.speed_of(1.0)<=AguaH.SPEED.nado+0.001,"velocidade decresce com a profundidade")
	check(AguaH.current_drift(Vector2(100,100),0.0)==Vector2.ZERO,"fora d'água não há correnteza")
	var Atlas=preload("res://scripts/sim/atlas.gd")
	var ch: Array=Atlas.meta().get("canais",[])
	if not ch.is_empty():
		var pp: Array=ch[0].pontos
		var mid_p: Vector2=Vector2(float(pp[2][0]),float(pp[2][1]))
		var dr: Vector2=AguaH.current_drift(mid_p,1.0)
		var tg: Vector2=(Vector2(float(pp[3][0]),float(pp[3][1]))-Vector2(float(pp[2][0]),float(pp[2][1]))).normalized()
		check(dr.length()>3.0 and dr.normalized().dot(Atlas.flow_dir(mid_p,40.0))>0.99,"a deriva segue a tangente local do canal (%.1f px/s)" % dr.length())
		check(AguaH.current_drift(mid_p,1.0).length()>AguaH.current_drift(mid_p,0.3).length(),"mais fundo, mais correnteza")
	# campaign accounting: energy falls with swimming time, minutes counted separately for wading and swimming
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	var c: Dictionary=w.camp()
	c.needs.energy=0.9
	var msg: String=AguaH.tick(w.state,10.0,"nado",18.0)
	check(float(c.needs.energy)<0.9-0.05 and float(c.needs.energy)>0.7,"10 min nadando gastam energia moderada (%.2f)" % float(c.needs.energy))
	AguaH.tick(w.state,5.0,"vau",18.0)
	check(float(c.progress.stats.get("swum",0.0))==10.0 and float(c.progress.stats.get("waded",0.0))==5.0,"minutos nadados e vadeados registrados")
	c.needs.energy=0.17
	check(AguaH.tick(w.state,3.0,"nado",18.0)!="","exaustão gera aviso para voltar à margem")
	# hydration bug guard: being in the water must never lower thirst (swimming makes the player thirstier)
	c.needs.thirst=0.3
	AguaH.tick(w.state,10.0,"nado",18.0)
	check(float(c.needs.thirst)>0.3,"nadar não hidrata: a sede sobe (%.3f)" % float(c.needs.thirst))
	c.needs.thirst=0.3
	AguaH.tick(w.state,10.0,"vau",18.0)
	check(float(c.needs.thirst)>=0.3,"vadear não hidrata")
	# safety: the rescue point is on dry land outside the water, for every position in the channel
	var worst: float=0.0
	for y in range(2,40,6):
		for x in range(2,40,6):
			var rp: Vector2=AguaH.rescue_point(Vector2(x,y),polys)
			worst=maxf(worst,AguaH.depth(rp,polys))
	check(worst==0.0,"o ponto de resgate fica fora da água em todo o canal (profundidade máxima %.2f)" % worst)
	var before: float=float(c.needs.energy)
	AguaH.tick(w.state,10.0,"terra",18.0)
	check(float(c.needs.energy)==before,"em terra a função não altera a energia")
	check(w.validate()=="","a campanha continua válida depois de nadar: "+w.validate())
	print("M10_AGUA ",JSON.stringify({"failures":failures.size()}))
	if failures.is_empty():
		print("M10_AGUA_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
