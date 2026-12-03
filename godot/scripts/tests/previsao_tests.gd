extends SceneTree
## M17 IV-19: previsão offline determinística (hoje+3), pura, igual à simulação, com onda de frio e conselhos facultativos sem recompensa/penalidade.
const Prev=preload("res://scripts/sim/previsao.gd")
const Climate=preload("res://scripts/sim/climate.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var fails: int=0

func check(ok: bool,msg: String) -> void:
	if not ok:
		fails+=1
		print("FALHA: ",msg)

func _initialize() -> void:
	var world=S.make({"profile":"campaign","seed":4242})
	var state: Dictionary=world.state
	var seed: int=int(state.seed)
	# 1. pura: nada muda no estado, na semente, no relógio
	var h0: int=JSON.stringify(state).hash()
	var f=Prev.forecast(state)
	var f2=Prev.forecast(state)
	Prev.conselhos(state)
	Prev.linha_hud(state)
	check(JSON.stringify(state).hash()==h0,"previsão e conselhos não alteram o estado")
	check(JSON.stringify(f)==JSON.stringify(f2),"previsão determinística")
	check(f.dias.size()==4 and int(f.dias[0].offset)==0 and int(f.dias[3].offset)==3,"hoje + 3 dias")
	# 2. igual à simulação ao longo de 3 anos (inclui cold_snap)
	var snaps: int=0
	var rains: int=0
	for d in range(0,365*3,1):
		var ff=Prev.forecast(state,d)
		for e in ff.dias:
			var real=Prev.clima_dia(state,int(e.dia))
			if absf(float(e.tempC)-float(real.tempC))>1e-6 or absf(float(e.rainMm)-float(real.rainMm))>1e-6:
				check(false,"D+%d difere do clima real no dia %d" % [e.offset,e.dia])
				break
			if float(e.cold_snap)<-0.5:
				snaps+=1
			if float(e.rainMm)>0.0:
				rains+=1
	check(snaps>0,"a previsão enxerga ondas de frio (%d)" % snaps)
	check(rains>100,"a previsão enxerga chuva (%d)" % rains)
	# 3. mesma semente => mesma previsão; outra semente => diferente em algum ponto
	var other: Dictionary=state.duplicate(true)
	other.seed=seed+1
	var diff: bool=false
	for d in range(0,60):
		if JSON.stringify(Prev.forecast(state,d))!=JSON.stringify(Prev.forecast(other,d)):
			diff=true
			break
	check(diff,"sementes diferentes dão previsões diferentes")
	# 4. linguagem de possibilidade: sem imperativo/ordem nos conselhos
	var scen: Array=[]
	if state.farm.has("campaign"):
		var st2: Dictionary=state.duplicate(true)
		# força um dia com chuva próxima, horta seca e lenha baixa
		for d in range(0,365):
			var fx=Prev.forecast(st2,d)
			if float(fx.dias[1].rainMm)>=Prev.CHUVA_MM and float(fx.dias[1].tempC)>0.5:
				st2.farm.world.day=d
				break
		var c: Dictionary=st2.farm.campaign
		var cons=Prev.conselhos(st2)
		for k in cons:
			check(str(k.tom)=="possibilidade","conselho em tom de possibilidade: "+str(k.id))
			var t: String=str(k.texto).to_lower()
			check(t.find("deve")<0 or t.find("deve haver")>=0 or t.find("deve se")>=0,"sem ordem: "+t)
			check(t.find("você precisa")<0 and t.find("obrigat")<0 and t.find("recompensa")<0 and t.find("penal")<0,"sem pressão: "+t)
		var h1: int=JSON.stringify(st2).hash()
		Prev.conselhos(st2)
		check(JSON.stringify(st2).hash()==h1,"conselhos não executam nada sozinhos")
	# 5. ocultar
	var st3: Dictionary=state.duplicate(true)
	check(Prev.visivel(st3) and Prev.linha_hud(st3)!="","visível por padrão")
	Prev.set_visivel(st3,false)
	check(not Prev.visivel(st3) and Prev.linha_hud(st3)=="","pode ser ocultada")
	Prev.set_visivel(st3,true)
	check(Prev.linha_hud(st3)!="","pode voltar a aparecer")
	print("M17_PREVISAO_OK" if fails==0 else "M17_PREVISAO_FALHAS=%d" % fails)
	quit(0 if fails==0 else 1)
