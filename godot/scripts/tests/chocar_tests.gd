extends SceneTree
## M09.2 reprodução das galinhas: godot --headless --path godot -s res://scripts/tests/chocar_tests.gd
## galo comprável (limite 1), choca só com galo + galinha adulta + ovos, galinha choca não bota, 21 dias, pintinhos crescem alimentados,
## matéria conservada (campanha + fauna), choca abandonada devolve ao solo, save/load no meio da choca.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const PoultryCare=preload("res://scripts/sim/poultry_care.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	var home: Vector2=PoultryCare.shelter_point({})
	var w=S.make({"profile":"campaign","coop":{"x":home.x,"y":home.y},"delivery":{"x":735.0,"y":438.0}})
	w.camp().structures.galinheiro.state="reparado"
	w.camp().doors.galinheiro=true
	return w

func balances(w,label: String) -> void:
	var v=w.validate()
	check(v=="","%s: validação %s" % [label,v])
	var r=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,"%s: balanço terrestre C=%s N=%s" % [label,r.landResidualC,r.landResidualN])
	check(absf(r.faunaResidualC)<1e-6 and absf(r.faunaResidualN)<1e-6,"%s: balanço fauna %s %s" % [label,r.faunaResidualC,r.faunaResidualN])

func day(w) -> void:
	# PF-38: o LOD conduz as aves ao cocho exterior e ao abrigo real.
	# A fixture abre de manhã e fecha depois do recolhimento, sem transportar aves.
	w.camp().doors.galinheiro=true
	w.camp().needs.energy=1.0
	w.fill_trough(0.5)
	var until_evening: float=1200.0-float(w.state.minute)
	w.advance(until_evening)
	var poultry: Array=owned(w,"hen")+owned(w,"rooster")
	var inside: bool=true
	for a in poultry:
		inside=inside and PoultryCare.inside_coop(w.camp(),Vector2(float(a.x),float(a.y)))
	check(inside,"aves recolhidas antes de fechar a porta na fixture de choca")
	if not poultry.is_empty():
		w.camp().doors.galinheiro=false
	w.advance(1440.0-until_evening)

func owned(w,kind: String) -> Array:
	var out: Array=[]
	for a in Fauna.alive_of(w.state.fauna,kind):
		if str(a.get("owner",""))!="":
			out.append(a)
	return out

func _init() -> void:
	var w=make()
	var c: Dictionary=w.camp()
	check(c.has("brood") and int(c.brood.eggs)==0,"campanha nova tem reservatório de choca vazio")
	# gates: no rooster -> refused with reason; one rooster only
	check(w.buy("galinha",2.0,"g0").ok,"compra de 2 galinhas")
	var r0=w.brood()
	check(not r0.ok and str(r0.message).contains("ovos"),"choca sem ovos recusada com motivo: "+str(r0.message))
	check(w.buy("galo",1.0,"r0").ok,"compra do galo")
	check(w.buy("racao",80.0,"f0").ok,"ração para a criação")
	check(not w.buy("galo",1.0,"r1").ok,"limite de 1 galo (inclui pedido em trânsito)")
	for i in range(2):
		day(w)
	check(w.collect_delivered().ok,"entrega recebida")
	check(owned(w,"rooster").size()==1 and owned(w,"hen").size()==2,"galo e galinhas chegaram ao galinheiro")
	check(not w.buy("galo",1.0,"r2").ok,"limite de 1 galo com galo no galinheiro")
	# eggs accumulate (hens must reach laying age: bought adult at age 200)
	for i in range(8):
		day(w)
	check(int(c.nest.eggs)>=1,"as galinhas botam ovos (%d no ninho)" % int(c.nest.eggs))
	balances(w,"antes da choca")
	# rooster missing -> refused; restore afterwards (use a copy of the world state via save round trip)
	var saved=Save.encode(w.state)
	var roosters=owned(w,"rooster")
	var rid: int=int(roosters[0].id)
	roosters[0].alive=false
	var r1=w.brood()
	check(not r1.ok and str(r1.message).contains("galo"),"sem galo a choca é recusada com motivo: "+str(r1.message))
	roosters[0].alive=true
	# start the brood
	var eggs0: int=int(c.nest.eggs)
	var nest_c0: float=float(c.nest.C)
	var r2=w.brood()
	check(r2.ok,"choca iniciada: "+str(r2.message))
	var n_set: int=int(c.brood.eggs)
	check(n_set>=1 and n_set<=4 and int(c.nest.eggs)==eggs0-n_set,"ovos saíram do ninho para a choca (%d)" % n_set)
	check(absf((nest_c0-float(c.nest.C))-float(c.brood.C))<1e-9,"o carbono dos ovos choca é o mesmo que saiu do ninho")
	check(not w.brood().ok and str(w.brood().message).contains("andamento"),"segunda choca simultânea recusada")
	var hen=Fauna.find(w.state.fauna,int(c.brood.hen))
	check(hen!=null and bool(hen.get("brooding",false)),"a galinha escolhida está chocando")
	balances(w,"início da choca")
	# the broody hen stops laying; the other hen keeps going (laid counter grows slower than 2 hens)
	var laid0: int=int(c.counters.eggsLaid)
	var chicks0: int=0
	var chicks_seen: int=0
	for d in range(Fauna.BROOD_DAYS+1):
		day(w)
		if int(c.brood.eggs)==0 and chicks0==0:
			chicks0=1
			notes["choca_encerrou_no_dia"]=d
			notes["hen_hungry"]=int(hen.hungryDays) if hen!=null else -1
			notes["births"]=int(w.state.fauna.births)
		for a in w.state.fauna.animals:
			if a.alive and bool(a.get("chick",false)):
				chicks_seen=maxi(chicks_seen,1)
	var laid1: int=int(c.counters.eggsLaid)-laid0
	check(laid1<=Fauna.BROOD_DAYS+1,"somente a outra galinha botou durante a choca (%d ovos em 22 dias)" % laid1)
	var chicks=[]
	for a in w.state.fauna.animals:
		if a.alive and bool(a.get("chick",false)):
			chicks.append(a)
	notes["ovos_postos"]=n_set
	notes["pintinhos"]=chicks.size()
	check(int(c.brood.eggs)==0,"choca encerrada após 21 dias")
	check(chicks.size()<=n_set,"nascem no máximo os ovos postos (%d de %d)" % [chicks.size(),n_set])
	check(chicks.size()>=maxi(1,n_set-2) and int(c.counters.get("chicks",0))==chicks.size(),"ao menos %d pintinhos nasceram e a contagem confere (%d)" % [maxi(1,n_set-2),chicks.size()])
	check(not bool(hen.get("brooding",false)),"a galinha deixa o ninho depois da choca")
	balances(w,"após a eclosão")
	# chicks grow with feed: matter moves reserve->body, never created
	if not chicks.is_empty():
		var ch=chicks[0]
		check(str(ch.owner)=="player" and int(ch.motherId)==int(hen.id),"pintinho é do jogador e filho da galinha")
		check(ch.C<Fauna.SPECIES[ch.kind].body*0.4,"pintinho nasce pequeno")
		var c0: float=float(ch.C)
		for d in range(60):
			day(w)
		ch=Fauna.find(w.state.fauna,int(ch.id))
		check(ch!=null and ch.alive and ch.C>c0*2.0,"pintinho alimentado cresce (%.3f -> %.3f kg C)" % [c0,float(ch.C) if ch!=null else -1.0])
		balances(w,"pintinhos crescendo")
		# starved chicks fall behind: no feed, no growth
	# save/load in the middle of a new brood
	if int(c.nest.eggs)>=1:
		var r3=w.brood()
		if r3.ok:
			for d in range(6):
				day(w)
			var dec=Save.decode(Save.encode(w.state))
			check(dec.has("state"),"save no meio da choca: "+str(dec.get("error")))
			var w2=WorldSim.new()
			w2.setup(dec.get("state",{}))
			for d in range(18):
				day(w)
				day(w2)
			var dd: String=WT.deep_diff(w.state.fauna,w2.state.fauna,"")
			check(dd=="","após carregar a choca evolui igual: "+dd)
			check(WT.deep_diff(w.state.farm.campaign,w2.state.farm.campaign,"")=="","campanha igual após carregar a choca")
	# abandoned brood: the rooster dies -> eggs return to the soil, matter conserved
	var w3=make()
	w3.buy("galinha",2.0,"a0")
	w3.buy("galo",1.0,"a1")
	w3.buy("racao",30.0,"a2")
	for i in range(2):
		day(w3)
	w3.collect_delivered()
	for i in range(9):
		day(w3)
	if int(w3.camp().nest.eggs)>=1:
		var ok3=w3.brood()
		check(ok3.ok,"segunda choca: "+str(ok3.message))
		var returned0: float=float(w3.state.fauna.ledger.returnedC)
		var rr=owned(w3,"rooster")
		Fauna.die(w3.state.fauna,rr[0],"predation")
		day(w3)
		check(int(w3.camp().brood.eggs)==0,"sem galo a choca é abandonada")
		check(float(w3.state.fauna.ledger.returnedC)>returned0,"ovos abandonados devolvem carbono ao solo")
		balances(w3,"choca abandonada")
	# territorial guard: only a rooster gives the alarm; about 45% of nights
	var wg=make()
	wg.buy("galo",1.0,"g1")
	wg.buy("racao",10.0,"g2")
	for i in range(2):
		day(wg)
	wg.collect_delivered()
	var alarms: int=0
	var alarms_none: int=0
	for d in range(300):
		if Fauna.rooster_guard(wg.state.fauna,d):
			alarms+=1
	var rr0=owned(wg,"rooster")
	check(rr0.size()==1,"galo para a guarda")
	rr0[0].alive=false
	for d in range(300):
		if Fauna.rooster_guard(wg.state.fauna,d):
			alarms_none+=1
	notes["alarmes_300_noites"]=alarms
	check(alarms>=90 and alarms<=180,"o galo dá alarme em cerca de 45%% das noites (%d de 300)" % alarms)
	check(alarms_none==0,"sem galo não há alarme")
	# shelter: the repaired coop halves cold stress, so sheltered hens burn less reserve in a cold spell (same hens, only the structure differs)
	var ws=make()
	var wu=make()
	wu.camp().structures.galinheiro.state="ruina"
	# Contraste térmico isolado: mesmo ponto dentro do piso canônico, só a reforma varia.
	var shelter: Vector2=PoultryCare.shelter_point(ws.camp())
	for w_ in [ws,wu]:
		Fauna.spawn_hen(w_.state.fauna,shelter.x,shelter.y)
	var ra: Dictionary=Fauna.alive_of(ws.state.fauna,"hen")[0]
	var rb: Dictionary=Fauna.alive_of(wu.state.fauna,"hen")[0]
	check(PoultryCare.sheltered(ws.state.farm,ra) and not PoultryCare.sheltered(wu.state.farm,rb),"fixture térmica distingue abrigo reformado de ruína na mesma posição")
	var res0: float=float(ra.reserve.C)
	for i in range(2):
		Fauna.metabolize(ws.state.fauna,ws.state.farm,1440.0,-6.0)
		Fauna.metabolize(wu.state.fauna,wu.state.farm,1440.0,-6.0)
	check(res0>float(ra.reserve.C),"a reserva é de fato consumida")
	notes["reserva_abrigada_vs_exposta"]=[snappedf(float(ra.reserve.C),0.001),snappedf(float(rb.reserve.C),0.001)]
	check(float(ra.reserve.C)>float(rb.reserve.C),"galinha abrigada gasta menos reserva no frio (%.3f contra %.3f kg C)" % [float(ra.reserve.C),float(rb.reserve.C)])
	print("M09_CHOCAR ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M09_CHOCAR_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
