extends SceneTree
## M09.2 fishing: godot --headless --path godot -s res://scripts/tests/pesca_tests.gd
## fish stock grows from the water's detritus (aquatic ledger), catches remove real matter, mortality returns it, overfishing is self-limiting, balances hold.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Aquatic=preload("res://scripts/aquatic.gd")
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
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

func aq_ok(w,label: String) -> void:
	check(Aquatic.validate(w.state.aquatic),"%s: balanço aquático (C/N/água/O2) íntegro" % label)
	var v=w.validate()
	check(v=="","%s: validação %s" % [label,v])
	var r=w.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6,"%s: balanço terrestre" % label)

func total_cn(w) -> Array:
	var a=Aquatic.totals(w.state.aquatic)
	var c: Dictionary=w.camp()
	var inv=Campaign.inventory_totals(c)
	return [float(a.C)+float(c.fish.C)+inv.C,float(a.N)+float(c.fish.N)+inv.N]

func _init() -> void:
	var w=make()
	var c: Dictionary=w.camp()
	check(float(c.fish.C)==0.0,"o riacho começa sem estoque de peixes pescáveis")
	var aq0=Aquatic.totals(w.state.aquatic)
	for d in range(30):
		w.advance(1440.0)
		c.needs.energy=1.0
	aq_ok(w,"30 dias")
	check(float(c.fish.C)>0.05,"o estoque de peixes cresceu (%.3f kg C) tomando carbono do detrito" % float(c.fish.C))
	check(float(w.state.aquatic.ledger.carbonOut)>0.0 and float(w.state.aquatic.ledger.nitrogenOut)>0.0,"o crescimento aparece como saída no livro do modelo aquático")
	check(float(c.fish.C)<=Campaign.FISH_CAP_C+1e-9,"estoque respeita o teto sustentável")
	# fishing: success/failure follow the stock; the matter of a catch comes from the stock exactly
	var fish_c0: float=float(c.fish.C)
	var tot0=total_cn(w)
	var caught=0
	var tries=0
	while caught<3 and tries<80:
		tries+=1
		c.needs.energy=1.0
		var r=w.fish()
		check(r.ok,"tentativa de pesca válida: "+str(r.message))
		if bool(r.get("caught",false)):
			caught+=1
	check(caught>=1,"pescou (%d peixes em %d tentativas)" % [caught,tries])
	notes["tentativas_para_3"]=tries
	var tot1=total_cn(w)
	check(absf(tot1[0]-tot0[0])<1e-9 and absf(tot1[1]-tot0[1])<1e-9,"pescar apenas move matéria (água+peixes+inventário constantes)")
	check(float(c.fish.C)<fish_c0 and Campaign.qty(c,"peixe")>=0.29*float(caught),"o peixe sai do estoque e vai para o inventário")
	# overfishing is self limiting (no free fish): drain the stock, then fishing says so and the stock recovers slowly
	var guard=0
	while float(c.fish.C)>0.02 and guard<400:
		guard+=1
		c.needs.energy=1.0
		c.inv.erase("peixe")
		w.fish()
	var empty=w.fish()
	check(empty.ok and not bool(empty.get("caught",true)) and str(empty.message).contains("peixes"),"com o estoque esgotado a pesca informa a causa: "+str(empty.message))
	var after: float=float(c.fish.C)
	for d in range(10):
		w.advance(1440.0)
	check(float(c.fish.C)>after,"o estoque se recupera com o tempo (%.3f -> %.3f)" % [after,float(c.fish.C)])
	aq_ok(w,"após pesca excessiva")
	# gates and skill
	c.needs.energy=0.05
	check(not w.fish().ok,"cansado demais para pescar")
	c.needs.energy=1.0
	check(Campaign.price_sell(c,"peixe",5)>0,"o mercado compra peixe")
	# save round trip
	var dec=Save.decode(Save.encode(w.state))
	check(dec.has("state"),"save com peixes: "+str(dec.get("error")))
	var w2=WorldSim.new()
	w2.setup(dec.get("state",{}))
	for i in range(8):
		w.advance(1440.0)
		w2.advance(1440.0)
	var dd: String=WT.deep_diff(w.state,w2.state,"")
	check(dd=="","após carregar a pesca/peixes evoluem de forma idêntica: "+dd)
	print("M09_PESCA ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M09_PESCA_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
