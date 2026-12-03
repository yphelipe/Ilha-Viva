extends SceneTree
## M12 solo vivo: godot --headless --path godot -s res://scripts/tests/solo_tests.gd
## Causalidade ecológica: substrato, compactação por pisoteio, infiltração, poça, erosão que conserva C/N, recuperação, cadeia chuva->solo->planta->animal, save/migração.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Solo=preload("res://scripts/sim/solo_vivo.gd")
const Land=preload("res://scripts/sim/land.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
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

func rain(mm: float) -> Dictionary:
	return {"rainMm":mm,"tempC":14.0,"light":0.5,"month":4,"daylightHours":13.0}

func _init() -> void:
	var w=make()
	var farm: Dictionary=w.state.farm
	Solo.ensure(farm)
	# ---- substrate: deterministic, valid fractions, sandier near the channel than on the slopes
	var sand_mid: float=0.0
	var sand_edge: float=0.0
	var n_mid: int=0
	var n_edge: int=0
	for i in range(farm.world.cells.size()):
		var s: Dictionary=farm.world.cells[i].soil
		check(float(s.sand)>=0.0 and float(s.clay)>=0.0 and float(s.gravel)>=0.0 and absf(float(s.sand)+float(s.clay)+float(s.gravel)-1.0)<1e-9,"substrato válido na célula %d" % i)
		var u: float=float(i%8)/7.0
		var v: float=float(i/8)/6.0
		var valley: float=0.49+0.14*sin(v*6.3)
		if absf(u-valley)<0.12:
			sand_mid+=float(s.sand)
			n_mid+=1
		elif absf(u-valley)>0.35:
			sand_edge+=float(s.sand)
			n_edge+=1
	check(n_mid>0 and n_edge>0 and sand_mid/float(n_mid)>sand_edge/float(n_edge),"o leito é mais arenoso que as encostas (%.2f contra %.2f)" % [sand_mid/float(maxi(n_mid,1)),sand_edge/float(maxi(n_edge,1))])
	check(WT.deep_diff(Solo.ensure(make().state.farm),Solo.ensure(make().state.farm),"")=="","substrato determinístico entre mundos")
	# ---- compaction cuts infiltration and raises runoff under the same rain (same world, only the wear differs)
	var a=make().state.farm
	var b=make().state.farm
	Solo.ensure(a)
	Solo.ensure(b)
	var wear: PackedByteArray=PackedByteArray()
	wear.resize(Solo.GW*Solo.GH)
	wear.fill(255)
	b.solo.wear=wear
	var fa: Dictionary={"animals":[]}
	Solo.daily(a,fa)
	Solo.daily(b,fa)
	var ia: float=0.0
	var ib: float=0.0
	var ca: float=0.0
	var cb: float=0.0
	for i in range(a.world.cells.size()):
		ia+=float(a.world.cells[i].soil.infil)
		ib+=float(b.world.cells[i].soil.infil)
		ca+=float(a.world.cells[i].soil.compact)
		cb+=float(b.world.cells[i].soil.compact)
		check(float(b.world.cells[i].soil.infil)<=float(a.world.cells[i].soil.infil)+1e-9,"compactar nunca aumenta a infiltração (célula %d)" % i)
	check(cb/56.0>0.8 and ca/56.0<0.1,"pisoteio máximo compacta o solo (%.2f contra %.2f)" % [cb/56.0,ca/56.0])
	check(ib<ia*0.7,"compactação reduz a infiltração média (%.2f contra %.2f)" % [ib/56.0,ia/56.0])
	var ra=Land.world_advance(a.world,rain(45.0),true)
	var rb=Land.world_advance(b.world,rain(45.0),true)
	check(not ra.is_empty() and not rb.is_empty(),"passo de solo aceito")
	check(float(rb.last.ledger.routed+rb.last.ledger.outflow)>float(ra.last.ledger.routed+ra.last.ledger.outflow),"a mesma chuva escorre mais no solo compactado (%.1f contra %.1f mm)" % [float(rb.last.ledger.routed+rb.last.ledger.outflow),float(ra.last.ledger.routed+ra.last.ledger.outflow)])
	var surf_a: float=0.0
	var surf_b: float=0.0
	for c in ra.cells:
		surf_a+=float(c.surface)
	for c in rb.cells:
		surf_b+=float(c.surface)
	notes["poca_total_mm_normal_compactado"]=[snappedf(surf_a,0.1),snappedf(surf_b,0.1)]
	# ---- erosion: same slope, bare ground loses more litter than covered ground; totals of C and N unchanged
	var e1=make().state.farm
	var e2=make().state.farm
	for pair in [[e1,0.0],[e2,0.7]]:
		var f: Dictionary=pair[0]
		Solo.ensure(f)
		for c in f.world.cells:
			c.soil.litterC=0.5
			c.soil.litterN=0.02
			c.soil.plantC=float(pair[1])
			c.surface=30.0
	var t1=Land.totals(e1.world)
	Solo.after_step(e1)
	Solo.after_step(e2)
	var t1b=Land.totals(e1.world)
	check(absf(t1b.C-t1.C)<1e-9 and absf(t1b.N-t1.N)<1e-9,"a erosão só desloca matéria: C e N totais iguais")
	check(float(e1.solo.erodido)>0.0,"há erosão em encostas com água na superfície (%.4f kg C)" % float(e1.solo.erodido))
	check(float(e1.solo.erodido)>float(e2.solo.erodido)*1.5,"solo nu perde mais que solo coberto (%.4f contra %.4f)" % [float(e1.solo.erodido),float(e2.solo.erodido)])
	var dry=make().state.farm
	Solo.ensure(dry)
	Solo.after_step(dry)
	check(float(dry.solo.erodido)==0.0,"sem água na superfície não há erosão")
	# ---- footsteps and cows trample; vegetation and moisture let the ground recover
	var t=make().state.farm
	Solo.ensure(t)
	var p: Vector2=Vector2(500,300)
	for i in range(40):
		Solo.step_on(t,p,18.0)
	var idx: int=Solo.wear_idx(p)
	check(int(t.solo.wear[idx])>150,"o caminho repetido desgasta o chão (%d/255)" % int(t.solo.wear[idx]))
	var before: int=int(t.solo.wear[idx])
	for c in t.world.cells:
		c.soil.plantC=0.6
		c.soil.water=90.0
	for i in range(30):
		Solo.daily(t,{"animals":[]})
	check(int(t.solo.wear[idx])<before*0.5,"com vegetação e umidade o desgaste se recupera (%d -> %d)" % [before,int(t.solo.wear[idx])])
	var dryground=make().state.farm
	Solo.ensure(dryground)
	for i in range(40):
		Solo.step_on(dryground,p,18.0)
	var b2: int=int(dryground.solo.wear[idx])
	for c in dryground.world.cells:
		c.soil.plantC=0.0
		c.soil.water=45.0
	for i in range(30):
		Solo.daily(dryground,{"animals":[]})
	check(int(dryground.solo.wear[idx])>int(t.solo.wear[idx]),"sem vegetação e com seca o chão cura mais devagar (%d contra %d)" % [int(dryground.solo.wear[idx]),int(t.solo.wear[idx])])
	var cows=make().state.farm
	Solo.ensure(cows)
	var herd={"animals":[{"alive":true,"kind":"cow","x":500.0,"y":300.0,"owner":"player"}]}
	for i in range(10):
		Solo.daily(cows,herd)
	check(int(cows.solo.wear[Solo.wear_idx(Vector2(500,300))])>int(Solo.ensure(make().state.farm).wear[0])+40,"a vaca do jogador pisoteia o pasto")
	# wet ground is damaged faster than dry ground by the same footsteps
	var wet=make().state.farm
	var dr=make().state.farm
	Solo.ensure(wet)
	Solo.ensure(dr)
	for c in wet.world.cells:
		c.soil.water=105.0
	for c in dr.world.cells:
		c.soil.water=46.0
	for i in range(5):
		Solo.step_on(wet,p,16.0)
		Solo.step_on(dr,p,16.0)
	check(int(wet.solo.wear[idx])>int(dr.solo.wear[idx])+10,"solo molhado estraga mais rápido (%d contra %d)" % [int(wet.solo.wear[idx]),int(dr.solo.wear[idx])])
	# ---- chain: wetter soil -> more plant growth -> larger herbivore capacity (same weather, only the water differs)
	var wa=make()
	var wb=make()
	for d in range(25):
		for c in wb.state.farm.world.cells:
			c.soil.water=maxf(5.0,float(c.soil.water)-22.0)       # drought in world B only (water-limited growth)
		wa.advance(1440.0)
		wb.advance(1440.0)
	var pc_a: float=0.0
	var pc_b: float=0.0
	for c in wa.state.farm.world.cells:
		pc_a+=float(c.soil.plantC)
	for c in wb.state.farm.world.cells:
		pc_b+=float(c.soil.plantC)
	check(pc_a>pc_b,"com água suficiente a vegetação cresce mais que na seca (%.2f contra %.2f kg C/m2 somados)" % [pc_a,pc_b])
	check(Fauna.capacity(wa.state.fauna,wa.state.farm,"rabbit")>=Fauna.capacity(wb.state.fauna,wb.state.farm,"rabbit"),"mais vegetação sustenta ao menos tantos herbívoros")
	notes["plantC_umido_seco"]=[snappedf(pc_a,0.01),snappedf(pc_b,0.01)]
	# ---- long run: balances stay exact with the soil hooks active, save/load and migration of an old save
	var lw=make()
	for d in range(60):
		lw.advance(1440.0)
	var r=lw.report()
	check(absf(r.landResidualC)<1e-6 and absf(r.landResidualN)<1e-6 and absf(r.faunaResidualC)<1e-6,"balanços de 60 dias com o solo vivo ativo: C=%s N=%s" % [r.landResidualC,r.landResidualN])
	check(lw.validate()=="","mundo válido: "+lw.validate())
	check(float(lw.state.farm.solo.erodido)>=0.0 and int(lw.state.farm.solo.dias)>=59,"o solo vivo rodou todos os dias")
	var dec=Save.decode(Save.encode(lw.state))
	check(dec.has("state"),"save com solo vivo decodifica: "+str(dec.get("error")))
	if dec.has("state"):
		var w2=WorldSim.new()
		w2.setup(dec.state)
		for d in range(10):
			lw.advance(1440.0)
			w2.advance(1440.0)
		check(WT.deep_diff(lw.state.farm.solo,w2.state.farm.solo,"")=="","após carregar, o solo evolui igual")
	var old=make()
	for d in range(5):
		old.advance(1440.0)
	old.state.farm.erase("solo")
	for c in old.state.farm.world.cells:
		for k in ["sand","clay","gravel","compact","eroded","infil"]:
			c.soil.erase(k)
	for d in range(3):
		old.advance(1440.0)
	check(old.state.farm.has("solo") and old.state.farm.world.cells[0].soil.has("sand") and old.validate()=="","save antigo migra aditivamente e continua válido")
	# M17: o clima é regional; o povoado e a mata recebem a MÉDIA da simulação (pura, sem alterar o estado)
	var rf: Dictionary=lw.state.farm
	var h_before: int=JSON.stringify(rf).hash()
	var reg: Image=Solo.regional_coarse(rf)
	check(JSON.stringify(rf).hash()==h_before,"mapa regional não altera o estado")
	check(reg.get_width()==2 and reg.get_height()==2,"mapa regional 2x2")
	var avg_wet: float=0.0
	for c in rf.world.cells:
		avg_wet+=Solo._wet(c.soil)
	avg_wet/=float(rf.world.cells.size())
	check(absf(reg.get_pixel(1,1).r-avg_wet)<1e-5,"umidade regional = média das células")
	var dry_farm: Dictionary=make().state.farm
	Solo.ensure(dry_farm)
	for c in dry_farm.world.cells:
		c.surface=0.0
	for c in rf.world.cells:
		c.surface=30.0
	check(Solo.regional_coarse(rf).get_pixel(0,0).g>Solo.regional_coarse(dry_farm).get_pixel(0,0).g,"poças regionais crescem com a água em superfície")
	var sm=Solo.summary(lw.state.farm,Vector2(500,300))
	notes["resumo_celula"]=sm
	print("M12_SOLO ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M12_SOLO_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
